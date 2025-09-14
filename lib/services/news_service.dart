import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_item.dart';
import '../utils/logger.dart';

class NewsService {
  // Base URL for the API - change this to your deployed URL when ready
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  
  // Get news for a specific category
  Future<NewsResponse> getNews({
    String category = 'technology',
    int page = 1,
    int pageSize = 10,
    bool forceRefresh = false,
  }) async {
    try {
      final url = Uri.parse(
        '$baseUrl/news?category=$category&page=$page&page_size=$pageSize&force_refresh=$forceRefresh',
      );
      
      AppLogger.info('Fetching news from: $url');
      
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          AppLogger.error('Request timeout when fetching news');
          throw Exception('Request timeout');
        },
      );
      
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return NewsResponse.fromJson(jsonData);
      } else {
        AppLogger.error('Error fetching news: ${response.statusCode}');
        throw Exception('Failed to load news: ${response.statusCode}');
      }
    } catch (e) {
      AppLogger.error('Error in getNews', e);
      rethrow;
    }
  }
  
  // Get available categories
  Future<List<String>> getCategories() async {
    try {
      final url = Uri.parse('$baseUrl/categories');
      
      final response = await http.get(url).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );
      
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return List<String>.from(jsonData['categories']);
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      AppLogger.error('Error in getCategories', e);
      // Return default categories if API fails
      return ['technology', 'fashion', 'home', 'health', 'food'];
    }
  }
}