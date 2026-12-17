import 'dart:async';
import 'package:flutter/material.dart';
import '../data/dummy_data.dart';
import '../models/movie_model.dart';
import '../services/tmdb_service.dart';
import '../state/app_state.dart';
import 'downloads_screen.dart';
import 'favorite_screen.dart';
import 'home_screen.dart';
import 'movie_detail_screen.dart';
import 'new_popular_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'video_player_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final TextEditingController _desktopSearchController = TextEditingController();
  Timer? _searchDebounce;
  List<Movie> _desktopSearchResults = [];
  bool _isSearching = false;

  static const List<String> _primaryCategories = [
    'Movies',
    'TV Series',
    'Animation',
    'Thriller',
    'Drama',
  ];

  static const List<String> _moreCategories = [
    'Action',
    'Sci-Fi',
    'Comedy',
    'Horror',
    'Documentary',
  ];

  final List<Widget> _mobileScreens = const [
    HomeScreen(),
    NewPopularScreen(),
    DownloadsScreen(),
    ProfileScreen(),
  ];

  final List<Widget> _desktopScreens = const [
    HomeScreen(isDesktopShell: true),
    NewPopularScreen(isDesktopShell: true),
    FavoriteScreen(),
    ProfileScreen(),
    SettingsScreen(),
  ];

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _desktopSearchController.dispose();
    super.dispose();
  }

  void _onDesktopSearchChanged(String value) {
    AppState.instance.setSearchQuery(value);
    _searchDebounce?.cancel();
    if (value.trim().isEmpty) {
      setState(() {
        _desktopSearchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
      final results = await TmdbService.searchMovies(value);
      if (mounted) {
        setState(() {
          _desktopSearchResults = results;
          _isSearching = false;
        });
      }
    });
  }

  void _showNotificationsDialog(BuildContext context) {
    final appState = AppState.instance;
    showDialog(
      context: context,
      builder: (context) {
        return ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            return AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              titlePadding: const EdgeInsets.fromLTRB(22, 20, 16, 10),
              title: Row(
                children: [
                  const Text(
                    'Notifications',
                    style: TextStyle(
                      color: Color(0xFF171923),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: appState.markAllNotificationsRead,
                    child: const Text(
                      'Mark all read',
                      style: TextStyle(color: Color(0xFFE50914), fontSize: 12),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 380,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: appState.notifications.map((notif) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: notif.isUnread
                            ? const Color(0xFFFFF5F6)
                            : const Color(0xFFF6F7FA),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 5),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: notif.isUnread
                                  ? const Color(0xFFE50914)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notif.title,
                                        style: const TextStyle(
                                          color: Color(0xFF171923),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      notif.timeAgo,
                                      style: const TextStyle(
                                        color: Color(0xFF9CA3AF),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  notif.message,
                                  style: const TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close', style: TextStyle(color: Color(0xFF374151))),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.instance;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 900) {
              return _buildDesktopLayout(appState);
            }
            return _buildMobileLayout(appState);
          },
        );
      },
    );
  }

  Widget _buildMobileLayout(AppState appState) {
    final mobileIndex = appState.navIndex.clamp(0, _mobileScreens.length - 1);
    return Scaffold(
      body: IndexedStack(
        index: mobileIndex,
        children: _mobileScreens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: mobileIndex,
        onTap: appState.setNavIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF181818),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey[600],
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_library_outlined),
            activeIcon: Icon(Icons.video_library),
            label: 'Baru & Populer',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.file_download_outlined),
            activeIcon: Icon(Icons.file_download),
            label: 'Unduhan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Saya',
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(AppState appState) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F8),
      body: SafeArea(
        child: Column(
          children: [
            _buildDesktopTopBar(appState),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildDesktopSidebar(appState),
                    const SizedBox(width: 22),
                    Expanded(
                      child: appState.searchQuery.trim().isNotEmpty
                          ? _buildDesktopSearchResults(appState)
                          : IndexedStack(
                              index: appState.navIndex.clamp(0, _desktopScreens.length - 1),
                              children: _desktopScreens,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopTopBar(AppState appState) {
    final activeCategory = appState.desktopCategory;
    final isMoreSelected = _moreCategories.contains(activeCategory);

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
      child: Row(
        children: [
          // Top-left Search pill aligned with sidebar width
          Container(
            width: 244,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _desktopSearchController,
              onChanged: _onDesktopSearchChanged,
              style: const TextStyle(color: Color(0xFF171923), fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                prefixIcon: const Icon(Icons.search, size: 19, color: Color(0xFF6B7280)),
                suffixIcon: _desktopSearchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 17, color: Color(0xFF6B7280)),
                        onPressed: () {
                          _desktopSearchController.clear();
                          _onDesktopSearchChanged('');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
          const SizedBox(width: 22),

          // Category pills
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ..._primaryCategories.map((cat) {
                    final selected = activeCategory == cat &&
                        appState.searchQuery.trim().isEmpty;
                    return _TopCategoryPill(
                      label: cat,
                      selected: selected,
                      onTap: () {
                        _desktopSearchController.clear();
                        appState.setDesktopCategory(cat);
                      },
                    );
                  }),
                  PopupMenuButton<String>(
                    color: Colors.white,
                    surfaceTintColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    onSelected: (cat) {
                      _desktopSearchController.clear();
                      appState.setDesktopCategory(cat);
                    },
                    itemBuilder: (context) => _moreCategories
                        .map(
                          (cat) => PopupMenuItem<String>(
                            value: cat,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: activeCategory == cat
                                      ? const Color(0xFFE50914)
                                      : Colors.transparent,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  cat,
                                  style: TextStyle(
                                    color: const Color(0xFF171923),
                                    fontWeight: activeCategory == cat
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMoreSelected ? 18 : 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isMoreSelected ? const Color(0xFFE50914) : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isMoreSelected ? activeCategory : 'More',
                            style: TextStyle(
                              color: isMoreSelected ? Colors.white : const Color(0xFF1F2430),
                              fontSize: 13.5,
                              fontWeight: isMoreSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          if (isMoreSelected) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.white),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Notification bell button
          InkWell(
            onTap: () => _showNotificationsDialog(context),
            borderRadius: BorderRadius.circular(22),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    size: 21,
                    color: Color(0xFF374151),
                  ),
                  if (appState.unreadNotificationsCount > 0)
                    Positioned(
                      top: 11,
                      right: 12,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE50914),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Profile Pill
          PopupMenuButton<String>(
            color: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            offset: const Offset(0, 52),
            onSelected: (value) {
              if (value == 'profile') {
                appState.setNavIndex(3);
              } else if (value == 'settings') {
                appState.setNavIndex(4);
              } else {
                final found = DummyData.profiles.where((p) => p.id == value).firstOrNull;
                if (found != null) {
                  appState.setActiveProfile(found);
                }
              }
            },
            itemBuilder: (context) => [
              ...DummyData.profiles.map(
                (profile) => PopupMenuItem<String>(
                  value: profile.id,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundImage: NetworkImage(profile.avatarUrl),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        profile.name,
                        style: TextStyle(
                          color: const Color(0xFF171923),
                          fontWeight: profile.id == appState.activeProfile.id
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      if (profile.id == appState.activeProfile.id) ...[
                        const Spacer(),
                        const Icon(Icons.check, size: 16, color: Color(0xFFE50914)),
                      ],
                    ],
                  ),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person_outline, size: 18, color: Color(0xFF374151)),
                    SizedBox(width: 10),
                    Text('Manage Profile', style: TextStyle(color: Color(0xFF171923))),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings_outlined, size: 18, color: Color(0xFF374151)),
                    SizedBox(width: 10),
                    Text('Platform Settings', style: TextStyle(color: Color(0xFF171923))),
                  ],
                ),
              ),
            ],
            child: Container(
              height: 44,
              padding: const EdgeInsets.fromLTRB(6, 5, 14, 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0xFFE5E7EB),
                    backgroundImage: NetworkImage(appState.activeProfile.avatarUrl),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    appState.activeProfile.name,
                    style: const TextStyle(
                      color: Color(0xFF1F2430),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: 18,
                    color: Color(0xFF4B5563),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopSidebar(AppState appState) {
    final navIndex = appState.navIndex;

    return Container(
      width: 244,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Brand wordmark
            Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 24),
              child: Image.asset(
                'assets/singkilix_logo.png',
                width: 132,
                height: 34,
                fit: BoxFit.contain,
                alignment: Alignment.centerLeft,
              ),
            ),

            // Primary Navigation
            _DesktopSideItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'Home',
              selected: navIndex == 0 && appState.searchQuery.trim().isEmpty,
              onTap: () {
                _desktopSearchController.clear();
                appState.setSearchQuery('');
                appState.setNavIndex(0);
              },
            ),
            _DesktopSideItem(
              icon: Icons.explore_outlined,
              activeIcon: Icons.explore,
              label: 'Explore',
              selected: navIndex == 1 && appState.searchQuery.trim().isEmpty,
              showDot: true,
              onTap: () {
                _desktopSearchController.clear();
                appState.setSearchQuery('');
                appState.setNavIndex(1);
              },
            ),
            _DesktopSideItem(
              icon: Icons.favorite_border_rounded,
              activeIcon: Icons.favorite_rounded,
              label: 'Favorite',
              selected: navIndex == 2 && appState.searchQuery.trim().isEmpty,
              onTap: () {
                _desktopSearchController.clear();
                appState.setSearchQuery('');
                appState.setNavIndex(2);
              },
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14, horizontal: 6),
              child: Divider(height: 1, color: Color(0xFFECEEF3)),
            ),

            _DesktopSideItem(
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              label: 'Profile',
              selected: navIndex == 3 && appState.searchQuery.trim().isEmpty,
              onTap: () {
                _desktopSearchController.clear();
                appState.setSearchQuery('');
                appState.setNavIndex(3);
              },
            ),
            _DesktopSideItem(
              icon: Icons.settings_outlined,
              activeIcon: Icons.settings_rounded,
              label: 'Settings',
              selected: navIndex == 4 && appState.searchQuery.trim().isEmpty,
              onTap: () {
                _desktopSearchController.clear();
                appState.setSearchQuery('');
                appState.setNavIndex(4);
              },
            ),

            const SizedBox(height: 20),

            const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Text(
                'Continue watching',
                style: TextStyle(
                  color: Color(0xFF171923),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),

            ...appState.continueWatching.take(3).map(
                  (item) => _ContinueWatchingCard(
                    item: item,
                    onTap: () {
                      appState.recordWatch(item.movie, episode: item.episode);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VideoPlayerScreen(
                            movie: item.movie,
                            episode: item.episode,
                          ),
                        ),
                      );
                    },
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopSearchResults(AppState appState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Search results for "${appState.searchQuery}"',
                style: const TextStyle(
                  color: Color(0xFF171923),
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 12),
              if (_isSearching)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFFE50914),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (!_isSearching && _desktopSearchResults.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(48),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                children: [
                  Icon(Icons.search_off_rounded, size: 48, color: Color(0xFF9CA3AF)),
                  SizedBox(height: 12),
                  Text(
                    'No matching movies or series found',
                    style: TextStyle(
                      color: Color(0xFF171923),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 1050
                    ? 3
                    : constraints.maxWidth >= 650
                        ? 2
                        : 1;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _desktopSearchResults.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.55,
                  ),
                  itemBuilder: (context, index) {
                    final movie = _desktopSearchResults[index];
                    return _SearchResultDesktopCard(
                      movie: movie,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MovieDetailScreen(movie: movie),
                          ),
                        );
                      },
                      onPlayTap: () {
                        appState.recordWatch(movie);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => VideoPlayerScreen(movie: movie),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}

class _TopCategoryPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TopCategoryPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(
            horizontal: selected ? 22 : 14,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFE50914) : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF1F2430),
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopSideItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final bool showDot;
  final VoidCallback onTap;

  const _DesktopSideItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF1F2) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              selected ? activeIcon : icon,
              size: 20,
              color: selected ? const Color(0xFFE50914) : const Color(0xFF4B5563),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                color: selected ? const Color(0xFFE50914) : const Color(0xFF1F2430),
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            if (showDot) ...[
              const SizedBox(width: 8),
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFFE50914),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ContinueWatchingCard extends StatelessWidget {
  final ContinueWatchingItem item;
  final VoidCallback onTap;

  const _ContinueWatchingCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F7FA),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 66,
                height: 50,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      item.episode?.thumbnailUrl ?? item.movie.backdropUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: const Color(0xFF2B303A),
                        child: const Icon(Icons.movie, color: Colors.white54, size: 20),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: LinearProgressIndicator(
                        value: item.progress,
                        minHeight: 3,
                        backgroundColor: Colors.black38,
                        color: const Color(0xFFE50914),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF1F2430),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF8A92A6),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.play_arrow_rounded,
              size: 22,
              color: Color(0xFF1F2430),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultDesktopCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;
  final VoidCallback onPlayTap;

  const _SearchResultDesktopCard({
    required this.movie,
    required this.onTap,
    required this.onPlayTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF2B303A),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              movie.backdropUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFF39404D),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC0D0E12)],
                  stops: [0.4, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 62,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${movie.year}  •  ${movie.category}  •  ${movie.duration}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFFD1D5DB), fontSize: 11.5),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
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
                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
