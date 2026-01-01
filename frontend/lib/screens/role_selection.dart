import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../theme.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.nepalGradient),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 60),
              const Text('🇳🇵', style: TextStyle(fontSize: 100)),
              const Text(
                'Dukan Nepal',
                style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2),
              ),
              const Text(
                'Quality at your doorstep',
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(32),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(48)),
                ),
                child: Column(
                  children: [
                    const Text(
                      "Who are you today?",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.royalBlue),
                    ),
                    const SizedBox(height: 32),
                    _buildModuleCard(
                      context,
                      title: "I want to Buy",
                      subtitle: "Food, Groceries & Essentials",
                      emoji: "🛒",
                      color: AppTheme.crimsonRed,
                      isMerchant: false,
                    ),
                    const SizedBox(height: 20),
                    _buildModuleCard(
                      context,
                      title: "I want to Sell",
                      subtitle: "Register & Manage your Shop",
                      emoji: "🏪",
                      color: AppTheme.royalBlue,
                      isMerchant: true,
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModuleCard(BuildContext context, {required String title, required String subtitle, required String emoji, required Color color, required bool isMerchant}) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LoginScreen(isMerchant: isMerchant))),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: color.withOpacity(0.1), width: 2),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.black12),
          ],
        ),
      ),
    );
  }
}