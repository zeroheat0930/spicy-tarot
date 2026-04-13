import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models/tarot_card.dart';
import '../services/tarot_service.dart';
import '../widgets/tarot_card_front.dart';

class ResultScreen extends StatefulWidget {
  final CategoryInfo category;
  final List<TarotCard> cards;
  final List<bool> isUprightList;

  const ResultScreen({
    super.key,
    required this.category,
    required this.cards,
    required this.isUprightList,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  bool _unlocked = false;
  double _blurSigma = 10.0;
  String _displayedText = '';
  String _fullText = '';
  Timer? _typingTimer;
  bool _typingDone = false;
  bool _showCursor = true;
  Timer? _cursorTimer;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _buildFullText();
  }

  void _buildFullText() {
    final tarotService = context.read<TarotService>();
    final buffer = StringBuffer();

    for (int i = 0; i < widget.cards.length; i++) {
      final card = widget.cards[i];
      final isUpright = widget.isUprightList[i];
      final directionLabel = isUpright ? '정위치' : '역위치';
      final reading = tarotService.getReading(
        card,
        widget.category.id,
        isUpright,
      );

      if (widget.cards.length > 1) {
        buffer.writeln('\u{1F0CF} ${card.cardKr} ($directionLabel)');
        buffer.writeln();
      }
      buffer.writeln(reading);
      if (i < widget.cards.length - 1) {
        buffer.writeln();
        buffer.writeln('---');
        buffer.writeln();
      }
    }

    _fullText = buffer.toString();
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _cursorTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _simulateAdWatch() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  '\u{1F4FA} 광고 로딩 중...',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pop(); // close dialog
      _unlock();
    });
  }

  void _unlock() {
    final tarotService = context.read<TarotService>();
    tarotService.useReading();

    if (!mounted) return;
    setState(() {
      _unlocked = true;
    });

    // Animate blur away
    Future.delayed(const Duration(milliseconds: 50), () {
      if (!mounted) return;
      setState(() {
        _blurSigma = 0.0;
      });
    });

    // Start typing after blur animation
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _startTyping();
    });
  }

  void _startTyping() {
    int charIndex = 0;

    _cursorTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted) return;
      setState(() {
        _showCursor = !_showCursor;
      });
    });

    _typingTimer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted) {
        _typingTimer?.cancel();
        return;
      }
      if (charIndex >= _fullText.length) {
        _typingTimer?.cancel();
        _cursorTimer?.cancel();
        if (mounted) {
          setState(() {
            _typingDone = true;
            _showCursor = false;
          });
        }
        return;
      }
      charIndex++;
      setState(() {
        _displayedText = _fullText.substring(0, charIndex);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category.emoji} ${widget.category.label} 결과'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Selected cards display
            SizedBox(
              height: 180,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.cards.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        TarotCardFront(
                          card: widget.cards[i],
                          isUpright: widget.isUprightList[i],
                          width: 80,
                          height: 120,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${widget.cards[i].cardKr} (${widget.isUprightList[i] ? "정" : "역"})',
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 24),
            // Reading text area
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 200),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.purple.withValues(alpha: 0.3),
                ),
              ),
              child: _unlocked ? _buildUnlockedText() : _buildLockedText(),
            ),
            const SizedBox(height: 24),
            // Action buttons
            if (!_unlocked) ...[
              _buildAdButton(),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  // Placeholder for IAP ticket usage
                  _unlock();
                },
                child: const Text(
                  '\u{1F39F}\uFE0F 티켓 사용하기',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
            if (_typingDone) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Placeholder for share
                      },
                      icon: const Icon(Icons.share),
                      label: const Text('공유하기'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).popUntil((r) => r.isFirst);
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('한 번 더?'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildLockedText() {
    return Stack(
      children: [
        // Blurred text
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Text(
            _fullText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.6,
            ),
          ),
        ),
        // Lock overlay
        Positioned.fill(
          child: Center(
            child: Icon(
              Icons.lock_outline,
              color: AppColors.gold.withValues(alpha: 0.5),
              size: 48,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnlockedText() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: _blurSigma,
          sigmaY: _blurSigma,
        ),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.6,
            ),
            children: [
              TextSpan(text: _displayedText),
              if (!_typingDone)
                TextSpan(
                  text: _showCursor ? '\u2588' : '',
                  style: const TextStyle(color: AppColors.gold),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdButton() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final scale = 1.0 + _pulseController.value * 0.05;
        return Transform.scale(
          scale: scale,
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _simulateAdWatch,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.black,
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: const Text('\u{1F441}\uFE0F 광고 보고 신령님의 팩폭 듣기'),
            ),
          ),
        );
      },
    );
  }
}
