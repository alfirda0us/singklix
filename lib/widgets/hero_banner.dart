import 'package:flutter/material.dart';
import '../models/movie_model.dart';

class HeroBanner extends StatelessWidget {
  final Movie movie;
  final VoidCallback onPlayTap;
  final VoidCallback onInfoTap;
  final VoidCallback onMyListTap;
  final bool isInMyList;

  const HeroBanner({
    super.key,
    required this.movie,
    required this.onPlayTap,
    required this.onInfoTap,
    required this.onMyListTap,
    this.isInMyList = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background Image
        SizedBox(
          height: 480,
          width: double.infinity,
          child: Image.network(
            movie.backdropUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey[900],
              child: const Icon(Icons.movie, size: 80, color: Colors.white24),
            ),
          ),
        ),

        // Dark Gradients overlay (Top and Bottom)
        Container(
          height: 480,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black87,
                Colors.transparent,
                Colors.transparent,
                Color(0xFF141414),
              ],
              stops: [0.0, 0.25, 0.65, 1.0],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        // Hero Info and Action Buttons
        Positioned(
          bottom: 20,
          left: 0,
          right: 0,
          child: Column(
            children: [
              // Original Tag
              if (movie.isOriginal)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Text(
                      'S I N G K L I X',
                      style: TextStyle(
                        color: Color(0xFFE50914),
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'ORIGINAL',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 6),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  movie.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Genres chips
              Text(
                movie.genres.join(' • '),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),

              // Action Buttons Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // My List Button
                  GestureDetector(
                    onTap: onMyListTap,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isInMyList ? Icons.check : Icons.add,
                          color: Colors.white,
                          size: 26,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isInMyList ? 'Daftar Saya' : 'Daftar Saya',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Play Button (White filled)
                  ElevatedButton.icon(
                    onPressed: onPlayTap,
                    icon: const Icon(Icons.play_arrow, color: Colors.black, size: 28),
                    label: const Text(
                      'Putar',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),

                  // Info Button
                  GestureDetector(
                    onTap: onInfoTap,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.info_outline,
                          color: Colors.white,
                          size: 26,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Informasi',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
