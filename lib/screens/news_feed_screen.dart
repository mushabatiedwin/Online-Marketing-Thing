import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_item.dart';

class NewsResponse {
  final List<NewsItem> items;
  final int total;

  NewsResponse({required this.items, required this.total});
}

class NewsService {
  static const String _apiKey = 'YOUR_NEWSAPI_KEY'; // <-- Replace with your key
  static const String _baseUrl = 'https://newsapi.org/v2';

  Future<List<String>> getCategories() async {
    // NewsAPI doesn’t have categories endpoint, so we define manually
    return ['technology', 'business', 'science', 'sports', 'health', 'entertainment'];
  }

  Future<NewsResponse> getNews({
    required String category,
    int page = 1,
    int pageSize = 5,
    bool forceRefresh = false,
  }) async {
    final url = Uri.parse(
      '$_baseUrl/top-headlines?category=$category&page=$page&pageSize=$pageSize&apiKey=$_apiKey&country=us',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      final articles = data['articles'] as List;
      final items = articles.map((article) {
        return NewsItem(
          id: article['url'] ?? '',
          title: article['title'] ?? '',
          summary: article['description'] ?? '',
          publicationDate: article['publishedAt'] ?? DateTime.now().toIso8601String(),
          sourceName: article['source']?['name'] ?? 'Unknown',
          sourceUrl: article['url'] ?? '',
          imageUrl: article['urlToImage'] ?? 'https://picsum.photos/800/400',
          category: category,
          relevanceScore: 1.0, // Could calculate later
        );
      }).toList();

      return NewsResponse(items: items, total: data['totalResults'] ?? 0);
    } else {
      throw Exception('Failed to load news: ${response.body}');
    }
  }
}
