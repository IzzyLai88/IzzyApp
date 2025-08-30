import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import 'PlaylistSuggestionScreen.dart';

class SelectionScreen extends StatefulWidget {
  final List<String>? preselectedGenres;
  final String? moodType;

  // From EntryOne
  final String? journalText;
  final String? journalEntryId;

  const SelectionScreen({
    super.key,
    this.preselectedGenres,
    this.moodType,
    this.journalText,
    this.journalEntryId,
  });

  @override
  State<SelectionScreen> createState() => _SelectionScreenState();
}

class _SelectionScreenState extends State<SelectionScreen>
    with SingleTickerProviderStateMixin {
  final List<String> genres = [
    'Pop',
    'Rock',
    'Indie',
    'Hip-Hop',
    'R&B',
    'Electronic',
    'Jazz',
    'Classical',
    'Lo-Fi',
    'Country',
  ];

  List<String> selectedGenres = [];
  String? moodType;

  // call state
  bool _loading = false;
  String? _error;

  // Your deployed function URL
  static const String _endpoint =
      'https://us-central1-izzyapp-c9d73.cloudfunctions.net/analyzeJournal';

  @override
  void initState() {
    super.initState();
    if (widget.preselectedGenres != null) {
      selectedGenres = List.from(widget.preselectedGenres!);
    }
    moodType = widget.moodType;
  }

  void toggleGenre(String genre) {
    setState(() {
      if (selectedGenres.contains(genre)) {
        selectedGenres.remove(genre);
      } else {
        selectedGenres.add(genre);
      }
    });
  }

  void selectAllGenres() {
    setState(() {
      selectedGenres = List.from(genres);
    });
  }

  void clearAllGenres() {
    setState(() {
      selectedGenres.clear();
    });
  }

  Future<void> _analyzeAndGo() async {
    final text = widget.journalText?.trim() ?? '';
    final entryId = widget.journalEntryId ?? '';

    if (text.isEmpty || entryId.isEmpty) {
      setState(() => _error = 'Missing journal text or entry id.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final idToken =
      await FirebaseAuth.instance.currentUser?.getIdToken(true);
      if (idToken == null) {
        throw Exception('Not signed in.');
      }

      final resp = await http.post(
        Uri.parse(_endpoint),
        headers: {
          'Authorization': 'Bearer $idToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'journalEntryId': entryId,
          'journalText': text,
          'moodType': moodType, // may be null if user skipped
          'selectedGenres': selectedGenres, // can be empty
        }),
      );

      if (resp.statusCode != 200) {
        throw Exception('Server ${resp.statusCode}: ${resp.body}');
      }

      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final playlist = (data['playlist'] ?? {}) as Map<String, dynamic>;

      // Build a simple list for your existing UI
      final recentPlaylists = <Map<String, String>>[
        {
          'title': (playlist['title'] ?? 'Untitled').toString(),
          'description': (playlist['description'] ?? '').toString(),
        }
      ];

      // NEW: Map songs into List<Map<String, String>>
      final songs = (playlist['songs'] as List?)
          ?.map<Map<String, String>>((s) => {
        'title': s['title']?.toString() ?? '',
        'artist': s['artist']?.toString() ?? '',
      })
          .toList();

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PlaylistSuggestionScreen(
            // prefer user-selected moodType; fallback to playlist title
            moodType: moodType ?? playlist['title']?.toString(),
            selectedGenres: (playlist['genres'] as List?)
                ?.map((e) => e.toString())
                .toList(),
            recentPlaylists: recentPlaylists,
            songs: songs, // <-- NEW
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analysis failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Choose your playlist mood:',
            style: TextStyle(fontSize: 16, color: Color(0xFF4A4A4A)),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => moodType = 'match'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: moodType == 'match'
                          ? const Color(0xFFB6A6D4)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: moodType == 'match'
                            ? const Color(0xFFB6A6D4)
                            : const Color(0xFFE0E0E0),
                        width: 1.2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Match Mood',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: moodType == 'match'
                              ? Colors.white
                              : const Color(0xFF444444),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => moodType = 'uplift'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: moodType == 'uplift'
                          ? const Color(0xFFB6A6D4)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: moodType == 'uplift'
                            ? const Color(0xFFB6A6D4)
                            : const Color(0xFFE0E0E0),
                        width: 1.2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Uplift Mood',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: moodType == 'uplift'
                              ? Colors.white
                              : const Color(0xFF444444),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Choose any genres you’d like to include in your playlist',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF4A4A4A),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: selectAllGenres, child: const Text('Select All')),
              TextButton(onPressed: clearAllGenres, child: const Text('Clear All')),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: genres.map((genre) {
                  final isSelected = selectedGenres.contains(genre);
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFB6A6D4)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFFB6A6D4)
                            : const Color(0xFFE0E0E0),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: GestureDetector(
                      onTap: () => toggleGenre(genre),
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 200),
                        scale: isSelected ? 1.05 : 1.0,
                        child: Text(
                          genre,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF444444),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${selectedGenres.length} genres selected',
            style: const TextStyle(fontSize: 14, color: Color(0xFF777777)),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // SKIP – still calls the function with null/empty prefs
              Expanded(
                child: OutlinedButton(
                  onPressed: _loading ? null : _analyzeAndGo,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFB6A6D4)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Skip',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFB6A6D4),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // CONFIRM – requires mood + at least one genre; then calls the same function
              Expanded(
                child: ElevatedButton(
                  onPressed: (_loading || selectedGenres.isEmpty || moodType == null)
                      ? null
                      : _analyzeAndGo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB6A6D4),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Confirm',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(color: Colors.red),
            ),
          ],
        ],
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F7),
      appBar: AppBar(
        title: const Text(
          'Select Genres',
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
        elevation: 0,
      ),
      body: Stack(
        children: [
          body,
          if (_loading)
            Container(
              color: Colors.black.withOpacity(0.06),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}