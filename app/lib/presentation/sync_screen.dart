import 'strings.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'air_quality_widgets.dart';
import 'favorites_widgets.dart';
import 'navigation.dart';
import 'language_controller.dart';

class SyncScreen extends StatefulWidget {
  const SyncScreen({this.onContinue, this.onBack, super.key});
  final Future<bool> Function()? onContinue;
  final Future<bool> Function()? onBack;
  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  final _code = TextEditingController();
  Timer? _clock;
  bool _enterCode = false;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final c = FavoritesScope.of(context);
      if (c.session == null && !c.busy) await c.initialize();
      if (mounted && !c.busy && c.failure == null) await c.readInvite();
    });
  }

  Future<void> _continue() async {
    if (widget.onContinue != null) {
      await widget.onContinue!();
    } else if (mounted) {
      AppNavigationScope.of(context)?.value = 0;
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<bool> _confirm(String title, String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.strings.confirm),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _connect() async {
    final c = FavoritesScope.of(context);
    if (!await _confirm(
      context.strings.connectTitle,
      context.strings.connectHelp,
    )) {
      return;
    }
    if (!mounted) return;
    await c.connect(_code.text);
    if (!mounted) return;
    if (c.failure == null) {
      _code.clear();
      if (widget.onContinue != null) {
        await _continue();
        return;
      }
      AppNavigationScope.of(context)?.value = 0;
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.strings.connectedNotice)));
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = FavoritesScope.of(context);
    final invite = c.invite;
    final seconds = invite?.expiresAt.difference(DateTime.now()).inSeconds ?? 0;
    return PopScope(
      canPop: widget.onBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.onBack != null) unawaited(widget.onBack!());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.strings.sync),
          leading: widget.onBack == null
              ? null
              : BackButton(onPressed: () => widget.onBack!()),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    context.strings.syncHeadline,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  Text(context.strings.anonymousHelp),
                  const SizedBox(height: 16),
                  if (!_enterCode) const FavoritesStatus(),
                  const SizedBox(height: 16),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: false,
                        label: Text(context.strings.createCode),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(context.strings.enterCode),
                      ),
                    ],
                    selected: {_enterCode},
                    showSelectedIcon: false,
                    onSelectionChanged: c.busy
                        ? null
                        : (value) => setState(() => _enterCode = value.single),
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: Colors.white,
                      selectedForegroundColor: skyBlue,
                      side: BorderSide.none,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (c.session == null) ...[
                    FilledButton(
                      onPressed: c.busy ? null : c.initialize,
                      child: Text(context.strings.checkCloud),
                    ),
                  ] else ...[
                    if (!_enterCode)
                      WhiteCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              c.snapshot == null
                                  ? context.strings.cloudChecking
                                  : c.isOwner
                                  ? context.strings.ownCode
                                  : context.strings.linkedList,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            if (c.isOwner) ...[
                              Text(context.strings.codeNotice),
                              if (invite != null) ...[
                                const SizedBox(height: 16),
                                SelectableText(
                                  invite.code,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 4,
                                    color: skyBlue,
                                  ),
                                ),
                                Text(
                                  seconds > 0
                                      ? context.strings.codeTime(
                                          (seconds ~/ 60).toString(),
                                          (seconds % 60).toString(),
                                        )
                                      : context.strings.expiredCode,
                                  textAlign: TextAlign.center,
                                ),
                                TextButton.icon(
                                  onPressed: seconds > 0
                                      ? () async {
                                          await Clipboard.setData(
                                            ClipboardData(text: invite.code),
                                          );
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  context.strings.codeCopied,
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      : null,
                                  icon: const Icon(Icons.copy),
                                  label: Text(context.strings.copyCode),
                                ),
                              ],
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: c.busy ? null : c.createInvite,
                                child: Text(context.strings.issueCode),
                              ),
                              const SizedBox(height: 8),
                              Text(context.strings.newCodeHelp),
                            ] else if (c.snapshot != null) ...[
                              Text(context.strings.ownerCodeOnly),
                              const SizedBox(height: 8),
                              OutlinedButton(
                                onPressed: c.busy ? null : c.returnToOwnList,
                                child: Text(context.strings.ownList),
                              ),
                            ],
                          ],
                        ),
                      ),
                    const SizedBox(height: 16),
                    if (_enterCode)
                      WhiteCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              context.strings.enterOtherCode,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _code,
                              enabled: !c.busy,
                              maxLength: 6,
                              textCapitalization: TextCapitalization.characters,
                              autocorrect: false,
                              enableSuggestions: false,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp('[A-Za-z0-9]'),
                                ),
                              ],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                letterSpacing: 4,
                                fontWeight: FontWeight.w700,
                              ),
                              decoration: InputDecoration(
                                labelText: context.strings.connectionCode,
                                hintText: context.strings.codeHint,
                                border: const OutlineInputBorder(),
                              ),
                              onSubmitted: (_) {
                                if (!c.busy) unawaited(_connect());
                              },
                            ),
                            const SizedBox(height: 8),
                            const FavoritesStatus(),
                            FilledButton(
                              onPressed: c.busy ? null : _connect,
                              child: Text(context.strings.connect),
                            ),
                          ],
                        ),
                      ),
                    if (!_enterCode && c.snapshot != null) ...[
                      FilledButton.icon(
                        onPressed: c.busy ? null : _continue,
                        icon: const Icon(Icons.arrow_forward),
                        label: Text(context.strings.continueList),
                      ),
                    ],
                    if (!_enterCode && c.isOwner && c.snapshot != null) ...[
                      const SizedBox(height: 16),
                      WhiteCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              context.strings.memberCount(
                                c.snapshot!.memberUids.length.toString(),
                              ),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(context.strings.revokeHelp),
                            for (final uid in c.snapshot!.memberUids.where(
                              (id) => id != c.session!.uid,
                            ))
                              TextButton.icon(
                                onPressed: c.busy
                                    ? null
                                    : () async {
                                        if (await _confirm(
                                          context.strings.revokeTitle,
                                          context.strings.revokeBody,
                                        )) {
                                          await c.revoke(uid);
                                        }
                                      },
                                icon: const Icon(Icons.link_off),
                                label: Text(
                                  context.strings.revokeDevice(
                                    uid.substring(
                                      uid.length > 6 ? uid.length - 6 : 0,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 20),
                  Text(context.strings.anonymousLoss),
                  if (widget.onContinue != null) ...[
                    const SizedBox(height: 24),
                    if (LanguageScope.of(context).storageFailure)
                      Text(context.strings.preferencesFailed),
                    OutlinedButton(
                      onPressed: c.busy || LanguageScope.of(context).busy
                          ? null
                          : _continue,
                      child: Text(context.strings.skipSync),
                    ),
                    Text(
                      context.strings.skipSyncHelp,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
