import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livestock/core/data/model/base_response.dart';
import 'package:livestock/features/monitoring/data/weight_monitoring_model.dart';
import 'package:livestock/features/monitoring/monitoring_provider.dart';

class WeightMonitoringListNotifier
    extends AutoDisposeAsyncNotifier<BaseResponse<WeightMonitoring>> {
  static const int _perPage = 10;
  int _page = 1;
  int _generation = 0;
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  Future<BaseResponse<WeightMonitoring>> build() async {
    _generation++;
    _page = 1;
    _loadingMore = false;
    _hasMore = true;
    final api = ref.read(monitoringApiProvider);
    final search = ref.watch(weightMonitoringSearchProvider);
    final type = ref.watch(weightMonitoringTypeProvider);

    final result = await api.getWeightMonitoring(
      page: _page,
      perPage: _perPage,
      search: search.isEmpty ? null : search,
      type: type.isEmpty ? null : type,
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
    final search = ref.read(weightMonitoringSearchProvider);
    final type = ref.read(weightMonitoringTypeProvider);

    try {
      final outcome = await executePaginatedLoadMore(
        current: current,
        nextPage: _page + 1,
        perPage: _perPage,
        fetchPage: (page) => api.getWeightMonitoring(
          page: page,
          perPage: _perPage,
          search: search.isEmpty ? null : search,
          type: type.isEmpty ? null : type,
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

final weightMonitoringListProvider = AsyncNotifierProvider.autoDispose<
    WeightMonitoringListNotifier, BaseResponse<WeightMonitoring>>(
  WeightMonitoringListNotifier.new,
);
