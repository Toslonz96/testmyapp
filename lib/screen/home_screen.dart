import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? selectedMood;
  String? username;
  bool checkedInToday = false; // ✅ กดเช็คอินวันนี้แล้วหรือยัง

  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<Map<String, dynamic>> moods = [
    {"emoji": "😃", "label": "Great"},
    {"emoji": "🙂", "label": "Good"},
    {"emoji": "😐", "label": "Okay"},
    {"emoji": "🙁", "label": "Low"},
    {"emoji": "😣", "label": "Rough"},
  ];

  int streakDays = 7; // ตัวอย่าง streak

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _checkTodayStatus();
  }

  Future<void> _loadUsername() async {
    User? user = _auth.currentUser;
    if (user != null) {
      final snap = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      if (snap.exists) {
        setState(() {
          username = snap["username"];
        });
      }
    }
  }

  /// ✅ ตรวจสอบว่าเช็คอินวันนี้หรือยัง
  Future<void> _checkTodayStatus() async {
    User? user = _auth.currentUser;
    if (user == null) return;

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    final query = await FirebaseFirestore.instance
        .collection("checkins")
        .where("uid", isEqualTo: user.uid)
        .where("timestamp",
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .get();

    if (query.docs.isNotEmpty) {
      setState(() {
        checkedInToday = true;
      });
    }
  }

  Future<void> _checkIn() async {
    if (selectedMood == null) return;
    if (checkedInToday) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ You already checked in today.")),
      );
      return;
    }

    User? user = _auth.currentUser;
    if (user != null) {
      final mood = moods[selectedMood!];
      try {
        await FirebaseFirestore.instance.collection("checkins").add({
          "uid": user.uid,
          "username": username ?? user.email,
          "mood": mood["label"],
          "emoji": mood["emoji"],
          "timestamp": FieldValue.serverTimestamp(),
        });

        setState(() {
          checkedInToday = true; // ✅ อัปเดตสถานะเช็คอินแล้ว
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                "✅ Checked in feeling ${mood["label"]} ${mood["emoji"]}"),
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Error: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f7f7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Home",
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 30),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Good Morning, ${username ?? "..."}",
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
              const SizedBox(height: 8),
              const Text("How are you feeling today?",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),

              const SizedBox(height: 16),

              // 🔹 Mood Check-in Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("mood check-in",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(moods.length, (index) {
                        final mood = moods[index];
                        final isSelected = selectedMood == index;

                        return GestureDetector(
                          onTap: checkedInToday
                              ? null
                              : () {
                                  setState(() {
                                    selectedMood = index;
                                  });
                                },
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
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
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 🔹 แสดงอารมณ์ที่เลือก
              if (selectedMood != null)
                Text(
                  "Today you feel: ${moods[selectedMood!]["label"]} ${moods[selectedMood!]["emoji"]}",
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.deepOrange),
                ),

              const SizedBox(height: 24),

              // 🔹 ปุ่ม Check-in
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  color: (selectedMood != null && !checkedInToday)
                      ? Colors.deepOrange
                      : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextButton(
                  onPressed:
                      (selectedMood != null && !checkedInToday) ? _checkIn : null,
                  child: Text(
                    checkedInToday ? "Already Checked-in" : "Check-in",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 🔹 Your Streak Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: _cardDecoration(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("your streak",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54)),
                    Column(
                      children: [
                        const Icon(Icons.local_fire_department,
                            color: Colors.deepOrange, size: 24),
                        const SizedBox(width: 6),
                        Text(
                          "$streakDays days",
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepOrange),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 🔹 Daily Quote
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Image(image:  
                    AssetImage('lib/images/Stevejob.jpg'),
                     height: 200,
                     width: 400,
                      fit: BoxFit.cover,
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    Text("Daily Quote",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54)),
                    SizedBox(height: 12),
                    Text(
                      "\"The only way to do great work is to love what you do.\" - Steve Jobs",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                          fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 🔹 Tip of the Day
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text("Tip of the Day",
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54)),
                    SizedBox(height: 12),
                    Text(
                      "Take a short walk during your breaks to refresh your mind and boost creativity.",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.15),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}
