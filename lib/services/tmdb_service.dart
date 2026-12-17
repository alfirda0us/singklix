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

  static const Map<int, String> _genreMap = {
    28: 'Action',
    12: 'Adventure',
    16: 'Animation',
    35: 'Comedy',
    80: 'Crime',
    99: 'Documentary',
    18: 'Drama',
    10751: 'Family',
    14: 'Fantasy',
    36: 'History',
    27: 'Horror',
    10402: 'Music',
    9648: 'Mystery',
    10749: 'Romance',
    878: 'Sci-Fi',
    53: 'Thriller',
    10752: 'War',
    37: 'Western',
    10759: 'Action',
    10765: 'Sci-Fi',
  };

  static const Map<String, int> desktopCategoryGenreIds = {
    'Animation': 16,
    'Thriller': 53,
    'Drama': 18,
    'Action': 28,
    'Sci-Fi': 878,
    'Comedy': 35,
    'Horror': 27,
    'Documentary': 99,
  };

  // Helper parser converting TMDB JSON to Movie model
  static Movie _parseMovieJson(Map<String, dynamic> json, {bool isTv = false, int? rank}) {
    final id = json['id']?.toString() ?? '0';
    final title = json['title'] ?? json['name'] ?? json['original_title'] ?? 'Untitled';
    final overview = json['overview'] != null && (json['overview'] as String).isNotEmpty
        ? json['overview']
        : 'No description available for this title.';
    final posterPath = json['poster_path'];
    final backdropPath = json['backdrop_path'];
    final releaseDate = json['release_date'] ?? json['first_air_date'] ?? '2025';
    final year = releaseDate.toString().split('-').first;
    final voteAverage = (json['vote_average'] as num?)?.toDouble() ?? 8.2;
    final imdbRating = double.parse(voteAverage.clamp(5.0, 9.8).toStringAsFixed(1));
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
    final duration = isTv ? '3 Season' : '2h 15m';

    List<String> genresList = [];
    if (json['genres'] != null && json['genres'] is List) {
      genresList = (json['genres'] as List)
          .map((g) => g['name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
    } else if (json['genre_ids'] != null && json['genre_ids'] is List) {
      genresList = (json['genre_ids'] as List)
          .map((gid) => _genreMap[gid] ?? '')
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList();
    }
    if (genresList.isEmpty) {
      genresList = isTv ? ['Drama', 'Thriller'] : ['Action', 'Sci-Fi'];
    }

    return Movie(
      id: id,
      title: title.toString().toUpperCase(),
      description: overview,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      category: genresList.first,
      rating: rating,
      year: year,
      duration: duration,
      matchScore: matchScore,
      imdbRating: imdbRating,
      genres: genresList,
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
            Uri.parse('$baseUrl/trending/movie/day?api_key=$apiKey&language=en-US'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results.map((m) => _parseMovieJson(m)).toList();
        }
      }
    } catch (_) {}
    return [...DummyData.top10Movies, ...DummyData.trendingMovies];
  }

  // 2. Fetch Top Rated Movies for Top 10 Row
  static Future<List<Movie>> fetchTop10Movies() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/movie/top_rated?api_key=$apiKey&language=en-US&page=1'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 6));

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
    return fetchMoviesByGenre(28);
  }

  // 3b. Fetch Movies by Genre ID
  static Future<List<Movie>> fetchMoviesByGenre(int genreId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/discover/movie?api_key=$apiKey&with_genres=$genreId&language=en-US&sort_by=popularity.desc'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results.map((m) => _parseMovieJson(m)).toList();
        }
      }
    } catch (_) {}

    final targetName = _genreMap[genreId]?.toLowerCase() ?? '';
    final pool = [
      ...DummyData.top10Movies,
      ...DummyData.trendingMovies,
      ...DummyData.actionMovies,
    ];
    final filtered = pool
        .where((m) =>
            m.category.toLowerCase().contains(targetName) ||
            m.genres.any((g) => g.toLowerCase().contains(targetName)))
        .toList();
    return filtered.isNotEmpty ? filtered : DummyData.actionMovies;
  }

  // 4. Fetch Popular TV Shows
  static Future<List<Movie>> fetchTvShows() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/tv/popular?api_key=$apiKey&language=en-US'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results.map((m) => _parseMovieJson(m, isTv: true)).toList();
        }
      }
    } catch (_) {}
    return [
      DummyData.strangerThings,
      ...DummyData.top10Movies.where((m) => m.isTvShow),
      ...DummyData.trendingMovies.where((m) => m.isTvShow),
    ];
  }

  // 5. Fetch Upcoming / Coming Soon Movies
  static Future<List<Movie>> fetchUpcomingMovies() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/movie/upcoming?api_key=$apiKey&language=en-US'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 6));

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
            Uri.parse('$baseUrl/search/multi?api_key=$apiKey&query=${Uri.encodeComponent(query)}&language=en-US'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 6));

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

    final lower = query.trim().toLowerCase();
    final pool = [
      DummyData.avatarHero,
      DummyData.strangerThings,
      ...DummyData.top10Movies,
      ...DummyData.trendingMovies,
      ...DummyData.actionMovies,
      ...DummyData.comingSoon,
    ];
    final seen = <String>{};
    return pool.where((m) {
      if (!seen.add(m.id)) return false;
      return m.title.toLowerCase().contains(lower) ||
          m.category.toLowerCase().contains(lower) ||
          m.genres.any((g) => g.toLowerCase().contains(lower));
    }).toList();
  }
}
