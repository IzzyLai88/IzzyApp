import 'package:flutter/material.dart';

class AppScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final double textScale;
  final Function(ThemeMode) onThemeChanged;
  final Function(double) onTextSizeChanged;

  const AppScreen({
    super.key,
    required this.themeMode,
    required this.textScale,
    required this.onThemeChanged,
    required this.onTextSizeChanged,
  });

  @override
  State<AppScreen> createState() => _AppScreenState();
}

class _AppScreenState extends State<AppScreen> {
  late ThemeMode _selectedTheme;
  late double _textSize;

  @override
  void initState() {
    super.initState();
    _selectedTheme = widget.themeMode;
    _textSize = widget.textScale;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("App Settings"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Theme',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          RadioListTile<ThemeMode>(
            title: const Text('Light'),
            value: ThemeMode.light,
            groupValue: _selectedTheme,
            onChanged: (val) {
              setState(() {
                _selectedTheme = val!;
                widget.onThemeChanged(_selectedTheme);
              });
            },
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Dark'),
            value: ThemeMode.dark,
            groupValue: _selectedTheme,
            onChanged: (val) {
              setState(() {
                _selectedTheme = val!;
                widget.onThemeChanged(_selectedTheme);
              });
            },
          ),
          RadioListTile<ThemeMode>(
            title: const Text('System'),
            value: ThemeMode.system,
            groupValue: _selectedTheme,
            onChanged: (val) {
              setState(() {
                _selectedTheme = val!;
                widget.onThemeChanged(_selectedTheme);
              });
            },
          ),

          const SizedBox(height: 30),
          const Text(
            'Text Size',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          Slider(
            value: _textSize,
            min: 0.8,
            max: 1.5,
            divisions: 7,
            label: _textSize.toStringAsFixed(1),
            onChanged: (val) {
              setState(() {
                _textSize = val;
                widget.onTextSizeChanged(_textSize);
              });
            },
          ),
          Center(
            child: Text(
              'Example Text',
              style: TextStyle(fontSize: 16 * _textSize),
            ),
          ),
        ],
      ),
    );
  }
}
