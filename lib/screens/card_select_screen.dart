import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models/tarot_card.dart';
import '../services/tarot_service.dart';
import '../widgets/tarot_card_back.dart';
import '../widgets/tarot_card_front.dart';
import 'result_screen.dart';

class _SelectedCard {
  final TarotCard card;
  final bool isUpright;

  _SelectedCard({required this.card, required this.isUpright});
}

class CardSelectScreen extends StatefulWidget {
  final CategoryInfo category;

  const CardSelectScreen({super.key, required this.category});

  @override
  State<CardSelectScreen> createState() => _CardSelectScreenState();
}

class _CardSelectScreenState extends State<CardSelectScreen>
    with TickerProviderStateMixin {
  late final AnimationController _spreadController;
  late final List<Animation<double>> _spreadAnimations;
  final List<_SelectedCard> _selectedCards = [];
  final Set<int> _selectedIndices = {};
  int? _flippingIndex;
  AnimationController? _flipController;

  static const int _totalCards = 10;
  late List<TarotCard> _deckCards;
  late List<bool> _uprightList;
  final _random = Random();

  @override
  void initState() {
    super.initState();

    final tarotService = context.read<TarotService>();
    _deckCards = tarotService.getRandomCards(_totalCards);
    _uprightList = List.generate(_totalCards, (_) => _random.nextBool());

    _spreadController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _spreadAnimations = List.generate(_totalCards, (index) {
      final start = index * 0.06;
      final end = (start + 0.4).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _spreadController,
        curve: Interval(start, end, curve: Curves.easeOutBack),
      );
    });

    _spreadController.forward();
  }

  @override
  void dispose() {
    _spreadController.dispose();
    _flipController?.dispose();
    super.dispose();
  }

  bool get _allSelected => _selectedCards.length >= widget.category.cardCount;

  void _onCardTap(int index) {
    if (_selectedIndices.contains(index) || _allSelected || _flippingIndex != null) return;

    _flipController?.dispose();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    if (mounted) {
      setState(() {
        _flippingIndex = index;
      });
    }

    _flipController!.forward().then((_) {
      if (!mounted) return;
      setState(() {
        _selectedIndices.add(index);
        _selectedCards.add(_SelectedCard(
          card: _deckCards[index],
          isUpright: _uprightList[index],
        ));
        _flippingIndex = null;
      });
    });
  }

  void _goToResult() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          category: widget.category,
          cards: _selectedCards.map((s) => s.card).toList(),
          isUprightList: _selectedCards.map((s) => s.isUpright).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final centerX = screenSize.width / 2;
    final centerY = screenSize.height * 0.45;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category.emoji} ${widget.category.label}'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              '${widget.category.cardCount}장을 선택하세요 (${_selectedCards.length}/${widget.category.cardCount})',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ),
          // Selected cards display
          if (_selectedCards.isNotEmpty)
            SizedBox(
              height: 80,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _selectedCards.map((sel) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        Text(
                          sel.card.cardKr,
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          sel.isUpright ? '정위치' : '역위치',
                          style: TextStyle(
                            color: sel.isUpright ? Colors.lightBlueAccent : Colors.redAccent,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          // Card fan area
          Expanded(
            child: Stack(
              children: List.generate(_totalCards, (index) {
                final angle = _getCardAngle(index);
                final radians = angle * pi / 180;
                const radius = 200.0;

                return AnimatedBuilder(
                  animation: _spreadAnimations[index],
                  builder: (context, child) {
                    final progress = _spreadAnimations[index].value;
                    final dx = centerX - 50 + sin(radians) * radius * progress;
                    final dy = centerY - 75 + cos(radians.abs()) * 40 * progress;

                    final isFlipping = _flippingIndex == index;
                    final isSelected = _selectedIndices.contains(index);

                    Widget cardWidget;

                    if (isFlipping && _flipController != null) {
                      cardWidget = AnimatedBuilder(
                        animation: _flipController!,
                        builder: (context, _) {
                          final flipValue = _flipController!.value;
                          final showFront = flipValue > 0.5;
                          final rotationY = flipValue * pi;

                          return Transform.translate(
                            offset: Offset(0, -80.0 * flipValue),
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001)
                                ..rotateY(rotationY),
                              child: showFront
                                  ? Transform(
                                      alignment: Alignment.center,
                                      transform: Matrix4.identity()..rotateY(pi),
                                      child: TarotCardFront(
                                        card: _deckCards[index],
                                        isUpright: _uprightList[index],
                                      ),
                                    )
                                  : const TarotCardBack(),
                            ),
                          );
                        },
                      );
                    } else if (isSelected) {
                      cardWidget = Opacity(
                        opacity: 0.3,
                        child: TarotCardFront(
                          card: _deckCards[index],
                          isUpright: _uprightList[index],
                        ),
                      );
                    } else {
                      cardWidget = const TarotCardBack();
                    }

                    return Positioned(
                      left: dx,
                      top: dy,
                      child: Transform.rotate(
                        angle: radians * progress,
                        child: GestureDetector(
                          onTap: () => _onCardTap(index),
                          child: cardWidget,
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
          // Result button
          Padding(
            padding: const EdgeInsets.all(24),
            child: AnimatedOpacity(
              opacity: _allSelected ? 1.0 : 0.3,
              duration: const Duration(milliseconds: 300),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _allSelected ? _goToResult : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: Colors.black,
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: const Text('\u{1F4A1} 결과 보기'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getCardAngle(int index) {
    const startAngle = -25.0;
    const endAngle = 25.0;
    if (_totalCards <= 1) return 0;
    return startAngle + (endAngle - startAngle) * index / (_totalCards - 1);
  }
}
