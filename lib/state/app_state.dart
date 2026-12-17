import 'package:flutter/material.dart';
import '../data/dummy_data.dart';
import '../models/movie_model.dart';

class AppState extends ChangeNotifier {
  AppState._internal();
  static final AppState instance = AppState._internal();

  int _navIndex = 0;
  String _desktopCategory = 'Movies';
  String _searchQuery = '';
  UserProfile _activeProfile = DummyData.profiles.first;

  final List<Movie> _favorites = [
    DummyData.avatarHero,
    DummyData.top10Movies[1],
    DummyData.top10Movies[2],
  ];

  final List<Movie> _downloads = [
    DummyData.trendingMovies[0],
    DummyData.top10Movies[1],
  ];

  final List<ContinueWatchingItem> _continueWatching = [
    ContinueWatchingItem(
      movie: DummyData.strangerThings,
      subtitle: 'EP 3',
      progress: 0.65,
      episode: DummyData.strangerThings.episodes![2],
    ),
    ContinueWatchingItem(
      movie: DummyData.strangerThings,
      subtitle: 'EP 4',
      progress: 0.25,
      episode: DummyData.strangerThings.episodes![3],
    ),
    ContinueWatchingItem(
      movie: DummyData.top10Movies[1],
      subtitle: 'S1 • EP 5',
      progress: 0.80,
    ),
  ];

  final List<AppNotification> _notifications = [
    const AppNotification(
      id: 'n1',
      title: 'Avatar 3: Fire and Ash',
      message: 'Now trending #1 on Singkilix in 4K Ultra HD.',
      timeAgo: '10m ago',
    ),
    const AppNotification(
      id: 'n2',
      title: 'Stranger Things — EP 5',
      message: 'Continue watching right where you left off.',
      timeAgo: '2h ago',
    ),
    const AppNotification(
      id: 'n3',
      title: 'House of the Dragon',
      message: 'New season episodes are ready to stream.',
      timeAgo: '1d ago',
      isUnread: false,
    ),
  ];

  // Settings state
  String _streamingQuality = '4K Ultra HD';
  String _subtitleLanguage = 'English';
  bool _autoPlayNext = true;
  bool _smartDownloads = true;
  bool _notificationsEnabled = true;

  int get navIndex => _navIndex;
  String get desktopCategory => _desktopCategory;
  String get searchQuery => _searchQuery;
  UserProfile get activeProfile => _activeProfile;
  List<Movie> get favorites => List.unmodifiable(_favorites);
  List<Movie> get downloads => List.unmodifiable(_downloads);
  List<ContinueWatchingItem> get continueWatching => List.unmodifiable(_continueWatching);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationsCount => _notifications.where((n) => n.isUnread).length;

  String get streamingQuality => _streamingQuality;
  String get subtitleLanguage => _subtitleLanguage;
  bool get autoPlayNext => _autoPlayNext;
  bool get smartDownloads => _smartDownloads;
  bool get notificationsEnabled => _notificationsEnabled;

  void setNavIndex(int index) {
    if (_navIndex == index) return;
    _navIndex = index;
    notifyListeners();
  }

  void setDesktopCategory(String category) {
    _desktopCategory = category;
    _searchQuery = '';
    if (_navIndex != 0 && _navIndex != 1) {
      _navIndex = 0;
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setActiveProfile(UserProfile profile) {
    _activeProfile = profile;
    notifyListeners();
  }

  bool isFavorite(String movieId) => _favorites.any((m) => m.id == movieId);

  void toggleFavorite(Movie movie) {
    final idx = _favorites.indexWhere((m) => m.id == movie.id);
    if (idx >= 0) {
      _favorites.removeAt(idx);
    } else {
      _favorites.insert(0, movie);
    }
    notifyListeners();
  }

  bool isDownloaded(String movieId) => _downloads.any((m) => m.id == movieId);

  void toggleDownload(Movie movie) {
    final idx = _downloads.indexWhere((m) => m.id == movie.id);
    if (idx >= 0) {
      _downloads.removeAt(idx);
    } else {
      _downloads.insert(0, movie);
    }
    notifyListeners();
  }

  void recordWatch(Movie movie, {Episode? episode}) {
    final subtitle = episode != null
        ? 'EP ${episode.number}'
        : (movie.isTvShow ? 'EP 1' : movie.duration);
    _continueWatching.removeWhere(
      (item) => item.movie.id == movie.id && item.subtitle == subtitle,
    );
    _continueWatching.insert(
      0,
      ContinueWatchingItem(
        movie: movie,
        subtitle: subtitle,
        progress: 0.35,
        episode: episode,
      ),
    );
    if (_continueWatching.length > 6) {
      _continueWatching.removeLast();
    }
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isUnread: false);
    }
    notifyListeners();
  }

  void updateStreamingQuality(String value) {
    _streamingQuality = value;
    notifyListeners();
  }

  void updateSubtitleLanguage(String value) {
    _subtitleLanguage = value;
    notifyListeners();
  }

  void setAutoPlayNext(bool value) {
    _autoPlayNext = value;
    notifyListeners();
  }

  void setSmartDownloads(bool value) {
    _smartDownloads = value;
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }
}
