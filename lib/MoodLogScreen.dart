import 'package:flutter/material.dart';
import 'MoodDetailsScreen.dart';

class MoodLogScreen extends StatefulWidget {
  const MoodLogScreen({super.key});

  @override
  State<MoodLogScreen> createState() => _MoodLogScreenState();
}

class _MoodLogScreenState extends State<MoodLogScreen> {
  final List<Map<String, dynamic>> _moods = const [
    {'mood': 'Happy', 'emoji': '😊'},
    {'mood': 'Sad', 'emoji': '😢'},
    {'mood': 'Stressed', 'emoji': '😫'},
    {'mood': 'Calm', 'emoji': '😌'},
    {'mood': 'Excited', 'emoji': '🤩'},
    {'mood': 'Angry', 'emoji': '😡'},
    {'mood': 'Lonely', 'emoji': '🥲'},
    {'mood': 'Anxious', 'emoji': '😰'},
    {'mood': 'Grateful', 'emoji': '🙏'},
    {'mood': 'Tired', 'emoji': '😴'},
    {'mood': 'Confused', 'emoji': '😕'},
  ];

  List<Map<String, dynamic>> _filteredMoods = [];

  @override
  void initState() {
    super.initState();
    _filteredMoods = _moods;
  }

  void _filterMoods(String query) {
    setState(() {
      _filteredMoods = _moods
          .where((mood) =>
          mood['mood'].toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  Color _moodColor(String mood) {
    switch (mood) {
      case 'Happy':
        return const Color(0xFFFFF3CC);
      case 'Sad':
        return const Color(0xFFBFD6FF);
      case 'Stressed':
        return const Color(0xFFFFD6D6);
      case 'Calm':
        return const Color(0xFFD6F0FF);
      case 'Excited':
        return const Color(0xFFFFF0B6);
      case 'Angry':
        return const Color(0xFFFFB3B3);
      case 'Lonely':
        return const Color(0xFFE0D6FF);
      case 'Anxious':
        return const Color(0xFFFFDAD6);
      case 'Grateful':
        return const Color(0xFFD6FFD9);
      case 'Tired':
        return const Color(0xFFE0E0E0);
      case 'Confused':
        return const Color(0xFFFFE6B3);
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F7),
      appBar: AppBar(
        title: const Text(
          'Mood Log',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
            color: Color(0xFF3E3E3E),
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFF1EFED),
        iconTheme: const IconThemeData(color: Color(0xFF3E3E3E)),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              onChanged: _filterMoods,
              decoration: InputDecoration(
                hintText: 'Search moods...',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search, color: Color(0xFF888888)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                ),
                itemCount: _filteredMoods.length,
                itemBuilder: (context, index) {
                  final mood = _filteredMoods[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              MoodDetailsScreen(mood: mood['mood']),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: _moodColor(mood['mood']),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          '${mood['emoji']} ${mood['mood']}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF444444),
                          ),
                        ),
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
