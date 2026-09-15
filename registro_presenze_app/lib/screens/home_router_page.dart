import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'admin_home_page.dart';
import 'docente_home_page.dart';
import 'login_page.dart';
import 'studente_home_page.dart';

class HomeRouterPage extends StatelessWidget {
  const HomeRouterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ruolo = AuthService.ruolo;

    if (ruolo == 'Admin') {
      return const AdminHomePage();
    }

    if (ruolo == 'Docente') {
      return const DocenteHomePage();
    }

    if (ruolo == 'Studente') {
      return const StudenteHomePage();
    }

    return const LoginPage();
  }
}
