import 'package:flutter/material.dart';

import 'screens/home_router_page.dart';
import 'screens/login_page.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AuthService.loadSession();

  runApp(const RegistroPresenzeApp());
}

class RegistroPresenzeApp extends StatelessWidget {
  const RegistroPresenzeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Registro Presenze',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: AuthService.isLoggedIn ? const HomeRouterPage() : const LoginPage(),
    );
  }
}
