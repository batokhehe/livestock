import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:livestock/app/providers.dart';
import 'package:livestock/core/data/model/animal_group_model.dart';
import 'package:livestock/core/data/model/animal_profile_model.dart';
import 'package:livestock/core/errors/error_parser.dart';
import 'package:livestock/core/helpers/snackbar_helper.dart';
import 'package:livestock/core/helpers/utils.dart';
import 'package:livestock/core/theme/AppColors.dart';
import 'package:livestock/core/theme/AppImages.dart';
import 'package:livestock/core/theme/AppTypography.dart';
import 'package:livestock/core/widgets/animal_group_bottom_sheet.dart';
import 'package:livestock/core/widgets/error_state_card.dart';
import 'package:livestock/core/widgets/input_field_card.dart';
import 'package:livestock/core/widgets/success_notification.dart';

import '../../../../core/widgets/text_field_with_inner_counter.dart';

class UpdateProductPage extends ConsumerStatefulWidget {
  final String productId;

  const UpdateProductPage({super.key, required this.productId});

  @override
  ConsumerState<UpdateProductPage> createState() => _UpdateProductPageState();
}

class _UpdateProductPageState extends ConsumerState<UpdateProductPage> {
  final _animalCodeCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _poelCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  AnimalGroup? _selectedAnimalGroup;
  String _selectedStatus = 'active';
  bool _initialized = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _animalCodeCtrl.dispose();
    _ageCtrl.dispose();
    _poelCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _initFromAnimal(AnimalProfile data) {
    if (_initialized) return;
    _initialized = true;
    _animalCodeCtrl.text = data.animalCode;
    _ageCtrl.text = data.age.toString();
    _poelCtrl.text = data.poel ?? '';
    _notesCtrl.text = data.notes ?? '';
    _selectedAnimalGroup = data.animalGroup;
    _selectedStatus = data.status.isNotEmpty ? data.status.toLowerCase() : 'active';
  }

  String _formatGender(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
      case 'jantan':
        return 'Jantan';
      case 'female':
      case 'betina':
        return 'Betina';
      default:
        return gender.isNotEmpty ? gender : '-';
    }
  }

  String _formatStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'aktif':
        return 'Aktif';
      case 'inactive':
      case 'nonaktif':
        return 'Nonaktif';
      default:
        return status.isNotEmpty ? status : '-';
    }
  }

  Future<void> _pickAnimalGroup() async {
    final result = await showModalBottomSheet<AnimalGroup>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AnimalGroupBottomSheet(
        initialSelectedId: _selectedAnimalGroup?.id,
      ),
    );
    if (result != null) {
      setState(() {
        _selectedAnimalGroup = result;
      });
    }
  }

  Future<void> _pickStatus() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih Status Hewan',
                  style: AppTypography.mediumBoldBlack,
                ),
                const SizedBox(height: 12),
                for (final option in [
                  {'value': 'active', 'label': 'Aktif'},
                  {'value': 'inactive', 'label': 'Nonaktif'},
                ])
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      option['label']!,
                      style: AppTypography.smallNormalBlack,
                    ),
                    trailing: _selectedStatus == option['value']
                        ? const Icon(Icons.check_circle, color: AppColors.primary)
                        : null,
                    onTap: () => Navigator.pop(sheetCtx, option['value']),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (result != null) {
      setState(() {
        _selectedStatus = result;
      });
    }
  }

  Future<void> _submit(AnimalProfile data) async {
    final animalCode = _animalCodeCtrl.text.trim();
    if (animalCode.isEmpty) {
      SnackBarHelper.showWarning(context, 'Kode hewan tidak boleh kosong');
      return;
    }

    final parsedAge = int.tryParse(_ageCtrl.text.trim());
    if (parsedAge == null) {
      SnackBarHelper.showWarning(context, 'Umur harus berupa angka yang valid');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final payload = <String, dynamic>{
        'animal_code': animalCode,
        'age': parsedAge,
        'poel': _poelCtrl.text.trim(),
        'animal_group_id': _selectedAnimalGroup?.id ?? data.animalGroup?.id,
        'status': _selectedStatus,
        'notes': _notesCtrl.text.trim(),
      };

      await ref
          .read(masterRepositoryProvider)
          .updateAnimalProfile(widget.productId, payload);

      ref.invalidate(animalDetailProvider(widget.productId));
      ref.invalidate(productDataProvider);
      ref.invalidate(animalProfileSummaryProvider);

      if (!mounted) return;
      SuccessNotification.show(
        title: 'Berhasil',
        subtitle: 'Data hewan berhasil diperbarui',
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      SnackBarHelper.showWarning(context, ErrorParser.message(e));
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(animalDetailProvider(widget.productId));

    return Scaffold(
      backgroundColor: AppColors.greyBg,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        title: const Text(
          "Perbarui Data Hewan",
          style: AppTypography.largeBoldBlack,
        ),
        leading: const BackButton(),
      ),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ErrorStateCard(
              error: e,
              onRetry: () => ref.invalidate(animalDetailProvider(widget.productId)),
            ),
          ),
        ),
        data: (data) {
          _initFromAnimal(data);
          final weightStr = data.weight.toStringAsFixed(2);
          final refCode = (data.currentClassName?.isNotEmpty ?? false)
              ? data.currentClassName!
              : '-';

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _Section(
                          title: "Informasi Hewan",
                          child: Column(
                            children: [
                              TextFields(
                                label: "Kode Hewan",
                                controller: _animalCodeCtrl,
                                isMandatoryField: true,
                              ),
                              TextFields(
                                label: "Nama Hewan",
                                initial: data.name.isNotEmpty ? data.name : '-',
                                enabled: false,
                              ),
                              TextFields(
                                label: "Kode Ref. Hewan",
                                initial: refCode,
                                enabled: false,
                              ),
                              TextFields(
                                label: "Umur",
                                controller: _ageCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                              ),
                              TextFields(
                                label: "POEL",
                                controller: _poelCtrl,
                              ),
                              Dropdowns(
                                label: "Jenis Kelamin",
                                value: _formatGender(data.gender),
                                icon: AppImages.icMan,
                                enabled: false,
                              ),
                              Dropdowns(
                                label: "Grup hewan",
                                value: _selectedAnimalGroup?.name ?? '-',
                                icon: AppImages.icProduct,
                                onTap: _pickAnimalGroup,
                              ),
                              Dropdowns(
                                label: "Status hewan",
                                value: _formatStatusLabel(_selectedStatus),
                                icon: AppImages.icStatus,
                                onTap: _pickStatus,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFields(
                                      label: "Berat",
                                      initial: weightStr,
                                      suffix: "kg",
                                      enabled: false,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFields(
                                      label: "Berat Hari Ini",
                                      initial: weightStr,
                                      suffix: "kg",
                                      enabled: false,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _Section(
                          title: "Informasi Peternakan",
                          child: Column(
                            children: [
                              Dropdowns(
                                label: "Lokasi peternakan",
                                value: data.farmLocation?.name ?? '-',
                                enabled: false,
                                icon: AppImages.icHomeHashTag,
                              ),
                              Dropdowns(
                                label: "Area peternakan",
                                value: data.farmArea?.name ?? '-',
                                enabled: false,
                                icon: AppImages.icMap,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _Section(
                          title: "Informasi Harga",
                          child: Column(
                            children: [
                              TextFields(
                                label: "Harga Beli",
                                initial: "Rp ${formatPrice(data.purchPrice)}",
                                enabled: false,
                              ),
                              TextFields(
                                label: "Ref Harga Jual (kg)",
                                initial: "Rp ${formatPrice(data.refSalesPrice)}",
                                enabled: false,
                              ),
                              TextFields(
                                label: "Ref Total Harga Jual",
                                initial:
                                    "Rp ${formatPrice(data.refSalesPriceTotal)}",
                                enabled: false,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFieldWithInnerCounter(
                          label: 'Catatan',
                          subLabel: '(Opsional)',
                          hint: 'Masukkan catatan',
                          maxLength: 80,
                          controller: _notesCtrl,
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isSubmitting ? null : () => _submit(data),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              "Simpan Perubahan",
                              style: AppTypography.mediumBoldWhite,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.smallNormalBlack),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
