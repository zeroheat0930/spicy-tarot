import 'package:flutter/material.dart';

import '../config.dart';

class TarotCardBack extends StatelessWidget {
  final double width;
  final double height;

  const TarotCardBack({
    super.key,
    this.width = 100,
    this.height = 150,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold, width: 2),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2D1B69),
            Color(0xFF7B2FBE),
            Color(0xFF2D1B69),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.4),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Corner decorations
          Positioned(
            top: 8,
            left: 8,
            child: Icon(Icons.star, color: AppColors.gold.withValues(alpha: 0.5), size: 12),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Icon(Icons.star, color: AppColors.gold.withValues(alpha: 0.5), size: 12),
          ),
          Positioned(
            bottom: 8,
            left: 8,
            child: Icon(Icons.star, color: AppColors.gold.withValues(alpha: 0.5), size: 12),
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: Icon(Icons.star, color: AppColors.gold.withValues(alpha: 0.5), size: 12),
          ),
          // Center design
          Container(
            width: width * 0.6,
            height: height * 0.4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.6), width: 1),
            ),
            child: Icon(
              Icons.auto_awesome,
              color: AppColors.gold.withValues(alpha: 0.8),
              size: width * 0.3,
            ),
          ),
          // Inner border
          Container(
            margin: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
