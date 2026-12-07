import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'air_quality_widgets.dart';
import 'favorites_widgets.dart';
import 'navigation.dart';

class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(FavoritesScope.of(context).readInvite());
    });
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
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('확인'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _connect() async {
    final c = FavoritesScope.of(context);
    if (!await _confirm(
      '다른 기기의 목록으로 연결할까요?',
      '현재 목록을 합치거나 삭제하지 않고 연결한 목록으로 전환합니다. 본인이 생성한 코드만 입력해 주세요.',
    )) {
      return;
    }
    if (!mounted) return;
    await c.connect(_code.text);
    if (!mounted) return;
    if (c.failure == null) {
      _code.clear();
      AppNavigationScope.of(context)?.value = 0;
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('연결되었습니다. 같은 목록을 사용합니다.')));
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
    return Scaffold(
      appBar: AppBar(title: const Text(FavoriteStrings.sync)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  '내 다른 기기에서도 같은 즐겨찾기',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  '이메일이나 전화번호 없이 연결합니다. 기기마다 익명 계정은 다르며, 연결한 계정만 같은 목록에 접근합니다.',
                ),
                const SizedBox(height: 16),
                if (!_enterCode) const FavoritesStatus(),
                const SizedBox(height: 16),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('새 코드 만들기')),
                    ButtonSegment(value: true, label: Text('코드 입력')),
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
                    child: const Text('클라우드 연결 확인'),
                  ),
                ] else ...[
                  if (!_enterCode)
                    WhiteCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            c.isOwner ? '내 목록의 연결 코드' : '다른 기기의 목록에 연결됨',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          if (c.isOwner) ...[
                            const Text(FavoriteStrings.codeNotice),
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
                                    ? '유효 시간 ${seconds ~/ 60}분 ${seconds % 60}초 · 사용 여부는 서버에서 확인'
                                    : '만료된 코드입니다. 새 코드를 만들어 주세요.',
                                textAlign: TextAlign.center,
                              ),
                              TextButton.icon(
                                onPressed: seconds > 0
                                    ? () async {
                                        await Clipboard.setData(
                                          ClipboardData(text: invite.code),
                                        );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                                const SnackBar(
                                                  content: Text('코드를 복사했습니다.'),
                                                ),
                                              );
                                        }
                                      }
                                    : null,
                                icon: const Icon(Icons.copy),
                                label: const Text('코드 복사'),
                              ),
                            ],
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: c.busy ? null : c.createInvite,
                              child: const Text('새 코드 발급'),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              '새 코드를 만들면 이전 코드는 사용할 수 없습니다. 이미 연결한 기기의 권한은 유지됩니다.',
                            ),
                          ] else ...[
                            const Text('새 연결 코드는 목록을 만든 기기에서 발급할 수 있습니다.'),
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: c.busy ? null : c.returnToOwnList,
                              child: const Text('내 원래 목록으로 돌아가기'),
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
                            '다른 기기의 코드 입력',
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
                            decoration: const InputDecoration(
                              labelText: '연결 코드',
                              hintText: '영문·숫자 6자리',
                              border: OutlineInputBorder(),
                            ),
                            onSubmitted: (_) {
                              if (!c.busy) unawaited(_connect());
                            },
                          ),
                          const SizedBox(height: 8),
                          const FavoritesStatus(),
                          FilledButton(
                            onPressed: c.busy ? null : _connect,
                            child: const Text('연결'),
                          ),
                        ],
                      ),
                    ),
                  if (!_enterCode && c.snapshot != null) ...[
                    FilledButton.icon(
                      onPressed: c.busy
                          ? null
                          : () {
                              AppNavigationScope.of(context)?.value = 0;
                              Navigator.of(context).popUntil((route) => route.isFirst);
                            },
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('이 목록으로 계속'),
                    ),
                  ],
                  if (!_enterCode && c.isOwner && c.snapshot != null) ...[
                    const SizedBox(height: 16),
                    WhiteCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '연결된 익명 계정 ${c.snapshot!.memberUids.length}개',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            '이 기기의 계정은 유지됩니다. 접근을 해제한 기기는 새 코드로 다시 연결해야 합니다.',
                          ),
                          for (final uid in c.snapshot!.memberUids.where(
                            (id) => id != c.session!.uid,
                          ))
                            TextButton.icon(
                              onPressed: c.busy
                                  ? null
                                  : () async {
                                      if (await _confirm(
                                        '이 기기의 접근을 해제할까요?',
                                        '해당 익명 계정은 이 목록을 더 이상 읽거나 수정할 수 없습니다. 즐겨찾기 목록 자체는 유지됩니다.',
                                      )) {
                                        await c.revoke(uid);
                                      }
                                    },
                              icon: const Icon(Icons.link_off),
                              label: Text(
                                '기기 …${uid.substring(uid.length > 6 ? uid.length - 6 : 0)} 접근 해제',
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 20),
                const Text(
                  '앱 삭제나 데이터 초기화로 익명 계정을 잃을 수 있습니다. 모든 연결 기기를 잃은 경우 이메일·비밀번호로 복구하는 기능은 없습니다.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
