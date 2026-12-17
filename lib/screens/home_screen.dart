import 'package:flutter/material.dart';
import '../data/dummy_data.dart';
import '../models/movie_model.dart';
import '../services/tmdb_service.dart';
import '../state/app_state.dart';
import '../widgets/hero_banner.dart';
import '../widgets/movie_card.dart';
import '../widgets/top_10_card.dart';
import 'movie_detail_screen.dart';
import 'search_screen.dart';
import 'video_player_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDesktopShell;

  const HomeScreen({
    super.key,
    this.isDesktopShell = false,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  double _appBarOpacity = 0.0;
  String _selectedMobileCategory = 'Semua';
  final Set<String> _myListIds = {};

  bool _isLoading = true;
  bool _isCategoryLoading = false;
  String _loadedDesktopCategory = 'Movies';
  int _heroIndex = 0;

  Movie _heroMovie = DummyData.avatarHero;
  List<Movie> _trendingMovies = [];
  List<Movie> _top10Movies = [];
  List<Movie> _actionMovies = [];
  List<Movie> _tvShows = [];
  List<Movie> _categoryMovies = [];

  @override
  void initState() {
    super.initState();
    AppState.instance.addListener(_onAppStateChanged);
    _loadTmdbData();
    _scrollController.addListener(() {
      if (widget.isDesktopShell) return;
      final offset = _scrollController.offset;
      if (offset <= 0) {
        if (_appBarOpacity != 0.0) setState(() => _appBarOpacity = 0.0);
      } else if (offset < 200) {
        setState(() => _appBarOpacity = offset / 200.0);
      } else if (_appBarOpacity != 1.0) {
        setState(() => _appBarOpacity = 1.0);
      }
    });
  }

  void _onAppStateChanged() {
    final targetCategory = AppState.instance.desktopCategory;
    if (targetCategory != _loadedDesktopCategory) {
      _loadDesktopCategory(targetCategory);
    }
  }

  Future<void> _loadTmdbData() async {
    setState(() => _isLoading = true);
    final results = await Future.wait([
      TmdbService.fetchTrendingMovies(),
      TmdbService.fetchTop10Movies(),
      TmdbService.fetchActionMovies(),
      TmdbService.fetchTvShows(),
    ]);

    if (mounted) {
      setState(() {
        _trendingMovies = results[0];
        _top10Movies = results[1];
        _actionMovies = results[2];
        _tvShows = results[3];
        _categoryMovies = _trendingMovies;

        if (_trendingMovies.isNotEmpty) {
          _heroMovie = _trendingMovies.first;
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _loadDesktopCategory(String category) async {
    _loadedDesktopCategory = category;
    setState(() {
      _isCategoryLoading = true;
      _heroIndex = 0;
    });

    List<Movie> fetched;
    if (category == 'Movies') {
      fetched = _trendingMovies.isNotEmpty
          ? _trendingMovies
          : await TmdbService.fetchTrendingMovies();
    } else if (category == 'TV Series') {
      fetched = _tvShows.isNotEmpty ? _tvShows : await TmdbService.fetchTvShows();
    } else {
      final genreId = TmdbService.desktopCategoryGenreIds[category] ?? 28;
      fetched = await TmdbService.fetchMoviesByGenre(genreId);
    }

    if (mounted) {
      setState(() {
        _categoryMovies = fetched;
        _isCategoryLoading = false;
      });
    }
  }

  @override
  void dispose() {
    AppState.instance.removeListener(_onAppStateChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _navigateToDetail(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MovieDetailScreen(movie: movie),
      ),
    );
  }

  void _navigateToPlayer(Movie movie) {
    AppState.instance.recordWatch(movie);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoPlayerScreen(movie: movie),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isDesktopShell) {
      return _buildDesktopHome();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return _buildDesktopHome();
        }
        return _buildMobileHome();
      },
    );
  }

  Widget _buildDesktopHome() {
    final appState = AppState.instance;
    final activeCat = appState.desktopCategory;
    final activePool = _categoryMovies.isNotEmpty
        ? _categoryMovies
        : (_trendingMovies.isNotEmpty ? _trendingMovies : DummyData.top10Movies);
    final heroPool = activePool.take(5).toList();
    final safeHeroIndex = heroPool.isEmpty ? 0 : _heroIndex % heroPool.length;
    final bannerMovie = heroPool.isNotEmpty ? heroPool[safeHeroIndex] : DummyData.avatarHero;

    final youMightLikePool = activeCat == 'Movies'
        ? (_tvShows.isNotEmpty ? _tvShows : DummyData.top10Movies.skip(1).toList())
        : activePool.skip(1).toList();
    final youMightLike = youMightLikePool.isNotEmpty ? youMightLikePool : activePool;

    final topRatedPool = _top10Movies.isNotEmpty ? _top10Movies : DummyData.top10Movies;
    final actionPool = _actionMovies.isNotEmpty ? _actionMovies : DummyData.actionMovies;

    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE50914)),
      );
    }

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isCategoryLoading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    color: Color(0xFFE50914),
                    backgroundColor: Color(0xFFE5E7EB),
                  ),
                ),

              // Hero Carousel Banner
              _buildDesktopHeroCarousel(bannerMovie, heroPool.length, safeHeroIndex, activeCat),
              const SizedBox(height: 22),

              // You Might Like Header
              _buildDesktopSectionHeader(
                title: activeCat == 'Movies' ? 'You Might Like' : 'Popular in $activeCat',
                onSeeAll: () => appState.setNavIndex(1),
              ),
              const SizedBox(height: 14),

              // You Might Like Landscape Cards Row
              LayoutBuilder(
                builder: (context, constraints) {
                  final visibleCards = youMightLike.take(8).toList();
                  final cardWidth = constraints.maxWidth >= 900
                      ? (constraints.maxWidth - 36) / 3.15
                      : (constraints.maxWidth - 18) / 2.15;

                  return SizedBox(
                    height: 196,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: visibleCards.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 18),
                      itemBuilder: (context, index) {
                        final movie = visibleCards[index];
                        return _DesktopLandscapeCard(
                          movie: movie,
                          width: cardWidth.clamp(220.0, 320.0),
                          onTap: () => _navigateToDetail(movie),
                          onPlayTap: () => _navigateToPlayer(movie),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 26),

              // Top Rated Row
              _buildDesktopSectionHeader(
                title: 'Top Rated on Singkilix',
                onSeeAll: () => appState.setNavIndex(1),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 196,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: topRatedPool.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 18),
                  itemBuilder: (context, index) {
                    final movie = topRatedPool[index];
                    return _DesktopLandscapeCard(
                      movie: movie,
                      width: 260,
                      rank: index + 1,
                      onTap: () => _navigateToDetail(movie),
                      onPlayTap: () => _navigateToPlayer(movie),
                    );
                  },
                ),
              ),
              const SizedBox(height: 26),

              // Action & Thriller Hits Row
              _buildDesktopSectionHeader(
                title: 'Action & Sci-Fi Hits',
                onSeeAll: () => appState.setDesktopCategory('Action'),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 196,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: actionPool.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 18),
                  itemBuilder: (context, index) {
                    final movie = actionPool[index];
                    return _DesktopLandscapeCard(
                      movie: movie,
                      width: 260,
                      onTap: () => _navigateToDetail(movie),
                      onPlayTap: () => _navigateToPlayer(movie),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDesktopHeroCarousel(
    Movie movie,
    int totalSlides,
    int currentSlide,
    String category,
  ) {
    final appState = AppState.instance;
    final isFav = appState.isFavorite(movie.id);
    final isDownloaded = appState.isDownloaded(movie.id);

    return Container(
      height: 365,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF1F1616),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: Image.network(
              movie.backdropUrl,
              key: ValueKey(movie.id),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFF3A1A17),
              ),
            ),
          ),
          // Cinematic left-to-right gradient scrim
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xE6140F10),
                  Color(0xAA291A1B),
                  Color(0x22291A1B),
                ],
                stops: [0.0, 0.48, 1.0],
              ),
            ),
          ),

          // Top-left Trending pill
          Positioned(
            left: 26,
            top: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0x992E1C1B),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_fire_department, color: Color(0xFFFF7A2F), size: 15),
                  const SizedBox(width: 6),
                  Text(
                    category == 'Movies' ? 'Trending Now' : 'Trending in $category',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom-left Movie Metadata & Actions
          Positioned(
            left: 26,
            bottom: 24,
            right: 96,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      children: [
                        TextSpan(text: '${movie.year}  •  ${movie.duration}  •  IMDB ${movie.imdbRating}'),
                        TextSpan(
                          text: '/10',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    movie.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.86),
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _navigateToPlayer(movie),
                        icon: const Icon(Icons.play_arrow_rounded, size: 20, color: Colors.black),
                        label: const Text(
                          'Watch',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          appState.toggleDownload(movie);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isDownloaded
                                    ? 'Removed "${movie.title}" from Downloads'
                                    : 'Downloading "${movie.title}" for offline playback...',
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        icon: Icon(
                          isDownloaded ? Icons.check_rounded : Icons.download_outlined,
                          size: 18,
                          color: Colors.white,
                        ),
                        label: Text(
                          isDownloaded ? 'Downloaded' : 'Download',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                          backgroundColor: const Color(0x662B2B2E),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        ),
                      ),
                      Tooltip(
                        message: isFav ? 'Saved in Favorites' : 'Save to Favorites',
                        child: InkWell(
                          onTap: () => appState.toggleFavorite(movie),
                          borderRadius: BorderRadius.circular(22),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isFav
                                  ? const Color(0xFFE50914)
                                  : const Color(0x662B2B2E),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                            ),
                            child: Icon(
                              isFav ? Icons.playlist_add_check_rounded : Icons.sort_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      Tooltip(
                        message: 'More Info',
                        child: InkWell(
                          onTap: () => _navigateToDetail(movie),
                          borderRadius: BorderRadius.circular(22),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0x662B2B2E),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                            ),
                            child: const Icon(
                              Icons.info_outline_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Right-middle stacked carousel navigation controls (^ and v)
          if (totalSlides > 1)
            Positioned(
              right: 22,
              top: 0,
              bottom: 0,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() {
                          _heroIndex = (currentSlide - 1 + totalSlides) % totalSlides;
                        });
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.keyboard_arrow_up_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _heroIndex = (currentSlide + 1) % totalSlides;
                        });
                      },
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF1F2430),
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDesktopSectionHeader({
    required String title,
    required VoidCallback onSeeAll,
  }) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF171923),
            fontSize: 21,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: onSeeAll,
          borderRadius: BorderRadius.circular(12),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Text(
              'See all',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileHome() {
    final top10List = _top10Movies.isNotEmpty ? _top10Movies : DummyData.top10Movies;
    final trendingList = _trendingMovies.isNotEmpty ? _trendingMovies : DummyData.trendingMovies;
    final actionList = _actionMovies.isNotEmpty ? _actionMovies : DummyData.actionMovies;
    final tvList = _tvShows.isNotEmpty ? _tvShows : DummyData.trendingMovies;

    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFE50914)),
            )
          : Stack(
              children: [
                RefreshIndicator(
                  color: const Color(0xFFE50914),
                  backgroundColor: const Color(0xFF181818),
                  onRefresh: _loadTmdbData,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HeroBanner(
                          movie: _heroMovie,
                          isInMyList: _myListIds.contains(_heroMovie.id),
                          onPlayTap: () => _navigateToPlayer(_heroMovie),
                          onInfoTap: () => _navigateToDetail(_heroMovie),
                          onMyListTap: () {
                            setState(() {
                              if (_myListIds.contains(_heroMovie.id)) {
                                _myListIds.remove(_heroMovie.id);
                              } else {
                                _myListIds.add(_heroMovie.id);
                              }
                            });
                            AppState.instance.toggleFavorite(_heroMovie);
                          },
                        ),
                        const SizedBox(height: 20),

                        _buildSectionHeader('Top 10 Hari Ini di Singkilix (TMDB)'),
                        SizedBox(
                          height: 175,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.only(left: 16),
                            itemCount: top10List.length,
                            itemBuilder: (context, index) {
                              final movie = top10List[index];
                              return Top10Card(
                                movie: movie,
                                rank: index + 1,
                                onTap: () => _navigateToDetail(movie),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),

                        _buildSectionHeader('Sedang Tren saat ini'),
                        SizedBox(
                          height: 165,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.only(left: 16),
                            itemCount: trendingList.length,
                            itemBuilder: (context, index) {
                              final movie = trendingList[index];
                              return MovieCard(
                                movie: movie,
                                onTap: () => _navigateToDetail(movie),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),

                        _buildSectionHeader('Serial TV Populer'),
                        SizedBox(
                          height: 220,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.only(left: 16),
                            itemCount: tvList.length,
                            itemBuilder: (context, index) {
                              final movie = tvList[index];
                              return MovieCard(
                                movie: movie,
                                width: 140,
                                height: 210,
                                onTap: () => _navigateToDetail(movie),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),

                        _buildSectionHeader('Aksi & Thriller TMDB'),
                        SizedBox(
                          height: 165,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.only(left: 16),
                            itemCount: actionList.length,
                            itemBuilder: (context, index) {
                              final movie = actionList[index];
                              return MovieCard(
                                movie: movie,
                                onTap: () => _navigateToDetail(movie),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),

                // Custom Transparent Top Bar
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: Colors.black.withValues(alpha: _appBarOpacity * 0.9),
                    padding: const EdgeInsets.only(top: 40, left: 16, right: 16, bottom: 8),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Image.asset(
                              'assets/singkilix_logo.png',
                              width: 150,
                              height: 42,
                              fit: BoxFit.contain,
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.cast, color: Colors.white),
                                  onPressed: () {},
                                ),
                                IconButton(
                                  icon: const Icon(Icons.search, color: Colors.white),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const SearchScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildCategoryChip('Acara TV'),
                            _buildCategoryChip('Film'),
                            _buildCategoryChip('Kategori ▼'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String title) {
    final isSelected = _selectedMobileCategory == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMobileCategory = title;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE50914) : Colors.black45,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFFE50914) : Colors.white38,
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _DesktopLandscapeCard extends StatelessWidget {
  final Movie movie;
  final double width;
  final int? rank;
  final VoidCallback onTap;
  final VoidCallback onPlayTap;

  const _DesktopLandscapeCard({
    required this.movie,
    required this.width,
    required this.onTap,
    required this.onPlayTap,
    this.rank,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: width,
        height: 196,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF39404D),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              movie.backdropUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Image.network(
                movie.posterUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xFF4B5563),
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0x33000000),
                    Color(0xCC111216),
                  ],
                  stops: [0.35, 0.62, 1.0],
                ),
              ),
            ),
            if (rank != null)
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE50914),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '#$rank',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 16,
              right: 64,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${movie.year}  ${movie.category}  ${movie.duration}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFE5E7EB),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 14,
              bottom: 14,
              child: InkWell(
                onTap: onPlayTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE50914),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
