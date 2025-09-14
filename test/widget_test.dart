import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// DATA_MODEL
/// Manages the counter's state and notifies listeners of changes.
class CounterData extends ChangeNotifier {
  int _count;

  /// Initializes the counter to zero.
  CounterData() : _count = 0;

  /// The current value of the counter.
  int get count => _count;

  /// Increments the counter by one.
  void increment() {
    _count++;
    notifyListeners();
  }

  /// Decrements the counter by one.
  void decrement() {
    _count--;
    notifyListeners();
  }

  /// Resets the counter to zero.
  void reset() {
    _count = 0;
    notifyListeners();
  }
}

/// The main application widget for the Counter App.
class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Counter Application',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: ChangeNotifierProvider<CounterData>(
        create: (BuildContext context) => CounterData(),
        builder: (BuildContext context, Widget? child) {
          return const CounterHomePage();
        },
      ),
    );
  }
}

/// The home page widget displaying the counter and controls.
class CounterHomePage extends StatelessWidget {
  const CounterHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch the CounterData to rebuild this widget when its state changes.
    final CounterData counter = context.watch<CounterData>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Counter'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'Current count:',
              style: TextStyle(fontSize: 24),
            ),
            Text(
              '${counter.count}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                ElevatedButton.icon(
                  onPressed: () => counter.decrement(),
                  icon: const Icon(Icons.remove),
                  label: const Text('Decrement'),
                ),
                ElevatedButton.icon(
                  onPressed: () => counter.increment(),
                  icon: const Icon(Icons.add),
                  label: const Text('Increment'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => counter.reset(),
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  runApp(const CounterApp());
}