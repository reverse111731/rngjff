import 'package:flutter/material.dart';

import '../common_util/game_chip.dart';
import '../common_util/playing_cards.dart';

class BlackJack extends StatefulWidget {
  const BlackJack({super.key});

  @override
  State<BlackJack> createState() => _BlackJackState();
}

class _BlackJackState extends State<BlackJack> {
  int _startingBalance = 1000;
  static const List<int> _chipValues = [10, 25, 50, 100, 500, 1000];

  final Shoe _shoe = Shoe(deckCount: 8);
  int _balance = 1000;
  int _currentBet = 0;
  List<PlayingCard> _playerHand = [];
  List<PlayingCard> _dealerHand = [];
  bool _roundStarted = false;
  bool _dealerRevealed = false;
  String? _resultMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showStartingCapitalDialog();
    });
  }

  Future<void> _showStartingCapitalDialog() async {
    final controller = TextEditingController();
    const presets = [500, 1000, 2000, 5000, 10000, 20000];
    var selectedPreset = _startingBalance;
    String? customError;

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => PopScope(
            canPop: false,
            child: AlertDialog(
              title: const Text('Select Starting Capital'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: presets.map((amount) {
                      return ChoiceChip(
                        label: Text('$amount'),
                        selected: selectedPreset == amount,
                        onSelected: (_) {
                          setDialogState(() {
                            selectedPreset = amount;
                            controller.clear();
                            customError = null;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Custom amount',
                      errorText: customError,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      if (value.trim().isNotEmpty) {
                        setDialogState(() {
                          selectedPreset = -1;
                          customError = null;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    final customText = controller.text.trim();
                    final customAmount = int.tryParse(customText);
                    final selectedAmount =
                        customText.isEmpty ? selectedPreset : customAmount;

                    if (selectedAmount == null || selectedAmount <= 0) {
                      setDialogState(() {
                        customError = 'Please enter a valid amount';
                      });
                      return;
                    }

                    setState(() {
                      _startingBalance = selectedAmount;
                      _balance = selectedAmount;
                      _currentBet = 0;
                      _playerHand = [];
                      _dealerHand = [];
                      _roundStarted = false;
                      _dealerRevealed = false;
                      _resultMessage = null;
                    });
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Start Game'),
                ),
              ],
            ),
          ),
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  int _cardValue(PlayingCard card) => card.rank >= 10 ? 10 : card.rank;

  int _handValue(List<PlayingCard> hand) {
    var total = 0;
    var aces = 0;
    for (final card in hand) {
      if (card.rank == 1) {
        aces++;
      } else {
        total += _cardValue(card);
      }
    }
    total += aces * 11;
    while (total > 21 && aces > 0) {
      total -= 10;
      aces--;
    }
    return total;
  }

  bool _isBlackjack(List<PlayingCard> hand) =>
      hand.length == 2 && _handValue(hand) == 21;

  void _placeBet(int amount) {
    if (_roundStarted || _balance < amount) return;
    setState(() {
      _balance -= amount;
      _currentBet += amount;
      _resultMessage = null;
    });
  }

  void _clearBet() {
    if (_roundStarted) return;
    setState(() {
      _balance += _currentBet;
      _currentBet = 0;
    });
  }

  void _deal() {
    if (_roundStarted || _currentBet == 0) return;

    setState(() {
      _roundStarted = true;
      _dealerRevealed = false;
      _resultMessage = null;
      _playerHand = [_shoe.draw(), _shoe.draw()];
      _dealerHand = [_shoe.draw(), _shoe.draw()];
    });

    final playerHasBlackjack = _isBlackjack(_playerHand);
    final dealerHasBlackjack = _isBlackjack(_dealerHand);
    if (playerHasBlackjack || dealerHasBlackjack) {
      _dealerRevealed = true;
      if (playerHasBlackjack && dealerHasBlackjack) {
        _finishRound('Push — both have Blackjack.', _currentBet);
      } else if (playerHasBlackjack) {
        _finishRound('Blackjack! You win 3:2.', _currentBet * 5 ~/ 2);
      } else {
        _finishRound('Dealer has Blackjack.', 0);
      }
    }
  }

  void _hit() {
    if (!_roundStarted || _dealerRevealed) return;
    setState(() => _playerHand.add(_shoe.draw()));
    _finishPlayerBustIfNeeded();
  }

  void _stand() {
    if (!_roundStarted || _dealerRevealed) return;
    if (_finishPlayerBustIfNeeded()) return;

    _dealerRevealed = true;
    while (_handValue(_dealerHand) < 17) {
      _dealerHand.add(_shoe.draw());
    }

    final playerTotal = _handValue(_playerHand);
    final dealerTotal = _handValue(_dealerHand);
    if (dealerTotal > 21 || playerTotal > dealerTotal) {
      _finishRound(
        dealerTotal > 21 ? 'Dealer busts — you win!' : 'You win!',
        _currentBet * 2,
      );
    } else if (playerTotal == dealerTotal) {
      _finishRound('Push — it’s a tie.', _currentBet);
    } else {
      _finishRound('Dealer wins.', 0);
    }
  }

  void _doubleDown() {
    if (!_canDouble) return;
    setState(() {
      _balance -= _currentBet;
      _currentBet *= 2;
      _playerHand.add(_shoe.draw());
    });
    if (!_finishPlayerBustIfNeeded()) _stand();
  }

  bool get _canDouble =>
      _roundStarted &&
      !_dealerRevealed &&
      _playerHand.length == 2 &&
      _balance >= _currentBet;

  bool _finishPlayerBustIfNeeded() {
    if (_handValue(_playerHand) <= 21) return false;
    _finishRound('Bust — dealer wins.', 0);
    return true;
  }

  void _finishRound(String message, int payout) {
    setState(() {
      _balance += payout;
      _resultMessage = message;
      _dealerRevealed = true;
    });
  }

  void _newRound() {
    setState(() {
      _currentBet = 0;
      _playerHand = [];
      _dealerHand = [];
      _roundStarted = false;
      _dealerRevealed = false;
      _resultMessage = null;
    });
  }

  void _resetBalance() {
    setState(() {
      _balance = _startingBalance;
      _currentBet = 0;
      _playerHand = [];
      _dealerHand = [];
      _roundStarted = false;
      _dealerRevealed = false;
      _resultMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B6623),
      appBar: AppBar(
        title: const Text(
          'Blackjack',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0A4F1C),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            tooltip: 'Rules',
            icon: const Icon(Icons.info_outline),
            onPressed: _showRules,
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                children: [
                  _buildBalanceBar(),
                  const SizedBox(height: 28),
                  _buildHandSection('Dealer', _dealerHand, isDealer: true),
                  const SizedBox(height: 30),
                  _buildHandSection('You', _playerHand),
                  const SizedBox(height: 22),
                  if (_resultMessage != null) _buildResultBanner(),
                  if (!_roundStarted) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'Choose your bet',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GameChipRow(
                      chipValues: _chipValues,
                      isVisible: true,
                      onChipTap: _placeBet,
                    ),
                    const SizedBox(height: 20),
                    _buildBettingActions(),
                  ] else if (_resultMessage == null) ...[
                    const SizedBox(height: 18),
                    _buildPlayerActions(),
                  ] else ...[
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _newRound,
                      icon: const Icon(Icons.refresh),
                      label: const Text('New Round'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amberAccent,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ],
                  if (_balance == 0 && _currentBet == 0 && !_roundStarted) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _resetBalance,
                      child: const Text(
                        'Reset balance',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Balance: $_balance',
            style: const TextStyle(
              color: Colors.amberAccent,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Bet: $_currentBet',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandSection(
    String label,
    List<PlayingCard> hand, {
    bool isDealer = false,
  }) {
    final hideHoleCard = isDealer && _roundStarted && !_dealerRevealed;
    final visibleTotal = hideHoleCard && hand.length > 1
        ? _handValue([hand.first]).toString()
        : hand.isEmpty
            ? '-'
            : _handValue(hand).toString();

    return Column(
      children: [
        Text(
          '$label  ($visibleTotal)',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: hand.isEmpty
              ? [_buildEmptySlot(), _buildEmptySlot()]
              : [
                  for (var index = 0; index < hand.length; index++)
                    hideHoleCard && index == 1
                        ? _buildCardBack()
                        : _buildCard(hand[index]),
                ],
        ),
      ],
    );
  }

  Widget _buildCard(PlayingCard card) {
    return Container(
      width: 68,
      height: 96,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(2, 2)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            card.rankLabel,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: card.suitColor,
            ),
          ),
          Text(
            card.suitSymbol,
            style: TextStyle(fontSize: 23, color: card.suitColor),
          ),
        ],
      ),
    );
  }

  Widget _buildCardBack() {
    return Container(
      width: 68,
      height: 96,
      decoration: BoxDecoration(
        color: const Color(0xFF173D73),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(2, 2)),
        ],
      ),
      child: const Center(
        child: Icon(Icons.star, color: Colors.white70, size: 30),
      ),
    );
  }

  Widget _buildEmptySlot() {
    return Container(
      width: 68,
      height: 96,
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
    );
  }

  Widget _buildResultBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        _resultMessage!,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.amberAccent,
          fontSize: 21,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBettingActions() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        ElevatedButton(
          onPressed: _currentBet > 0 ? _clearBet : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade800,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: const Text('Clear bet'),
        ),
        ElevatedButton(
          onPressed: _currentBet > 0 ? _deal : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amberAccent,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: const Text(
            'Deal',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerActions() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        ElevatedButton(
          onPressed: _hit,
          style: _actionButtonStyle(Colors.white),
          child: const Text('Hit'),
        ),
        ElevatedButton(
          onPressed: _stand,
          style: _actionButtonStyle(Colors.amberAccent),
          child: const Text('Stand'),
        ),
        ElevatedButton(
          onPressed: _canDouble ? _doubleDown : null,
          style: _actionButtonStyle(Colors.lightBlueAccent),
          child: const Text('Double'),
        ),
      ],
    );
  }

  ButtonStyle _actionButtonStyle(Color color) => ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
        textStyle: const TextStyle(
          inherit: false,
          fontWeight: FontWeight.bold,
        ),
      );

  void _showRules() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Blackjack Rules'),
        content: const Text(
          'Get closer to 21 than the dealer without going over. Number cards '
          'count at face value, J/Q/K count as 10, and Aces count as 1 or 11. '
          'The dealer stands on all 17s, including soft 17. Blackjack pays '
          '3:2, a tie returns your bet, and Double draws one card before standing.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}
