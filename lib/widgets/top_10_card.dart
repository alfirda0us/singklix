import 'package:flutter/material.dart';
import '../models/movie_model.dart';

class Top10Card extends StatelessWidget {
  final Movie movie;
  final int rank;
  final VoidCallback onTap;

  const Top10Card({
    super.key,
    required this.movie,
    required this.rank,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 155,
        height: 175,
        margin: const EdgeInsets.only(right: 12),
        child: Stack(
          children: [
            // Number shadow and text
            Positioned(
              left: 0,
              bottom: -15,
              child: Text(
                '$rank',
                style: TextStyle(
                  fontSize: 110,
                  fontWeight: FontWeight.w900,
                  color: Colors.grey[900],
                  shadows: [
                    Shadow(
                      color: Colors.grey[600]!,
                      offset: const Offset(2, 2),
                      blurRadius: 1,
                    ),
                    Shadow(
                      color: Colors.black,
                      offset: const Offset(-2, -2),
                      blurRadius: 1,
                    ),
                  ],
                ),
              ),
            ),
            // Poster offset to right
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 105,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: Colors.grey[900],
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(
                    movie.posterUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[850],
                      child: Center(
                        child: Text(
                          movie.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ),
                    ),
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
