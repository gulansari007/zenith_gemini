import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gemini_clone/screens/chats/chats_detail.dart';
import 'package:intl/intl.dart';

class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  final Set<DateTime> _selectedDates = {}; // multi-select dates
  bool _isSelecting = false;

  String _getDaySection(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDate = DateTime(date.year, date.month, date.day);

    if (msgDate == today) {
      return "Today";
    } else if (msgDate == today.subtract(const Duration(days: 1))) {
      return "Yesterday";
    } else if (msgDate.isAfter(today.subtract(const Duration(days: 7)))) {
      return DateFormat('EEEE').format(msgDate); // Monday, Tuesday...
    } else {
      return DateFormat('MMM dd, yyyy').format(msgDate);
    }
  }

  /// Delete chats for a given date section (returns deleted docs)
  Future<List<Map<String, dynamic>>> _deleteChatsByDate(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final query = await FirebaseFirestore.instance
        .collection("chats")
        .doc("chat_1")
        .collection("messages")
        .where(
          "createdAt",
          isGreaterThanOrEqualTo: startOfDay.millisecondsSinceEpoch,
        )
        .where("createdAt", isLessThan: endOfDay.millisecondsSinceEpoch)
        .get();

    final deletedData = query.docs.map((doc) {
      return {"id": doc.id, ...doc.data()};
    }).toList();

    for (var doc in query.docs) {
      await doc.reference.delete();
    }
    return deletedData;
  }

  /// Delete all chats (returns deleted docs)
  Future<List<Map<String, dynamic>>> _deleteAllChats() async {
    final query = await FirebaseFirestore.instance
        .collection("chats")
        .doc("chat_1")
        .collection("messages")
        .get();

    final deletedData = query.docs.map((doc) {
      return {"id": doc.id, ...doc.data()};
    }).toList();

    for (var doc in query.docs) {
      await doc.reference.delete();
    }
    return deletedData;
  }

  /// Restore deleted chats
  Future<void> _restoreChats(List<Map<String, dynamic>> deletedDocs) async {
    final batch = FirebaseFirestore.instance.batch();
    final collection = FirebaseFirestore.instance
        .collection("chats")
        .doc("chat_1")
        .collection("messages");

    for (var doc in deletedDocs) {
      final docRef = collection.doc(doc["id"]);
      final data = Map<String, dynamic>.from(doc)..remove("id");
      batch.set(docRef, data);
    }
    await batch.commit();
  }

  void _showUndoSnackbar(
    BuildContext context,
    String msg,
    List<Map<String, dynamic>> deletedDocs,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        action: SnackBarAction(
          label: "Undo",
          onPressed: () async {
            await _restoreChats(deletedDocs);
            ScaffoldMessenger.of(
              // ignore: use_build_context_synchronously
              context,
            ).showSnackBar(const SnackBar(content: Text("Chats restored")));
          },
        ),
      ),
    );
  }

  Future<void> _deleteSelected() async {
    List<Map<String, dynamic>> allDeleted = [];

    for (var date in _selectedDates) {
      final deleted = await _deleteChatsByDate(date);
      allDeleted.addAll(deleted);
    }

    _showUndoSnackbar(
      context,
      "${_selectedDates.length} chat(s) deleted",
      allDeleted,
    );

    setState(() {
      _selectedDates.clear();
      _isSelecting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSelecting
            ? Text("${_selectedDates.length} selected")
            : const Text("Chat History"),
        leading: _isSelecting
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    _selectedDates.clear();
                    _isSelecting = false;
                  });
                },
              )
            : null,
        actions: [
          if (_isSelecting)
            IconButton(
              icon: const Icon(Icons.delete_forever),
              tooltip: "Delete Selected",
              onPressed: () async {
                await _deleteSelected();
              },
            ),
          if (!_isSelecting)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: "Delete All Chats",
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Delete All Chats"),
                    content: const Text(
                      "Are you sure you want to delete all chats? This cannot be undone.",
                    ),
                    actions: [
                      TextButton(
                        child: const Text("Cancel"),
                        onPressed: () => Navigator.pop(ctx, false),
                      ),
                      ElevatedButton(
                        child: const Text("Delete"),
                        onPressed: () => Navigator.pop(ctx, true),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  final deletedDocs = await _deleteAllChats();
                  // ignore: use_build_context_synchronously
                  _showUndoSnackbar(context, "All chats deleted", deletedDocs);
                }
              },
            ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("chats")
            .doc("chat_1")
            .collection("messages")
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No chats found"));
          }

          final docs = snapshot.data!.docs;
          final Map<String, DateTime> sectionDates = {};

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final createdAt = DateTime.fromMillisecondsSinceEpoch(
              data["createdAt"] ?? 0,
            );
            final section = _getDaySection(createdAt);
            sectionDates.putIfAbsent(section, () => createdAt);
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: sectionDates.entries.map((entry) {
              final isSelected = _selectedDates.contains(entry.value);

              return GestureDetector(
                onLongPress: () {
                  setState(() {
                    _isSelecting = true;
                    _selectedDates.add(entry.value);
                  });
                },
                onTap: () {
                  if (_isSelecting) {
                    setState(() {
                      if (isSelected) {
                        _selectedDates.remove(entry.value);
                        if (_selectedDates.isEmpty) {
                          _isSelecting = false;
                        }
                      } else {
                        _selectedDates.add(entry.value);
                      }
                    });
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DayChatScreen(date: entry.value, title: entry.key),
                      ),
                    );
                  }
                },
                child: Card(
                  color: isSelected ? Colors.blue.shade100 : null,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(
                      isSelected
                          ? Icons.check_circle
                          : Icons.chat_bubble_outline,
                      color: isSelected ? Colors.blue : Colors.blueAccent,
                    ),
                    title: Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text("View conversations from ${entry.key}"),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
