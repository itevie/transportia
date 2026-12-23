class ApiPaginationResponse<T> {
  final int totalCount;
  final List<T> items;

  ApiPaginationResponse({required this.totalCount, required this.items});

  factory ApiPaginationResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return ApiPaginationResponse<T>(
      totalCount: json['total_count'],
      items: (json['items'] as List)
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  ApiPaginationResponse<U> copyWith<U>({required List<U> items}) {
    return ApiPaginationResponse(totalCount: totalCount, items: items);
  }
}
