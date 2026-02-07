import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF1a1a2e),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  String _currentNumber = '';
  String _previousNumber = '';
  String _operation = '';
  bool _shouldResetDisplay = false;
  final List<String> _history = [];

  void _onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        _clear();
      } else if (value == 'AC') {
        _allClear();
      } else if (value == '⌫') {
        _backspace();
      } else if (value == '=') {
        _calculate();
      } else if (['+', '-', '×', '÷'].contains(value)) {
        _setOperation(value);
      } else {
        _appendNumber(value);
      }
    });
  }

  void _clear() {
    _display = '0';
    _currentNumber = '';
  }

  void _allClear() {
    _display = '0';
    _currentNumber = '';
    _previousNumber = '';
    _operation = '';
    _shouldResetDisplay = false;
  }

  void _backspace() {
    if (_currentNumber.isNotEmpty) {
      _currentNumber = _currentNumber.substring(0, _currentNumber.length - 1);
      _display = _currentNumber.isEmpty ? '0' : _currentNumber;
    }
  }

  void _appendNumber(String number) {
    if (_shouldResetDisplay) {
      _currentNumber = '';
      _shouldResetDisplay = false;
    }

    // Prevent multiple decimal points
    if (number == '.' && _currentNumber.contains('.')) {
      return;
    }

    // Handle leading zero
    if (_currentNumber == '0' && number != '.') {
      _currentNumber = number;
    } else {
      _currentNumber += number;
    }

    _display = _currentNumber;
  }

  void _setOperation(String op) {
    if (_currentNumber.isEmpty && _previousNumber.isEmpty) {
      return;
    }

    if (_previousNumber.isNotEmpty && _currentNumber.isNotEmpty) {
      _calculate();
    }

    _operation = op;
    _previousNumber = _currentNumber.isEmpty ? _previousNumber : _currentNumber;
    _currentNumber = '';
  }

  void _calculate() {
    if (_previousNumber.isEmpty || _currentNumber.isEmpty || _operation.isEmpty) {
      return;
    }

    double num1 = double.parse(_previousNumber);
    double num2 = double.parse(_currentNumber);
    double result = 0;

    switch (_operation) {
      case '+':
        result = num1 + num2;
        break;
      case '-':
        result = num1 - num2;
        break;
      case '×':
        result = num1 * num2;
        break;
      case '÷':
        if (num2 == 0) {
          _display = 'Error';
          _allClear();
          return;
        }
        result = num1 / num2;
        break;
    }

    // Format result to remove unnecessary decimals
    String formattedResult;
    if (result == result.toInt()) {
      formattedResult = result.toInt().toString();
    } else {
      formattedResult = result.toStringAsFixed(8).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
    }

    // Add to history
    _history.insert(0, '$_previousNumber $_operation $_currentNumber = $formattedResult');

    _display = formattedResult;
    _currentNumber = _display;
    _previousNumber = '';
    _operation = '';
    _shouldResetDisplay = true;
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1a1a2e),
              Color(0xFF16213e),
            ],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'History',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        _history.clear();
                      });
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white24),
            Expanded(
              child: _history.isEmpty
                  ? const Center(
                      child: Text(
                        'No calculations yet',
                        style: TextStyle(color: Colors.white54, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF00d4ff),
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            _history[index],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                          onTap: () {
                            // Extract result from history and set as current display
                            final result = _history[index].split('=').last.trim();
                            setState(() {
                              _display = result;
                              _currentNumber = result;
                            });
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required String text,
    required Color color,
    Color textColor = Colors.white,
    double fontSize = 24,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(16),
          elevation: 4,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _onButtonPressed(text),
            child: Container(
              height: 70,
              alignment: Alignment.center,
              child: Text(
                text,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1a1a2e),
              Color(0xFF16213e),
              Color(0xFF0f3460),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Display Area
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // History button
                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          icon: const Icon(
                            Icons.history,
                            color: Color(0xFF00d4ff),
                            size: 32,
                          ),
                          onPressed: _showHistory,
                          tooltip: 'View History',
                        ),
                      ),
                      const Spacer(),
                      // Display
                      Text(
                        _display,
                        style: const TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w300,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),
                ),
              ),

              // Button Grid
              Expanded(
                flex: 5,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                  child: Column(
                    children: [
                      // Row 1: AC, C, ⌫, ÷
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton(
                              text: 'AC',
                              color: const Color(0xFFe94560),
                              fontSize: 20,
                            ),
                            _buildButton(
                              text: 'C',
                              color: const Color(0xFFe94560),
                              fontSize: 20,
                            ),
                            _buildButton(
                              text: '⌫',
                              color: const Color(0xFFe94560),
                              fontSize: 24,
                            ),
                            _buildButton(
                              text: '÷',
                              color: const Color(0xFF00d4ff),
                              fontSize: 28,
                            ),
                          ],
                        ),
                      ),

                      // Row 2: 7, 8, 9, ×
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton(text: '7', color: const Color(0xFF2d4059)),
                            _buildButton(text: '8', color: const Color(0xFF2d4059)),
                            _buildButton(text: '9', color: const Color(0xFF2d4059)),
                            _buildButton(
                              text: '×',
                              color: const Color(0xFF00d4ff),
                              fontSize: 28,
                            ),
                          ],
                        ),
                      ),

                      // Row 3: 4, 5, 6, -
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton(text: '4', color: const Color(0xFF2d4059)),
                            _buildButton(text: '5', color: const Color(0xFF2d4059)),
                            _buildButton(text: '6', color: const Color(0xFF2d4059)),
                            _buildButton(
                              text: '-',
                              color: const Color(0xFF00d4ff),
                              fontSize: 32,
                            ),
                          ],
                        ),
                      ),

                      // Row 4: 1, 2, 3, +
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton(text: '1', color: const Color(0xFF2d4059)),
                            _buildButton(text: '2', color: const Color(0xFF2d4059)),
                            _buildButton(text: '3', color: const Color(0xFF2d4059)),
                            _buildButton(
                              text: '+',
                              color: const Color(0xFF00d4ff),
                              fontSize: 28,
                            ),
                          ],
                        ),
                      ),

                      // Row 5: 0, ., =
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton(
                              text: '0',
                              color: const Color(0xFF2d4059),
                              flex: 2,
                            ),
                            _buildButton(text: '.', color: const Color(0xFF2d4059)),
                            _buildButton(
                              text: '=',
                              color: const Color(0xFF4ecca3),
                              fontSize: 28,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
