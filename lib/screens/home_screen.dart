import 'package:flutter/material.dart';
import '../data/dummy_data.dart';
import '../models/movie_model.dart';
import '../services/tmdb_service.dart';
import '../widgets/hero_banner.dart';
import '../widgets/movie_card.dart';
import '../widgets/top_10_card.dart';
import 'movie_detail_screen.dart';
import 'video_player_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  double _appBarOpacity = 0.0;
  String _selectedCategory = 'Semua';
  final Set<String> _myListIds = {};

  bool _isLoading = true;
  Movie _heroMovie = DummyData.heroMovie;
  List<Movie> _trendingMovies = [];
  List<Movie> _top10Movies = [];
  List<Movie> _actionMovies = [];
  List<Movie> _tvShows = [];

  @override
  void initState() {
    super.initState();
    _loadTmdbData();
    _scrollController.addListener(() {
      final offset = _scrollController.offset;
      if (offset <= 0) {
        setState(() => _appBarOpacity = 0.0);
      } else if (offset < 200) {
        setState(() => _appBarOpacity = offset / 200.0);
      } else {
        setState(() => _appBarOpacity = 1.0);
      }
    });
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

        if (_trendingMovies.isNotEmpty) {
          _heroMovie = _trendingMovies.first;
        }
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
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
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoPlayerScreen(movie: movie),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
    final trendingList =
        _trendingMovies.isNotEmpty ? _trendingMovies : DummyData.trendingMovies;
    final bannerMovie = _heroMovie;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFE50914)),
            )
          : SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDesktopTopBar(),
                  const SizedBox(height: 12),
                  _buildDesktopHero(bannerMovie),
                  const SizedBox(height: 18),
                  _buildDesktopSectionTitle('You Might Like'),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 178,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: trendingList.take(6).length,
                      separatorBuilder: (context, index) => const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        final movie = trendingList[index];
                        return _DesktopMovieCard(
                          movie: movie,
                          onTap: () => _navigateToDetail(movie),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDesktopTopBar() {
    return Row(
      children: [
        SizedBox(
          width: 238,
          height: 42,
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search',
              hintStyle: const TextStyle(color: Color(0xFF5D6472), fontSize: 13),
              prefixIcon: const Icon(Icons.search, size: 19, color: Color(0xFF737B8C)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
        const SizedBox(width: 18),
        _buildDesktopCategory('Movies', selected: true),
        _buildDesktopCategory('TV Series'),
        _buildDesktopCategory('Animation'),
        _buildDesktopCategory('Thriller'),
        _buildDesktopCategory('Drama'),
        _buildDesktopCategory('More'),
        const Spacer(),
        const Icon(Icons.notifications_none, size: 20, color: Color(0xFF596172)),
        const SizedBox(width: 12),
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: NetworkImage(
                'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=100',
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'Alex Morgan',
          style: TextStyle(
            color: Color(0xFF252B38),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 5),
        const Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF596172)),
      ],
    );
  }

  Widget _buildDesktopCategory(String label, {bool selected = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 18 : 0,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE50914) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF252B38),
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopHero(Movie movie) {
    return Container(
      height: 320,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF242933),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            movie.backdropUrl,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (context, error, stackTrace) => Container(
              color: const Color(0xFF3A1A17),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xCC24191A),
                  Color(0x704F3030),
                  Color(0x003A0E0D),
                ],
                stops: [0.0, 0.52, 1.0],
              ),
            ),
          ),
          Positioned(
            left: 22,
            bottom: 18,
            child: SizedBox(
              width: 390,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xA3321A1A),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.local_fire_department, color: Color(0xFFFF6B35), size: 15),
                        SizedBox(width: 6),
                        Text(
                          'Treading Now',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 70),
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${movie.year}  •  ${movie.duration}  •  IMDB 8.2/10',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    movie.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFE5E5E5),
                      fontSize: 11,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _navigateToPlayer(movie),
                        icon: const Icon(Icons.play_arrow, size: 18, color: Colors.black),
                        label: const Text('Watch',
                            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.download_outlined, size: 18, color: Colors.white),
                        label: const Text('Download', style: TextStyle(color: Colors.white)),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide.none,
                          backgroundColor: const Color(0x55313131),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 16,
            top: 18,
            child: Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: Color(0x66FFFFFF),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.keyboard_arrow_up, color: Colors.white, size: 18),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 18,
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF29303D), size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopSectionTitle(String title) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF252B38),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        const Text(
          'See all',
          style: TextStyle(color: Color(0xFF626A78), fontSize: 12),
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
                // Main Scrollable Feed
          RefreshIndicator(
            color: const Color(0xFFE50914),
            backgroundColor: const Color(0xFF181818),
            onRefresh: _loadTmdbData,
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Banner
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
                    },
                  ),
                  const SizedBox(height: 20),

                  // Top 10 Row in Singkilix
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

                  // Trending Now Row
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

                  // Singkilix TV Shows Row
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

                  // Action & Thriller Row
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

          // Custom Transparent Top Bar with Singkilix Branding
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
                      // Singkilix branding logo
                      Image.asset(
                        'assets/singkilix_logo.png',
                        width: 150,
                        height: 42,
                        fit: BoxFit.contain,
                      ),

                      // Top Icons (Cast & Search)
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

                  // Sub-category Filter Bar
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
    final isSelected = _selectedCategory == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = title;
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

class _DesktopMovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  const _DesktopMovieCard({
    required this.movie,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 210,
        height: 178,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF6D7581),
          borderRadius: BorderRadius.circular(16),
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
                  color: const Color(0xFF5D6572),
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xA6000000)],
                  stops: [0.45, 1],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${movie.year} ${movie.category}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFE3E5E9),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFFE50914),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
