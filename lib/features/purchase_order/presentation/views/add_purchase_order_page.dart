import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:livestock/core/data/model/farm_location_model.dart';
import 'package:livestock/core/helpers/utils.dart';
import 'package:livestock/core/theme/AppImages.dart';
import 'package:livestock/core/widgets/animal_group_bottom_sheet.dart';
import 'package:livestock/core/widgets/input_field_card.dart';
import 'package:livestock/core/widgets/supplier_paginated_bottom_sheet.dart';
import 'package:livestock/core/widgets/text_field_with_inner_counter.dart';

import '../../../../core/theme/AppColors.dart';
import '../../../../core/theme/AppTypography.dart';
import '../../../../core/widgets/custom_date_picker_sheet.dart';
import '../../../../core/widgets/farm_location_paginated_bottom_sheet.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/select_field.dart';
import '../../../../core/widgets/step_info_card.dart';
import '../../data/model/purchase_order_request_model.dart';
import '../../purchase_order_provider.dart';
import '../widgets/feed_type_picker_sheet.dart';

class AddPurchaseOrderPage extends ConsumerStatefulWidget {
  final String? type;

  const AddPurchaseOrderPage({super.key, this.type});

  @override
  ConsumerState<AddPurchaseOrderPage> createState() =>
      _AddPurchaseOrderPageState();
}

class _AddPurchaseOrderPageState extends ConsumerState<AddPurchaseOrderPage> {
  late TextEditingController nameController = TextEditingController();
  late TextEditingController supplierAddressController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref
          .read(purchaseOrderFormProvider.notifier)
          .setPurchaseItemType(widget.type);
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(purchaseOrderFormProvider);

    return Scaffold(
      backgroundColor: AppColors.greyBg,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        title: const Text(
          "Tambah Pembelian",
          style: AppTypography.largeBoldBlack,
        ),
        leading: const BackButton(),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const StepInfoCard(
                  title: "Informasi Pesanan Pembelian",
                  step: 1,
                  totalStep: 3,
                ),
                const SizedBox(height: 12),
                _PurchaseOrderInfoSection(
                  form: form,
                  supplierNameController: nameController,
                  supplierAddressController: supplierAddressController,
                ),
                if (form.purchaseItemType == 'animal') ...[
                  const SizedBox(height: 12),
                  _CustomerInfoSection(form: form),
                ],
              ],
            ),
          ),
          const _NextButton(),
        ],
      ),
    );
  }
}

class _PurchaseOrderInfoSection extends ConsumerWidget {
  final TextEditingController supplierNameController;
  final TextEditingController supplierAddressController;
  final PurchaseOrderRequest form;

  const _PurchaseOrderInfoSection({
    required this.form,
    required this.supplierNameController,
    required this.supplierAddressController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (supplierNameController.text != (form.supplier?.name ?? "")) {
      supplierNameController.text = form.supplier?.name ?? "";
    }

    if (supplierAddressController.text != (form.supplier?.address ?? "")) {
      supplierAddressController.text = form.supplier?.address ?? "";
    }

    return SectionCard(
      title: "Informasi Pembelian",
      children: [
        SelectField(
          label: "Tanggal Pembelian",
          hint: formatDateTime(form.purchDate),
          icon: AppImages.icCalendarSearch,
          isMandatoryField: true,
          onTap: () async {
            final pickedDate = await showModalBottomSheet<DateTime?>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const CustomDatePickerSheet(
                title: "Pilih Tanggal Pembelian",
              ),
            );

            if (pickedDate != null) {
              ref
                  .read(purchaseOrderFormProvider.notifier)
                  .setPurchaseOrderDate(pickedDate);
            }
          },
        ),
        if (form.purchaseItemType == 'animal') ...[
          SelectField(
            label: "Grup Hewan",
            hint: form.animalGroup?.name ?? "Pilih Grup Hewan",
            icon: AppImages.icProduct,
            isMandatoryField: true,
            onTap: () async {
              final animalGroup = await showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const AnimalGroupBottomSheet(),
              );
              if (animalGroup != null) {
                ref
                    .read(purchaseOrderFormProvider.notifier)
                    .setAnimalGroup(animalGroup);
              }
            },
          ),
          SizedBox(height: 12),
        ],
        if (form.purchaseItemType == 'feed') ...[
          SelectField(
            label: "Tipe Pembelian",
            hint: form.feedType == 'obat'
                ? "Obat"
                : (form.feedType == 'pakan'
                    ? "Pakan"
                    : "Pilih Tipe (Pakan / Obat)"),
            icon: AppImages.icProduct,
            isMandatoryField: true,
            onTap: () async {
              final selected = await FeedTypePickerSheet.show(
                context,
                selectedType: form.feedType,
              );
              if (selected != null) {
                ref
                    .read(purchaseOrderFormProvider.notifier)
                    .setFeedType(selected);
              }
            },
          ),
          SizedBox(height: 12),
        ],
        SelectField(
          label: "Pemasok",
          hint: form.supplier?.name ?? "Pilih Pemasok",
          icon: AppImages.icUserTag,
          isMandatoryField: true,
          onTap: () async {
            if (form.purchaseItemType == 'feed' &&
                (form.feedType == null || form.feedType!.isEmpty)) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pilih tipe (Pakan / Obat) terlebih dahulu'),
                ),
              );
              return;
            }
            final supplier = await showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => SupplierPaginatedBottomSheet(
                type: form.purchaseItemType == 'feed'
                    ? form.feedType
                    : form.purchaseItemType,
              ),
            );
            if (supplier != null) {
              ref
                  .read(purchaseOrderFormProvider.notifier)
                  .setSupplier(supplier);
            }
          },
        ),
        SizedBox(height: 12),
        TextFields(
          label: "Nama Pemasok",
          hint: "Masukkan nama Pemasok",
          prefixIcon: AppImages.icUser,
          controller: supplierNameController,
          enabled: false,
        ),
        TextFieldWithInnerCounter(
          label: "Alamat Pemasok",
          subLabel: "",
          hint: "Masukkan lokasi pemasok",
          maxLength: 150,
          controller: supplierAddressController,
          onChanged: (value) {
            ref
                .read(purchaseOrderFormProvider.notifier)
                .setSupplierAddress(value);
          },
        ),
        if (form.purchaseItemType == 'feed' ||
            form.purchaseItemType == 'equipment') ...[
          const SizedBox(height: 12),
          _FarmLocationSelectField(form: form),
        ],
      ],
    );
  }
}

class _FarmLocationSelectField extends ConsumerWidget {
  final PurchaseOrderRequest form;

  const _FarmLocationSelectField({required this.form});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SelectField(
      label: "Lokasi peternakan",
      hint: form.farmLocation?.name ?? "Pilih lokasi",
      icon: AppImages.icHomeHashTag,
      isMandatoryField: true,
      onTap: () async {
        final result = await showModalBottomSheet<FarmLocation?>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => FarmLocationPaginatedBottomSheet(
            initialSelectedId: form.farmLocation?.id,
          ),
        );

        if (result != null) {
          ref.read(purchaseOrderFormProvider.notifier).setFarmLocation(result);
        }
      },
    );
  }
}

class _CustomerInfoSection extends ConsumerWidget {
  final PurchaseOrderRequest form;

  const _CustomerInfoSection({required this.form});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (form.purchaseItemType != 'animal') return const SizedBox.shrink();

    return SectionCard(
      title: "Informasi Pengiriman",
      children: [
        _FarmLocationSelectField(form: form),
        SizedBox(height: 12),
        TextFields(
          label: "Biaya Pengiriman",
          hint: "Masukkan biaya",
          prefixIcon: AppImages.icMoneys,
          prefixText: 'Rp ',
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            CurrencyInputFormatter(),
          ],
          onChanged: (value) {
            ref
                .read(purchaseOrderFormProvider.notifier)
                .setShippingCost(value.replaceAll('.', ''));
          },
        ),
        SizedBox(height: 12),
        TextFields(
          label: "Biaya Lainnya",
          hint: "Masukkan biaya lainnya",
          prefixIcon: AppImages.icMoneyTick,
          prefixText: 'Rp ',
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            CurrencyInputFormatter(),
          ],
          onChanged: (value) {
            ref
                .read(purchaseOrderFormProvider.notifier)
                .setAdditionalCost(value.replaceAll('.', ''));
          },
        ),
      ],
    );
  }
}

class _NextButton extends ConsumerWidget {
  const _NextButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(purchaseOrderFormProvider);
    final isValid = form.isValid;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isValid ? AppColors.primary : AppColors.grey,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: isValid
                ? () {
                    context.push('/purchase-order/add/step-2');
                  }
                : null,
            child: Text("Selanjutnya", style: AppTypography.mediumBoldWhite),
          ),
        ),
      ),
    );
  }
}
