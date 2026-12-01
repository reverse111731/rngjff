import 'package:flutter/material.dart';

import '../common_util/input_validation.dart';

class FibonacciListPage extends StatefulWidget {
  const FibonacciListPage({super.key});

  @override
  FibonacciListPageState createState() => FibonacciListPageState();
}

class FibonacciListPageState extends State<FibonacciListPage> {
  // Use BigInt to handle large Fibonacci numbers
  final List<BigInt> _fibNumbers = [BigInt.from(1)];
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false; // To prevent multiple calls while loading
  final TextEditingController unitController = TextEditingController();
  int unit = 1;

  @override
  void initState() {
    super.initState();
    // Add a listener to the scroll controller
    _scrollController.addListener(_onScroll);
    // Generate an initial set of numbers to fill the screen
    _generateMoreFibonacci();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    unitController.dispose();
    super.dispose();
  }

  void compute() {
    final parsedUnit = positiveInteger(unitController.text);
    if (parsedUnit == null) {
      showComingSoonModal(context);
      return;
    }

    setState(() {
      unit = parsedUnit;
      _fibNumbers.clear();
      _fibNumbers.addAll([BigInt.one, BigInt.one]);
      _appendFibonacciNumbers(20);
    });
    FocusScope.of(context).unfocus();
    unitController.clear();
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void showComingSoonModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter a number'),
        content:
            const Text('You have not placed a number to compute Fibonacci.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Listener for scroll events
  void _onScroll() {
    // Check if the user has scrolled to the end of the list
    if (_scrollController.position.pixels ==
            _scrollController.position.maxScrollExtent &&
        !_isLoadingMore) {
      _generateMoreFibonacci();
    }
  }

  // Function to generate the next batch of Fibonacci numbers
  void _generateMoreFibonacci() {
    setState(() {
      _isLoadingMore = true; // Set loading state
    });

    _appendFibonacciNumbers(20);
    setState(() {
      _isLoadingMore = false; // Reset loading state
    });
  }

  void _appendFibonacciNumbers(int count) {
    for (int i = 0; i < count; i++) {
      if (_fibNumbers.length < 2) {
        if (_fibNumbers.isEmpty) {
          _fibNumbers.add(BigInt.zero);
        } else {
          _fibNumbers.add(BigInt.one);
        }
      } else {
        final nextFib = _fibNumbers[_fibNumbers.length - 1] +
            _fibNumbers[_fibNumbers.length - 2];
        _fibNumbers.add(nextFib);
      }
    }
    setState(() {
      _isLoadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text('Fibonacci Scroller'),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      keyboardType: TextInputType.number,
                      controller: unitController,
                      decoration: InputDecoration(
                        labelText: 'Enter a number to compute Fibonacci',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.blue.shade50,
                      ),
                      onSubmitted: (_) => compute(),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    onPressed: compute,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('compute'),
                  ),
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController, // Attach the scroll controller
                itemCount: _fibNumbers.length +
                    (_isLoadingMore ? 1 : 0), // Add 1 for loading indicator
                itemBuilder: (context, index) {
                  if (index == _fibNumbers.length) {
                    // This is the loading indicator at the bottom
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  // Display each Fibonacci number
                  return Card(
                    margin:
                        EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    elevation: 4.0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'F(${index + 1}): ${_fibNumbers[index].toString()} = ${_fibNumbers[index] * BigInt.from(unit)}',
                            style: TextStyle(
                                fontSize: 20.0, fontWeight: FontWeight.w500),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Total capital needed: ${_fibNumbers.sublist(0, index + 1).fold(BigInt.zero, (prev, e) => prev + (e * BigInt.from(unit)))}',
                            style: TextStyle(
                                fontSize: 16.0, color: Colors.grey[700]),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
