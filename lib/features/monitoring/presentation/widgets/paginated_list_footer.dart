import 'package:flutter/material.dart';
import 'package:livestock/core/theme/AppColors.dart';
import 'package:livestock/core/theme/AppTypography.dart';

class PaginatedListFooter extends StatefulWidget {
  final bool hasMore;
  final String? loadMoreError;
  final VoidCallback onLoadMore;
  final ScrollController? scrollController;

  const PaginatedListFooter({
    super.key,
    required this.hasMore,
    required this.onLoadMore,
    this.loadMoreError,
    this.scrollController,
  });

  @override
  State<PaginatedListFooter> createState() => _PaginatedListFooterState();
}

class _PaginatedListFooterState extends State<PaginatedListFooter> {
  @override
  void initState() {
    super.initState();
    _scheduleViewportCheck();
  }

  @override
  void didUpdateWidget(covariant PaginatedListFooter oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleViewportCheck();
  }

  void _scheduleViewportCheck() {
    if (!widget.hasMore ||
        widget.loadMoreError != null ||
        widget.scrollController == null) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = widget.scrollController!;
      if (controller.hasClients && controller.position.maxScrollExtent <= 0) {
        widget.onLoadMore();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Gagal memuat data tambahan',
              style: AppTypography.xSmallNormalGrey,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: widget.onLoadMore,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (!widget.hasMore) {
      return const SizedBox.shrink();
    }

    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
