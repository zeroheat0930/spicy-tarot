import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config.dart';
import 'screens/home_screen.dart';
import 'services/tarot_service.dart';

void main() {
  runApp(const SpicyTarotApp());
}

class SpicyTarotApp extends StatelessWidget {
  const SpicyTarotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TarotService()..loadCards(),
      child: MaterialApp(
        title: '매운맛 팩폭 타로',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
