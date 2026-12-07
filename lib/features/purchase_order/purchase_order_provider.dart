import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livestock/core/data/model/animal_group_model.dart';
import 'package:livestock/core/data/model/farm_location_model.dart';
import 'package:livestock/core/data/model/supplier_model.dart';
import 'package:livestock/features/user/providers/user_provider.dart';

import '../../core/network/dio_client.dart';
import 'data/api/purchase_order_api.dart';
import 'data/model/purchase_order_item_request_model.dart';
import 'data/model/purchase_order_list_model.dart';
import 'data/model/purchase_order_request_model.dart';
import 'data/model/purchase_invoice_model.dart';

enum PurchaseOrderTab { animal, feed, equipment }

extension PurchaseOrderTabX on PurchaseOrderTab {
  String get apiValue {
    switch (this) {
      case PurchaseOrderTab.animal:
        return 'animal';
      case PurchaseOrderTab.feed:
        return 'feed';
      case PurchaseOrderTab.equipment:
        return 'equipment';
    }
  }

  String get label {
    switch (this) {
      case PurchaseOrderTab.animal:
        return 'Hewan';
      case PurchaseOrderTab.feed:
        return 'Pakan & Obat';
      case PurchaseOrderTab.equipment:
        return 'Peralatan';
    }
  }

  String get readPermission {
    switch (this) {
      case PurchaseOrderTab.animal:
        return 'purchorders-animal-read';
      case PurchaseOrderTab.feed:
        return 'purchorders-feed-medicine-read';
      case PurchaseOrderTab.equipment:
        return 'purchorders-equipment-read';
    }
  }

  String get createPermission {
    switch (this) {
      case PurchaseOrderTab.animal:
        return 'purchorders-animal-create';
      case PurchaseOrderTab.feed:
        return 'purchorders-feed-medicine-create';
      case PurchaseOrderTab.equipment:
        return 'purchorders-equipment-create';
    }
  }

  String get updatePermission {
    switch (this) {
      case PurchaseOrderTab.animal:
        return 'purchorders-animal-update';
      case PurchaseOrderTab.feed:
        return 'purchorders-feed-medicine-update';
      case PurchaseOrderTab.equipment:
        return 'purchorders-equipment-update';
    }
  }
}

final purchaseOrderSearchProvider = StateProvider.autoDispose<String>((ref) => '');

final purchaseOrderTabProvider =
    StateProvider.autoDispose<PurchaseOrderTab>((ref) {
      final user = ref.read(userProvider).value;
      final allowedTabs = PurchaseOrderTab.values
          .where((tab) => user?.hasPermission(tab.readPermission) ?? false)
          .toList();
      return allowedTabs.isNotEmpty
          ? allowedTabs.first
          : PurchaseOrderTab.animal;
    });

final purchaseOrderApiProvider = Provider((ref) {
  return PurchaseOrderApi(ref.read(dioProvider));
});

final purchaseOrderListProvider =
    StateNotifierProvider.autoDispose<
      PurchaseOrderListNotifier,
      AsyncValue<List<PurchaseOrderList>>
    >((ref) => PurchaseOrderListNotifier(ref));

class PurchaseOrderListNotifier
    extends StateNotifier<AsyncValue<List<PurchaseOrderList>>> {
  final Ref ref;
  int _page = 1;
  final int _perPage = 10;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  int _requestId = 0;

  PurchaseOrderListNotifier(this.ref) : super(const AsyncLoading()) {
    _init();
  }

  void _init() {
    ref.listen(purchaseOrderTabProvider, (previous, next) {
      refresh();
    });
    ref.listen(purchaseOrderSearchProvider, (previous, next) {
      refresh();
    });

    fetch();
  }

  Future<void> fetch({bool isRefresh = false}) async {
    if (isRefresh) {
      _page = 1;
      _hasMore = true;
      _isLoadingMore = false;
    }

    if (!_hasMore || _isLoadingMore) return;

    final tab = ref.read(purchaseOrderTabProvider);
    final user = ref.read(userProvider).value;
    if (user != null && !user.hasPermission(tab.readPermission)) {
      final hasAnyAllowed = PurchaseOrderTab.values.any(
        (t) => user.hasPermission(t.readPermission),
      );
      if (hasAnyAllowed) {
        // Tab is about to switch to the first permitted tab; skip unauthorized fetch.
        return;
      }
    }

    final requestId = ++_requestId;

    if (_page > 1) {
      _isLoadingMore = true;
      state = AsyncData(state.value ?? []);
    } else {
      state = const AsyncLoading();
    }

    try {
      final api = ref.read(purchaseOrderApiProvider);
      final search = ref.read(purchaseOrderSearchProvider);

      final items = await api.getPurchaseOrder(
        type: tab.apiValue,
        search: search,
        page: _page,
        perPage: _perPage,
      );

      if (!mounted || requestId != _requestId) return;

      if (isRefresh) {
        state = AsyncData(items);
      } else {
        final currentItems = state.value ?? [];
        state = AsyncData([...currentItems, ...items]);
      }

      _hasMore = items.length == _perPage;
      _page++;
    } catch (e, st) {
      if (!mounted || requestId != _requestId) return;
      state = AsyncError(e, st);
    } finally {
      if (requestId == _requestId) {
        _isLoadingMore = false;
      }
    }
  }

  Future<void> refresh() async {
    await fetch(isRefresh: true);
  }

  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;
}

final purchaseOrderFormProvider =
    StateNotifierProvider.autoDispose<
      PurchaseOrderFormNotifier,
      PurchaseOrderRequest
    >((ref) => PurchaseOrderFormNotifier(ref));

class PurchaseOrderFormNotifier extends StateNotifier<PurchaseOrderRequest> {
  final Ref ref;

  PurchaseOrderFormNotifier(this.ref) : super(PurchaseOrderRequest());

  /// =============================
  /// SETTERS
  /// =============================

  void setPurchaseOrderDate(DateTime value) {
    state = state.copyWith(purchDate: value);
  }

  void setPurchaseItemType(String? value) {
    state = state.copyWith(purchaseItemType: value);
  }

  void setFeedType(String value) {
    if (state.feedType == value) return;
    state = state.copyWith(
      feedType: value,
      clearSupplier: true,
      items: [],
    );
  }

  void setSupplier(Supplier value) {
    final prevType = state.supplier?.tipePemasok.trim().toLowerCase();
    final nextType = value.tipePemasok.trim().toLowerCase();
    final shouldClearItems =
        prevType != null &&
        prevType != nextType &&
        (state.items?.isNotEmpty ?? false);
    state = state.copyWith(
      supplier: value,
      supplierAddress: value.address,
      items: shouldClearItems ? [] : state.items,
    );
  }

  void setSupplierAddress(String value) {
    state = state.copyWith(supplierAddress: value);
  }

  void setFarmLocation(FarmLocation value) {
    state = state.copyWith(farmLocation: value);
  }

  void setAnimalGroup(AnimalGroup value) {
    state = state.copyWith(animalGroup: value);
  }

  void setItems(List<PurchaseOrderItemRequest> items) {
    state = state.copyWith(items: items);
  }

  void addItem(PurchaseOrderItemRequest item) {
    final currentItems = state.items ?? [];
    state = state.copyWith(items: [...currentItems, item]);
  }

  void removeItem(PurchaseOrderItemRequest item) {
    final currentItems = state.items ?? [];
    currentItems.remove(item);
    state = state.copyWith(items: [...currentItems]);
  }

  void reset() {
    state = PurchaseOrderRequest();
  }

  void setShippingCost(String value) {
    state = state.copyWith(shippingCost: double.tryParse(value));
  }

  void setAdditionalCost(String value) {
    state = state.copyWith(additionalCost: double.tryParse(value));
  }

  /// =============================
  /// SUBMIT
  /// =============================

  Future<void> submitPurchaseOrder() async {
    final api = ref.read(purchaseOrderApiProvider);
    if (state.supplier == null) {
      throw Exception("Suplier belum dipilih");
    }

    if (state.items == null || state.items!.isEmpty) {
      throw Exception("Item tidak boleh kosong");
    }

    await api.submitPurchaseOrder(state);
  }

  Future<void> updatePurchaseOrder(int id) async {
    final api = ref.read(purchaseOrderApiProvider);
    if (state.supplier == null) {
      throw Exception("Suplier belum dipilih");
    }

    if (state.items == null || state.items!.isEmpty) {
      throw Exception("Item tidak boleh kosong");
    }

    await api.updatePurchaseOrder(id, state);
  }
}

extension PurchaseOrderValidation on PurchaseOrderRequest {
  bool get isValid {
    final isBasicFilled =
        purchDate != null &&
        supplier != null &&
        supplierAddress != null &&
        supplierAddress!.trim().isNotEmpty &&
        farmLocation != null;

    if (purchaseItemType == 'animal') {
      return isBasicFilled && animalGroup != null;
    }

    if (purchaseItemType == 'feed') {
      return isBasicFilled && feedType != null && feedType!.isNotEmpty;
    }

    return isBasicFilled;
  }
}

final purchaseOrderDetailProvider = FutureProvider.family
    .autoDispose<PurchaseOrderList, int>((ref, id) async {
      final api = ref.read(purchaseOrderApiProvider);
      final res = await api.getPurchaseOrderDetail(id);
      return res.data;
    });


class PurchaseInvoiceState {
  final List<PurchaseInvoice> invoices;
  final bool isLoading;
  final bool hasMore;
  final int currentPage;
  final bool isExpanded;

  PurchaseInvoiceState({
    this.invoices = const [],
    this.isLoading = false,
    this.hasMore = false,
    this.currentPage = 1,
    this.isExpanded = true,
  });

  PurchaseInvoiceState copyWith({
    List<PurchaseInvoice>? invoices,
    bool? isLoading,
    bool? hasMore,
    int? currentPage,
    bool? isExpanded,
  }) {
    return PurchaseInvoiceState(
      invoices: invoices ?? this.invoices,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      isExpanded: isExpanded ?? this.isExpanded,
    );
  }
}

class PurchaseInvoiceListNotifier extends StateNotifier<PurchaseInvoiceState> {
  final Ref ref;
  final int poId;

  PurchaseInvoiceListNotifier(this.ref, this.poId) : super(PurchaseInvoiceState()) {
    fetchInvoices();
  }

  Future<void> fetchInvoices() async {
    state = state.copyWith(isLoading: true);
    try {
      final api = ref.read(purchaseOrderApiProvider);
      final result = await api.getPurchaseInvoices(poId, page: 1);
      state = state.copyWith(
        invoices: result.invoices,
        hasMore: result.hasMore,
        currentPage: 1,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true);
    try {
      final api = ref.read(purchaseOrderApiProvider);
      final nextPage = state.currentPage + 1;
      final result = await api.getPurchaseInvoices(poId, page: nextPage);
      state = state.copyWith(
        invoices: [...state.invoices, ...result.invoices],
        hasMore: result.hasMore,
        currentPage: nextPage,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void toggleExpand() {
    state = state.copyWith(isExpanded: !state.isExpanded);
  }
}

final purchaseInvoiceListProvider = StateNotifierProvider.family
    .autoDispose<PurchaseInvoiceListNotifier, PurchaseInvoiceState, int>((ref, id) {
  return PurchaseInvoiceListNotifier(ref, id);
});
