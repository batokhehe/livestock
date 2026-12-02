import 'package:flutter/material.dart';
import 'package:livestock/core/errors/error_parser.dart';
import 'package:livestock/core/theme/AppColors.dart';
import 'package:livestock/core/theme/AppTypography.dart';

/// Card error reusable dengan tampilan khusus untuk 403 (Akses Tidak Diizinkan).
class ErrorStateCard extends StatelessWidget {
  final dynamic error;
  final String? message;
  final int? statusCode;
  final VoidCallback? onRetry;
  final bool compact;

  const ErrorStateCard({
    super.key,
    this.error,
    this.message,
    this.statusCode,
    this.onRetry,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final parsed = error != null ? ErrorParser.parse(error) : null;
    final effectiveCode = statusCode ?? parsed?.code;
    final isForbidden = effectiveCode == 403;
    final displayMessage =
        message ?? parsed?.message ?? 'Terjadi kesalahan saat memuat data.';
    final title = isForbidden ? 'Akses Tidak Diizinkan' : 'Gagal Memuat Data';
    final accentColor = isForbidden ? AppColors.primary : AppColors.danger;
    final badgeBg = isForbidden
        ? AppColors.bgColorShadeAwareness
        : AppColors.bgColorShadeError;

    if (compact) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.fieldBorder),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: badgeBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isForbidden ? Icons.lock_outline : Icons.error_outline,
                size: 22,
                color: accentColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.smallBoldBlack,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    displayMessage,
                    style: AppTypography.xSmallNormalGrey,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: onRetry,
                icon: Icon(Icons.refresh, color: accentColor, size: 20),
                tooltip: 'Coba Lagi',
              ),
            ],
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: badgeBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isForbidden ? Icons.lock_outline : Icons.error_outline,
              size: 32,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.mediumBoldBlack,
          ),
          const SizedBox(height: 6),
          Text(
            displayMessage,
            textAlign: TextAlign.center,
            style: AppTypography.xSmallNormalGrey,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
