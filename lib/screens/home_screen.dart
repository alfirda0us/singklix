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

                  // Top 10 Row in Singklix
                  _buildSectionHeader('Top 10 Hari Ini di Singklix (TMDB)'),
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

                  // Singklix TV Shows Row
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

          // Custom Transparent Top Bar with Singklix Branding
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.black.withOpacity(_appBarOpacity * 0.9),
              padding: const EdgeInsets.only(top: 40, left: 16, right: 16, bottom: 8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Singklix Red Branding Logo
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE50914),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'S',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'SINGKLIX',
                            style: TextStyle(
                              color: Color(0xFFE50914),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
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
