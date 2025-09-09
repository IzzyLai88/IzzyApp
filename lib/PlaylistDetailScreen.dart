import 'package:flutter/material.dart';
import 'Playlist.dart';

class PlaylistDetailScreen extends StatelessWidget {
  final Playlist playlist;
  const PlaylistDetailScreen({super.key, required this.playlist});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(playlist.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView.builder(
          itemCount: playlist.songs.length,
          itemBuilder: (context, index) {
            return ListTile(
              leading: const Icon(Icons.music_note),
              title: Text(playlist.songs[index]),
            );
          },
        ),
      ),
    );
  }
}
