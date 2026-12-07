import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livestock/app/providers.dart';
import 'package:livestock/core/data/model/farm_area_model.dart';
import 'package:livestock/core/data/model/farm_location_model.dart';
import 'package:livestock/core/helpers/snackbar_helper.dart';
import 'package:livestock/core/theme/AppColors.dart';
import 'package:livestock/core/theme/AppTypography.dart';
import 'package:livestock/core/widgets/farm_location_paginated_bottom_sheet.dart';

import 'farm_area_bottom_sheet.dart';

class ProductFilterBottomSheet extends ConsumerStatefulWidget {
  const ProductFilterBottomSheet({super.key});

  @override
  ConsumerState<ProductFilterBottomSheet> createState() =>
      _ProductFilterBottomSheetState();
}

class _ProductFilterBottomSheetState
    extends ConsumerState<ProductFilterBottomSheet> {
  static const _availableOptions = [
    {'value': '', 'label': 'Semua'},
    {'value': 'available', 'label': 'Tersedia'},
    {'value': 'sold', 'label': 'Terjual'},
    {'value': 'booked', 'label': 'Dipesan'},
  ];

  late String _tempAvailable;
  int? _tempFarmLocationId;
  int? _tempFarmAreaId;

  @override
  void initState() {
    super.initState();
    _tempAvailable = ref.read(animalAvailableProvider);
    _tempFarmLocationId = ref.read(animalFarmLocationIdProvider);
    _tempFarmAreaId = ref.read(animalFarmAreaIdProvider);
  }

  @override
  Widget build(BuildContext context) {
    final farmLocationsAsync = ref.watch(farmLocationListProvider);
    final farmAreasAsync = ref.watch(farmAreaListProvider);

    String locationLabel = "Semua Lokasi";
    if (_tempFarmLocationId != null) {
      locationLabel = farmLocationsAsync.when(
        data: (list) => list
            .firstWhere(
              (e) => e.id == _tempFarmLocationId,
              orElse: () => FarmLocation(id: 0, name: "Lokasi"),
            )
            .name,
        loading: () => "Memuat...",
        error: (_, __) => "Error",
      );
    }

    String areaLabel = "Semua Area";
    if (_tempFarmAreaId != null) {
      areaLabel = farmAreasAsync.when(
        data: (list) => list
            .firstWhere(
              (e) => e.id == _tempFarmAreaId,
              orElse: () => FarmArea(id: 0, name: "Area"),
            )
            .name,
        loading: () => "Memuat...",
        error: (_, __) => "Error",
      );
    }

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 22,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(),
          const SizedBox(height: 20),
          const Text("Ketersediaan", style: AppTypography.smallBoldBlack),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availableOptions.map((item) {
              final value = item['value']!;
              final isSelected = _tempAvailable == value;
              return InkWell(
                onTap: () => setState(() => _tempAvailable = value),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryShade : AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.fieldBorder,
                    ),
                  ),
                  child: Text(
                    item['label']!,
                    style: isSelected
                        ? AppTypography.smallNormalPrimary
                        : AppTypography.smallNormalBlack,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          const Text("Lokasi Peternakan", style: AppTypography.smallBoldBlack),
          const SizedBox(height: 8),
          _pickerField(
            label: locationLabel,
            onTap: () async {
              final result = await showModalBottomSheet<FarmLocation>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => FarmLocationPaginatedBottomSheet(
                  initialSelectedId: _tempFarmLocationId,
                  showAllOption: true,
                  showSearch: false,
                ),
              );
              if (result != null) {
                setState(() {
                  _tempFarmLocationId = result.id == -1 ? null : result.id;
                  _tempFarmAreaId = null;
                });
              }
            },
          ),
          const SizedBox(height: 16),
          const Text("Area Peternakan", style: AppTypography.smallBoldBlack),
          const SizedBox(height: 8),
          _pickerField(
            label: areaLabel,
            enabled: _tempFarmLocationId != null,
            onTap: () {
              if (_tempFarmLocationId == null) {
                SnackBarHelper.showInfo(
                  context,
                  "Pilih lokasi peternakan terlebih dahulu",
                );
                return;
              }
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => FarmAreaBottomSheet(
                  farmLocationIdOverride: _tempFarmLocationId,
                  selectedAreaIdOverride: _tempFarmAreaId,
                  onSelected: (areaId) {
                    setState(() => _tempFarmAreaId = areaId);
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 28),
          _actions(),
        ],
      ),
    );
  }

  Widget _header() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text("Filter Hewan", style: AppTypography.mediumBoldBlack),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _pickerField({
    required String label,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: enabled ? Colors.white : AppColors.greyBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.fieldBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: enabled
                    ? AppTypography.smallNormalBlack
                    : AppTypography.smallNormalGrey,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: AppColors.grey),
          ],
        ),
      ),
    );
  }

  Widget _actions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              ref.read(animalAvailableProvider.notifier).state = '';
              ref.read(animalFarmLocationIdProvider.notifier).state = null;
              ref.read(animalFarmAreaIdProvider.notifier).state = null;
              Navigator.pop(context);
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: const BorderSide(color: AppColors.primary),
            ),
            child: const Text("Reset", style: AppTypography.smallBoldPrimary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              ref.read(animalAvailableProvider.notifier).state = _tempAvailable;
              ref.read(animalFarmLocationIdProvider.notifier).state =
                  _tempFarmLocationId;
              ref.read(animalFarmAreaIdProvider.notifier).state =
                  _tempFarmAreaId;
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: const Text("Terapkan", style: AppTypography.smallBoldWhite),
          ),
        ),
      ],
    );
  }
}
