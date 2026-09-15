import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'classi_lezioni_page.dart';
import 'classi_report_page.dart';
import 'corsi_page.dart';
import 'lezioni_page.dart';
import 'login_page.dart';

class DocenteHomePage extends StatelessWidget {
  const DocenteHomePage({super.key});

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
    final docenteNomeCompleto = AuthService.docenteNomeCompleto;
    final descrizioneAccount = docenteNomeCompleto == null
        ? email
        : '$email\nDocente: $docenteNomeCompleto';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home docente'),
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
              leading: const Icon(Icons.school),
              title: const Text('Area docente'),
              subtitle: Text(descrizioneAccount),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const LezioniPage(mieLezioni: true),
                ),
              );
            },
            icon: const Icon(Icons.calendar_month),
            label: const Text('Le mie lezioni'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CorsiPage(mieiCorsi: true),
                ),
              );
            },
            icon: const Icon(Icons.account_tree),
            label: const Text('I miei corsi'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ClassiLezioniPage(mieClassi: true),
                ),
              );
            },
            icon: const Icon(Icons.groups),
            label: const Text('Le mie classi'),
          ),

          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ClassiReportPage(mieClassi: true),
                ),
              );
            },
            icon: const Icon(Icons.assessment),
            label: const Text('Report classi'),
          ),
        ],
      ),
    );
  }
}
