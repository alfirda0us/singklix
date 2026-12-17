import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie_model.dart';
import '../data/dummy_data.dart';

class TmdbService {
  static const String apiKey = '1455669bf7da7838da5e169c6f088889';
  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const String backdropBaseUrl = 'https://image.tmdb.org/t/p/w1280';

  static const String readAccessToken =
      'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIxNDU1NjY5YmY3ZGE3ODM4ZGExNjlhNDA0Dg4OSIsImF1dG9yaXRpZXMiOiJZMjQ2MDMsInN1YiI6IjZiMDNlMThjODk0NTQ2MGFjOGQ1NjM1NyIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.96uFDcWhEJe-jNh1xqVVnfE4lH_YkeCYTRBoOwc95Wc';

  static final Map<String, String> _headers = {
    'Authorization': 'Bearer $readAccessToken',
    'Content-Type': 'application/json;charset=utf-8',
  };

  // Helper parser converting TMDB JSON to Movie model
  static Movie _parseMovieJson(Map<String, dynamic> json, {bool isTv = false, int? rank}) {
    final id = json['id']?.toString() ?? '0';
    final title = json['title'] ?? json['name'] ?? json['original_title'] ?? 'Tanpa Judul';
    final overview = json['overview'] != null && (json['overview'] as String).isNotEmpty
        ? json['overview']
        : 'Tidak ada deskripsi tersedia untuk judul ini.';
    final posterPath = json['poster_path'];
    final backdropPath = json['backdrop_path'];
    final releaseDate = json['release_date'] ?? json['first_air_date'] ?? '2025';
    final year = releaseDate.toString().split('-').first;
    final voteAverage = (json['vote_average'] as num?)?.toDouble() ?? 8.5;
    final matchScore = (voteAverage * 10).clamp(70.0, 99.0);

    final posterUrl = posterPath != null
        ? '$imageBaseUrl$posterPath'
        : 'https://images.unsplash.com/photo-1578632767115-351597cf2477?w=600';

    final backdropUrl = backdropPath != null
        ? '$backdropBaseUrl$backdropPath'
        : (posterPath != null
            ? '$backdropBaseUrl$posterPath'
            : 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=1200');

    final rating = json['adult'] == true ? '18+' : '13+';
    final duration = isTv ? '3 Musim' : '2j 15m';

    // Extract genre names if available
    List<String> genresList = ['Aksi', 'Drama'];
    if (json['genres'] != null && json['genres'] is List) {
      genresList = (json['genres'] as List)
          .map((g) => g['name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
    }

    return Movie(
      id: id,
      title: title.toUpperCase(),
      description: overview,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      category: isTv ? 'Acara TV' : 'Film',
      rating: rating,
      year: year,
      duration: duration,
      matchScore: matchScore,
      genres: genresList.isNotEmpty ? genresList : ['Aksi', 'Petualangan'],
      cast: ['Tom Cruise', 'Zendaya', 'Cillian Murphy'],
      isTvShow: isTv,
      isOriginal: (rank != null && rank <= 3) || isTv,
      top10Rank: rank,
    );
  }

  // 1. Fetch Trending Movies
  static Future<List<Movie>> fetchTrendingMovies() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/trending/movie/day?api_key=$apiKey&language=id-ID'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results.map((m) => _parseMovieJson(m)).toList();
        }
      }
    } catch (_) {}
    return DummyData.trendingMovies;
  }

  // 2. Fetch Top Rated Movies for Top 10 Row
  static Future<List<Movie>> fetchTop10Movies() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/movie/top_rated?api_key=$apiKey&language=id-ID&page=1'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          final list = <Movie>[];
          for (int i = 0; i < results.length && i < 10; i++) {
            list.add(_parseMovieJson(results[i], rank: i + 1));
          }
          return list;
        }
      }
    } catch (_) {}
    return DummyData.top10Movies;
  }

  // 3. Fetch Popular Action Movies
  static Future<List<Movie>> fetchActionMovies() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/discover/movie?api_key=$apiKey&with_genres=28&language=id-ID'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results.map((m) => _parseMovieJson(m)).toList();
        }
      }
    } catch (_) {}
    return DummyData.actionMovies;
  }

  // 4. Fetch Popular TV Shows
  static Future<List<Movie>> fetchTvShows() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/tv/popular?api_key=$apiKey&language=id-ID'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results.map((m) => _parseMovieJson(m, isTv: true)).toList();
        }
      }
    } catch (_) {}
    return DummyData.trendingMovies;
  }

  // 5. Fetch Upcoming / Coming Soon Movies
  static Future<List<Movie>> fetchUpcomingMovies() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/movie/upcoming?api_key=$apiKey&language=id-ID'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results.map((m) => _parseMovieJson(m)).toList();
        }
      }
    } catch (_) {}
    return DummyData.comingSoon;
  }

  // 6. Search Movies
  static Future<List<Movie>> searchMovies(String query) async {
    if (query.trim().isEmpty) return fetchTrendingMovies();
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/search/multi?api_key=$apiKey&query=${Uri.encodeComponent(query)}&language=id-ID'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results
              .where((m) => m['media_type'] == 'movie' || m['media_type'] == 'tv')
              .map((m) => _parseMovieJson(m, isTv: m['media_type'] == 'tv'))
              .toList();
        }
      }
    } catch (_) {}
    return [];
  }
}
