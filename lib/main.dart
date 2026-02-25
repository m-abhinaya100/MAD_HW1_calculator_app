import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

/// Root widget for the calculator application.
/// Holds theme mode state and provides light/dark theme.
class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  bool _isDarkTheme = true;

  void _toggleTheme() {
    setState(() => _isDarkTheme = !_isDarkTheme);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange, brightness: Brightness.light),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      themeMode: _isDarkTheme ? ThemeMode.dark : ThemeMode.light,
      home: CalculatorScreen(
        isDarkTheme: _isDarkTheme,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

/// iOS-style calculator screen with display and button grid.
/// Manages all calculator state and handles user input.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, required this.isDarkTheme, required this.onToggleTheme});

  final bool isDarkTheme;
  final VoidCallback onToggleTheme;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // --- State variables (required for setState and UI updates) ---
  /// Current string shown on the display (user input or result).
  String _display = '0';
  /// First operand for binary operations (e.g. "12.5").
  String _firstOperand = '';
  /// Current operator: '+', '-', '×', '÷', or ''.
  String _operator = '';
  /// True when the last action was "=" so next digit starts fresh.
  bool _shouldResetDisplay = false;

  /// Handles digit button press (0-9). Appends to display or replaces if after "=".
  void _onDigitPressed(String digit) {
    setState(() {
      if (_shouldResetDisplay) {
        _display = digit;
        _shouldResetDisplay = false;
      } else {
        // Prevent leading zeros (e.g. "007" -> "7") except "0.xxx"
        if (_display == '0' && digit != '.') {
          _display = digit;
        } else {
          _display += digit;
        }
      }
    });
  }

  /// Handles decimal point. Prevents multiple decimals in one number.
  void _onDecimalPressed() {
    setState(() {
      if (_shouldResetDisplay) {
        _display = '0.';
        _shouldResetDisplay = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  /// Handles operator (+, -, ×, ÷). Can chain: first operand + operator, then second number.
  void _onOperatorPressed(String op) {
    setState(() {
      if (_firstOperand.isNotEmpty && _operator.isNotEmpty && !_shouldResetDisplay) {
        // User is chaining: compute previous result and use as first operand.
        _computeResult();
      }
      _firstOperand = _display;
      _operator = op;
      _shouldResetDisplay = true;
    });
  }

  /// Performs the current operation and updates display. Handles errors (e.g. division by zero).
  void _computeResult() {
    if (_firstOperand.isEmpty || _operator.isEmpty) return;

    final double a = double.tryParse(_firstOperand) ?? 0;
    final double b = double.tryParse(_display) ?? 0;
    double result = 0;
    bool isError = false;

    switch (_operator) {
      case '+':
        result = a + b;
        break;
      case '-':
        result = a - b;
        break;
      case '×':
        result = a * b;
        break;
      case '÷':
        if (b == 0) {
          isError = true; // Division by zero
        } else {
          result = a / b;
        }
        break;
      default:
        return;
    }

    setState(() {
      if (isError) {
        _display = 'Cannot divide by 0';
        _firstOperand = '';
        _operator = '';
      } else {
        // Format: remove trailing zeros and unnecessary decimal.
        _display = _formatResult(result);
        _firstOperand = '';
        _operator = '';
      }
      _shouldResetDisplay = true;
    });
  }

  /// Formats a double for display (e.g. 6.0 -> "6", 6.2 -> "6.2").
  String _formatResult(double value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  /// Clear / All Clear: resets display and all stored operands/operator to initial state.
  void _onClearPressed() {
    setState(() {
      _display = '0';
      _firstOperand = '';
      _operator = '';
      _shouldResetDisplay = false;
    });
  }

  /// Toggle positive/negative for current number.
  void _onPlusMinusPressed() {
    setState(() {
      if (_display == '0' || _display.isEmpty) return;
      if (_display.startsWith('Cannot') || _display.startsWith('Error')) return;
      if (_display.startsWith('-')) {
        _display = _display.substring(1);
      } else {
        _display = '-$_display';
      }
    });
  }

  /// Convert current number to percentage (divide by 100).
  void _onPercentagePressed() {
    setState(() {
      if (_display.startsWith('Cannot') || _display.startsWith('Error')) {
        _onClearPressed();
        return;
      }
      final num? value = num.tryParse(_display);
      if (value == null) return;
      _display = _formatResult(value / 100);
    });
  }

  /// Equals: compute result. Show error if expression is incomplete (error handling).
  void _onEqualsPressed() {
    if (_firstOperand.isEmpty || _operator.isEmpty) {
      setState(() {
        _display = 'Error: incomplete';
      });
      return;
    }
    _computeResult();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkTheme;
    final colors = _CalculatorColors(isDark);

    return Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Theme toggle (sun/moon) at top-right
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: widget.onToggleTheme,
                    icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: colors.displayText),
                  ),
                ),
              ),
              // Display area
              Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: SingleChildScrollView(
                      reverse: true,
                      child: Text(
                        _display,
                        style: TextStyle(
                          color: colors.displayText,
                          fontSize: 64,
                          fontWeight: FontWeight.w300,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
              // Button grid (iOS layout: 5 rows, 4 columns; 0 spans 2)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                child: Column(
                  children: [
                    // Row 1: C, ±, %, ÷
                    _buildButtonRow(
                      colors: colors,
                      buttons: [
                        _CalcButton(text: 'C', style: _CalcButtonStyle.function, onTap: _onClearPressed),
                        _CalcButton(text: '±', style: _CalcButtonStyle.function, onTap: _onPlusMinusPressed),
                        _CalcButton(text: '%', style: _CalcButtonStyle.function, onTap: _onPercentagePressed),
                        _CalcButton(text: '÷', style: _CalcButtonStyle.operator, onTap: () => _onOperatorPressed('÷')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildButtonRow(
                      colors: colors,
                      buttons: [
                        _CalcButton(text: '7', style: _CalcButtonStyle.number, onTap: () => _onDigitPressed('7')),
                        _CalcButton(text: '8', style: _CalcButtonStyle.number, onTap: () => _onDigitPressed('8')),
                        _CalcButton(text: '9', style: _CalcButtonStyle.number, onTap: () => _onDigitPressed('9')),
                        _CalcButton(text: '×', style: _CalcButtonStyle.operator, onTap: () => _onOperatorPressed('×')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildButtonRow(
                      colors: colors,
                      buttons: [
                        _CalcButton(text: '4', style: _CalcButtonStyle.number, onTap: () => _onDigitPressed('4')),
                        _CalcButton(text: '5', style: _CalcButtonStyle.number, onTap: () => _onDigitPressed('5')),
                        _CalcButton(text: '6', style: _CalcButtonStyle.number, onTap: () => _onDigitPressed('6')),
                        _CalcButton(text: '-', style: _CalcButtonStyle.operator, onTap: () => _onOperatorPressed('-')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildButtonRow(
                      colors: colors,
                      buttons: [
                        _CalcButton(text: '1', style: _CalcButtonStyle.number, onTap: () => _onDigitPressed('1')),
                        _CalcButton(text: '2', style: _CalcButtonStyle.number, onTap: () => _onDigitPressed('2')),
                        _CalcButton(text: '3', style: _CalcButtonStyle.number, onTap: () => _onDigitPressed('3')),
                        _CalcButton(text: '+', style: _CalcButtonStyle.operator, onTap: () => _onOperatorPressed('+')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Row 5: 0 (wide), ., =
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _buildCalcButton(
                            colors: colors,
                            text: '0',
                            style: _CalcButtonStyle.number,
                            onTap: () => _onDigitPressed('0'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildCalcButton(
                            colors: colors,
                            text: '.',
                            style: _CalcButtonStyle.number,
                            onTap: _onDecimalPressed,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildCalcButton(
                            colors: colors,
                            text: '=',
                            style: _CalcButtonStyle.operator,
                            onTap: _onEqualsPressed,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildButtonRow({
    required _CalculatorColors colors,
    required List<_CalcButton> buttons,
  }) {
    return Row(
      children: [
        for (int i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: _buildCalcButton(
              colors: colors,
              text: buttons[i].text,
              style: buttons[i].style,
              onTap: buttons[i].onTap,
            ),
          ),
        ],
      ],
    );
  }

  /// Single calculator button with press animation (scale + splash).
  Widget _buildCalcButton({
    required _CalculatorColors colors,
    required String text,
    required _CalcButtonStyle style,
    required VoidCallback onTap,
  }) {
    final Color bg = style == _CalcButtonStyle.number
        ? colors.numberButton
        : style == _CalcButtonStyle.operator
            ? colors.operatorButton
            : colors.functionButton;
    final Color fg = style == _CalcButtonStyle.operator ? colors.operatorText : colors.buttonText;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40),
          splashColor: Colors.white24,
          highlightColor: Colors.white12,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            height: 76,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  color: fg,
                  fontSize: 32,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Data for a single button in the grid.
class _CalcButton {
  final String text;
  final _CalcButtonStyle style;
  final VoidCallback onTap;

  _CalcButton({required this.text, required this.style, required this.onTap});
}

enum _CalcButtonStyle { number, operator, function }

/// Centralized colors for light and dark (iOS-style) themes.
class _CalculatorColors {
  final bool isDark;

  _CalculatorColors(this.isDark);

  Color get background => isDark ? const Color(0xFF000000) : const Color(0xFFF5F5F5);
  Color get displayText => isDark ? const Color(0xFFFFFFFF) : const Color(0xFF1C1C1E);
  Color get numberButton => isDark ? const Color(0xFF333333) : const Color(0xFFE0E0E0);
  Color get operatorButton => isDark ? const Color(0xFFFF9F0A) : const Color(0xFFFF9F0A);
  Color get operatorText => isDark ? const Color(0xFFFFFFFF) : const Color(0xFFFFFFFF);
  Color get functionButton => isDark ? const Color(0xFFA5A5A5) : const Color(0xFFD1D1D6);
  Color get buttonText => isDark ? const Color(0xFF000000) : const Color(0xFF000000);
}
