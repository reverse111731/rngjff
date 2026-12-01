import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:rngjff/presentation/screens/dragon_tiger/dragon_tiger.dart';

import 'index.dart';

class SelectionPageV2 extends StatelessWidget {
  final String title;

  const SelectionPageV2({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final List<_SelectionItem> items = [
      _SelectionItem(
        label: "Wheel of Names",
        fontSize: 32,
        builder: (context) => const WheelOfNamesScreen(),
      ),
       _SelectionItem(
        label: "Martingale Scroller",
        fontSize: 32,
        builder: (context) => const MartingaleListPage(),
      ),
      _SelectionItem(
        label: "Baccarat",
        fontSize: 32,
        builder: (context) => const BaccaratScreen(),
      ),
      _SelectionItem(
        label: "Poker Hand Rankings",
        fontSize: 32,
        builder: (context) => const PokerHandRule(),
      ),
      _SelectionItem(
        label: "Blackjack",
        fontSize: 32,
        builder: (context) => const BlackJack(),
      ),
      _SelectionItem(
        label: "Method Channel Demo",
        fontSize: 32,
        builder: (context) => const MethodChannelDemoScreen(),
      ),
      _SelectionItem(
        label: "Dragon Tiger",
        fontSize: 32,
        builder: (context) => const DragonTigerScreen(),
      ),
      _SelectionItem(
        label: "Date Calculator Countdown",
        fontSize: 32,
        builder: (context) => const DateCalculatorScreen(),
      ),
      _SelectionItem(
        label: "Dice",
        fontSize: 32,
        builder: (context) => const GradientContainer(
          Colors.purple,
          Colors.deepPurple,
        ),
      ),
      _SelectionItem(
        label: "Color Game",
        fontSize: 32,
        builder: (context) => const ColorGameScreen(),
      ),
       _SelectionItem(
        label: "Roulette Board Guide",
        fontSize: 32,
        builder: (context) => const RouletteBoardPage(),
      ),
      _SelectionItem(
        label: "Random Numbers",
        fontSize: 32,
        builder: (context) => const RandomNumberGenerator(),
      ),
      _SelectionItem(
        label: "Coin Flip",
        fontSize: 32,
        builder: (context) => const CoinFlipHomePage(),
      ),
      _SelectionItem(
        label: "Random Name Generator",
        fontSize: 32,
        builder: (context) => const NameGeneratorHomePage(),
      ),
      _SelectionItem(
        label: "Fibonacci Scroller",
        fontSize: 32,
        builder: (context) => const FibonacciListPage(),
      ),
      _SelectionItem(
        label: "Labouchere System",
        fontSize: 32,
        builder: (context) => const LabouchereHomePage(),
      ),
    ];

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            title,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.grey.shade400,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              iconSize: 32,
              color: Colors.black,
              tooltip: 'Reload',
              onPressed: () {
                // Reload the screen by rebuilding the widget
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation1, animation2) =>
                        SelectionPageV2(title: title),
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                  ),
                );
              },
            ),
          ],
        ),
        backgroundColor: Colors.grey.shade200,
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GridView.count(
            crossAxisCount:
                kIsWeb ? 2 : (Platform.isAndroid || Platform.isIOS ? 1 : 2),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 5,
            children: items.map((item) {
              // Generate a random color from the primary swatches
              final Color randomColor = Colors
                  .primaries[(items.indexOf(item) + DateTime.now().second) %
                      Colors.primaries.length]
                  .shade900;
              return LayoutBuilder(
                builder: (context, constraints) {
                  // Calculate font size based on available width and text length
                  double baseFontSize = item.fontSize;
                  double maxWidth = constraints.maxWidth;
                  double textLength = item.label.length.toDouble();
                  // Adjust font size: longer text = smaller font
                  double responsiveFontSize =
                      (maxWidth / (textLength * 0.7)).clamp(16, baseFontSize);

                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: randomColor,
                      foregroundColor:
                          ThemeData.estimateBrightnessForColor(randomColor) ==
                                  Brightness.dark
                              ? Colors.white
                              : Colors.black,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: item.builder),
                      );
                    },
                    child: Text(
                      item.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: responsiveFontSize),
                    ),
                  );
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _SelectionItem {
  final String label;
  final double fontSize;

  /// The builder function to create the widget for this selection item.
  final WidgetBuilder builder;

  _SelectionItem({
    required this.label,
    required this.fontSize,
    required this.builder,
  });
}
