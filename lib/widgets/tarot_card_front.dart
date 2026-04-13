import 'package:flutter/material.dart';

import '../config.dart';
import '../models/tarot_card.dart';

class TarotCardFront extends StatelessWidget {
  final TarotCard card;
  final bool isUpright;
  final double width;
  final double height;

  const TarotCardFront({
    super.key,
    required this.card,
    required this.isUpright,
    this.width = 100,
    this.height = 150,
  });

  IconData _getCardIcon() {
    switch (card.cardNumber) {
      case 0:
        return Icons.mood;
      case 1:
        return Icons.auto_fix_high;
      case 2:
        return Icons.visibility;
      case 3:
        return Icons.favorite;
      case 4:
        return Icons.shield;
      case 5:
        return Icons.account_balance;
      case 6:
        return Icons.people;
      case 7:
        return Icons.directions_car;
      case 8:
        return Icons.fitness_center;
      case 9:
        return Icons.lightbulb;
      case 10:
        return Icons.casino;
      case 11:
        return Icons.balance;
      case 12:
        return Icons.swap_vert;
      case 13:
        return Icons.transform;
      case 14:
        return Icons.water_drop;
      case 15:
        return Icons.whatshot;
      case 16:
        return Icons.flash_on;
      case 17:
        return Icons.star;
      case 18:
        return Icons.nightlight_round;
      case 19:
        return Icons.wb_sunny;
      case 20:
        return Icons.gavel;
      case 21:
        return Icons.public;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold, width: 2),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1A1A2E),
            Color(0xFF16213E),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.3),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Transform(
        alignment: Alignment.center,
        transform: isUpright ? Matrix4.identity() : Matrix4.rotationZ(3.14159),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getCardIcon(),
              color: AppColors.gold,
              size: width * 0.35,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                card.cardKr,
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: width * 0.14,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isUpright
                    ? AppColors.purple.withValues(alpha: 0.5)
                    : Colors.red.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isUpright ? '정위치' : '역위치',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: width * 0.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
