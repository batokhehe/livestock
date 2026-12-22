import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livestock/core/data/model/farm_location_model.dart';
import 'package:livestock/features/dispatch/data/model/dispatch_list_model.dart';
import 'package:livestock/features/dispatch/data/model/sales_order_dispatch_model.dart';

import '../../core/network/dio_client.dart';
import 'data/api/dispatch_api.dart';
import 'data/model/dispatch_item_request_model.dart';
import 'data/model/dispatch_lines_model.dart';
import 'data/model/dispatch_request_model.dart';
import 'data/repository/dispatch_repository.dart';

enum DispatchTab { all, ready, inTransit, delivered, canceled }

extension DispatchTabX on DispatchTab {
  String get apiValue {
    switch (this) {
      case DispatchTab.all:
        return 'all';
      case DispatchTab.ready:
        return 'ready';
      case DispatchTab.inTransit:
        return 'in_transit';
      case DispatchTab.delivered:
        return 'delivered';
      case DispatchTab.canceled:
        return 'canceled';
    }
  }

  String get label {
    switch (this) {
      case DispatchTab.all:
        return 'Semua';
      case DispatchTab.ready:
        return 'Siap Dikirim';
      case DispatchTab.inTransit:
        return 'Sedang Dikirim';
      case DispatchTab.delivered:
        return 'Selesai Dikirim';
      case DispatchTab.canceled:
        return 'Dibatalkan';
    }
  }
}

extension DispatchTabParser on DispatchTab {
  static DispatchTab fromApi(String? value) {
    switch (value) {
      case 'ready':
        return DispatchTab.ready;
      case 'in_transit':
        return DispatchTab.inTransit;
      case 'delivered':
        return DispatchTab.delivered;
      case 'canceled':
        return DispatchTab.canceled;
      default:
        return DispatchTab.all;
    }
  }
}

enum DispatchSOTab { all, paid, unpaid }

extension DispatchSOTabX on DispatchSOTab {
  String get apiValue {
    switch (this) {
      case DispatchSOTab.all:
        return 'all';
      case DispatchSOTab.paid:
        return 'paid';
      case DispatchSOTab.unpaid:
        return 'unpaid';
    }
  }

  String get label {
    switch (this) {
      case DispatchSOTab.all:
        return 'Semua';
      case DispatchSOTab.paid:
        return 'Lunas';
      case DispatchSOTab.unpaid:
        return 'Belum Lunas';
    }
  }
}

final dispatchSearchProvider =
    StateNotifierProvider.autoDispose<DispatchSearchNotifier, String>((ref) {
      return DispatchSearchNotifier();
    });

class DispatchSearchNotifier extends StateNotifier<String> {
  DispatchSearchNotifier() : super('');

  Timer? _debounce;

  void onSearchChanged(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      state = value;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

final dispatchTabProvider = StateProvider.autoDispose<DispatchTab>((ref) {
  return DispatchTab.all;
});

final dispatchSoTabProvider = StateProvider<DispatchSOTab>((ref) {
  return DispatchSOTab.all;
});


final dispatchApiProvider = Provider((ref) {
  return DispatchApi(ref.read(dioProvider));
});

final dispatchListProvider =
    StateNotifierProvider.autoDispose<DispatchListNotifier, AsyncValue<List<DispatchList>>>(
      (ref) => DispatchListNotifier(ref),
    );

class DispatchListNotifier
    extends StateNotifier<AsyncValue<List<DispatchList>>> {
  final Ref ref;
  int _page = 1;
  final int _perPage = 15;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  DispatchListNotifier(this.ref) : super(const AsyncLoading()) {
    _init();
  }

  void _init() {
    // Listen to tab and search changes to reset pagination
    ref.listen(dispatchTabProvider, (previous, next) {
      refresh();
    });
    ref.listen(dispatchSearchProvider, (previous, next) {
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

    if (_page > 1) {
      _isLoadingMore = true;
    } else {
      state = const AsyncLoading();
    }

    try {
      final api = ref.read(dispatchApiProvider);
      final tab = ref.read(dispatchTabProvider);
      final search = ref.read(dispatchSearchProvider);

      final items = await api.getDispatch(
        status: tab.apiValue,
        search: search,
        page: _page,
        perPage: _perPage,
      );

      if (isRefresh) {
        state = AsyncData(items);
      } else {
        final currentItems = state.value ?? [];
        state = AsyncData([...currentItems, ...items]);
      }

      _hasMore = items.length == _perPage;
      _page++;
    } catch (e, st) {
      state = AsyncError(e, st);
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> refresh() async {
    await fetch(isRefresh: true);
  }

  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;
}

final dispatchFormProvider =
    StateNotifierProvider<DispatchFormNotifier, DispatchRequest>(
      (ref) => DispatchFormNotifier(ref),
    );

class DispatchFormNotifier extends StateNotifier<DispatchRequest> {
  final Ref ref;

  DispatchFormNotifier(this.ref) : super(DispatchRequest());

  /// =============================
  /// SETTERS
  /// =============================

  void setDispatchDate(DateTime value) {
    state = state.copyWith(dispatchDate: value);
  }

  void setDriver(String value) {
    state = state.copyWith(driverName: value);
  }

  void setVehicle(String value) {
    state = state.copyWith(vehicleNumber: value);
  }

  void setDownPayment(int value) {
    state = state.copyWith(downPayment: value);
  }

  void setAdditionalCost(int value) {
    state = state.copyWith(additionalCost: value);
  }

  void setTotalShippingCost(int value) {
    state = state.copyWith(shippingCostTotal: value);
  }

  void setFarmLocation(FarmLocation value) {
    state = state.copyWith(farmLocation: value, farmLocationId: value.id);
  }

  void setItems(List<DispatchItemRequest> items) {
    state = state.copyWith(items: items);
  }

  void addItem(DispatchItemRequest item) {
    final currentItems = state.items ?? [];
    final updated = [...currentItems, item];

    final totalShipping = updated.fold<int>(
      0,
      (sum, e) => sum + e.shippingCost,
    );

    state = state.copyWith(items: updated, shippingCostTotal: totalShipping);
  }

  void removeItem(DispatchItemRequest item) {
    final currentItems = state.items ?? [];
    final updated = [...currentItems]..remove(item);

    final totalShipping = updated.fold<int>(
      0,
      (sum, e) => sum + e.shippingCost,
    );

    state = state.copyWith(items: updated, shippingCostTotal: totalShipping);
  }

  void updateItem(int index, DispatchItemRequest updatedItem) {
    final currentItems = state.items ?? [];
    if (index < 0 || index >= currentItems.length) return;

    final updated = [...currentItems];
    updated[index] = updatedItem;

    final totalShipping = updated.fold<int>(
      0,
      (sum, e) => sum + e.shippingCost,
    );

    state = state.copyWith(items: updated, shippingCostTotal: totalShipping);
  }

  void setStatus(String status) {
    state = state.copyWith(dispatchStatus: status);
  }

  void reset() {
    state = DispatchRequest();
  }

  void setFromDetail(DispatchList detail) {
    final dp = int.tryParse(detail.downPayment) ?? 0;
    final additional = int.tryParse(detail.additionalCost) ?? 0;

    final items = detail.items.map((e) {
      return e.toRequest(downPayment: dp, additionalCost: additional);
    }).toList();

    final shippingTotal = int.tryParse(detail.shippingCostTotal) ?? 0;

    state = state.copyWith(
      dispatchDate: DateTime.tryParse(detail.dispatchDate),
      vehicleNumber: detail.vehicleNumber,
      driverName: detail.driverName,
      downPayment: dp,
      additionalCost: additional,
      shippingCostTotal: shippingTotal,
      farmLocationId: detail.farmLocationId,
      dispatchStatus: detail.dispatchStatus,
      items: items,
    );
  }

  /// =============================
  /// SUBMIT
  /// =============================

  Future<void> submitDispatch() async {
    final api = ref.read(dispatchApiProvider);

    if (state.items == null || state.items!.isEmpty) {
      throw Exception("Item tidak boleh kosong");
    }

    print("iqballl ${jsonEncode(state)}");

    await api.submitDispatch(state);
  }

  Future<void> updateDispatch(int id) async {
    final api = ref.read(dispatchApiProvider);

    if (state.items == null || state.items!.isEmpty) {
      throw Exception("Item tidak boleh kosong");
    }

    await api.updateDispatch(state, id);
  }
}

final dispatchRepositoryProvider = Provider<DispatchRepository>((ref) {
  final api = ref.read(dispatchApiProvider);
  return DispatchRepository(api);
});

// SO Dispatch
final selectedSoProvider = StateProvider<SalesOrderDispatch?>((ref) => null);
final soSearchProvider = StateNotifierProvider<SoSearchNotifier, String>((ref) {
  return SoSearchNotifier();
});

class SoSearchNotifier extends StateNotifier<String> {
  SoSearchNotifier() : super('');

  Timer? _debounce;

  void onSearchChanged(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      state = value;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

final dispatchDetailProvider = FutureProvider.autoDispose
    .family<DispatchList, int>((ref, id) async {
      final api = ref.read(dispatchApiProvider);
      return api.getDispatchDetail(id);
    });
