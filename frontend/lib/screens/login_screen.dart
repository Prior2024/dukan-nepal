import 'package:flutter/material.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  final bool isMerchant;

  const LoginScreen({super.key, required this.isMerchant});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  bool _isLoading = false;

  void _sendOTP() {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty || phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid phone number')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Simulate OTP send (real backend call coming next)
    Future.delayed(const Duration(seconds: 2), () {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('OTP sent to +977 $phone (Test: OTP is 123456)'),
          backgroundColor: widget.isMerchant ? const Color(0xFF7B1FA2) : const Color(0xFFAB47BC),
        ),
      );

      // Next step: Navigate to OTP verification screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OTPScreen(
            phone: phone,
            isMerchant: widget.isMerchant,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE6E6FA), Color(0xFFF5F5FF)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🇳🇵', style: TextStyle(fontSize: 100)),
                const SizedBox(height: 24),
                Text(
                  widget.isMerchant ? 'Merchant Login' : 'Customer Login',
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFF6A1B9A)),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Enter your phone number to continue',
                  style: TextStyle(fontSize: 18, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 60),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    prefixText: '+977 ',
                    hintText: '9800000000',
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  maxLength: 10,
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _sendOTP,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.isMerchant ? const Color(0xFF7B1FA2) : const Color(0xFFAB47BC),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Send OTP', style: TextStyle(fontSize: 20, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to Role Selection', style: TextStyle(color: Color(0xFF6A1B9A))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Temporary OTP Screen (next file will be this)
class OTPScreen extends StatelessWidget {
  final String phone;
  final bool isMerchant;

  const OTPScreen({super.key, required this.phone, required this.isMerchant});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Enter OTP sent to +977 $phone', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            const Text('TEST OTP: 123456', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isMerchant ? 'Merchant logged in!' : 'Customer logged in!')),
                );
              },
              child: const Text('Verify & Login'),
            ),
          ],
        ),
      ),
    );
  }
}