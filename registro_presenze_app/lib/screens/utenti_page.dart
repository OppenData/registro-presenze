import 'package:flutter/material.dart';

import '../models/utente.dart';
import '../services/utenti_service.dart';
import '../widgets/errore_caricamento.dart';
import 'utente_form_page.dart';

class UtentiPage extends StatefulWidget {
  const UtentiPage({super.key});

  @override
  State<UtentiPage> createState() => _UtentiPageState();
}

class _UtentiPageState extends State<UtentiPage> {
  final UtentiService _utentiService = UtentiService();

  late Future<List<Utente>> _futureUtenti;

  @override
  void initState() {
    super.initState();
    _futureUtenti = _utentiService.getUtenti();
  }

  void _ricaricaUtenti() {
    setState(() {
      _futureUtenti = _utentiService.getUtenti();
    });
  }

  Future<void> _apriForm({Utente? utente}) async {
    final aggiornato = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => UtenteFormPage(utente: utente)),
    );

    if (aggiornato == true) {
      _ricaricaUtenti();
    }
  }

  String _nomeRuolo(int ruolo) {
    switch (ruolo) {
      case 0:
        return 'Admin';
      case 1:
        return 'Docente';
      case 2:
        return 'Studente';
      default:
        return 'Ruolo sconosciuto';
    }
  }

  String _statoUtente(bool attivo) {
    return attivo ? 'Attivo' : 'Non attivo';
  }

  String _collegamentoUtente(Utente utente) {
    if (utente.docenteNome != null) {
      return 'Docente: ${utente.docenteNome}';
    }
    if (utente.studenteNome != null) {
      return 'Studente: ${utente.studenteNome}';
    }
    return 'Nessun collegamento anagrafico';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Utenti e ruoli'),
        actions: [
          IconButton(
            onPressed: () => _apriForm(),
            icon: const Icon(Icons.add),
            tooltip: 'Nuovo utente',
          ),
          IconButton(
            onPressed: _ricaricaUtenti,
            icon: const Icon(Icons.refresh),
            tooltip: 'Ricarica',
          ),
        ],
      ),

      body: FutureBuilder<List<Utente>>(
        future: _futureUtenti,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErroreCaricamento(
              messaggio: snapshot.error.toString(),
              onRetry: _ricaricaUtenti,
            );
          }

          final utenti = snapshot.data ?? [];

          if (utenti.isEmpty) {
            return const Center(child: Text('Nessun utente trovato.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: utenti.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final utente = utenti[index];

              return Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  leading: const Icon(Icons.manage_accounts),
                  title: Text(
                    utente.email,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ruolo: ${_nomeRuolo(utente.ruolo)}'),
                        Text('Stato: ${_statoUtente(utente.attivo)}'),
                        Text(_collegamentoUtente(utente)),
                      ],
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _apriForm(utente: utente),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
