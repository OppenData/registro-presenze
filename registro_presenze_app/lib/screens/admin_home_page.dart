import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'login_page.dart';
import 'corsi_page.dart';
import 'docenti_page.dart';
import 'classi_page.dart';
import 'assegnazioni_page.dart';
import 'classi_lezioni_page.dart';
import 'materie_home_page.dart';
import 'classi_report_page.dart';
import 'utenti_page.dart';
import 'studenti_page.dart';

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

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
    final ruolo = AuthService.ruolo ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home amministratore'),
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
              leading: const Icon(Icons.admin_panel_settings),
              title: const Text('Registro Presenze'),
              subtitle: Text('$email\nRuolo: $ruolo'),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              _AdminActionCard(
                icon: Icons.calendar_month,
                label: 'Lezioni',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ClassiLezioniPage(),
                    ),
                  );
                },
              ),
              _AdminActionCard(
                icon: Icons.account_tree,
                label: 'Corsi',
                onTap: () {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const CorsiPage()));
                },
              ),
              _AdminActionCard(
                icon: Icons.person,
                label: 'Studenti',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const StudentiPage()),
                  );
                },
              ),
              _AdminActionCard(
                icon: Icons.school,
                label: 'Docenti',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DocentiPage()),
                  );
                },
              ),
              _AdminActionCard(
                icon: Icons.groups,
                label: 'Classi',
                onTap: () {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const ClassiPage()));
                },
              ),
              _AdminActionCard(
                icon: Icons.menu_book,
                label: 'Materie',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MaterieHomePage()),
                  );
                },
              ),

              _AdminActionCard(
                icon: Icons.assignment_ind,
                label: 'Assegnazioni',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AssegnazioniPage()),
                  );
                },
              ),

              _AdminActionCard(
                icon: Icons.assessment,
                label: 'Report',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ClassiReportPage()),
                  );
                },
              ),

              _AdminActionCard(
                icon: Icons.manage_accounts,
                label: 'Utenti e ruoli',
                onTap: () {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const UtentiPage()));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminActionCard extends StatelessWidget {
  const _AdminActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 32,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
