import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:livestock/core/widgets/error_state_card.dart';
import 'package:livestock/core/widgets/search_bar_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:livestock/core/theme/AppImages.dart';
import 'package:livestock/features/product/data/product_tab.dart';
import 'package:livestock/features/product/presentation/widgets/product_card.dart';
import 'package:livestock/features/product/presentation/widgets/product_filter_bottom_sheet.dart';
import 'package:livestock/features/product/presentation/widgets/product_grade_card.dart';

import '../../../../app/providers.dart';
import '../../../../core/data/model/animal_class_model.dart';
import '../../../../core/data/model/animal_profile_model.dart';
import '../../../../core/helpers/utils.dart';
import '../../../../core/theme/AppColors.dart';
import '../../../../core/theme/AppTypography.dart';
import '../../data/product_provider_tab.dart';
import '../widgets/product_group_bottom_sheet.dart';

class ProductPage extends ConsumerStatefulWidget {
  const ProductPage({super.key});

  @override
  ConsumerState<ProductPage> createState() => _ProductPage();
}

class _ProductPage extends ConsumerState<ProductPage> {
  late final TextEditingController searchCtrl;
  Timer? _debounce;
  late final ScrollController _scrollController;

  final classItems = [
    {'value': '', 'label': 'Semua Kelas'},
    {'value': 'active', 'label': 'Aktif'},
    {'value': 'inactive', 'label': 'Nonaktif'},
  ];

  @override
  void initState() {
    super.initState();
    searchCtrl = TextEditingController();
    _scrollController = ScrollController();

    ref.read(animalSearchProvider.notifier).state = '';

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        ref.read(productDataProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    _resetFilters();
    ref.invalidate(productDataProvider);
    ref.invalidate(animalProfileSummaryProvider);
    await ref.read(productDataProvider.future);
  }

  void _resetFilters() {
    searchCtrl.clear();
    ref.read(animalSearchProvider.notifier).state = '';
    ref.read(animalAvailableProvider.notifier).state = '';
    ref.read(animalFarmLocationIdProvider.notifier).state = null;
    ref.read(animalFarmAreaIdProvider.notifier).state = null;
    ref.read(animalClassStatusProvider.notifier).state = '';
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(productTabProvider);
    final dataAsync = ref.watch(productDataProvider);

    return Scaffold(
      backgroundColor: AppColors.greyBg,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        title: const Text("Hewan", style: AppTypography.largeBoldBlack),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            context.go('/');
            Future.microtask(() {
              mainPageKey.currentState?.changeTab(0);
            });
          },
        ),
      ),
      body: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ErrorStateCard(
              error: error,
              onRetry: () => ref.invalidate(productDataProvider),
            ),
          ),
        ),
        data: (data) {
          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const _AnimalSummaryCards(),
                  const SizedBox(height: 12),
                  SearchBarCard(
                    hint: "Cari Hewan",
                    controller: searchCtrl,
                    onChanged: _onSearchChanged,
                    onClear: _clearSearch,
                    showFilter: true,
                    resetPadding: true,
                    onFilterTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const ProductFilterBottomSheet(),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _tabMenu(ref, tab),
                  const SizedBox(height: 12),
                  Expanded(
                    child: tab == ProductTab.product
                        ? _buildAnimalList(
                            data.data.cast<AnimalProfile>(),
                            data.total ?? 0,
                          )
                        : _buildAnimalClassList(
                            data.data.cast<AnimalClass>(),
                            data.total ?? 0,
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    if (value.length < 2 && value.isNotEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(animalSearchProvider.notifier).state = value;
    });
  }

  void _clearSearch() {
    searchCtrl.clear();
    _debounce?.cancel();
    ref.read(animalSearchProvider.notifier).state = '';
  }

  Widget _tabMenu(WidgetRef ref, ProductTab tab) {
    return Row(
      children: [
        _TabChip(
          label: "Data Sapi",
          selected: tab == ProductTab.product,
          onTap: () =>
              ref.read(productTabProvider.notifier).state = ProductTab.product,
        ),
        const SizedBox(width: 8),
        _TabChip(
          label: "Data Sapi Qurban",
          selected: tab == ProductTab.grade,
          onTap: () =>
              ref.read(productTabProvider.notifier).state = ProductTab.grade,
        ),
      ],
    );
  }

  Widget _buildAnimalList(List<AnimalProfile> animals, int total) {
    final hasMore = animals.length < total;

    return Column(
      children: [
        Expanded(
          child: animals.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 8.0,
                    children: [
                      Image.asset(
                        AppImages.icNoItem,
                        width: 250,
                        height: 250,
                        fit: BoxFit.fitWidth,
                      ),
                      Text(
                        "Belum Ada Data yang Tersedia",
                        style: AppTypography.mediumBoldBlack,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          "Belum ada sapi yang terdaftar pada kelas ini,\ntambahkan data atau ubah filter",
                          textAlign: TextAlign.center,
                          style: AppTypography.smallNormalWhite.copyWith(
                            color: AppColors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  itemCount: animals.length + (hasMore ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i == animals.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final e = animals[i];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => context.push('/product/${e.id}'),
                        child: ProductCard(
                          code: e.animalCode,
                          name: e.name,
                          gender: e.gender,
                          grade: e.animalGroup?.name ?? "-",
                          age: '${e.age} bulan',
                          weight: '${e.weight} kg',
                          price: 'Rp ${e.salesPrice}',
                          refSalesPriceTotal:
                              "Rp ${formatPrice(e.refSalesPriceTotal)}",
                          location: e.farmLocation?.name ?? "-",
                          status: e.available,
                          farmArea: e.farmArea,
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAnimalClassList(List<AnimalClass> classes, int total) {
    final hasMore = classes.length < total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: classes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 8.0,
                    children: [
                      Image.asset(
                        AppImages.icNoItem,
                        width: 250,
                        height: 250,
                        fit: BoxFit.fitWidth,
                      ),
                      Text(
                        "Belum Ada Data yang Tersedia",
                        style: AppTypography.mediumBoldBlack,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          "Belum ada sapi yang terdaftar pada kelas ini,\ntambahkan data atau ubah filter",
                          textAlign: TextAlign.center,
                          style: AppTypography.smallNormalWhite.copyWith(
                            color: AppColors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: classes.length,
                  itemBuilder: (_, i) {
                    final e = classes[i];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          _openProductGroupSheet(context, e.id);
                        },
                        child: ProductGradeCard(
                          grade: e.animalGroup.name,
                          weightRange: e.className,
                          total: '${e.total}',
                          available: '${e.available}',
                          sold: '${e.sold}',
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _filterGrade() {
    final selectedStatus = ref.watch(animalClassStatusProvider);
    final selectedLabel = classItems.firstWhere(
      (e) => e['value'] == selectedStatus,
    )['label']!;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          SizedBox(
            width: 170,
            child: DropdownButtonFormField2<String>(
              isExpanded: true,
              hint: Text(
                selectedLabel,
                style: AppTypography.smallNormalBlack,
                overflow: TextOverflow.ellipsis,
              ),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 4.0),
                alignLabelWithHint: true,
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.fieldBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.primaryDark,
                    width: 2.0,
                  ),
                ),
              ),
              iconStyleData: const IconStyleData(
                icon: Icon(Icons.keyboard_arrow_down),
              ),
              style: AppTypography.smallNormalBlack,
              items: classItems
                  .map(
                    (item) => DropdownItem<String>(
                      value: item['value']!,
                      child: Text(
                        item['label']!,
                        style: AppTypography.smallNormalBlack,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                ref.read(animalClassStatusProvider.notifier).state =
                    value ?? '';
              },
              dropdownStyleData: DropdownStyleData(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                ),
              ),
              onMenuStateChange: (isOpen) {
                if (!isOpen) FocusScope.of(context).unfocus();
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openProductGroupSheet(BuildContext context, int id) {
    ref.read(selectedAnimalClassPriceIdProvider.notifier).state = id;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProductGroupBottomSheet(),
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryShade : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.fieldBorder,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.smallNormalBlack.copyWith(
            color: selected ? AppColors.primary : AppColors.black,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _AnimalSummaryCards extends ConsumerWidget {
  const _AnimalSummaryCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(animalProfileSummaryProvider);
    final selectedAvailable = ref.watch(animalAvailableProvider);

    final availableText = summaryAsync.when(
      data: (s) => formatPrice(s.availableCount),
      loading: () => '...',
      error: (_, _) => '-',
    );
    final soldText = summaryAsync.when(
      data: (s) => formatPrice(s.soldCount),
      loading: () => '...',
      error: (_, _) => '-',
    );

    return Row(
      children: [
        Expanded(
          child: _SummaryStatCard(
            title: 'Total Sapi Tersisa',
            value: availableText,
            accentColor: AppColors.emerald700,
            isSelected: selectedAvailable == 'available',
            onTap: () {
              ref.read(animalAvailableProvider.notifier).state =
                  selectedAvailable == 'available' ? '' : 'available';
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryStatCard(
            title: 'Terjual',
            value: soldText,
            accentColor: AppColors.primaryDark,
            isSelected: selectedAvailable == 'sold',
            onTap: () {
              ref.read(animalAvailableProvider.notifier).state =
                  selectedAvailable == 'sold' ? '' : 'sold';
            },
          ),
        ),
      ],
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color accentColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _SummaryStatCard({
    required this.title,
    required this.value,
    required this.accentColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? accentColor : AppColors.fieldBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: AppTypography.mediumBoldBlack,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: AppTypography.xSmallNormalGrey,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
