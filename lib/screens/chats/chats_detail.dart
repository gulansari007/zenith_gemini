import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DayChatScreen extends StatelessWidget {
  final DateTime date;
  final String title;

  const DayChatScreen({super.key, required this.date, required this.title});

  bool _isSameDay(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("$title Chats")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("chats")
            .doc("chat_1")
            .collection("messages")
            .orderBy("createdAt", descending: false) // chronological
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final createdAt = DateTime.fromMillisecondsSinceEpoch(
              data["createdAt"] ?? 0,
            );
            return _isSameDay(createdAt, date);
          }).toList();

          if (docs.isEmpty) return Center(child: Text("No chats for $title"));

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final text = data["text"] ?? "";
              final userId = data["userId"] ?? "";
              final createdAt = DateTime.fromMillisecondsSinceEpoch(
                data["createdAt"] ?? 0,
              );

              final isGemini = userId == "0";

              return Align(
                alignment: isGemini
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 14,
                  ),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.7,
                  ),
                  decoration: BoxDecoration(
                    color: isGemini
                        ? Colors.blueAccent.shade100
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: isGemini
                          ? const Radius.circular(16)
                          : Radius.zero,
                      bottomRight: isGemini
                          ? Radius.zero
                          : const Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${userId == "1" ? "Gemini" : "You"} • ${DateFormat('hh:mm a').format(createdAt)}",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
