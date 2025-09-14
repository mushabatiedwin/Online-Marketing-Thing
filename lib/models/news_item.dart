class NewsItem {
  final String id;
  final String title;
  final String summary;
  final String publicationDate;
  final String sourceName;
  final String sourceUrl;
  final String imageUrl;
  final String category;
  final double relevanceScore;
  int likeCount;
  List<String> comments;
  int shareCount;
  bool isLiked;

  NewsItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.publicationDate,
    required this.sourceName,
    required this.sourceUrl,
    required this.imageUrl,
    required this.category,
    required this.relevanceScore,
    this.likeCount = 0,
    this.comments = const [],
    this.shareCount = 0,
    this.isLiked = false,
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      id: json['id'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      publicationDate: json['publication_date'] as String,
      sourceName: json['source_name'] as String,
      sourceUrl: json['source_url'] as String,
      imageUrl: json['image_url'] as String,
      category: json['category'] as String,
      relevanceScore: (json['relevance_score'] as num).toDouble(),
      likeCount: json['like_count'] as int? ?? 0,
      comments: (json['comments'] as List?)?.map((e) => e as String).toList() ?? [],
      shareCount: json['share_count'] as int? ?? 0,
      isLiked: json['is_liked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'publication_date': publicationDate,
      'source_name': sourceName,
      'source_url': sourceUrl,
      'image_url': imageUrl,
      'category': category,
      'relevance_score': relevanceScore,
      'like_count': likeCount,
      'comments': comments,
      'share_count': shareCount,
      'is_liked': isLiked,
    };
  }
}

class NewsResponse {
  final List<NewsItem> items;
  final int total;
  final int page;
  final int pageSize;
  final String category;

  NewsResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.category,
  });

  factory NewsResponse.fromJson(Map<String, dynamic> json) {
    return NewsResponse(
      items: (json['items'] as List)
          .map((item) => NewsItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int,
      page: json['page'] as int,
      pageSize: json['page_size'] as int,
      category: json['category'] as String,
    );
  }
}