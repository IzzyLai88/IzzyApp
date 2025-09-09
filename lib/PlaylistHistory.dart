import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class PlaylistHistory extends StatefulWidget {
  const PlaylistHistory({super.key});

  @override
  State<PlaylistHistory> createState() => _PlaylistHistoryState();
}

class _PlaylistHistoryState extends State<PlaylistHistory> {
  String searchQuery = '';

  Future<void> _deletePlaylist(BuildContext context, DocumentSnapshot doc) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Playlist"),
        content: const Text("Are you sure you want to delete this playlist?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance.collection('playlists').doc(doc.id).delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF1EFED),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'My Playlists',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
            color: Color(0xFF3E3E3E),
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF3E3E3E)),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase().trim();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search playlists by title or mood...',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search, color: Color(0xFF888888)),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: uid == null
                ? const Center(child: Text('Please sign in to see playlists.'))
                : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('playlists')
                  .where('userId', isEqualTo: uid)
                  .orderBy('createdAt', descending: true) // <- uses createdAt
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  debugPrint('Firestore error in PlaylistHistory: ${snapshot.error}');
                  return const Center(child: Text('Failed to load playlists.'));
                }

                if (!snapshot.hasData) {
                  debugPrint('Snapshot has no data (PlaylistHistory).');
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                // Debug: raw docs count and cache info
                debugPrint('PlaylistHistory: raw docs count = ${docs.length}, fromCache=${snapshot.data!.metadata.isFromCache}');

                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No playlists yet",
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF9E9E9E),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  );
                }

                // Map to simple records (safe field access)
                final records = docs.map((d) {
                  final data = (d.data() as Map<String, dynamic>? ?? {});
                  final ts = data['createdAt'] as Timestamp?;
                  final dt = ts?.toDate();

                  final title = data['title']?.toString() ?? '';
                  // Your screenshot shows `moodType`
                  final mood = data['moodType']?.toString() ?? '';
                  final songs = (data['songs'] is List)
                      ? List<String>.from(
                    (data['songs'] as List).map((e) => e.toString()),
                  )
                      : <String>[];

                  return {
                    'id': d.id,
                    'data': data,
                    'title': title,
                    'mood': mood,
                    'date': dt, // from createdAt
                    'songs': songs,
                    'raw': d,
                  };
                }).toList();

                // Filter by search
                final q = searchQuery;
                final filtered = q.isEmpty
                    ? records
                    : records.where((r) {
                  final title = (r['title'] as String).toLowerCase();
                  final mood = (r['mood'] as String).toLowerCase();
                  return title.contains(q) || mood.contains(q);
                }).toList();

                // Debug: after filtering
                debugPrint('PlaylistHistory: after filtering "$q", count = ${filtered.length}');
                if (filtered.isNotEmpty) {
                  final sampleCount = filtered.length > 3 ? 3 : filtered.length;
                  for (var i = 0; i < sampleCount; i++) {
                    final r = filtered[i];
                    debugPrint('Sample $i -> title="${r['title']}", mood="${r['mood']}", date=${r['date']}');
                  }
                }

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text(
                      "No playlists match your search",
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF9E9E9E),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  itemCount: filtered.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final r = filtered[index];
                    final title = r['title'] as String;
                    final mood = r['mood'] as String;
                    final date = r['date'] as DateTime?;
                    final formattedDate =
                    date != null ? DateFormat.yMMMMd().format(date) : 'No date';

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formattedDate,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF888888),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '$title • $mood',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFF3E3E3E),
                                    fontWeight: FontWeight.w400,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'delete') {
                                _deletePlaylist(context, r['raw'] as DocumentSnapshot);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}