import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import './article.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  final Dio dio = Dio();
  static const String PLACEHOLDER_IMAGE_LINK =
      "https://developers.elementor.com/docs/assets/img/elementor-placeholder-image.png";

  List<Article> articles = [];

  @override
  void initState() {
    super.initState();
    _getNews();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Set the background color to black
      appBar: AppBar(
        backgroundColor: Colors.green, // Set AppBar color to green
        title: const Text(
          "Latest News",
          style: TextStyle(color: Colors.white), // White text color for title
        ),
      ),
      body: _buildUI(),
    );
  }

  Widget _buildUI() {
    return articles.isEmpty
        ? const Center(
            child: CircularProgressIndicator(
              color: Colors.green, // Loader color to match the theme
            ),
          )
        : ListView.builder(
            itemCount: articles.length,
            itemBuilder: (context, index) {
              final article = articles[index];
              return Card(
                color: Colors.grey[900], // Dark grey card background
                margin: const EdgeInsets.all(8.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0), // Rounded corners
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12.0),
                  onTap: () {
                    _launchUrl(
                      Uri.parse(article.url ?? ""),
                    );
                  },
                  leading: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(8.0), // Rounded image corners
                    child: Image.network(
                      article.urlToImage ?? PLACEHOLDER_IMAGE_LINK,
                      height: 80,
                      width: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(
                    article.title ?? "",
                    style: const TextStyle(
                      color: Colors.white, // White text for the title
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    article.publishedAt ?? "",
                    style: const TextStyle(
                      color: Colors.grey, // Grey text for the date
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            },
          );
  }

  Future<void> _getNews() async {
    final response = await dio.get(
      'https://newsapi.org/v2/top-headlines?country=us&category=business&apiKey=4da6f092109145b38894313f2293cb7c',
    );
    final articlesJson = response.data["articles"] as List;
    setState(() {
      List<Article> newsArticle =
          articlesJson.map((a) => Article.fromJson(a)).toList();
      newsArticle = newsArticle.where((a) => a.title != "[Removed]").toList();
      articles = newsArticle;
    });
  }

  Future<void> _launchUrl(Uri url) async {
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }
}
