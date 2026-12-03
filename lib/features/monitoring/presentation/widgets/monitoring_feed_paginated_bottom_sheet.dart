import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livestock/core/errors/error_parser.dart';
import 'package:livestock/core/widgets/status_chips.dart';
import 'package:livestock/features/monitoring/data/monitoring_item_model.dart';
import 'package:livestock/features/monitoring/monitoring_provider.dart';
import 'package:livestock/features/monitoring/presentation/widgets/locked_unit_banner.dart';
import 'package:livestock/features/monitoring/presentation/widgets/paginated_list_footer.dart';

import '../../../../core/theme/AppColors.dart';
import '../../../../core/theme/AppTypography.dart';

class MonitoringFeedPaginatedBottomSheet extends ConsumerStatefulWidget {
  final String? lockedUnit;

  const MonitoringFeedPaginatedBottomSheet({super.key, this.lockedUnit});

  @override
  ConsumerState<MonitoringFeedPaginatedBottomSheet> createState() =>
      _MonitoringFeedPaginatedBottomSheetState();
}

class _MonitoringFeedPaginatedBottomSheetState
    extends ConsumerState<MonitoringFeedPaginatedBottomSheet> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        ref.read(paginatedMonitoringFeedStockProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(paginatedMonitoringFeedStockProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Pilih Pakan",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (widget.lockedUnit != null && widget.lockedUnit!.trim().isNotEmpty)
            LockedUnitBanner(lockedUnit: widget.lockedUnit!),
          Expanded(
            child: asyncData.when(
              data: (res) {
                final items = res.data;
                final hasMore = res.canLoadMore;
                final showFooter = hasMore || res.loadMoreError != null;

                if (items.isEmpty) {
                  return const Center(
                    child: Text(
                      "Pakan tidak ditemukan",
                      style: AppTypography.smallNormalGrey,
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  itemCount: items.length + (showFooter ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == items.length) {
                      return PaginatedListFooter(
                        hasMore: hasMore,
                        loadMoreError: res.loadMoreError,
                        scrollController: _scrollController,
                        onLoadMore: () => ref
                            .read(paginatedMonitoringFeedStockProvider.notifier)
                            .loadMore(),
                      );
                    }

                    final item = items[index];
                    final isAllowed = isMonitoringUnitAllowed(
                      item.uom,
                      widget.lockedUnit,
                      fallbackUom: 'Karung',
                    );

                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: isAllowed ? () => Navigator.pop(context, item) : null,
                      child: Opacity(
                        opacity: isAllowed ? 1.0 : 0.45,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isAllowed ? null : AppColors.greyBg,
                            border: Border.all(color: AppColors.fieldBorder),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: AppTypography.smallBoldBlack,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "${item.code} • ${item.uom.isNotEmpty ? item.uom : 'Karung'}",
                                      style: AppTypography.xSmallNormalBlack,
                                    ),
                                  ],
                                ),
                              ),
                              StatusChips(
                                text:
                                    "${item.quantity % 1 == 0 ? item.quantity.toInt() : item.quantity} Kuantitas",
                                color: AppColors.success,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(ErrorParser.message(e))),
            ),
          ),
        ],
      ),
    );
  }
}
