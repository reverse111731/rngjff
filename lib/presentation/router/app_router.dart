import 'package:flutter/material.dart';
import '/presentation/screens/index.dart';

class AppRouter {
  static const home = '/';
  static const wheelOfNames = '/wheel-of-names';
  static const martingale = '/martingale';
  static const baccarat = '/baccarat';
  static const pokerRules = '/poker-rules';
  static const blackjack = '/blackjack';
  static const methodChannelDemo = '/method-channel-demo';
  static const dragonTiger = '/dragon-tiger';
  static const dateCalculator = '/date-calculator';
  static const dice = '/dice';
  static const colorGame = '/color-game';
  static const roulette = '/roulette';
  static const randomNumbers = '/random-numbers';
  static const coinFlip = '/coin-flip';
  static const randomName = '/random-name';
  static const fibonacci = '/fibonacci';
  static const labouchere = '/labouchere';

  Route<dynamic>? generateRoute(RouteSettings settings) {
    final builders = <String, WidgetBuilder>{
      home: (_) => const SelectionPageV2(title: 'Selection Page'),
      dateCalculator: (_) => const DateCalculatorScreen(),
      wheelOfNames: (_) => const WheelOfNamesScreen(),
      martingale: (_) => const MartingaleListPage(),
      baccarat: (_) => const BaccaratScreen(),
      pokerRules: (_) => const PokerHandRule(),
      blackjack: (_) => const BlackJack(),
      methodChannelDemo: (_) => const MethodChannelDemoScreen(),
      dragonTiger: (_) => const DragonTigerScreen(),
      dice: (_) => const GradientContainer(
            Colors.purple,
            Colors.deepPurple,
          ),
      colorGame: (_) => const ColorGameScreen(),
      roulette: (_) => const RouletteBoardPage(),
      randomNumbers: (_) => const RandomNumberGenerator(),
      coinFlip: (_) => const CoinFlipHomePage(),
      randomName: (_) => const NameGeneratorHomePage(),
      fibonacci: (_) => const FibonacciListPage(),
      labouchere: (_) => const LabouchereHomePage(),
    };

    final builder = builders[settings.name];
    if (builder == null) return null;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: builder,
    );
  }
}
