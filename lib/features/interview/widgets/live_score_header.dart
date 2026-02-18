import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// A sticky header widget showing the live performance score
/// with an animated counter and horizontal progress bar.
class LiveScoreHeader extends StatelessWidget {
  /// Current score value (0–100)
  final int score;

  const LiveScoreHeader({super.key, required this.score});

  /// Return a color based on score range
  Color _scoreColor() {
    if (score >= 70) return const Color(0xFF000000);
    if (score >= 40) return const Color(0xFF616161);
    return const Color(0xFFD32F2F);
  }

  @override
  Widget build(BuildContext context) {
    final fraction = score / 100;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1)),
      ),
      child: Row(
        children: [
          // Label
          Text(
            'SCORE',
            style: GoogleFonts.robotoMono(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 2,
              color: const Color(0xFF9E9E9E),
            ),
          ),
          const SizedBox(width: 12),

          // Progress bar
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                  width: (MediaQuery.of(context).size.width - 160) * fraction,
                  decoration: BoxDecoration(
                    color: _scoreColor(),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Animated score counter
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, animation) {
              return ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: Text(
              score.toString(),
              key: ValueKey<int>(score),
              style: GoogleFonts.robotoMono(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: _scoreColor(),
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
