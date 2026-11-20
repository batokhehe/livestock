import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers.dart';
import '../data/model/base_response.dart';
import '../data/model/feed_medicine_model.dart';

class FeedMedicineNotifier
    extends AutoDisposeFamilyAsyncNotifier<BaseResponse<FeedMedicine>, String?> {
  static const int _perPage = 10;
  int _page = 1;
  int _generation = 0;
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  Future<BaseResponse<FeedMedicine>> build(String? arg) async {
    _generation++;
    _page = 1;
    _loadingMore = false;
    _hasMore = true;
    final search = ref.watch(feedMedicineSearchProvider);
    final useCase = ref.read(getMasterDataListUseCaseProvider);
    final result = await useCase.callFeedMedicinesPaginated(
      page: _page,
      perPage: _perPage,
      search: search.isEmpty ? null : search,
      feedType: arg,
      sortBy: 'name',
      sortDir: 'asc',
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

    final search = ref.read(feedMedicineSearchProvider);
    final useCase = ref.read(getMasterDataListUseCaseProvider);

    try {
      final nextPage = _page + 1;
      final result = await useCase.callFeedMedicinesPaginated(
        page: nextPage,
        perPage: _perPage,
        search: search.isEmpty ? null : search,
        feedType: arg,
        sortBy: 'name',
        sortDir: 'asc',
      );
      if (gen != _generation) return;
      final combined = [...current.data, ...result.data];
      final total =
          result.totalRows ?? result.total ?? current.totalRows ?? current.total;
      _hasMore = BaseResponse.computeHasMore(
        accumulated: combined,
        latestPage: result.data,
        total: total,
        perPage: _perPage,
      );
      _page = nextPage;
      state = AsyncData(
        BaseResponse(
          status: result.status,
          message: result.message,
          total: result.total ?? current.total,
          totalRows: result.totalRows ?? current.totalRows,
          data: combined,
          hasMore: _hasMore,
        ),
      );
    } catch (e) {
      if (gen == _generation) {
        state = AsyncData(current.copyWith(loadMoreError: e.toString()));
      }
    } finally {
      if (gen == _generation) {
        _loadingMore = false;
      }
    }
  }
}
