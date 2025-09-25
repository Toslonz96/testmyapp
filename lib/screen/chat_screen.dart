import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _entryController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  int? selectedMood;

  final List<Map<String, dynamic>> moods = [
    {"emoji": "😃", "label": "Great"},
    {"emoji": "🙂", "label": "Good"},
    {"emoji": "😐", "label": "Okay"},
    {"emoji": "🙁", "label": "Low"},
    {"emoji": "😣", "label": "Rough"},
  ];

  Future<void> _saveDailyEntry(String text, String mood, String emoji) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final username = user.displayName ?? user.email ?? "Unknown";

    await FirebaseFirestore.instance.collection("daily_entries").add({
      "uid": user.uid,
      "username": username,
      "entry": text,
      "mood": mood,
      "emoji": emoji,
      "timestamp": FieldValue.serverTimestamp(),
    });
  }

  Future<void> _deleteEntry(String docId) async {
    try {
      await FirebaseFirestore.instance
          .collection("daily_entries")
          .doc(docId)
          .delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Entry deleted successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error deleting entry: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Chat Diary',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 30,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome to Chat Diary!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Write your daily journal and check your mood.',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),

              const SizedBox(height: 16),
              TextField(
                controller: _entryController,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Start writing your journal...',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),

              const SizedBox(height: 16),
              const Text(
                'How are you feeling?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 16),

              // ✅ mood picker
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(moods.length, (index) {
                    final mood = moods[index];
                    final isSelected = selectedMood == index;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedMood = index;
                        });
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? Colors.deepOrange.withOpacity(0.2)
                                  : Colors.grey.shade100,
                              border: Border.all(
                                color: isSelected
                                    ? Colors.deepOrange
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              mood["emoji"],
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            mood["label"],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Colors.deepOrange
                                  : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 24),

              if (selectedMood != null)
                Text(
                  "Today you feel: ${moods[selectedMood!]["label"]} ${moods[selectedMood!]["emoji"]}",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.deepOrange,
                  ),
                ),

              const SizedBox(height: 24),

              // ✅ save button
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  color: selectedMood != null
                      ? Colors.deepOrange
                      : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextButton(
                  onPressed: selectedMood != null
                      ? () {
                          if (_entryController.text.trim().isNotEmpty) {
                            _saveDailyEntry(
                              _entryController.text.trim(),
                              moods[selectedMood!]["label"],
                              moods[selectedMood!]["emoji"],
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Saved with mood: ${moods[selectedMood!]["label"]} ${moods[selectedMood!]["emoji"]}",
                                ),
                              ),
                            );
                            _entryController.clear();
                            setState(() {
                              selectedMood = null;
                            });
                          }
                        }
                      : null,
                  child: const Text(
                    "Save your journal",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'Your journals',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),

              // ✅ StreamBuilder แสดงการ์ด entry
              if (user != null)
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("daily_entries")
                      .where("uid", isEqualTo: user.uid)
                      .orderBy("timestamp", descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Text("No entries yet.");
                    }

                    final entries = snapshot.data!.docs;

                    return Column(
                      children: entries.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final docId = doc.id; // ✅ เก็บ docId เอาไว้ลบ

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.shade300,
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    data["emoji"] ?? "🙂",
                                    style: const TextStyle(fontSize: 28),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    data["mood"] ?? "Unknown",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      _deleteEntry(docId);
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                data["entry"] ?? "",
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Text(
                                  data["timestamp"] != null
                                      ? (data["timestamp"] as Timestamp)
                                            .toDate()
                                            .toString()
                                            .substring(0, 16)
                                      : "saving...",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
