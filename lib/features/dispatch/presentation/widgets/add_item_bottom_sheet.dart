import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livestock/app/providers.dart';
import 'package:livestock/core/errors/error_parser.dart';
import 'package:livestock/core/helpers/utils.dart';
import 'package:livestock/core/widgets/search_bar_card.dart';

import '../../../../core/theme/AppColors.dart';
import '../../../../core/theme/AppImages.dart';
import '../../../../core/theme/AppTypography.dart';
import '../../../../core/widgets/two_column_row_card.dart';
import '../../data/model/sales_order_dispatch_item_model.dart';
import '../../data/model/sales_order_dispatch_model.dart';
import '../../dispatch_provider.dart';

class _SoDispatchItemEntry {
  final SalesOrderDispatch order;
  final SalesOrderDispatchItem item;

  const _SoDispatchItemEntry({required this.order, required this.item});

  String get uniqueKey =>
      '${order.id}_${item.salesOrderDetailId}_${item.animalProfileId}_${item.id}';
}

class AddItemBottomSheet extends ConsumerStatefulWidget {
  const AddItemBottomSheet({super.key});

  @override
  ConsumerState<AddItemBottomSheet> createState() => _AddItemBottomSheetState();
}

class _AddItemBottomSheetState extends ConsumerState<AddItemBottomSheet> {
  late final TextEditingController searchCtrl;
  String? _selectedKey;

  @override
  void initState() {
    super.initState();
    searchCtrl = TextEditingController();
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  String _formatTitle(SalesOrderDispatchItem item) {
    final code = item.animalProfileIdCode.trim().isNotEmpty
        ? item.animalProfileIdCode.trim()
        : item.itemCode.trim();
    final name = item.itemName.trim().isNotEmpty
        ? item.itemName.trim()
        : item.animalProfileName.trim();

    if (code.isNotEmpty && name.isNotEmpty) {
      return '$code - $name';
    }
    if (code.isNotEmpty) return code;
    if (name.isNotEmpty) return name;
    return '-';
  }

  String _formatSubtitle(SalesOrderDispatch order) {
    final orderId = order.orderId.trim();
    final recipient = order.recipientName.trim();
    if (orderId.isNotEmpty && recipient.isNotEmpty) {
      return '$orderId • $recipient';
    }
    if (orderId.isNotEmpty) return orderId;
    if (recipient.isNotEmpty) return recipient;
    return '-';
  }

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(soListProvider);
    final activeTab = ref.watch(dispatchSoTabProvider);

    return dataAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Text(
          "Gagal memuat data penjualan\n${ErrorParser.message(error)}",
          textAlign: TextAlign.center,
          style: AppTypography.smallNormalGrey,
        ),
      ),
      data: (d) {
        final selectedItems = ref.watch(dispatchFormProvider).items ?? [];
        final selectedDetailIds = selectedItems
            .where((e) => e.salesOrderDetailId > 0)
            .map((e) => e.salesOrderDetailId)
            .toSet();
        final selectedAnimalIds = selectedItems
            .where((e) => e.animalProfileId > 0)
            .map((e) => e.animalProfileId)
            .toSet();

        final list = <_SoDispatchItemEntry>[];
        for (final order in d) {
          for (final item in order.items) {
            final alreadyAdded =
                (item.salesOrderDetailId > 0 &&
                    selectedDetailIds.contains(item.salesOrderDetailId)) ||
                (item.animalProfileId > 0 &&
                    selectedAnimalIds.contains(item.animalProfileId));
            if (!alreadyAdded) {
              list.add(_SoDispatchItemEntry(order: order, item: item));
            }
          }
        }

        _SoDispatchItemEntry? selectedEntry;
        if (_selectedKey != null) {
          for (final entry in list) {
            if (entry.uniqueKey == _selectedKey) {
              selectedEntry = entry;
              break;
            }
          }
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ===== HEADER =====
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Pilih Hewan", style: AppTypography.mediumBoldBlack),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),

              // ===== SEARCH =====
              SearchBarCard(
                hint: "Cari hewan",
                controller: searchCtrl,
                onChanged: (value) {
                  ref.read(soSearchProvider.notifier).onSearchChanged(value);
                },
                onClear: () {
                  ref.read(soSearchProvider.notifier).onSearchChanged('');
                },
                resetPadding: true,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  _tabItem(ref, DispatchSOTab.all, activeTab),
                  const SizedBox(width: 8),
                  _tabItem(ref, DispatchSOTab.paid, activeTab),
                  const SizedBox(width: 8),
                  _tabItem(ref, DispatchSOTab.unpaid, activeTab),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Text(
                          "Hewan tidak ditemukan",
                          style: AppTypography.smallNormalGrey,
                        ),
                      )
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (_, i) {
                          final entry = list[i];
                          final order = entry.order;
                          final item = entry.item;
                          final isSelected =
                              selectedEntry?.uniqueKey == entry.uniqueKey;
                          final isPaid = order.amountRemainder <= 0;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedKey = entry.uniqueKey;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.fieldBorder,
                                ),
                                color: isSelected
                                    ? AppColors.primary.withOpacity(0.08)
                                    : Colors.white,
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryShade,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Center(
                                          child: Image.asset(
                                            AppImages.icProduct,
                                            width: 24,
                                            height: 24,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    _formatTitle(item),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: AppTypography
                                                        .smallBoldBlack,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                _paymentStatusChip(isPaid),
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              _formatSubtitle(order),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  AppTypography.smallNormalGrey,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: AppColors.fieldBorder,
                                  ),
                                  TwoColumnRowCard(
                                    leftValue: item.city,
                                    leftLabel: "Kota Tujuan",
                                    rightValue: item.dlvDate,
                                    rightLabel: "Tanggal Kirim",
                                  ),
                                  Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: AppColors.fieldBorder,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      0,
                                      16,
                                      0,
                                      0,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Biaya Kirim",
                                          style: AppTypography.smallNormalGrey,
                                        ),
                                        Text(
                                          "Rp ${formatPrice(item.shippingCost as num)}",
                                          style:
                                              AppTypography.mediumBoldPrimary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 24),

              // ===== BUTTON =====
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: selectedEntry != null
                        ? AppColors.primary
                        : AppColors.greyBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: selectedEntry == null
                      ? null
                      : () {
                          final picked = selectedEntry!;
                          Navigator.pop(
                            context,
                            picked.item.toDispatchRequest(
                              recipientName: picked.order.recipientName,
                              recipientNumber: picked.order.recipientNumber,
                              orderId: picked.order.orderId,
                              orderRemainder:
                                  picked.order.amountRemainder.toInt(),
                              orderPaid: picked.order.amountPaid.toInt(),
                              orderTotal: picked.order.amountTotal.toInt(),
                            ),
                          );
                        },
                  child: const Text(
                    "Simpan",
                    style: AppTypography.mediumBoldWhite,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _paymentStatusChip(bool isPaid) {
    final Color color = isPaid ? AppColors.success : AppColors.primary;
    final Color bgColor = isPaid
        ? AppColors.bgColorShadeSuccessFull
        : AppColors.bgColorShadeAwareness;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        isPaid ? 'Lunas' : 'Belum Lunas',
        style: AppTypography.xSmallNormalPrimary.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _tabItem(WidgetRef ref, DispatchSOTab value, DispatchSOTab active) {
    final isActive = value == active;

    return GestureDetector(
      onTap: () {
        ref.read(dispatchSoTabProvider.notifier).state = value;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryShade : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.fieldBorder,
          ),
        ),
        child: Text(
          value.label,
          style: AppTypography.smallNormalPrimary.copyWith(
            color: isActive ? AppColors.primary : AppColors.black,
          ),
        ),
      ),
    );
  }
}
