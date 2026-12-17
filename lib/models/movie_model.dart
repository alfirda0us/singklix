class Movie {
  final String id;
  final String title;
  final String description;
  final String posterUrl;
  final String backdropUrl;
  final String category;
  final String rating; // e.g., '18+', '13+', 'SU'
  final String year;
  final String duration; // e.g., '2j 15m' or '3 Musim'
  final double matchScore; // e.g. 98% Match
  final List<String> genres;
  final List<String> cast;
  final bool isTvShow;
  final bool isOriginal;
  final int? top10Rank;
  final List<Episode>? episodes;

  Movie({
    required this.id,
    required this.title,
    required this.description,
    required this.posterUrl,
    required this.backdropUrl,
    required this.category,
    required this.rating,
    required this.year,
    required this.duration,
    required this.matchScore,
    required this.genres,
    required this.cast,
    this.isTvShow = false,
    this.isOriginal = false,
    this.top10Rank,
    this.episodes,
  });
}

class Episode {
  final int number;
  final String title;
  final String duration;
  final String description;
  final String thumbnailUrl;

  Episode({
    required this.number,
    required this.title,
    required this.duration,
    required this.description,
    required this.thumbnailUrl,
  });
}

class UserProfile {
  final String id;
  final String name;
  final String avatarUrl;
  final bool isKids;

  UserProfile({
    required this.id,
    required this.name,
    required this.avatarUrl,
    this.isKids = false,
  });
}
