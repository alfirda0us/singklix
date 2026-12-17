import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'new_popular_screen.dart';
import 'downloads_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    NewPopularScreen(),
    DownloadsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;
        if (isDesktop) {
          return _buildDesktopLayout();
        }
        return _buildMobileLayout();
      },
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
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

  Widget _buildDesktopLayout() {
    return Container(
      color: const Color(0xFFEFF2F8),
      alignment: Alignment.center,
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 88),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1240, maxHeight: 760),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FC),
          borderRadius: BorderRadius.circular(34),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: Row(
            children: [
              Container(
                width: 235,
                padding: const EdgeInsets.fromLTRB(18, 26, 18, 18),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFFFFF),
                  border: Border(
                    right: BorderSide(color: Color(0xFFE8EAF0), width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Image.asset(
                        'assets/singkilix_logo.png',
                        width: 185,
                        height: 50,
                        fit: BoxFit.contain,
                        alignment: Alignment.centerLeft,
                      ),
                    ),
                    const SizedBox(height: 26),
                    _DesktopSideItem(
                      icon: Icons.home_outlined,
                      label: 'Home',
                      selected: _currentIndex == 0,
                      onTap: () => setState(() => _currentIndex = 0),
                    ),
                    _DesktopSideItem(
                      icon: Icons.explore_outlined,
                      label: 'Explore',
                      selected: _currentIndex == 1,
                      badge: true,
                      onTap: () => setState(() => _currentIndex = 1),
                    ),
                    _DesktopSideItem(
                      icon: Icons.favorite_border,
                      label: 'Favorite',
                      selected: false,
                      onTap: () {},
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 15),
                      child: Divider(height: 1, color: Color(0xFFE7E9EF)),
                    ),
                    _DesktopSideItem(
                      icon: Icons.person_outline,
                      label: 'Profile',
                      selected: _currentIndex == 3,
                      onTap: () => setState(() => _currentIndex = 3),
                    ),
                    _DesktopSideItem(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      selected: false,
                      onTap: () {},
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Continue watching',
                      style: TextStyle(
                        color: Color(0xFF172033),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...[
                      ('Stranger Things', 'EP 3'),
                      ('Stranger Things', 'EP 4'),
                      ('Stranger Things', 'EP 5'),
                    ].map((item) => _ContinueWatchingItem(
                          title: item.$1,
                          episode: item.$2,
                        )),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    IndexedStack(
                      index: _currentIndex,
                      children: _screens,
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 18,
                      child: Center(
                        child: _DesktopBottomDock(
                          currentIndex: _currentIndex,
                          onTap: (index) => setState(() => _currentIndex = index),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopSideItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool badge;
  final VoidCallback onTap;

  const _DesktopSideItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFEEF0) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: selected ? const Color(0xFFE50914) : const Color(0xFF5F6573)),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: selected ? const Color(0xFFE50914) : const Color(0xFF303849),
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            if (badge) ...[
              const Spacer(),
              Container(
                width: 7,
                height: 7,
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

class _ContinueWatchingItem extends StatelessWidget {
  final String title;
  final String episode;

  const _ContinueWatchingItem({required this.title, required this.episode});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 66,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Container(
              width: 68,
              color: const Color(0xFF2A2E37),
              child: const Icon(Icons.movie, color: Colors.white38),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF252B38), fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(episode, style: const TextStyle(color: Color(0xFF9298A5), fontSize: 11)),
              ],
            ),
          ),
          const Icon(Icons.play_arrow, size: 19, color: Color(0xFF252B38)),
        ],
      ),
    );
  }
}

class _DesktopBottomDock extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _DesktopBottomDock({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = [
      Icons.home,
      Icons.favorite_border,
      Icons.download,
      Icons.notifications_none,
      Icons.calendar_today_outlined,
      Icons.person_outline,
    ];
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF111214),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white24, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(items.length, (index) {
          final selected = index == 0 && currentIndex == 0 ||
              index == 1 && currentIndex == 3 ||
              index == 2 && currentIndex == 2 ||
              index == 3 && currentIndex == 1;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              onTap: () {
                if (index == 0) onTap(0);
                if (index == 1) onTap(3);
                if (index == 2) onTap(2);
                if (index == 3) onTap(1);
                if (index == 4) onTap(1);
                if (index == 5) onTap(3);
              },
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFFE50914) : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Icon(items[index], color: Colors.white, size: 20),
              ),
            ),
          );
        }),
      ),
    );
  }
}
