import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart';

import '../models/tarot_card.dart';

class TarotService extends ChangeNotifier {
  List<TarotCard> _cards = [];
  bool _isLoaded = false;
  final _random = Random();

  List<TarotCard> get cards => _cards;
  bool get isLoaded => _isLoaded;

  int _freeReadingsLeft = 3;
  int get freeReadingsLeft => _freeReadingsLeft;

  Future<void> loadCards() async {
    if (_isLoaded) return;

    final files = [
      'assets/readings/major_00_07.json',
      'assets/readings/major_08_14.json',
      'assets/readings/major_15_21.json',
      'assets/readings/minor_wands.json',
      'assets/readings/minor_cups.json',
      'assets/readings/minor_swords.json',
      'assets/readings/minor_pentacles.json',
    ];

    final allCards = <TarotCard>[];
    for (final file in files) {
      final jsonStr = await rootBundle.loadString(file);
      final List<dynamic> jsonList = json.decode(jsonStr) as List<dynamic>;
      for (final item in jsonList) {
        allCards.add(TarotCard.fromJson(item as Map<String, dynamic>));
      }
    }

    _cards = allCards;
    _isLoaded = true;
    notifyListeners();
  }

  List<TarotCard> getRandomCards(int count) {
    final shuffled = List<TarotCard>.from(_cards)..shuffle(_random);
    return shuffled.take(count).toList();
  }

  String getReading(TarotCard card, String category, bool isUpright) {
    final direction = isUpright ? 'upright' : 'reversed';
    return card.readings[category]?[direction] ?? '해석을 찾을 수 없습니다.';
  }

  void useReading() {
    if (_freeReadingsLeft > 0) {
      _freeReadingsLeft--;
      notifyListeners();
    }
  }
}
