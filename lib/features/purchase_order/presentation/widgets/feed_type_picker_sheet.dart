import 'package:flutter/material.dart';
import 'package:livestock/core/theme/AppColors.dart';
import 'package:livestock/core/theme/AppTypography.dart';

class FeedTypePickerSheet extends StatelessWidget {
  final String? selectedType;

  const FeedTypePickerSheet({super.key, this.selectedType});

  static Future<String?> show(BuildContext context, {String? selectedType}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FeedTypePickerSheet(selectedType: selectedType),
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = const [
      (value: 'pakan', label: 'Pakan'),
      (value: 'obat', label: 'Obat'),
    ];

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).padding.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pilih Tipe Pembelian',
                style: AppTypography.largeBoldBlack,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih tipe item untuk memfilter pemasok yang sesuai.',
            style: AppTypography.smallNormalGrey,
          ),
          const SizedBox(height: 16),
          ...options.map((opt) {
            final isSelected = selectedType == opt.value;
            return GestureDetector(
              onTap: () => Navigator.pop(context, opt.value),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        isSelected ? AppColors.primary : AppColors.fieldBorder,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      opt.label,
                      style: isSelected
                          ? AppTypography.smallBoldBlack
                          : AppTypography.smallNormalBlack,
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.primary,
                        size: 20,
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
