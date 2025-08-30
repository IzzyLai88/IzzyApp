import 'package:flutter/material.dart';

class PlaylistSuggestionScreen extends StatefulWidget {
  final String? moodType;
  final List<String>? selectedGenres;

  /// Passed in when AI generates a new playlist
  final List<Map<String, String>>? recentPlaylists;

  /// AI songs: [{ "title": "...", "artist": "..." }]
  final List<Map<String, String>>? songs;

  const PlaylistSuggestionScreen({
    super.key,
    this.moodType,
    this.selectedGenres,
    this.recentPlaylists,
    this.songs,
  });

  @override
  State<PlaylistSuggestionScreen> createState() => _PlaylistSuggestionScreenState();
}

class _PlaylistSuggestionScreenState extends State<PlaylistSuggestionScreen> {
  // Keep a static history in memory for this session
  static final List<Map<String, dynamic>> _playlistHistory = [];

  @override
  void initState() {
    super.initState();
    if (widget.songs != null && widget.songs!.isNotEmpty) {
      // Add new playlist into history
      _playlistHistory.add({
        "mood": widget.moodType ?? "Unknown",
        "genres": widget.selectedGenres ?? [],
        "songs": widget.songs!,
        "timestamp": DateTime.now(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F7),
      appBar: AppBar(
        title: const Text(
          'Your Playlists',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF3E3E3E),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Color(0xFF3E3E3E)),
      ),
      body: _playlistHistory.isEmpty
          ? const Center(
        child: Text(
          "No playlists yet.\nGenerate one from journaling!",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54, fontSize: 16),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _playlistHistory.length,
        itemBuilder: (context, index) {
          final playlist = _playlistHistory[index];
          final mood = playlist["mood"];
          final genres = (playlist["genres"] as List).join(", ");
          final songs = playlist["songs"] as List<Map<String, String>>;

          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              title: Text("Mood: $mood"),
              subtitle: Text("Genres: $genres\n${songs.length} songs"),
              isThreeLine: true,
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PlaylistDetailScreen(
                      mood: mood,
                      genres: genres,
                      songs: songs,
                      index: index + 1,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class PlaylistDetailScreen extends StatelessWidget {
  final String mood;
  final String genres;
  final List<Map<String, String>> songs;
  final int index;

  const PlaylistDetailScreen({
    super.key,
    required this.mood,
    required this.genres,
    required this.songs,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Playlist $index"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text("Mood: $mood", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          if (genres.isNotEmpty)
            Text("Genres: $genres", style: const TextStyle(fontSize: 14, color: Colors.black54)),
          const SizedBox(height: 16),
          ...songs.map((s) => ListTile(
            leading: const Icon(Icons.music_note),
            title: Text(s['title'] ?? ''),
            subtitle: Text(s['artist'] ?? ''),
          )),
        ],
      ),
    );
  }
}
