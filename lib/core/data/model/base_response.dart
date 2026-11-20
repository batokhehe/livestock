class BaseResponse<T> {
  final int status;
  final String message;
  final int? totalRows;
  final int? total;
  final List<T> data;
  final bool? hasMore;
  final String? loadMoreError;

  BaseResponse({
    required this.status,
    required this.message,
    required this.data,
    this.totalRows,
    this.total,
    this.hasMore,
    this.loadMoreError,
  });

  bool get canLoadMore =>
      hasMore ?? ((totalRows ?? total ?? 0) > data.length);

  static bool computeHasMore<T>({
    required List<T> accumulated,
    required List<T> latestPage,
    required int? total,
    required int perPage,
  }) {
    if (latestPage.isEmpty) return false;
    if (latestPage.length < perPage) return false;
    if (total != null && total > 0 && accumulated.length >= total) return false;
    return true;
  }

  BaseResponse<T> copyWith({
    int? status,
    String? message,
    int? totalRows,
    int? total,
    List<T>? data,
    bool? hasMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return BaseResponse<T>(
      status: status ?? this.status,
      message: message ?? this.message,
      totalRows: totalRows ?? this.totalRows,
      total: total ?? this.total,
      data: data ?? this.data,
      hasMore: hasMore ?? this.hasMore,
      loadMoreError:
          clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
    );
  }

  factory BaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    List rawList = [];
    int? total = json['total'] ?? json['total_rows'] ?? json['totalRows'] ?? json['meta']?['total'];
    int? totalRows = json['total_rows'] ?? json['total'] ?? json['totalRows'] ?? json['meta']?['total'];

    if (json['data'] is List) {
      rawList = json['data'] as List;
    } else if (json['data'] is Map && json['data']['data'] is List) {
      rawList = json['data']['data'] as List;
      total ??= json['data']['total'] ?? json['data']['total_rows'];
      totalRows ??= json['data']['total_rows'] ?? json['data']['total'];
    }

    return BaseResponse<T>(
      status: json['status'] is int
          ? json['status']
          : (json['success'] == true ? 200 : (int.tryParse(json['status']?.toString() ?? '200') ?? 200)),
      message: json['message']?.toString() ?? '',
      totalRows: totalRows,
      total: total,
      data: rawList.whereType<Map<String, dynamic>>().map((e) => fromJsonT(e)).toList(),
    );
  }
}
