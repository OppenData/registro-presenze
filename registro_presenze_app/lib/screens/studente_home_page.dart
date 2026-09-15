import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'login_page.dart';
import 'report_studente_page.dart';
import 'lezioni_page.dart';

class StudenteHomePage extends StatelessWidget {
  const StudenteHomePage({super.key});

  Future<void> _logout(BuildContext context) async {
    await AuthService.logout();

    if (!context.mounted) return;

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    final email = AuthService.email ?? '';
    final studenteId = AuthService.studenteId;
    final studenteNomeCompleto = AuthService.studenteNomeCompleto;
    final descrizioneAccount = studenteNomeCompleto == null
        ? email
        : '$email\nStudente: $studenteNomeCompleto';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home studente'),
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Esci',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Area studente'),
              subtitle: Text(descrizioneAccount),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: studenteId == null
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ReportStudentePage(studenteId: studenteId),
                      ),
                    );
                  },
            icon: const Icon(Icons.assessment),
            label: const Text('Il mio report presenze'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: studenteId == null
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const LezioniPage(mieLezioniStudente: true),
                      ),
                    );
                  },
            icon: const Icon(Icons.calendar_month),
            label: const Text('Le mie lezioni'),
          ),
        ],
      ),
    );
  }
}
