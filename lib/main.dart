// lib/main.dart
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const GuessNumberApp());

class GuessNumberApp extends StatelessWidget {
  const GuessNumberApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guess the Number',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
      home: const GuessNumberHome(),
    );
  }
}

class GuessNumberHome extends StatefulWidget {
  const GuessNumberHome({super.key});

  @override
  State<GuessNumberHome> createState() => _GuessNumberHomeState();
}

class _GuessNumberHomeState extends State<GuessNumberHome> {
  final TextEditingController _controller = TextEditingController();
  late int _target;
  String _feedback = '';
  int _attempts = 0;
  final List<int> _guesses = [];
  bool _won = false;
  int _min = 1, _max = 100;

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    final rnd = Random();
    _target = _min + rnd.nextInt(_max - _min + 1);
    _attempts = 0;
    _guesses.clear();
    _controller.clear();
    _won = false;
    _feedback = 'I\'m thinking of a number between $_min and $_max.';
    setState(() {});
  }

  void _submitGuess() {
    if (_won) return;
    final text = _controller.text.trim();
    if (text.isEmpty) {
      _showSnack('Please enter a number.');
      return;
    }
    final guess = int.tryParse(text);
    if (guess == null) {
      _showSnack('Enter a valid integer.');
      return;
    }
    if (guess < _min || guess > _max) {
      _showSnack('Guess must be between $_min and $_max.');
      return;
    }

    _attempts++;
    _guesses.insert(0, guess);
    _controller.clear();

    if (guess == _target) {
      _won = true;
      _feedback = '🎉 Correct! You guessed $_target in $_attempts ${_attempts == 1 ? "attempt" : "attempts"}.';
      _showWinDialog();
    } else if (guess < _target) {
      _feedback = '⬆️ Higher than $guess';
    } else {
      _feedback = '⬇️ Lower than $guess';
    }
    setState(() {});
  }

  void _showSnack(String txt) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(txt), duration: const Duration(seconds: 2)),
    );
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('You won!'),
        content: Text('Correct answer: $_target\nAttempts: $_attempts'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
            },
            child: const Text('Nice'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _newGame();
            },
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildGuesses() {
    if (_guesses.isEmpty) {
      return const Text('No guesses yet.',
          style: TextStyle(fontStyle: FontStyle.italic));
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _guesses
          .map(
            (g) => Chip(
              label: Text(g.toString()),
              backgroundColor: Colors.teal.shade50,
            ),
          )
          .toList(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Difficulty dialog to set min/max range
  void _openDifficultyDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _DifficultyDialog(
        currentMin: _min,
        currentMax: _max,
        onApply: (min, max) {
          setState(() {
            _min = min;
            _max = max;
          });
          _newGame();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Colors and styling inspired by the generated image
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF7FD3CF), // soft teal
              Color(0xFF9EE6C5), // light green
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28)),
              elevation: 12,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    const Text(
                      'Guess the Number!',
                      style:
                          TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    // Feedback / instructions
                    Text(
                      _feedback,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: _won ? Colors.green.shade700 : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Input with arrow button (styled like the image)
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.teal.shade200, width: 1.2),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    child: TextField(
                                      controller: _controller,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        hintText: 'Enter your guess',
                                        border: InputBorder.none,
                                      ),
                                      onSubmitted: (_) => _submitGuess(),
                                      enabled: !_won,
                                    ),
                                  ),
                                ),
                                Container(
                                  height: double.infinity,
                                  width: 64,
                                  decoration: BoxDecoration(
                                    color: Colors.teal.shade400,
                                    borderRadius: const BorderRadius.only(
                                      topRight: Radius.circular(12),
                                      bottomRight: Radius.circular(12),
                                    ),
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.arrow_forward),
                                    color: Colors.white,
                                    onPressed: _won ? null : _submitGuess,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Attempts and range
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Attempts: $_attempts',
                            style: TextStyle(
                                color: Colors.grey.shade800,
                                fontWeight: FontWeight.w600)),
                        Text('Range: $_min - $_max',
                            style: TextStyle(
                                color: Colors.grey.shade800,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Previous guesses label
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Previous guesses:',
                          style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 8),
                    // Chips for previous guesses
                    Container(
                      width: double.infinity,
                      child: _buildGuesses(),
                    ),
                    const SizedBox(height: 18),
                    // Buttons (Difficulty + Reset)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _openDifficultyDialog,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Difficulty'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _newGame,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              backgroundColor: Colors.teal.shade600,
                            ),
                            child: const Text('Reset'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Small footer text
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        'Tip: change difficulty to increase or lower the range.',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade600),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DifficultyDialog extends StatefulWidget {
  final int currentMin;
  final int currentMax;
  final void Function(int min, int max) onApply;

  const _DifficultyDialog({
    required this.currentMin,
    required this.currentMax,
    required this.onApply,
  });

  @override
  State<_DifficultyDialog> createState() => _DifficultyDialogState();
}

class _DifficultyDialogState extends State<_DifficultyDialog> {
  late TextEditingController _minController;
  late TextEditingController _maxController;

  @override
  void initState() {
    super.initState();
    _minController =
        TextEditingController(text: widget.currentMin.toString());
    _maxController =
        TextEditingController(text: widget.currentMax.toString());
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  void _apply() {
    final min = int.tryParse(_minController.text.trim());
    final max = int.tryParse(_maxController.text.trim());
    if (min == null || max == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter valid integers for range')));
      return;
    }
    if (max <= min) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Max must be greater than Min')));
      return;
    }
    widget.onApply(min, max);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Choose range'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            Expanded(
              child: TextField(
                controller: _minController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Min'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _maxController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Max'),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          const Text(
            'Try larger ranges for a harder game.',
            style: TextStyle(fontSize: 12),
          )
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _apply, child: const Text('Apply'))
      ],
    );
  }
}
