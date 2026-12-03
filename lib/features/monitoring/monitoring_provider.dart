import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livestock/core/constant/enum.dart';
import 'package:livestock/features/monitoring/data/api/monitoring_api.dart';
import 'package:livestock/core/data/model/base_response.dart';
import 'package:livestock/features/monitoring/data/monitoring_type_item_model.dart';

import '../../app/providers.dart';
import '../attendance/data/model/employee_model.dart';
import 'data/health_monitoring_model.dart';
import 'data/medicine_monitoring_model.dart';
import 'data/feed_monitoring_model.dart';
import 'data/monitoring_item_model.dart';
import 'data/monitoring_model.dart';
import 'data/total_animal_model.dart';
import 'data/animal_health_check_model.dart';
import 'package:livestock/core/data/model/animal_profile_model.dart';
import 'package:livestock/core/data/model/farm_area_model.dart';
import 'package:livestock/core/data/model/farm_location_model.dart';

final selectedMonitoringEmployeeProvider = StateProvider.autoDispose<Employee?>(
  (ref) => null,
);
final selectedMonitoringDateProvider = StateProvider.autoDispose<DateTime?>(
  (ref) => null,
);
final selectedHealthMonitoringDateProvider =
    StateProvider.autoDispose<DateTime?>((ref) => null);
final selectedMedicineMonitoringDateProvider =
    StateProvider.autoDispose<DateTime?>((ref) => null);

final selectedMonitoringMedicineProvider =
    StateProvider.autoDispose<MonitoringTypeItemModel?>((ref) => null);

final selectedMonitoringFarmProvider = StateProvider.autoDispose<FarmLocation?>(
  (ref) => null,
);
final selectedMonitoringAreaProvider = StateProvider.autoDispose<FarmArea?>(
  (ref) => null,
);

final monitoringFeedSatuanProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);

final monitoringAnimalAvailableCountProvider = FutureProvider.autoDispose<int>((
  ref,
) async {
  final farmId = ref.watch(selectedMonitoringFarmProvider)?.id;
  final areaId = ref.watch(selectedMonitoringAreaProvider)?.id;

  if (farmId == null || areaId == null) return 0;

  final dio = ref.watch(dioProvider);
  try {
    final res = await dio.get(
      '/monitoring/health-monitoring/total-animal',
      queryParameters: {'farm_location_id': farmId, 'farm_area_id': areaId}
        ..removeWhere((k, v) => v == null),
    );

    final responseData = res.data;
    if (responseData is Map) {
      final dataField = responseData['data'];
      if (dataField is Map) {
        return TotalAnimal.fromJson(
          dataField as Map<String, dynamic>,
        ).totalAnimal;
      }
      return TotalAnimal.fromJson(
        responseData as Map<String, dynamic>,
      ).totalAnimal;
    }

    return 0;
  } catch (e) {
    return 0;
  }
});
final monitoringApiProvider = Provider((ref) {
  final dio = ref.read(dioProvider);
  return MonitoringApi(dio);
});

final medicineMonitoringDetailProvider = FutureProvider.autoDispose
    .family<MedicineMonitoring, int>((ref, id) async {
      final api = ref.read(monitoringApiProvider);
      return api.getMedicineMonitoringDetail(id);
    });

final feedMonitoringDetailProvider = FutureProvider.autoDispose
    .family<FeedMonitoring, int>((ref, id) async {
      final api = ref.read(monitoringApiProvider);
      return api.getFeedMonitoringDetail(id);
    });

// Weight monitoring list filters
final weightMonitoringSearchProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);
final weightMonitoringTypeProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);
final feedMonitoringSearchProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);
final healthMonitoringSearchProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);

final addedMonitoringWeightItemsProvider =
    StateProvider.autoDispose<List<MonitoringItem>>((ref) => []);
final addedMonitoringFeedItemsProvider =
    StateProvider.autoDispose<List<MonitoringItem>>((ref) => []);
final addedMonitoringMedicineItemsProvider =
    StateProvider.autoDispose<List<MonitoringItem>>((ref) => []);
final addedMonitoringHealthItemsProvider =
    StateProvider.autoDispose<List<MonitoringItem>>((ref) => []);

final selectedHealthCheckAnimalProvider =
    StateProvider.autoDispose<AnimalProfile?>((ref) => null);
final healthCheckAnimalSearchProvider = StateProvider.autoDispose<String>(
  (ref) => '',
);

Future<({int page, bool hasMore, BaseResponse<T> data})>
executePaginatedLoadMore<T>({
  required BaseResponse<T> current,
  required int nextPage,
  required int perPage,
  required Future<BaseResponse<T>> Function(int page) fetchPage,
}) async {
  try {
    final newData = await fetchPage(nextPage);
    final combined = [...current.data, ...newData.data];
    final total =
        newData.totalRows ??
        newData.total ??
        current.totalRows ??
        current.total;
    final hasMore = BaseResponse.computeHasMore<T>(
      accumulated: combined,
      latestPage: newData.data,
      total: total,
      perPage: perPage,
    );
    return (
      page: nextPage,
      hasMore: hasMore,
      data: BaseResponse<T>(
        status: newData.status,
        message: newData.message,
        total: newData.total ?? current.total,
        totalRows: newData.totalRows ?? current.totalRows,
        data: combined,
        hasMore: hasMore,
      ),
    );
  } catch (e) {
    return (
      page: nextPage - 1,
      hasMore: current.canLoadMore,
      data: current.copyWith(loadMoreError: e.toString()),
    );
  }
}

class HealthCheckAnimalNotifier
    extends
        AutoDisposeFamilyAsyncNotifier<
          BaseResponse<AnimalProfile>,
          ({int? farmLocationId, int? farmAreaId})
        > {
  static const int _perPage = 10;
  int _page = 1;
  int _generation = 0;
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  Future<BaseResponse<AnimalProfile>> build(
    ({int? farmLocationId, int? farmAreaId}) arg,
  ) async {
    _generation++;
    _page = 1;
    _loadingMore = false;
    _hasMore = true;
    final search = ref.watch(healthCheckAnimalSearchProvider);
    final api = ref.read(monitoringApiProvider);

    if (arg.farmLocationId == null || arg.farmAreaId == null) {
      _hasMore = false;
      return BaseResponse(
        status: 200,
        message: '',
        total: 0,
        data: [],
        hasMore: false,
      );
    }

    final result = await api.getHealthCheckAnimals(
      farmLocationId: arg.farmLocationId!,
      farmAreaId: arg.farmAreaId!,
      page: _page,
      perPage: _perPage,
      search: search.isEmpty ? null : search,
    );
    _hasMore = BaseResponse.computeHasMore(
      accumulated: result.data,
      latestPage: result.data,
      total: result.totalRows ?? result.total,
      perPage: _perPage,
    );
    return result.copyWith(hasMore: _hasMore);
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore || state.isLoading) return;
    final current = state.value;
    if (current == null) return;
    if (arg.farmLocationId == null || arg.farmAreaId == null) return;

    _loadingMore = true;
    final gen = _generation;
    if (current.loadMoreError != null) {
      state = AsyncData(current.copyWith(clearLoadMoreError: true));
    }

    final search = ref.read(healthCheckAnimalSearchProvider);
    final api = ref.read(monitoringApiProvider);

    try {
      final outcome = await executePaginatedLoadMore(
        current: current,
        nextPage: _page + 1,
        perPage: _perPage,
        fetchPage: (page) => api.getHealthCheckAnimals(
          farmLocationId: arg.farmLocationId!,
          farmAreaId: arg.farmAreaId!,
          page: page,
          perPage: _perPage,
          search: search.isEmpty ? null : search,
        ),
      );
      if (gen != _generation) return;
      _page = outcome.page;
      _hasMore = outcome.hasMore;
      state = AsyncData(outcome.data);
    } finally {
      if (gen == _generation) {
        _loadingMore = false;
      }
    }
  }
}

final paginatedHealthCheckAnimalProvider = AsyncNotifierProvider.autoDispose
    .family<
      HealthCheckAnimalNotifier,
      BaseResponse<AnimalProfile>,
      ({int? farmLocationId, int? farmAreaId})
    >(HealthCheckAnimalNotifier.new);

class AnimalHealthCheckListNotifier
    extends AutoDisposeAsyncNotifier<BaseResponse<AnimalHealthCheck>> {
  static const int _perPage = 10;
  int _page = 1;
  int _generation = 0;
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  Future<BaseResponse<AnimalHealthCheck>> build() async {
    _generation++;
    _page = 1;
    _loadingMore = false;
    _hasMore = true;
    final api = ref.read(monitoringApiProvider);
    final search = ref.watch(healthMonitoringSearchProvider);

    final result = await api.getAnimalHealthCheck(
      page: _page,
      perPage: _perPage,
      search: search.isEmpty ? null : search,
    );
    _hasMore = BaseResponse.computeHasMore(
      accumulated: result.data,
      latestPage: result.data,
      total: result.totalRows ?? result.total,
      perPage: _perPage,
    );
    return result.copyWith(hasMore: _hasMore);
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore || state.isLoading) return;
    final current = state.value;
    if (current == null) return;

    _loadingMore = true;
    final gen = _generation;
    if (current.loadMoreError != null) {
      state = AsyncData(current.copyWith(clearLoadMoreError: true));
    }

    final api = ref.read(monitoringApiProvider);
    final search = ref.read(healthMonitoringSearchProvider);

    try {
      final outcome = await executePaginatedLoadMore(
        current: current,
        nextPage: _page + 1,
        perPage: _perPage,
        fetchPage: (page) => api.getAnimalHealthCheck(
          page: page,
          perPage: _perPage,
          search: search.isEmpty ? null : search,
        ),
      );
      if (gen != _generation) return;
      _page = outcome.page;
      _hasMore = outcome.hasMore;
      state = AsyncData(outcome.data);
    } finally {
      if (gen == _generation) {
        _loadingMore = false;
      }
    }
  }
}

final animalHealthCheckListProvider =
    AsyncNotifierProvider.autoDispose<
      AnimalHealthCheckListNotifier,
      BaseResponse<AnimalHealthCheck>
    >(AnimalHealthCheckListNotifier.new);

final animalHealthCheckDetailProvider = FutureProvider.autoDispose
    .family<AnimalHealthCheck, int>((ref, id) async {
      final api = ref.read(monitoringApiProvider);
      return api.getAnimalHealthCheckDetail(id);
    });

class MonitoringFeedStockNotifier
    extends AutoDisposeAsyncNotifier<BaseResponse<MonitoringTypeItemModel>> {
  static const int _perPage = 15;
  int _page = 1;
  int _generation = 0;
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  Future<BaseResponse<MonitoringTypeItemModel>> build() async {
    _generation++;
    _page = 1;
    _loadingMore = false;
    _hasMore = true;
    final result = await _fetchPage(1);
    _hasMore = BaseResponse.computeHasMore(
      accumulated: result.data,
      latestPage: result.data,
      total: result.totalRows ?? result.total,
      perPage: _perPage,
    );
    return result.copyWith(hasMore: _hasMore);
  }

  Future<BaseResponse<MonitoringTypeItemModel>> _fetchPage(int page) async {
    final dio = ref.read(dioProvider);
    final farmId = ref.read(selectedMonitoringFarmProvider)?.id;
    final areaId = ref.read(selectedMonitoringAreaProvider)?.id;

    final res = await dio.get(
      '/monitoring/feed-monitoring/stock-feed',
      queryParameters: {
        'farm_location_id': farmId,
        'farm_area_id': areaId,
        'page': page,
        'per_page': _perPage,
        'sort_by': 'item_name',
        'sort_dir': 'asc',
      }..removeWhere((k, v) => v == null),
    );

    return BaseResponse<MonitoringTypeItemModel>.fromJson(
      res.data,
      (json) => MonitoringTypeItemModel.fromJson(json),
    );
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore || state.isLoading) return;
    final currentData = state.value;
    if (currentData == null) return;

    _loadingMore = true;
    final gen = _generation;
    if (currentData.loadMoreError != null) {
      state = AsyncData(currentData.copyWith(clearLoadMoreError: true));
    }

    try {
      final outcome = await executePaginatedLoadMore(
        current: currentData,
        nextPage: _page + 1,
        perPage: _perPage,
        fetchPage: _fetchPage,
      );
      if (gen != _generation) return;
      _page = outcome.page;
      _hasMore = outcome.hasMore;
      state = AsyncData(outcome.data);
    } finally {
      if (gen == _generation) {
        _loadingMore = false;
      }
    }
  }
}

final paginatedMonitoringFeedStockProvider =
    AsyncNotifierProvider.autoDispose<
      MonitoringFeedStockNotifier,
      BaseResponse<MonitoringTypeItemModel>
    >(MonitoringFeedStockNotifier.new);

class MonitoringMedicineStockNotifier
    extends AutoDisposeAsyncNotifier<BaseResponse<MonitoringTypeItemModel>> {
  static const int _perPage = 15;
  int _page = 1;
  int _generation = 0;
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  Future<BaseResponse<MonitoringTypeItemModel>> build() async {
    _generation++;
    _page = 1;
    _loadingMore = false;
    _hasMore = true;
    final result = await _fetchPage(1);
    _hasMore = BaseResponse.computeHasMore(
      accumulated: result.data,
      latestPage: result.data,
      total: result.totalRows ?? result.total,
      perPage: _perPage,
    );
    return result.copyWith(hasMore: _hasMore);
  }

  Future<BaseResponse<MonitoringTypeItemModel>> _fetchPage(int page) async {
    final dio = ref.read(dioProvider);
    final farmId = ref.read(selectedMonitoringFarmProvider)?.id;

    final res = await dio.get(
      '/monitoring/health-monitoring/stock-medicine',
      queryParameters: {
        'farm_location_id': farmId,
        'page': page,
        'per_page': _perPage,
        'sort_by': 'item_name',
        'sort_dir': 'asc',
      }..removeWhere((k, v) => v == null),
    );

    return BaseResponse<MonitoringTypeItemModel>.fromJson(
      res.data,
      (json) => MonitoringTypeItemModel.fromJson(json),
    );
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore || state.isLoading) return;
    final currentData = state.value;
    if (currentData == null) return;

    _loadingMore = true;
    final gen = _generation;
    if (currentData.loadMoreError != null) {
      state = AsyncData(currentData.copyWith(clearLoadMoreError: true));
    }

    try {
      final outcome = await executePaginatedLoadMore(
        current: currentData,
        nextPage: _page + 1,
        perPage: _perPage,
        fetchPage: _fetchPage,
      );
      if (gen != _generation) return;
      _page = outcome.page;
      _hasMore = outcome.hasMore;
      state = AsyncData(outcome.data);
    } finally {
      if (gen == _generation) {
        _loadingMore = false;
      }
    }
  }
}

final paginatedMonitoringMedicineStockProvider =
    AsyncNotifierProvider.autoDispose<
      MonitoringMedicineStockNotifier,
      BaseResponse<MonitoringTypeItemModel>
    >(MonitoringMedicineStockNotifier.new);

class AnimalHealthCheckMedicinesNotifier
    extends AutoDisposeAsyncNotifier<BaseResponse<MonitoringTypeItemModel>> {
  static const int _perPage = 15;
  int _page = 1;
  int _generation = 0;
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  Future<BaseResponse<MonitoringTypeItemModel>> build() async {
    _generation++;
    _page = 1;
    _loadingMore = false;
    _hasMore = true;
    final result = await _fetchPage(1);
    _hasMore = BaseResponse.computeHasMore(
      accumulated: result.data,
      latestPage: result.data,
      total: result.totalRows ?? result.total,
      perPage: _perPage,
    );
    return result.copyWith(hasMore: _hasMore);
  }

  Future<BaseResponse<MonitoringTypeItemModel>> _fetchPage(int page) async {
    final dio = ref.read(dioProvider);

    final res = await dio.get(
      '/monitoring/animal-health-check/medicines',
      queryParameters: {
        'page': page,
        'per_page': _perPage,
        'sort_by': 'item_name',
        'sort_dir': 'asc',
      },
    );

    return BaseResponse<MonitoringTypeItemModel>.fromJson(
      res.data,
      (json) => MonitoringTypeItemModel.fromJson(json),
    );
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore || state.isLoading) return;
    final currentData = state.value;
    if (currentData == null) return;

    _loadingMore = true;
    final gen = _generation;
    if (currentData.loadMoreError != null) {
      state = AsyncData(currentData.copyWith(clearLoadMoreError: true));
    }

    try {
      final outcome = await executePaginatedLoadMore(
        current: currentData,
        nextPage: _page + 1,
        perPage: _perPage,
        fetchPage: _fetchPage,
      );
      if (gen != _generation) return;
      _page = outcome.page;
      _hasMore = outcome.hasMore;
      state = AsyncData(outcome.data);
    } finally {
      if (gen == _generation) {
        _loadingMore = false;
      }
    }
  }
}

final paginatedAnimalHealthCheckMedicinesProvider =
    AsyncNotifierProvider.autoDispose<
      AnimalHealthCheckMedicinesNotifier,
      BaseResponse<MonitoringTypeItemModel>
    >(AnimalHealthCheckMedicinesNotifier.new);

final monitoringSearchProvider = StateProvider<String>((ref) => '');

final dummyItem = Monitoring(
  code: '29 Dec 2025',
  count: 100,
  subtitle: 'Pakan',
  total: 0,
  status: ItemStatus.feed,
  date: DateTime.now(),
  title: 'Nina Sari • 0861-2345-6789',
  location: 'Satuan Ember',
  description: "Satuan Ember",
  items: [],
);

final items = [
  MonitoringItem(
    id: '1',
    code: 'Andre',
    subtitle: '100 Pakan',
    age: '14 Bulan',
    weight: '315 kg',
    cutWeight: '31.5 kg',
    price: 23000000,
    vaccine: 'Vaksin 12/',
    note: 'Ini adalah baris catatan',
    status: MonitoringItemStatus.checked,
  ),
  MonitoringItem(
    id: '2',
    code: 'Andre',
    subtitle: '100 Pakan',
    age: '14 Bulan',
    weight: '10 kg',
    cutWeight: '10 kg',
    price: 8000000,
    note: 'Ini adalah baris catatan',
    status: MonitoringItemStatus.checked,
  ),
];

final monitoringListProvider = FutureProvider<List<Monitoring>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 500));

  return [
    Monitoring(
      code: "FMON-2511-00007",
      subtitle: "Sapi Jawara",
      status: ItemStatus.confirmed,
      count: 2,
      total: 2,
      date: DateTime(2025, 11, 14),
      items: items,
    ),
    Monitoring(
      code: "FMON-2511-00006",
      subtitle: "Sapi Jawara",
      status: ItemStatus.confirmed,
      count: 1,
      total: 1,
      date: DateTime(2025, 11, 14),
      items: items,
    ),

    // ================= 13 NOV 2025 =================
    Monitoring(
      code: "FMON-2511-00004",
      subtitle: "Sapi Jawara",
      status: ItemStatus.waiting,
      count: 1,
      total: 1,
      date: DateTime(2025, 11, 13),
      items: items,
    ),
    Monitoring(
      code: "FMON-2511-00005",
      subtitle: "Sapi Jawara",
      status: ItemStatus.received,
      count: 1,
      total: 1,
      date: DateTime(2025, 11, 13),
      items: items,
    ),

    Monitoring(
      code: "FMON-2511-00003",
      subtitle: "Sapi Jawara",
      status: ItemStatus.received,
      count: 1,
      total: 1,
      date: DateTime(2025, 11, 12),
      items: items,
    ),
  ];
});

final filteredMonitoringProvider = Provider<AsyncValue<List<Monitoring>>>((
  ref,
) {
  final filter = ref.watch(itemFilterProvider);
  final keyword = ref.watch(monitoringSearchProvider);
  final listAsync = ref.watch(monitoringListProvider);

  return listAsync.whenData((list) {
    return list.where((item) {
      final matchSearch = item.code.toLowerCase().contains(
        keyword.toLowerCase(),
      );

      final matchFilter = filter == ItemFilter.feed;

      return matchSearch && matchFilter;
    }).toList();
  });
});
