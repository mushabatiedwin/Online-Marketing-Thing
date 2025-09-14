import 'package:flutter/material.dart';

class AppTheme {
  // Color palette
  static const Color primaryColor = Color(0xFF28104E);
  static const Color secondaryColor = Color(0xFF6237A0);
  static const Color accentColor = Color(0xFF9754CB);
  static const Color highlightColor = Color(0xFFDEACF5);

  // Light theme
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: primaryColor,
      secondary: secondaryColor,
      tertiary: accentColor,
      surface: Colors.white,
      error: Colors.red,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onTertiary: Colors.white,
      onSurface: Colors.black,
      onError: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: secondaryColor,
        foregroundColor: Colors.white,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accentColor,
      ),
    ),
    chipTheme: ChipThemeData(
      selectedColor: accentColor,
      backgroundColor: highlightColor.withAlpha((255 * 0.3).round()),
    ),
    cardColor: Colors.white,
    cardTheme: const CardThemeData(
      elevation: 2,
    ),
  );

  // Dark theme
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.dark(
      primary: primaryColor,
      secondary: secondaryColor,
      tertiary: accentColor,
      surface: const Color(0xFF121212),
      error: Colors.red.shade300,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onTertiary: Colors.white,
      onSurface: Colors.white,
      onError: Colors.black,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1E1E1E),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: secondaryColor,
        foregroundColor: Colors.white,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: highlightColor,
      ),
    ),
    chipTheme: ChipThemeData(
      selectedColor: accentColor,
      backgroundColor: primaryColor.withAlpha((255 * 0.3).round()),
    ),
    cardColor: const Color(0xFF1E1E1E),
    cardTheme: const CardThemeData(
      elevation: 2,
    ),
  );

  // Method to get current theme based on brightness
  static ThemeData getTheme(Brightness brightness) {
    return brightness == Brightness.light ? lightTheme : darkTheme;
  }
}

// Minimal app to demonstrate theme
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Theme Showcase',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Uses system theme preference
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  bool _isLightTheme = true;

  @override
  Widget build(BuildContext context) {
    _isLightTheme = Theme.of(context).brightness == Brightness.light;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Custom UI Theme'),
        actions: [
          IconButton(
            icon: Icon(_isLightTheme ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              // In a real app, you would use a state management solution
              // (e.g., Provider) to change the theme mode for MaterialApp.
              // For this simple example, we just observe the system theme.
              // Toggling it directly here won't change the MaterialApp's
              // themeMode unless a state management solution is in place.
              // This is just for demonstration of theme colors.
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Welcome to your Custom UI!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: 20),
              Text(
                'Primary Color Example',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                'Secondary Color Example',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                'Accent Color Example',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {},
                child: const Text('Elevated Button'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {},
                child: const Text('Text Button'),
              ),
              const SizedBox(height: 20),
              Card(
                color: Theme.of(context).cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Card Title',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This is some content inside a card. It demonstrates the card theme.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8.0, // gap between adjacent chips
                runSpacing: 4.0, // gap between lines
                children: <Widget>[
                  Chip(
                    label: const Text('Chip 1'),
                    backgroundColor:
                        Theme.of(context).chipTheme.backgroundColor,
                  ),
                  Chip(
                    label: const Text('Chip 2'),
                    backgroundColor:
                        Theme.of(context).chipTheme.backgroundColor,
                  ),
                  // Fix: Chip does not have a 'selected' parameter.
                  // Use FilterChip or ChoiceChip for selectable chips.
                  FilterChip(
                    label: const Text('Selected Chip'),
                    selected: true,
                    selectedColor: Theme.of(context).chipTheme.selectedColor,
                    onSelected: (bool selected) {
                      // This callback is required for FilterChip even if selected is true.
                      // In a real app, you would manage the 'selected' state here.
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}