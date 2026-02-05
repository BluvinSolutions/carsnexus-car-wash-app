import 'dart:convert';

SearchHistoryResponse searchHistoryResponseFromJson(String str) =>
    SearchHistoryResponse.fromJson(json.decode(str));

String searchHistoryResponseToJson(SearchHistoryResponse data) =>
    json.encode(data.toJson());

class SearchHistoryResponse {
  bool? success;
  int? code;
  String? message;
  List<SearchHistoryItem>? data;

  SearchHistoryResponse({
    this.success,
    this.code,
    this.message,
    this.data,
  });

  factory SearchHistoryResponse.fromJson(Map<String, dynamic> json) =>
      SearchHistoryResponse(
        success: json["success"],
        code: json["code"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<SearchHistoryItem>.from(
                json["data"].map((x) => SearchHistoryItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "code": code,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class SearchHistoryItem {
  int? id;
  String? searchQuery;
  String? createdAt;

  SearchHistoryItem({
    this.id,
    this.searchQuery,
    this.createdAt,
  });

  factory SearchHistoryItem.fromJson(Map<String, dynamic> json) =>
      SearchHistoryItem(
        id: json["id"],
        searchQuery: json["search_query"] ?? '',
        createdAt: json["created_at"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "search_query": searchQuery,
        "created_at": createdAt,
      };
}
