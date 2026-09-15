import 'package:flutter/material.dart';

import '../models/classe.dart';
import '../services/classi_service.dart';
import '../widgets/errore_caricamento.dart';
import 'lezioni_page.dart';

class ClassiLezioniPage extends StatefulWidget {
  const ClassiLezioniPage({super.key, this.mieClassi = false});

  final bool mieClassi;

  @override
  State<ClassiLezioniPage> createState() => _ClassiLezioniPageState();
}

class _ClassiLezioniPageState extends State<ClassiLezioniPage> {
  final ClassiService _classiService = ClassiService();

  late Future<List<Classe>> _futureClassi;

  @override
  void initState() {
    super.initState();
    _futureClassi = widget.mieClassi
        ? _classiService.getMieClassi()
        : _classiService.getClassi();
  }

  void _ricaricaClassi() {
    setState(() {
      _futureClassi = widget.mieClassi
          ? _classiService.getMieClassi()
          : _classiService.getClassi();
    });
  }

  String _statoClasse(bool attiva) {
    return attiva ? 'Attiva' : 'Non attiva';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mieClassi ? 'Le mie classi' : 'Scegli classe'),
        actions: [
          IconButton(
            onPressed: _ricaricaClassi,
            icon: const Icon(Icons.refresh),
            tooltip: 'Ricarica',
          ),
        ],
      ),
      body: FutureBuilder<List<Classe>>(
        future: _futureClassi,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErroreCaricamento(
              messaggio: snapshot.error.toString(),
              onRetry: _ricaricaClassi,
            );
          }

          final classi = snapshot.data ?? [];

          if (classi.isEmpty) {
            return const Center(child: Text('Nessuna classe trovata.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: classi.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final classe = classi[index];

              return Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  leading: const Icon(Icons.groups),
                  title: Text(
                    classe.nome,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Corso: ${classe.corsoNome}'),
                        Text('Anno formativo: ${classe.annoFormativo}'),
                        if (classe.descrizione != null &&
                            classe.descrizione!.isNotEmpty)
                          Text('Descrizione: ${classe.descrizione}'),
                        Text('Stato: ${_statoClasse(classe.attiva)}'),
                      ],
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LezioniPage(
                          classeId: classe.id,
                          classeNome: classe.nome,
                          mieLezioniClasse: widget.mieClassi,
                        ),
                      ),
                    );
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
