import 'package:flutter/material.dart';

import '../models/corso.dart';
import '../services/corsi_service.dart';
import '../widgets/errore_caricamento.dart';
import 'corso_form_page.dart';

class CorsiPage extends StatefulWidget {
  final bool mieiCorsi;

  const CorsiPage({super.key, this.mieiCorsi = false});

  @override
  State<CorsiPage> createState() => _CorsiPageState();
}

class _CorsiPageState extends State<CorsiPage> {
  final CorsiService _corsiService = CorsiService();

  late Future<List<Corso>> _futureCorsi;

  @override
  void initState() {
    super.initState();
    _futureCorsi = _caricaCorsi();
  }

  Future<List<Corso>> _caricaCorsi() {
    return widget.mieiCorsi
        ? _corsiService.getMieiCorsi()
        : _corsiService.getCorsi();
  }

  void _ricaricaCorsi() {
    setState(() {
      _futureCorsi = _caricaCorsi();
    });
  }

  String _statoCorso(bool attivo) {
    return attivo ? 'Attivo' : 'Non attivo';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mieiCorsi ? 'I miei corsi' : 'Corsi'),
        actions: [
          if (!widget.mieiCorsi)
            IconButton(
              onPressed: () async {
                final creato = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(builder: (_) => const CorsoFormPage()),
                );

                if (creato == true) {
                  _ricaricaCorsi();
                }
              },
              icon: const Icon(Icons.add),
              tooltip: 'Nuovo corso',
            ),
          IconButton(
            onPressed: _ricaricaCorsi,
            icon: const Icon(Icons.refresh),
            tooltip: 'Ricarica',
          ),
        ],
      ),
      body: FutureBuilder<List<Corso>>(
        future: _futureCorsi,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErroreCaricamento(
              messaggio: snapshot.error.toString(),
              onRetry: _ricaricaCorsi,
            );
          }

          final corsi = snapshot.data ?? [];

          if (corsi.isEmpty) {
            return Center(
              child: Text(
                widget.mieiCorsi
                    ? 'Nessun corso assegnato.'
                    : 'Nessun corso trovato.',
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: corsi.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final corso = corsi[index];

              return Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  leading: const Icon(Icons.account_tree),
                  title: Text(
                    corso.nome,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (corso.codice != null && corso.codice!.isNotEmpty)
                          Text('Codice: ${corso.codice}'),
                        if (corso.descrizione != null &&
                            corso.descrizione!.isNotEmpty)
                          Text('Descrizione: ${corso.descrizione}'),
                        Text('Stato: ${_statoCorso(corso.attivo)}'),
                      ],
                    ),
                  ),
                  trailing: widget.mieiCorsi
                      ? null
                      : const Icon(Icons.chevron_right),
                  onTap: widget.mieiCorsi
                      ? null
                      : () async {
                          final aggiornato = await Navigator.of(
                            context,
                          ).push<bool>(
                            MaterialPageRoute(
                              builder: (_) => CorsoFormPage(corso: corso),
                            ),
                          );

                          if (aggiornato == true) {
                            _ricaricaCorsi();
                          }
                        },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
