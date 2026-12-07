import { readFile } from 'node:fs/promises';
import { before, after, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  doc, collection, getDoc, getDocs, updateDoc, setDoc, deleteDoc,
  writeBatch, runTransaction, serverTimestamp, Timestamp, deleteField,
} from 'firebase/firestore';

let env;
const projectId = 'demo-sky-state';
const anonymous = { firebase: { sign_in_provider: 'anonymous' } };
const db = uid => env.authenticatedContext(uid, anonymous).firestore();
const group = (database, uid) => doc(database, 'favoriteGroups', `group-${uid}`);
const profile = (database, uid) => doc(database, 'profiles', uid);
const invitation = (database, code) => doc(database, 'syncInvites', code);
const catalog = JSON.parse(await readFile('../app/assets/regions_kr.json', 'utf8'));
const aliases = new Set(['geonames-1835847', 'geonames-1838519', 'geonames-1846265']);
const ids = ['seoul', 'busan', 'jeju', ...catalog.regions.map(r => r.id).filter(id => !aliases.has(id))];

before(async () => {
  env = await initializeTestEnvironment({
    projectId,
    firestore: { host: '127.0.0.1', port: 8085, rules: await readFile('firestore.rules', 'utf8') },
  });
});
beforeEach(async () => env.clearFirestore());
after(async () => env?.cleanup());

async function create(uid) {
  const database = db(uid);
  const batch = writeBatch(database);
  batch.set(group(database, uid), {
    ownerUid: uid, members: { [uid]: true }, regionIds: [], activeCode: '',
    createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
  });
  batch.set(profile(database, uid), {
    groupId: `group-${uid}`, ownedGroupId: `group-${uid}`, updatedAt: serverTimestamp(),
  });
  await batch.commit();
  return database;
}

async function issue(database, uid, code) {
  const previous = (await getDoc(group(database, uid))).data().activeCode;
  const batch = writeBatch(database);
  if (previous) batch.delete(invitation(database, previous));
  batch.set(invitation(database, code), {
    groupId: `group-${uid}`, ownerUid: uid, createdAt: serverTimestamp(), claimedBy: '',
  });
  batch.update(group(database, uid), { activeCode: code, updatedAt: serverTimestamp() });
  await batch.commit();
}

async function join(database, uid, code) {
  await runTransaction(database, async tx => {
    const invite = await tx.get(invitation(database, code));
    if (!invite.exists()) throw new Error('Missing code');
    const target = doc(database, 'favoriteGroups', invite.data().groupId);
    tx.update(invite.ref, { claimedBy: uid });
    tx.update(target, { [`members.${uid}`]: true, updatedAt: serverTimestamp() });
    tx.update(profile(database, uid), { groupId: target.id, updatedAt: serverTimestamp() });
  });
}

async function change(database, owner, id, add = true) {
  await runTransaction(database, async tx => {
    const ref = group(database, owner);
    const current = new Set((await tx.get(ref)).data().regionIds);
    if (add) current.add(id); else current.delete(id);
    tx.update(ref, { regionIds: [...current], updatedAt: serverTimestamp() });
  });
}

test('anonymous owner initializes atomically; other UID and unauthenticated reads denied', async () => {
  const a = await create('a');
  await assertSucceeds(getDoc(group(a, 'a')));
  await assertFails(getDoc(group(db('b'), 'a')));
  await assertFails(getDoc(group(env.unauthenticatedContext().firestore(), 'a')));
  await assertFails(getDoc(group(env.authenticatedContext('a', {firebase: {sign_in_provider: 'password'}}).firestore(), 'a')));
  await assertFails(getDoc(profile(db('b'), 'a')));
  await assertFails(getDocs(collection(a, 'favoriteGroups')));
  await assertFails(getDocs(collection(a, 'profiles')));
});

test('20 valid regions accepted; 21, duplicates, arbitrary payloads and ownership takeover denied', async () => {
  const a = await create('a');
  const set = regionIds => updateDoc(group(a, 'a'), {regionIds, updatedAt: serverTimestamp()});
  await assertSucceeds(set(ids.slice(0, 20)));
  await assertFails(set(ids.slice(0, 21)));
  await assertFails(set(['seoul', 'seoul']));
  await assertFails(set(['not-a-region']));
  await assertFails(set(['seoul', 'geonames-1835847']));
  await assertFails(updateDoc(group(a, 'a'), {ownerUid: 'b', updatedAt: serverTimestamp()}));
  await assertFails(updateDoc(group(a, 'a'), {'members.b': true, updatedAt: serverTimestamp()}));
  await assertFails(updateDoc(group(a, 'a'), {other: 'payload', updatedAt: serverTimestamp()}));
  await assertFails(deleteDoc(group(a, 'a')));
  assert.equal((await getDoc(group(a, 'a'))).data().regionIds.length, 20);
});

test('code required for atomic membership; joining grants only one list and preserves the previous list', async () => {
  const a = await create('a'); const b = await create('b'); const c = await create('c');
  await change(b, 'b', 'busan');
  await issue(a, 'a', 'ABC123');
  await assertFails(updateDoc(group(b, 'a'), {'members.b': true, updatedAt: serverTimestamp()}));
  await assertFails(updateDoc(invitation(b, 'ABC123'), {claimedBy: 'b'}));
  await assertFails(getDoc(group(b, 'a')));
  await assertSucceeds(join(b, 'b', 'ABC123'));
  await assertSucceeds(change(b, 'a', 'seoul'));
  assert.deepEqual((await getDoc(group(a, 'a'))).data().regionIds, ['seoul']);
  assert.deepEqual((await getDoc(group(b, 'b'))).data().regionIds, ['busan']);
  assert.equal((await getDoc(profile(b, 'b'))).data().groupId, 'group-a');
  await assertFails(getDoc(group(b, 'c')));
  await assertFails(join(c, 'c', 'ABC123'));
  await assertFails(getDocs(collection(b, 'syncInvites')));
});

test('expiry is checked at server time and rejected join changes nothing', async () => {
  const a = await create('a'); const b = await create('b');
  await issue(a, 'a', 'OLD123');
  await env.withSecurityRulesDisabled(async context => {
    await updateDoc(invitation(context.firestore(), 'OLD123'), {createdAt: Timestamp.fromMillis(Date.now() - 11 * 60_000)});
  });
  await assertFails(join(b, 'b', 'OLD123'));
  assert.equal((await getDoc(profile(b, 'b'))).data().groupId, 'group-b');
  assert.deepEqual((await getDoc(group(a, 'a'))).data().members, {a: true});
});

test('two simultaneous claims allow exactly one joining UID', async () => {
  const a = await create('a'); const b = await create('b'); const c = await create('c');
  await issue(a, 'a', 'ONCE12');
  const results = await Promise.allSettled([join(b, 'b', 'ONCE12'), join(c, 'c', 'ONCE12')]);
  assert.equal(results.filter(r => r.status === 'fulfilled').length, 1);
  assert.equal(Object.keys((await getDoc(group(a, 'a'))).data().members).length, 2);
});

test('rotation invalidates old code, preserves members; revocation blocks reads and writes', async () => {
  const a = await create('a'); const b = await create('b'); const c = await create('c');
  await issue(a, 'a', 'FIRST1'); await join(b, 'b', 'FIRST1');
  await issue(a, 'a', 'SECOND');
  await assertSucceeds(getDoc(group(b, 'a')));
  await assert.rejects(join(c, 'c', 'FIRST1'));
  await assertFails(updateDoc(group(b, 'a'), {'members.a': deleteField(), updatedAt: serverTimestamp()}));
  await assertSucceeds(updateDoc(group(a, 'a'), {'members.b': deleteField(), updatedAt: serverTimestamp()}));
  await assertFails(getDoc(group(b, 'a')));
  await assertFails(change(b, 'a', 'jeju'));
  await assert.rejects(join(b, 'b', 'FIRST1'));
  await assertSucceeds(updateDoc(profile(b, 'b'), {groupId: 'group-b', updatedAt: serverTimestamp()}));
});

test('concurrent adds deduplicate, and two adds at 19 cannot exceed 20', async () => {
  const a = await create('a'); const b = await create('b');
  await issue(a, 'a', 'SHARED'); await join(b, 'b', 'SHARED');
  await Promise.all([change(a, 'a', 'seoul'), change(b, 'a', 'seoul')]);
  assert.deepEqual((await getDoc(group(a, 'a'))).data().regionIds, ['seoul']);
  await updateDoc(group(a, 'a'), {regionIds: ids.slice(0, 19), updatedAt: serverTimestamp()});
  const results = await Promise.allSettled([change(a, 'a', ids[19]), change(b, 'a', ids[20])]);
  assert.equal(results.filter(r => r.status === 'fulfilled').length, 1);
  assert.equal((await getDoc(group(a, 'a'))).data().regionIds.length, 20);
});

test('forged invitation, group switching without membership, and extra owned groups denied', async () => {
  const a = await create('a'); const b = await create('b');
  await assertFails(setDoc(invitation(b, 'FORGED'), {groupId: 'group-a', ownerUid: 'b', createdAt: serverTimestamp(), claimedBy: ''}));
  await assertFails(updateDoc(profile(b, 'b'), {groupId: 'group-a', updatedAt: serverTimestamp()}));
  await assertFails(updateDoc(profile(a, 'a'), {ownedGroupId: 'group-b', updatedAt: serverTimestamp()}));
  await assertFails(setDoc(group(a, 'extra'), {ownerUid: 'a', members: {a: true}, regionIds: [], activeCode: '', createdAt: serverTimestamp(), updatedAt: serverTimestamp()}));
});
