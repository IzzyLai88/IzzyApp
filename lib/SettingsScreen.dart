import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'LoginScreen.dart';
import 'Profile.dart';
import 'ChangePassword.dart';
import 'App.dart';
import 'Support.dart';
import 'About.dart';

class SettingsScreen extends StatelessWidget {
  final ThemeMode themeMode;
  final double textScale;
  final Function(ThemeMode) onThemeChanged;
  final Function(double) onTextSizeChanged;

  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.textScale,
    required this.onThemeChanged,
    required this.onTextSizeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF1EFED),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Settings',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
            color: Color(0xFF3E3E3E),
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF3E3E3E)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sectionTitle('Account'),
              _settingTile(
                context,
                title: 'Edit Profile',
                icon: Icons.person,
                screen: const ProfilePage(),
              ),
              _settingTile(
                context,
                title: 'Change Password',
                icon: Icons.lock_outline,
                screen: const ChangePasswordScreen(),
              ),
              const SizedBox(height: 30),
              _sectionTitle('App'),
              _settingTile(
                context,
                title: 'App Settings',
                icon: Icons.settings,
                screen: AppScreen(
                  themeMode: themeMode,
                  textScale: textScale,
                  onThemeChanged: onThemeChanged,
                  onTextSizeChanged: onTextSizeChanged,
                ),
              ),
              const SizedBox(height: 30),
              _sectionTitle('Support'),
              _settingTile(
                context,
                title: 'Support & Help',
                icon: Icons.support_agent,
                screen: const SupportPage(),
              ),
              _settingTile(
                context,
                title: 'About',
                icon: Icons.info_outline,
                screen: const AboutPage(),
              ),
              const SizedBox(height: 40),
              TextButton(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => LoginScreenPage()),
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red[400],
                ),
                child: const Text(
                  'Log Out',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF9A9A9A),
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _settingTile(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Widget screen,
      }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF6E6E6E)),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Color(0xFF444444),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Color(0xFFB4B4B4),
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        ),
      ),
    );
  }
}
