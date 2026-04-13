class TarotCard {
  final String card;
  final String cardKr;
  final int cardNumber;
  final String arcana;
  final String? suit;
  final Map<String, Map<String, String>> readings;

  const TarotCard({
    required this.card,
    required this.cardKr,
    required this.cardNumber,
    required this.arcana,
    this.suit,
    required this.readings,
  });

  factory TarotCard.fromJson(Map<String, dynamic> json) {
    final readingsRaw = json['readings'] as Map<String, dynamic>;
    final readings = <String, Map<String, String>>{};
    for (final category in readingsRaw.entries) {
      final inner = category.value as Map<String, dynamic>;
      readings[category.key] = inner.map(
        (key, value) => MapEntry(key, value as String),
      );
    }
    return TarotCard(
      card: json['card'] as String,
      cardKr: json['card_kr'] as String,
      cardNumber: json['card_number'] as int,
      arcana: json['arcana'] as String,
      suit: json['suit'] as String?,
      readings: readings,
    );
  }
}
