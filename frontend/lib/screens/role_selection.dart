import 'package:flutter/material.dart';
import '../theme.dart';
import 'login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFE6E6FA), // Light lavender purple
              const Color(0xFFF5F5FF), // Very light purple-white
            ],
            stops: [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo - Nepal Flag Emoji
                  const Text(
                    '🇳🇵',
                    style: TextStyle(fontSize: 120),
                  ),
                  const SizedBox(height: 32),
                  // App Name
                  const Text(
                    'Dukan Nepal',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6A1B9A), // Deep purple for title
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Nepali Subtitle
                  const Text(
                    'नेपालको आफ्नै डेलिभरी एप',
                    style: TextStyle(
                      fontSize: 24,
                      color: Color(0xFF7B1FA2),
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 80), // Space before buttons
                  // Customer Button
                  _buildRoleCard(
                    context,
                    emoji: '🛍️',
                    title: 'I am a Customer',
                    subtitle: 'Order food, groceries & more from local shops',
                    color: const Color(0xFFAB47BC),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(isMerchant: false),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                  // Merchant Button
                  _buildRoleCard(
                    context,
                    emoji: '🏪',
                    title: 'I am a Merchant',
                    subtitle: 'Grow your business — sell on Dukan Nepal',
                    color: const Color(0xFF7B1FA2),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(isMerchant: true),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context, {
    required String emoji,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 12,
      shadowColor: color.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.1), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 70)),
              const SizedBox(width: 28),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 17, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              // ✅ Clean right arrow using Unicode
              Text(
                '→',
                style: TextStyle(
                  fontSize: 36,
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}