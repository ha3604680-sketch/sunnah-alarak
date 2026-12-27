import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../localization/app_localizations.dart';

/// Graceful offline and error state UI with bilingual text & Retry button.
class ErrorStateWidget extends StatelessWidget {
  final String? title;
  final String? message;
  final bool isOffline;
  final VoidCallback? onRetry;
  final IconData? icon;

  const ErrorStateWidget({
    super.key,
    this.title,
    this.message,
    this.isOffline = false,
    this.onRetry,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final resolvedTitle =
        title ?? (isOffline ? loc.tr('offline_title') : loc.tr('error_title'));
    final resolvedMessage =
        message ?? (isOffline ? loc.tr('offline_desc') : '');

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: isOffline ? AppColors.warningSoft : AppColors.errorSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon ??
                        (isOffline
                            ? Icons.wifi_off_rounded
                            : Icons.error_outline_rounded),
                    color: isOffline ? AppColors.warning : AppColors.error,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  resolvedTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                ),
                if (resolvedMessage.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    resolvedMessage,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
                if (onRetry != null) ...[
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(loc.tr('retry')),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
