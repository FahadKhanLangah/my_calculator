import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Animated Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen>
    with TickerProviderStateMixin {
  String _display = '0';
  String _expression = '';
  double _result = 0;
  String _operator = '';
  bool _shouldResetDisplay = false;
  bool _isDarkMode = false;
  List<String> _history = [];
  bool _showHistory = false;

  late AnimationController _resultController;
  late AnimationController _themeController;
  late Animation<double> _resultScale;
  late Animation<double> _historySlide;

  @override
  void initState() {
    super.initState();
    _resultController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _themeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _resultScale = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _resultController, curve: Curves.easeInOut),
    );
    _historySlide = Tween<double>(begin: -300, end: 0).animate(
      CurvedAnimation(parent: _themeController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _resultController.dispose();
    _themeController.dispose();
    super.dispose();
  }

  void _onNumberPressed(String number) {
    setState(() {
      if (_shouldResetDisplay) {
        _display = number;
        _shouldResetDisplay = false;
      } else {
        _display = _display == '0' ? number : _display + number;
      }
    });
  }

  void _onOperatorPressed(String op) {
    if (_operator.isNotEmpty) {
      _calculateResult();
    }
    setState(() {
      _result = double.parse(_display);
      _operator = op;
      _expression = '$_display $op';
      _shouldResetDisplay = true;
    });
  }

  void _calculateResult() {
    double currentValue = double.parse(_display);
    double calculatedResult = 0;

    switch (_operator) {
      case '+':
        calculatedResult = _result + currentValue;
        break;
      case '-':
        calculatedResult = _result - currentValue;
        break;
      case '×':
        calculatedResult = _result * currentValue;
        break;
      case '÷':
        calculatedResult = currentValue != 0 ? _result / currentValue : 0;
        break;
      case 'F/C':
        calculatedResult = (_result - 32) * 5 / 9; // Fahrenheit to Celsius
        break;
    }

    String historyEntry = '$_expression $_display = $calculatedResult';
    setState(() {
      _display = _formatResult(calculatedResult);
      _history.insert(0, historyEntry);
      if (_history.length > 10) _history.removeLast();
      _operator = '';
      _expression = '';
      _shouldResetDisplay = true;
    });

    _resultController.forward().then((_) => _resultController.reverse());
  }

  String _formatResult(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  void _onClear() {
    setState(() {
      _display = '0';
      _expression = '';
      _result = 0;
      _operator = '';
      _shouldResetDisplay = false;
    });
  }

  void _onDecimal() {
    if (!_display.contains('.')) {
      setState(() {
        _display += '.';
      });
    }
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  void _toggleHistory() {
    setState(() {
      _showHistory = !_showHistory;
    });
    if (_showHistory) {
      _themeController.forward();
    } else {
      _themeController.reverse();
    }
  }

  Color _getBackgroundColor() {
    return _isDarkMode ? const Color(0xFF1a1a2e) : const Color(0xFFF5F5F5);
  }

  Color _getDisplayColor() {
    return _isDarkMode ? const Color(0xFF1a1a2e) : const Color(0xFFF5F5F5);
  }

  Color _getTextColor() {
    return _isDarkMode ? Colors.white : Colors.black87;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(),
                _buildDisplay(),
                const SizedBox(height: 20),
                Expanded(child: _buildButtonGrid()),
              ],
            ),
            if (_showHistory) _buildHistoryPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.history, color: _getTextColor()),
            onPressed: _toggleHistory,
          ),
          Text(
            'Calculator',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _getTextColor(),
            ),
          ),
          IconButton(
            icon: Icon(
              _isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: _getTextColor(),
            ),
            onPressed: _toggleTheme,
          ),
        ],
      ),
    );
  }

  Widget _buildDisplay() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5), // 1. REMOVE the margin
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _getDisplayColor(),
        // borderRadius: BorderRadius.circular(20), // Optional: you might want to remove this
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.0),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.end, // 2. ADD this to push text to the bottom
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_expression.isNotEmpty)
            Text(
              _expression,
              style: TextStyle(
                fontSize: 20,
                color: _getTextColor().withOpacity(0.6),
              ),
            ),
          const SizedBox(height: 8),
          ScaleTransition(
            scale: _resultScale,
            child: Text(
              _display,
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: _getTextColor(),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtonGrid() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                _buildButton('C', isOperator: true, onPressed: _onClear),
                _buildButton('÷', isOperator: true),
                _buildButton('×', isOperator: true),
                _buildButton(
                  '⌫',
                  isOperator: true,
                  onPressed: () {
                    if (_display.length > 1) {
                      setState(() {
                        _display = _display.substring(0, _display.length - 1);
                      });
                    } else {
                      _onClear();
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _buildButton('7'),
                _buildButton('8'),
                _buildButton('9'),
                _buildButton('-', isOperator: true),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _buildButton('4'),
                _buildButton('5'),
                _buildButton('6'),
                _buildButton('+', isOperator: true),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _buildButton('1'),
                _buildButton('2'),
                _buildButton('3'),
                _buildButton('F/C', isOperator: true, isEquals: false),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _buildButton('0', flex: 1),
                _buildButton('00', flex: 1),
                _buildButton('.', onPressed: _onDecimal),
                _buildButton('=', isOperator: true, isEquals: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
    String text, {
    bool isOperator = false,
    bool isEquals = false,
    int flex = 1,
    VoidCallback? onPressed,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        margin: const EdgeInsets.all(6),
        child: AspectRatio(
          // ADD THIS
          aspectRatio: 1.0, // AND THIS
          child: AnimatedButton(
            text: text,
            isOperator: isOperator,
            isEquals: isEquals,
            isDarkMode: _isDarkMode,
            onPressed:
                onPressed ??
                () {
                  if (isOperator && !isEquals) {
                    _onOperatorPressed(text);
                  } else if (isEquals) {
                    if (_operator.isNotEmpty) _calculateResult();
                  } else {
                    _onNumberPressed(text);
                  }
                },
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryPanel() {
    return AnimatedBuilder(
      animation: _historySlide,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_historySlide.value, 0),
          child: Container(
            width: 300,
            color: _getDisplayColor(),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'History',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _getTextColor(),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: _getTextColor()),
                        onPressed: _toggleHistory,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child:
                      _history.isEmpty
                          ? Center(
                            child: Text(
                              'No history yet',
                              style: TextStyle(
                                color: _getTextColor().withOpacity(0.5),
                              ),
                            ),
                          )
                          : ListView.builder(
                            itemCount: _history.length,
                            itemBuilder: (context, index) {
                              return Dismissible(
                                key: Key(_history[index]),
                                onDismissed: (direction) {
                                  setState(() {
                                    _history.removeAt(index);
                                  });
                                },
                                background: Container(
                                  color: Colors.red,
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                ),
                                child: ListTile(
                                  title: Text(
                                    _history[index],
                                    style: TextStyle(color: _getTextColor()),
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
      },
    );
  }
}

class AnimatedButton extends StatefulWidget {
  final String text;
  final bool isOperator;
  final bool isEquals;
  final bool isDarkMode;
  final VoidCallback onPressed;

  const AnimatedButton({
    Key? key,
    required this.text,
    required this.isOperator,
    required this.isEquals,
    required this.isDarkMode,
    required this.onPressed,
  }) : super(key: key);

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getButtonColor() {
    if (widget.isEquals) {
      return widget.isDarkMode
          ? const Color(0xFF0f4c75)
          : const Color(0xFF4A90E2);
    }
    if (widget.isOperator) {
      return widget.isDarkMode
          ? const Color(0xFF2c3e50)
          : const Color(0xFFE8E8E8);
    }
    return widget.isDarkMode ? const Color(0xFF16213e) : Colors.white;
  }

  Color _getTextColor() {
    if (widget.isEquals) return Colors.white;
    if (widget.isOperator) {
      return widget.isDarkMode ? Colors.white : const Color(0xFF4A90E2);
    }
    return widget.isDarkMode ? Colors.white : Colors.black87;
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _controller.forward().then((_) => _controller.reverse());
            widget.onPressed();
          },
          borderRadius: null, // CHANGE THIS
          customBorder: const CircleBorder(),
          child: Container(
            decoration: BoxDecoration(
              color: _getButtonColor(),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                widget.text,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight:
                      widget.isOperator ? FontWeight.bold : FontWeight.w500,
                  color: _getTextColor(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
