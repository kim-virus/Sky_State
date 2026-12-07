import 'package:flutter/material.dart';

import '../domain/favorites.dart';
import 'air_quality_widgets.dart';
import 'favorites_controller.dart';

class FavoritesScope extends InheritedNotifier<FavoritesController> {
  const FavoritesScope({
    required FavoritesController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);
  static FavoritesController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FavoritesScope>()!.notifier!;
}

class FavoriteStrings {
  static const title = '즐겨찾기';
  static const sync = '기기 간 동기화';
  static const empty = '아직 즐겨찾기가 없습니다';
  static const model = '모델 추정값이며 관측값이 아님';
  static const codeNotice =
      '코드는 10분 동안 한 번만 사용할 수 있습니다. 코드를 아는 사람은 내 즐겨찾기에 연결할 수 있으니 본인의 다른 기기에만 전달하세요.';

  static String error(FavoritesFailureKind kind) => switch (kind) {
    FavoritesFailureKind.configuration => '클라우드 연결 설정이 필요합니다. Firebase 설정과 익명 인증 활성화를 확인해 주세요. 대기질 조회는 계속 사용할 수 있습니다.',
    FavoritesFailureKind.network =>
      '클라우드에 연결하지 못했습니다. 인터넷 연결을 확인한 뒤 다시 시도해 주세요. 기존 목록은 유지됩니다.',
    FavoritesFailureKind.permission =>
      '접근 권한이 없거나 연결 코드가 만료되었습니다. 연결 상태를 확인해 주세요. 권한이 해제된 목록은 표시하지 않습니다.',
    FavoritesFailureKind.limit => '즐겨찾기는 최대 20개입니다. 기존 지역을 삭제한 뒤 추가해 주세요.',
    FavoritesFailureKind.invalidCode =>
      '연결 코드를 확인해 주세요. 영문 대문자와 숫자 6자리를 입력하세요.',
    FavoritesFailureKind.expiredCode =>
      '연결 코드가 만료되었습니다. 원래 기기에서 새 코드를 만들어 주세요.',
    FavoritesFailureKind.usedCode => '이미 사용한 코드입니다. 원래 기기에서 새 코드를 만들어 주세요.',
    FavoritesFailureKind.uncertain =>
      '서버 처리 결과를 아직 확인하지 못했습니다. 연결 상태 확인을 눌러 저장 결과를 다시 조회해 주세요.',
    FavoritesFailureKind.invalidData =>
      '즐겨찾기 자료를 읽지 못했습니다. 앱 버전과 연결 상태를 확인해 주세요.',
    FavoritesFailureKind.service =>
      '즐겨찾기 작업을 완료하지 못했습니다. 기존 목록을 유지하며 다시 시도할 수 있습니다.',
  };
}

class FavoritesStatus extends StatelessWidget {
  const FavoritesStatus({super.key});
  @override
  Widget build(BuildContext context) {
    final c = FavoritesScope.of(context);
    if (c.busy) {
      return WhiteCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
            Text(
              c.slow
                  ? '서버 응답을 기다리고 있습니다. 아직 성공이나 실패가 확정되지 않았습니다.'
                  : '클라우드에서 확인하고 있습니다…',
            ),
          ],
        ),
      );
    }
    if (c.failure case final failure?) {
      return Material(
        color: const Color(0xFF26323F),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                FavoriteStrings.error(failure),
                style: const TextStyle(color: Colors.white),
                semanticsLabel: '안내. ${FavoriteStrings.error(failure)}',
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF9CC9FF),
                  ),
                  onPressed: c.retry,
                  child: Text(
                    failure == FavoritesFailureKind.uncertain ||
                            failure == FavoritesFailureKind.permission
                        ? '연결 상태 확인'
                        : '다시 시도',
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (c.snapshot?.fromCache == true) {
      return const WhiteCard(
        child: Text('마지막으로 확인한 목록입니다. 서버의 최신 상태를 확인하고 있습니다.'),
      );
    }
    return const SizedBox.shrink();
  }
}

class FavoriteButton extends StatelessWidget {
  const FavoriteButton(this.regionId, {this.onManage, super.key});
  final String regionId;
  final VoidCallback? onManage;
  Future<void> _limit(BuildContext context) async {
    final manage = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        icon: const Icon(Icons.error_outline, color: Colors.orange, size: 42),
        title: const Text('즐겨찾기 한도에 도달했습니다'),
        content: const Text('최대 20개까지 저장할 수 있습니다. 기존 지역을 삭제한 뒤 추가해 주세요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('즐겨찾기 관리'),
          ),
        ],
      ),
    );
    if (manage == true && context.mounted) onManage?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = FavoritesScope.of(context);
    final selected = c.contains(regionId);
    return IconButton.filledTonal(
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.redAccent,
      ),
      tooltip: selected ? '즐겨찾기에서 삭제' : '즐겨찾기에 추가',
      onPressed: c.busy
          ? null
          : () async {
              if (c.session == null) await c.initialize();
              if (!context.mounted || c.session == null) return;
              if (!selected &&
                  c.regionIds.length >= FavoritesSnapshot.maximum) {
                await _limit(context);
                return;
              }
              await c.change(regionId, !selected);
              if (!context.mounted) return;
              if (c.failure == FavoritesFailureKind.limit) {
                await _limit(context);
              } else if (c.failure != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(FavoriteStrings.error(c.failure!)),
                    action: SnackBarAction(label: '다시 시도', onPressed: c.retry),
                  ),
                );
              }
            },
      icon: Icon(selected ? Icons.favorite : Icons.favorite_border),
    );
  }
}
