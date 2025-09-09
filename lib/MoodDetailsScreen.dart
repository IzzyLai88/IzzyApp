import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MoodDetailsScreen extends StatefulWidget {
  final String mood;           // Display label, e.g., "Happy"
  final String? canonicalMood; // Optional normalized label, e.g., "happy"

  const MoodDetailsScreen({
    super.key,
    required this.mood,
    this.canonicalMood,
  });

  @override
  State<MoodDetailsScreen> createState() => _MoodDetailsScreenState();
}

class _MoodDetailsScreenState extends State<MoodDetailsScreen> {
  String searchQuery = '';

  List<List<T>> _chunk<T>(List<T> list, int size) {
    final chunks = <List<T>>[];
    for (var i = 0; i < list.length; i += size) {
      chunks.add(list.sublist(i, min(i + size, list.length)));
    }
    return chunks;
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final selectedLower = (widget.canonicalMood ?? widget.mood).toLowerCase().trim();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF1EFED),
        elevation: 0,
        centerTitle: true,
        title: Text(
          '${widget.mood} Entries',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
            color: Color(0xFF3E3E3E),
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF3E3E3E)),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          children: [
            TextField(
              onChanged: (v) => setState(() => searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search entries...',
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
            const SizedBox(height: 20),

            Expanded(
              child: uid == null
                  ? const Center(child: Text('Please sign in to see entries.'))
                  : StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('moods')
                    .where('userId', isEqualTo: uid)
                    .where('detectedMood', isEqualTo: selectedLower) // exact one-word mood
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, moodSnap) {
                  if (moodSnap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (moodSnap.hasError) {
                    debugPrint('MoodDetails: mood query error: ${moodSnap.error}');
                    return const Center(child: Text('Failed to load moods.'));
                  }
                  if (!moodSnap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final moodDocs = moodSnap.data!.docs;
                  debugPrint('MoodDetails: mood docs (raw) = ${moodDocs.length}');

                  if (moodDocs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No entries for this mood yet',
                        style: TextStyle(fontSize: 16, color: Color(0xFF9E9E9E), fontWeight: FontWeight.w400),
                      ),
                    );
                  }

                  final entryIds = moodDocs
                      .map((d) {
                    final data = d.data() as Map<String, dynamic>? ?? {};
                    return (data['journalEntryId'] ?? '').toString().trim();
                  })
                      .where((id) => id.isNotEmpty)
                      .toSet()
                      .toList();

                  debugPrint('MoodDetails: unique journalEntryIds = ${entryIds.length}');

                  if (entryIds.isEmpty) {
                    return const Center(
                      child: Text(
                        'No entries for this mood yet',
                        style: TextStyle(fontSize: 16, color: Color(0xFF9E9E9E), fontWeight: FontWeight.w400),
                      ),
                    );
                  }

                  // Load entries with FutureBuilder to combine chunks
                  return FutureBuilder<List<QuerySnapshot>>(
                    future: Future.wait(_chunk(entryIds, 10).map((ids) {
                      return FirebaseFirestore.instance
                          .collection('journalEntries')
                          .where(FieldPath.documentId, whereIn: ids)
                          .get();
                    })),
                    builder: (context, entrySnap) {
                      if (entrySnap.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (entrySnap.hasError) {
                        debugPrint('MoodDetails: journalEntries load error: ${entrySnap.error}');
                        return const Center(child: Text('Failed to load entries.'));
                      }
                      final list = entrySnap.data ?? const <QuerySnapshot>[];
                      final allDocs = list.expand((r) => r.docs).toList();

                      // Cast to map before using []
                      allDocs.sort((a, b) {
                        final aMap = a.data() as Map<String, dynamic>;
                        final bMap = b.data() as Map<String, dynamic>;
                        final ta = (aMap['timestamp'] is Timestamp)
                            ? (aMap['timestamp'] as Timestamp).toDate()
                            : DateTime.fromMillisecondsSinceEpoch(0);
                        final tb = (bMap['timestamp'] is Timestamp)
                            ? (bMap['timestamp'] as Timestamp).toDate()
                            : DateTime.fromMillisecondsSinceEpoch(0);
                        return tb.compareTo(ta);
                      });

                      debugPrint('MoodDetails: fetched journal entries = ${allDocs.length}');

                      final q = searchQuery.toLowerCase().trim();
                      final filtered = q.isEmpty
                          ? allDocs
                          : allDocs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final title = (data['title'] ?? '').toString().toLowerCase();
                        final content = (data['content'] ?? '').toString().toLowerCase();
                        return title.contains(q) || content.contains(q);
                      }).toList();

                      debugPrint('MoodDetails: after search "$q" count = ${filtered.length}');

                      if (filtered.isEmpty) {
                        return const Center(
                          child: Text(
                            'No entries match your search',
                            style: TextStyle(fontSize: 16, color: Color(0xFF9E9E9E), fontWeight: FontWeight.w400),
                          ),
                        );
                      }

                      return ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final doc = filtered[index];
                          final data = doc.data() as Map<String, dynamic>;
                          final title = (data['title'] ?? 'Entry').toString();
                          final content = (data['content'] ?? '').toString();
                          final ts = data['timestamp'] as Timestamp?;
                          final when = ts != null
                              ? DateFormat.yMMMMd().add_jm().format(ts.toDate())
                              : '';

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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (when.isNotEmpty)
                                  Text(
                                    when,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF888888),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF3E3E3E),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  content,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFF3E3E3E),
                                    fontWeight: FontWeight.w400,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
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