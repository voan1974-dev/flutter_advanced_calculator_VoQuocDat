import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/calculator_provider.dart';
import 'providers/theme_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CalculatorProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return MaterialApp(
      title: 'Advanced Calculator',
      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const MyHomePage(title: 'Advanced Calculator'),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final calculator = context.watch<CalculatorProvider>();
    final isScientific = calculator.mode == CalculatorMode.scientific;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
        actions: [
          if (isScientific)
            TextButton(
              onPressed: () => context.read<CalculatorProvider>().toggleAngleMode(),
              child: Text(
                calculator.angleMode == AngleMode.degrees ? 'DEG' : 'RAD',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          // Basic / Scientific toggle
          IconButton(
            icon: Icon(isScientific ? Icons.calculate : Icons.science),
            tooltip: isScientific ? 'Basic Mode' : 'Scientific Mode',
            onPressed: () => context.read<CalculatorProvider>().toggleMode(
                  isScientific ? CalculatorMode.basic : CalculatorMode.scientific,
                ),
          ),
          IconButton(
            icon: Icon(
              context.watch<ThemeProvider>().themeMode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (calculator.hasMemory)
                    Text(
                      'M: ${calculator.memory}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey),
                    ),
                  // Current expression
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(
                      calculator.expression.isEmpty ? '0' : calculator.expression,
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.right,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Result
                  Text(
                    calculator.result,
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(fontWeight: FontWeight.w300),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
          ),

          const Divider(height: 1),

          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: isScientific
                  ? _ScientificGrid(calc: calculator)
                  : _BasicGrid(calc: calculator),
            ),
          ),
        ],
      ),
    );
  }
}

class _BasicGrid extends StatelessWidget {
  const _BasicGrid({required this.calc});
  final CalculatorProvider calc;

  static const _buttons = [
    ['C', 'CE', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['±', '0', '.', '='],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _buttons
          .map((row) => Expanded(
                child: Row(
                  children: row
                      .map((label) => Expanded(
                            child: _CalcButton(label: label, calc: calc),
                          ))
                      .toList(),
                ),
              ))
          .toList(),
    );
  }
}

class _ScientificGrid extends StatelessWidget {
  const _ScientificGrid({required this.calc});
  final CalculatorProvider calc;

  static const _buttons = [
    ['sin', 'cos', 'tan', 'ln', 'log', '÷'],
    ['x²',  '√',   'xʸ', '(',  ')',   '×'],
    ['MC',  '7',   '8',  '9',  'C',   '-'],
    ['MR',  '4',   '5',  '6',  'CE',  '+'],
    ['M+',  '1',   '2',  '3',  '%',   '='],
    ['M-',  '±',   '0',  '.',  'π',   '='],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _buttons
          .map((row) => Expanded(
                child: Row(
                  children: row
                      .map((label) => Expanded(
                            child: _CalcButton(label: label, calc: calc),
                          ))
                      .toList(),
                ),
              ))
          .toList(),
    );
  }
}


class _CalcButton extends StatelessWidget {
  const _CalcButton({required this.label, required this.calc});
  final String label;
  final CalculatorProvider calc;

  static const _operators  = ['÷', '×', '-', '+', 'xʸ'];
  static const _actions    = ['C', 'CE', '%', '±', 'MC', 'MR', 'M+', 'M-'];
  static const _scientific = ['sin', 'cos', 'tan', 'ln', 'log', 'x²', '√', '(', ')'];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Color? bg;
    Color? fg;
    if (label == '=') {
      bg = cs.primary;
      fg = cs.onPrimary;
    } else if (_operators.contains(label)) {
      bg = cs.secondaryContainer;
      fg = cs.onSecondaryContainer;
    } else if (_actions.contains(label)) {
      bg = cs.tertiaryContainer;
      fg = cs.onTertiaryContainer;
    } else if (_scientific.contains(label)) {
      bg = cs.surfaceVariant;
      fg = cs.onSurfaceVariant;
    }

    return Padding(
      padding: const EdgeInsets.all(3),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () => _onPressed(),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: const TextStyle(fontSize: 18)),
        ),
      ),
    );
  }

  void _onPressed() {
    switch (label) {
      case 'C':   calc.clear(); break;
      case 'CE':  calc.clearEntry(); break;
      case '=':   calc.calculate(); break;
      case '±':   calc.toggleSign(); break;
      case '%':   calc.addPercentage(); break;
      case 'M+':  calc.memoryAdd(); break;
      case 'M-':  calc.memorySubtract(); break;
      case 'MR':  calc.memoryRecall(); break;
      case 'MC':  calc.memoryClear(); break;
      case 'sin':
      case 'cos':
      case 'tan':
      case 'asin':
      case 'acos':
      case 'atan':
      case 'ln':
      case 'log':
      case 'x²':
      case '√':
      case 'xʸ':
      case '(':
      case ')':
      case 'π':   calc.addScientificFunction(label); break;
      default:    calc.addToExpression(label);
    }
  }
}