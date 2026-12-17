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
  final double imdbRating; // e.g. 8.2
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
    this.imdbRating = 8.2,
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

class ContinueWatchingItem {
  final Movie movie;
  final String subtitle;
  final double progress;
  final Episode? episode;

  const ContinueWatchingItem({
    required this.movie,
    required this.subtitle,
    required this.progress,
    this.episode,
  });
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final bool isUnread;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    this.isUnread = true,
  });

  AppNotification copyWith({bool? isUnread}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      timeAgo: timeAgo,
      isUnread: isUnread ?? this.isUnread,
    );
  }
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
