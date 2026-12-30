import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/network/server_reachability_provider.dart';
import 'package:pos_app/core/theme/app_colors.dart';
import 'package:pos_app/core/theme/app_spacing.dart';
import 'package:pos_app/core/theme/app_typography.dart';
import 'package:pos_app/features/pos/presentation/providers/checkout_controller.dart';

/// Franja de aviso que aparece cuando la última petición no llegó al servidor
/// o cuando hay ventas guardadas en la cola local pendientes por enviar.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({this.onRetry, super.key});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(serverOfflineProvider);
    final pendingCount = ref.watch(pendingSalesQueueProvider.select((queue) => queue.length));
    final visible = offline || pendingCount > 0;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: visible
          ? _OfflineBar(offline: offline, pendingCount: pendingCount, onRetry: onRetry)
          : const SizedBox(width: double.infinity),
    );
  }
}

class _OfflineBar extends StatelessWidget {
  const _OfflineBar({required this.offline, required this.pendingCount, this.onRetry});

  final bool offline;
  final int pendingCount;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final message = switch ((offline, pendingCount > 0)) {
      (true, true) => '${Strings.offlineBanner} · ${Strings.pendingSalesQueue(pendingCount)}',
      (true, false) => Strings.offlineBanner,
      (false, true) => Strings.pendingSalesQueue(pendingCount),
      (false, false) => '',
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: AppColors.warningSoft,
        padding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.sm),
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
        child: Row(
          children: [
            Icon(
              offline ? Icons.wifi_off_rounded : Icons.cloud_upload_outlined,
              color: AppColors.warning,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: AppTypography.label.copyWith(fontSize: 13, color: AppColors.warning),
              ),
            ),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(foregroundColor: AppColors.warning),
                child: const Text(Strings.retry),
              ),
          ],
        ),
      ),
    );
  }
}
