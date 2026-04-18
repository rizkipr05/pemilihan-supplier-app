import 'package:flutter/material.dart';
import 'package:spk_supplier_mobile/screens/dashboard_page.dart';
import 'package:spk_supplier_mobile/screens/login_page.dart';
import 'package:spk_supplier_mobile/services/api_service.dart';
import 'package:spk_supplier_mobile/utils/theme.dart';

void main() {
  runApp(const SPKApp());
}

class SPKApp extends StatelessWidget {
  const SPKApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SPK Supplier AHP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: FutureBuilder<bool>(
        future: ApiService.isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.data == true) {
            return const DashboardPage();
          }
          return const LoginPage();
        },
      ),
    );
  }
}
