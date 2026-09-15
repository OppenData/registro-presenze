import 'package:flutter/material.dart';

import '../models/materia.dart';
import '../services/materie_service.dart';
import '../widgets/errore_caricamento.dart';
import 'materia_detail_page.dart';
import 'materia_form_page.dart';

class MateriePage extends StatefulWidget {
  const MateriePage({super.key});

  @override
  State<MateriePage> createState() => _MateriePageState();
}

class _MateriePageState extends State<MateriePage> {
  final MaterieService _materieService = MaterieService();

  late Future<List<Materia>> _futureMaterie;

  @override
  void initState() {
    super.initState();
    _futureMaterie = _materieService.getMaterie();
  }

  void _ricaricaMaterie() {
    setState(() {
      _futureMaterie = _materieService.getMaterie();
    });
  }

  String _statoMateria(bool attiva) {
    return attiva ? 'Attiva' : 'Non attiva';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Materie'),
        actions: [
          IconButton(
            onPressed: () async {
              final creata = await Navigator.of(context).push<bool>(
                MaterialPageRoute(builder: (_) => const MateriaFormPage()),
              );

              if (creata == true) {
                _ricaricaMaterie();
              }
            },
            icon: const Icon(Icons.add),
            tooltip: 'Nuova materia',
          ),

          IconButton(
            onPressed: _ricaricaMaterie,
            icon: const Icon(Icons.refresh),
            tooltip: 'Ricarica',
          ),
        ],
      ),
      body: FutureBuilder<List<Materia>>(
        future: _futureMaterie,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErroreCaricamento(
              messaggio: snapshot.error.toString(),
              onRetry: _ricaricaMaterie,
            );
          }

          final materie = snapshot.data ?? [];

          if (materie.isEmpty) {
            return const Center(child: Text('Nessuna materia trovata.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: materie.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final materia = materie[index];

              return Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  leading: const Icon(Icons.menu_book),
                  title: Text(
                    materia.nome,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () async {
                    final aggiornata = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => MateriaDetailPage(materia: materia),
                      ),
                    );

                    if (aggiornata == true) {
                      _ricaricaMaterie();
                    }
                  },

                  trailing: const Icon(Icons.chevron_right),

                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (materia.descrizione != null &&
                            materia.descrizione!.isNotEmpty)
                          Text('Descrizione: ${materia.descrizione}'),
                        Text('Stato: ${_statoMateria(materia.attiva)}'),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
