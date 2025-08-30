import 'dart:math';
import 'package:flutter/material.dart';
import 'EntryOne.dart';
import 'PlaylistSuggestionScreen.dart';
import 'MoodLogScreen.dart';
import 'SettingsScreen.dart';
import 'JournalScreen.dart';
import 'Profile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ThemeMode themeMode = ThemeMode.system;
  double textScale = 1.0;

  final List<String> quotes = const [
    "Believe you can and you're halfway there",
    "Every day is a second chance",
    "Happiness is a journey, not a destination",
    "Be yourself; everyone else is already taken",
    "Do what you can, with what you have, where you are",
  ];

  final List<String> miniChallenges = const [
    "Take 3 deep breaths right now",
    "Write down one thing you're grateful for",
    "Stand up and stretch for 1 minute",
    "Send a quick 'thank you' message to someone",
  ];

  final List<String> moods = const ["😊", "😔", "😡", "😴", "😐"];

  @override
  Widget build(BuildContext context) {
    final String dailyQuote = quotes[Random().nextInt(quotes.length)];
    final String dailyChallenge =
    miniChallenges[Random().nextInt(miniChallenges.length)];

    final int streakDays = 4;
    final int weeklyTarget = 7;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData.light().copyWith(textTheme: ThemeData.light().textTheme.apply(fontSizeFactor: textScale)),
      darkTheme: ThemeData.dark().copyWith(textTheme: ThemeData.dark().textTheme.apply(fontSizeFactor: textScale)),
      home: Scaffold(
        backgroundColor: const Color(0xFFF9F8F7),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF1EFED),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.person_outline, color: Color(0xFF3E3E3E)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
            },
          ),
          centerTitle: true,
          title: const Text(
            'Welcome',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
              color: Color(0xFF3E3E3E),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings, color: Color(0xFF3E3E3E)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SettingsScreen(
                      themeMode: themeMode,
                      textScale: textScale,
                      onThemeChanged: (newTheme) {
                        setState(() {
                          themeMode = newTheme;
                        });
                      },
                      onTextSizeChanged: (newSize) {
                        setState(() {
                          textScale = newSize;
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 🔥 Streak at top
              Column(
                children: [
                  Text(
                    "🔥 $streakDays Day Streak",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3E3E3E),
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: streakDays / weeklyTarget,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFFA6B7F1),
                    backgroundColor: const Color(0xFFE0E0E0),
                  ),
                  const SizedBox(height: 24),
                ],
              ),

              const Center(
                child: Text(
                  "Choose Your Mood",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF3E3E3E),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 50,
                child: Center(
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    itemCount: moods.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            barrierDismissible: true,
                            builder: (context) {
                              return ScaleTransitionPopup(
                                emoji: moods[index],
                              );
                            },
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEFEFEF),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              moods[index],
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 30),

              _buildActionCard(context, 'New Journal Entry', Icons.edit_note, const EntryOne()),
              _buildActionCard(context, 'Playlists', Icons.music_note, const PlaylistSuggestionScreen()),
              _buildActionCard(context, 'My Moodlogs', Icons.insights, const MoodLogScreen()),
              _buildActionCard(context, 'All Entries', Icons.book, const JournalScreen()),

              const Spacer(),

              // 🗓 Weekly Mood Summary (MTW…)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      "Weekly Insights",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3E3E3E),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: const [
                        _MoodDayCircle(day: 'M', emoji: '😊'),
                        _MoodDayCircle(day: 'T', emoji: '😔'),
                        _MoodDayCircle(day: 'W', emoji: '😡'),
                        _MoodDayCircle(day: 'T', emoji: '😴'),
                        _MoodDayCircle(day: 'F', emoji: '😊'),
                        _MoodDayCircle(day: 'S', emoji: '😐'),
                        _MoodDayCircle(day: 'S', emoji: '😊'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 💡 Combined Quote + Challenge
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFCBDCFF),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  "💡Tip: $dailyChallenge\n\n“$dailyQuote”",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF3E3E3E),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(
      BuildContext context, String title, IconData icon, Widget screen) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF6E6E6E)),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Color(0xFF444444),
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios,
            size: 16, color: Color(0xFFB4B4B4)),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          );
        },
      ),
    );
  }
}

/// Weekly Mood Circle with emoji
class _MoodDayCircle extends StatelessWidget {
  final String day;
  final String emoji;
  const _MoodDayCircle({Key? key, required this.day, required this.emoji})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFEFEFEF),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          day,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF3E3E3E),
          ),
        ),
      ],
    );
  }
}

/// Popup Widget with animation
class ScaleTransitionPopup extends StatefulWidget {
  final String emoji;
  const ScaleTransitionPopup({Key? key, required this.emoji}) : super(key: key);

  @override
  State<ScaleTransitionPopup> createState() => _ScaleTransitionPopupState();
}

class _ScaleTransitionPopupState extends State<ScaleTransitionPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    )..forward();

    _scaleAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "You're feeling ${widget.emoji}",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF3E3E3E),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "✨ Start a journal entry with this mood\n📊 See your past moods",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF555555),
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  "Close",
                  style: TextStyle(fontSize: 16, color: Color(0xFF6E6E6E)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
