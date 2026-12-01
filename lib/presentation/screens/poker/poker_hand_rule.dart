import 'package:flutter/material.dart';

class PokerHandRule extends StatelessWidget {
  const PokerHandRule({super.key});

  static const List<_PokerHand> _hands = [
    _PokerHand(
      name: 'Royal Flush',
      description: 'A, K, Q, J, and 10, all in the same suit.',
      example: 'A♠  K♠  Q♠  J♠  10♠',
    ),
    _PokerHand(
      name: 'Straight Flush',
      description: 'Five consecutive cards, all in the same suit.',
      example: '9♥  8♥  7♥  6♥  5♥',
    ),
    _PokerHand(
      name: 'Four of a Kind',
      description: 'Four cards of the same rank, plus one other card.',
      example: 'K♠  K♥  K♦  K♣  3♠',
    ),
    _PokerHand(
      name: 'Full House',
      description: 'Three cards of one rank and two cards of another.',
      example: 'J♠  J♥  J♦  4♣  4♥',
    ),
    _PokerHand(
      name: 'Flush',
      description: 'Any five cards of the same suit, not in sequence.',
      example: 'A♦  J♦  8♦  5♦  2♦',
    ),
    _PokerHand(
      name: 'Straight',
      description: 'Five consecutive cards in any suits.',
      example: '10♠  9♥  8♦  7♣  6♠',
    ),
    _PokerHand(
      name: 'Three of a Kind',
      description: 'Three cards of the same rank, plus two other cards.',
      example: '8♠  8♥  8♦  K♣  2♠',
    ),
    _PokerHand(
      name: 'Two Pair',
      description: 'Two cards of one rank, two of another, and one other card.',
      example: 'Q♠  Q♥  5♦  5♣  A♠',
    ),
    _PokerHand(
      name: 'One Pair',
      description: 'Two cards of the same rank, plus three other cards.',
      example: '10♠  10♥  A♦  7♣  3♠',
    ),
    _PokerHand(
      name: 'High Card',
      description: 'No matching ranks or sequences; the highest card counts.',
      example: 'A♠  J♥  8♦  5♣  2♠',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Poker Hand Rankings'),
        centerTitle: true,
      ),
      body: Container(
        color: const Color(0xFFF3F6F2),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          children: [
            const Text(
              'Strongest to weakest',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Standard five-card poker hands. A higher hand beats any hand '
              'listed below it.',
              style: TextStyle(
                fontSize: 15,
                height: 1.4,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            for (var index = 0; index < _hands.length; index++)
              _HandRankCard(rank: index + 1, hand: _hands[index]),
            const SizedBox(height: 8),
            const Text(
              'Tip: If players have the same hand type, compare the card ranks. '
              'Suits do not break ties.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF59665A)),
            ),
          ],
        ),
      ),
    );
  }
}

class _PokerHand {
  const _PokerHand({
    required this.name,
    required this.description,
    required this.example,
  });

  final String name;
  final String description;
  final String example;
}

class _HandRankCard extends StatelessWidget {
  const _HandRankCard({required this.rank, required this.hand});

  final int rank;
  final _PokerHand hand;

  @override
  Widget build(BuildContext context) {
    final rankLabel = rank.toString().padLeft(2, '0');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE2E9E1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF1F6848),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                rankLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hand.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    hand.description,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: Color(0xFF59665A),
                    ),
                  ),
                  const SizedBox(height: 9),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F6F2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      hand.example,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
