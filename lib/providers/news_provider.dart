import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class NewsItem {
  final String title;
  final String description;
  final String url;
  final String imageUrl;

  NewsItem({
    required this.title,
    required this.description,
    required this.url,
    required this.imageUrl,
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      title: json['title'] ?? 'No Title',
      description: json['description'] ?? '',
      url: json['url'] ?? '',
      imageUrl: json['image'] ?? 'https://via.placeholder.com/150',
    );
  }
}

class NewsProvider with ChangeNotifier {
  final List<String> categories = [
    "technology",
    "business",
    "science",
    "health",
    "sports",
    "entertainment"
  ];

  String currentCategory = "technology";
  List<NewsItem> newsItems = [];
  bool isLoading = false;
  String? error;
  int page = 1;

  final String baseUrl = "http://127.0.0.1:8000/news"; // <-- FastAPI backend

  Future<void> initialize() async {
    await fetchNews();
  }

  Future<void> changeCategory(String category) async {
    currentCategory = category;
    page = 1;
    newsItems = [];
    await fetchNews();
  }

  Future<void> refreshNews() async {
    page = 1;
    newsItems = [];
    await fetchNews();
  }

  Future<void> loadMore() async {
    if (isLoading) return;
    page++;
    await fetchNews();
  }

  Future<void> fetchNews() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse("$baseUrl?query=$currentCategory&page=$page"));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data["news"] != null) {
          final List<dynamic> articles = data["news"];
          final newItems = articles.map((a) => NewsItem.fromJson(a)).toList();

          if (page == 1) {
            newsItems = newItems;
          } else {
            newsItems.addAll(newItems);
          }
        } else {
          error = "No news found";
        }
      } else {
        error = "Error: ${response.statusCode}";
      }
    } catch (e) {
      error = "Failed to fetch news: $e";
    }

    isLoading = false;
    notifyListeners();
  }
}
