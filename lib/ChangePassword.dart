import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'LoginScreen.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController currentPass = TextEditingController();
    final TextEditingController newPass = TextEditingController();
    final TextEditingController confirmPass = TextEditingController();

    Future<void> _changePassword() async {
      try {
        final user = FirebaseAuth.instance.currentUser;

        if (user == null) {
          throw Exception("No user signed in");
        }

        if (newPass.text != confirmPass.text) {
          throw Exception("New passwords do not match");
        }

        final cred = EmailAuthProvider.credential(
          email: user.email!,
          password: currentPass.text,
        );

        await user.reauthenticateWithCredential(cred);

        await user.updatePassword(newPass.text);

        await FirebaseAuth.instance.signOut();

        //return the user back to the login screen
        if (context.mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => LoginScreenPage()),
                (route) => false,
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: ${e.toString()}")),
          );
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Change Password"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: currentPass,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Current Password"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: newPass,
              obscureText: true,
              decoration: const InputDecoration(labelText: "New Password"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: confirmPass,
              obscureText: true,
              decoration:
              const InputDecoration(labelText: "Confirm New Password"),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              ),
              onPressed: _changePassword,
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}
