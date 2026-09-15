import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/lezione.dart';
import '../services/auth_service.dart';
import '../services/lezioni_service.dart';
import '../widgets/errore_caricamento.dart';
import 'login_page.dart';
import 'registro_lezione_page.dart';
import 'lezione_form_page.dart';
import 'lezione_detail_page.dart';

class LezioniPage extends StatefulWidget {
  const LezioniPage({
    super.key,
    this.classeId,
    this.classeNome,
    this.mieLezioni = false,
    this.mieLezioniStudente = false,
    this.mieLezioniClasse = false,
  });

  final int? classeId;
  final String? classeNome;
  final bool mieLezioni;
  final bool mieLezioniStudente;
  final bool mieLezioniClasse;

  @override
  State<LezioniPage> createState() => _LezioniPageState();
}

class _LezioniPageState extends State<LezioniPage> {
  final LezioniService _lezioniService = LezioniService();

  late Future<List<Lezione>> _futureLezioni;
  bool get _haFiltroClasse => widget.classeId != null;

  @override
  void initState() {
    super.initState();
    _futureLezioni = _caricaLezioni();
  }

  Future<List<Lezione>> _caricaLezioni() {
    if (widget.mieLezioni) {
      return _lezioniService.getMieLezioni();
    }

    if (widget.mieLezioniStudente) {
      return _lezioniService.getMieLezioniStudente();
    }

    final classeId = widget.classeId;

    if (classeId != null) {
      if (widget.mieLezioniClasse) {
        return _lezioniService.getMieLezioniByClasse(classeId);
      }

      return _lezioniService.getLezioniByClasse(classeId);
    }

    return _lezioniService.getLezioni();
  }

  void _ricaricaLezioni() {
    setState(() {
      _futureLezioni = _caricaLezioni();
    });
  }

  Future<void> _logout() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.mieLezioni || widget.mieLezioniStudente
              ? 'Le mie lezioni'
              : _haFiltroClasse
              ? 'Lezioni - ${widget.classeNome}'
              : 'Lezioni',
        ),

        actions: [
          if (!widget.mieLezioni &&
              !widget.mieLezioniClasse &&
              !widget.mieLezioniStudente)
            IconButton(
              onPressed: () async {
                final creata = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(builder: (_) => const LezioneFormPage()),
                );

                if (creata == true) {
                  _ricaricaLezioni();
                }
              },
              icon: const Icon(Icons.add),
              tooltip: 'Nuova lezione',
            ),

          IconButton(
            onPressed: _ricaricaLezioni,
            icon: const Icon(Icons.refresh),
            tooltip: 'Ricarica',
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Esci',
          ),
        ],
      ),
      body: FutureBuilder<List<Lezione>>(
        future: _futureLezioni,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErroreCaricamento(
              messaggio: snapshot.error.toString(),
              onRetry: _ricaricaLezioni,
            );
          }

          final lezioni = snapshot.data ?? [];

          if (lezioni.isEmpty) {
            return const Center(child: Text('Nessuna lezione trovata.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: lezioni.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final lezione = lezioni[index];
              return _LezioneCard(
                lezione: lezione,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => widget.mieLezioniStudente
                          ? LezioneDetailPage(lezione: lezione)
                          : RegistroLezionePage(lezione: lezione),
                    ),
                  );
                },
                onEdit:
                    widget.mieLezioni ||
                        widget.mieLezioniClasse ||
                        widget.mieLezioniStudente
                    ? null
                    : () async {
                        final salvata = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => LezioneFormPage(lezione: lezione),
                          ),
                        );

                        if (salvata == true) {
                          _ricaricaLezioni();
                        }
                      },
              );
            },
          );
        },
      ),
    );
  }
}

class _LezioneCard extends StatelessWidget {
  const _LezioneCard({
    required this.lezione,
    required this.onTap,
    required this.onEdit,
  });

  final Lezione lezione;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  @override
  Widget build(BuildContext context) {
    final data = DateFormat('dd/MM/yyyy').format(lezione.data);
    final orario =
        '${_formatOra(lezione.oraInizio)} - ${_formatOra(lezione.oraFine)}';

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        onTap: onTap,
        title: Text(
          '${lezione.materiaNome} - ${lezione.classeNome}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$data | $orario'),
              Text('Docente: ${lezione.docenteNomeCompleto}'),
              if (lezione.aula != null && lezione.aula!.isNotEmpty)
                Text('Aula: ${lezione.aula}'),
              if (lezione.argomento != null && lezione.argomento!.isNotEmpty)
                Text('Argomento: ${lezione.argomento}'),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onEdit != null)
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit),
                tooltip: 'Modifica',
              ),

            Chip(label: Text(lezione.attiva ? 'Attiva' : 'Chiusa')),
          ],
        ),
      ),
    );
  }

  static String _formatOra(String value) {
    if (value.length >= 5) {
      return value.substring(0, 5);
    }

    return value;
  }
}
