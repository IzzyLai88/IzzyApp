import 'package:flutter/material.dart';
import 'Playlist.dart';
import 'PlaylistDetailScreen.dart';

class PlaylistSuggestionScreen extends StatelessWidget {
  final String? moodType;
  final List<String>? selectedGenres;
  final List<String>? songs;

  final void Function(Playlist)? onSave;

  const PlaylistSuggestionScreen({
    super.key,
    this.moodType,
    this.selectedGenres,
    this.songs,
    this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final mood = moodType ?? "Unknown";
    final genres = (selectedGenres ?? []).join(", ");

    final Playlist currentPlaylist = Playlist(
      title: "Generated Playlist",
      mood: mood,
      date: DateTime.now(),
      songs: songs ?? [],
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text(
          'Your Playlist',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2E2E2E),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF2E2E2E)),
        actions: [
          if (songs != null && songs!.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.save, color: Colors.black54),
              onPressed: () {
                if (onSave != null) onSave!(currentPlaylist);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Playlist saved!')),
                );
              },
            )
        ],
      ),
      body: (songs == null || songs!.isEmpty)
          ? const Center(
        child: Text(
          "No playlist generated.\nTry journaling to create one!",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54, fontSize: 16),
        ),
      )
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            "Mood: $mood",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (genres.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                "Genres: $genres",
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
            ),
          const SizedBox(height: 20),
          ...songs!.map(
                (songTitle) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0.5,
              child: ListTile(
                leading: const Icon(Icons.music_note,
                    color: Colors.black54),
                title: Text(
                  songTitle,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
