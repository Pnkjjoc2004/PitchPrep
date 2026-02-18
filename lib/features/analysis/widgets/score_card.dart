import 'package:flutter/material.dart';

/// Widget to display ATS score prominently
class ScoreCard extends StatelessWidget {
  final int score;
  final String interpretation;

  const ScoreCard({
    super.key,
    required this.score,
    required this.interpretation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        border: Border.all(color: const Color(0xFF000000), width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text(
            'ATS Score',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Color(0xFF000000),
            ),
          ),
          const SizedBox(height: 16),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$score',
                  style: const TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF000000),
                    height: 1,
                  ),
                ),
                const TextSpan(
                  text: '/100',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF666666),
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: _getScoreColor(score),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              interpretation,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFFFFFF),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 90) return const Color(0xFF2E7D32); // Dark green
    if (score >= 75) return const Color(0xFF558B2F); // Green
    if (score >= 60) return const Color(0xFFF57C00); // Orange
    if (score >= 40) return const Color(0xFFE64A19); // Deep orange
    return const Color(0xFFC62828); // Red
  }
}
