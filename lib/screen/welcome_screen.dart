import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_app/screen/login_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Map<String, dynamic>? userData;
  User? user;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    user = _auth.currentUser;
    if (user != null) {
      DocumentSnapshot snap = await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .get();

      setState(() {
        userData = snap.data() as Map<String, dynamic>?;
      });
    }
  }

  Future<void> _logout(BuildContext context) async {
    await _auth.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const ModernLoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (userData == null || user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Profile",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30),
        ),
        backgroundColor: Colors.orangeAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.orangeAccent,
              backgroundImage:
                  userData!["profileImage"] != null &&
                      userData!["profileImage"].toString().isNotEmpty
                  ? NetworkImage(userData!["profileImage"])
                  : null,
              child:
                  (userData!["profileImage"] == null ||
                      userData!["profileImage"].toString().isEmpty)
                  ? Text(
                      (userData!["username"] != null &&
                              userData!["username"].isNotEmpty)
                          ? userData!["username"][0].toUpperCase()
                          : (user!.email != null && user!.email!.isNotEmpty)
                          ? user!.email![0].toUpperCase()
                          : "?",
                      style: const TextStyle(
                        fontSize: 40,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),

            const SizedBox(height: 20),

            // Username
            Text(
              userData!["username"] ?? "Unknown User",
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            // Email
            Text(
              userData!["email"] ?? user!.email ?? "",
              style: const TextStyle(fontSize: 18, color: Colors.black54),
            ),

            const SizedBox(height: 10),

            // Phone
            Text(
              "📞 ${userData!["phone"] ?? "-"}",
              style: const TextStyle(fontSize: 18, color: Colors.black54),
            ),

            const SizedBox(height: 30),

            // About
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: const Icon(Icons.info, color: Colors.deepOrange),
                title: const Text("About Me"),
                subtitle: Text(userData!["about"] ?? "No information"),
              ),
            ),

            const SizedBox(height: 20),

            // UID
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.perm_identity,
                  color: Colors.deepOrange,
                ),
                title: const Text("User ID"),
                subtitle: Text(user!.uid),
              ),
            ),

            const SizedBox(height: 20),

            // Creation Date
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: const Icon(Icons.date_range, color: Colors.deepOrange),
                title: const Text("Created At"),
                subtitle: Text(
                  user!.metadata.creationTime?.toLocal().toString().split(
                        '.',
                      )[0] ??
                      "-",
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Logout Button
            ElevatedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout),
              label: const Text("Logout"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 14,
                ),
                textStyle: const TextStyle(fontSize: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
