import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'customer/dashboard.dart';
import 'merchant/dashboard.dart';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  String? _sessionRole;

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  void _checkRole() async {
    final role = await apiService.getSessionRole();
    setState(() {
      _sessionRole = role;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_sessionRole == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_sessionRole == 'merchant') {
      return const MerchantDashboard();
    } else {
      return const CustomerDashboard();
    }
  }
}
