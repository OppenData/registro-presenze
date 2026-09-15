import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/lezione.dart';
import '../models/registro_lezione_studente.dart';
import '../services/presenze_service.dart';
import '../widgets/errore_caricamento.dart';
import '../widgets/registro_studente_card.dart';
import 'report_classe_page.dart';
import 'report_studente_page.dart';

class RegistroLezionePage extends StatefulWidget {
  const RegistroLezionePage({super.key, required this.lezione});

  final Lezione lezione;

  @override
  State<RegistroLezionePage> createState() => _RegistroLezionePageState();
}

class _RegistroLezionePageState extends State<RegistroLezionePage> {
  final PresenzeService _presenzeService = PresenzeService();

  late Future<void> _futureRegistro;
  List<RegistroLezioneStudente> _registro = [];
  bool _salvataggioInCorso = false;

  @override
  void initState() {
    super.initState();
    _futureRegistro = _caricaRegistro();
  }

  Future<void> _caricaRegistro() async {
    final registro = await _presenzeService.getRegistroLezione(
      widget.lezione.id,
    );

    setState(() {
      _registro = registro;
    });
  }

  void _ricaricaRegistro() {
    setState(() {
      _futureRegistro = _caricaRegistro();
    });
  }

  void _aggiornaStatoStudente(
    RegistroLezioneStudente studente,
    int nuovoStato,
  ) {
    setState(() {
      _registro = _registro.map((item) {
        if (item.studenteId != studente.studenteId) {
          return item;
        }

        return item.copyWith(stato: nuovoStato);
      }).toList();
    });
  }

  Future<void> _salvaRegistro() async {
    setState(() {
      _salvataggioInCorso = true;
    });

    try {
      await _presenzeService.salvaRegistroLezione(widget.lezione.id, _registro);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Registro salvato correttamente.'),
            ],
          ),
        ),
      );

      _ricaricaRegistro();
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Errore nel salvataggio: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _salvataggioInCorso = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = DateFormat('dd/MM/yyyy').format(widget.lezione.data);
    final orario =
        '${_formatOra(widget.lezione.oraInizio)} - ${_formatOra(widget.lezione.oraFine)}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro lezione'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      ReportClassePage(classeId: widget.lezione.classeId),
                ),
              );
            },
            icon: const Icon(Icons.assessment),
            tooltip: 'Report classe',
          ),
          IconButton(
            onPressed: _ricaricaRegistro,
            icon: const Icon(Icons.refresh),
            tooltip: 'Ricarica',
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed:
                _salvataggioInCorso ||
                    _registro.isEmpty ||
                    !widget.lezione.attiva
                ? null
                : _salvaRegistro,
            icon: _salvataggioInCorso
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(
              !widget.lezione.attiva
                  ? 'Lezione chiusa'
                  : _salvataggioInCorso
                  ? 'Salvataggio...'
                  : 'Salva registro',
            ),
          ),
        ),
      ),
      body: FutureBuilder<void>(
        future: _futureRegistro,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErroreCaricamento(
              messaggio: snapshot.error.toString(),
              onRetry: _ricaricaRegistro,
            );
          }

          final registro = _registro;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  title: Text(
                    '${widget.lezione.materiaNome} - ${widget.lezione.classeNome}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '$data | $orario\nDocente: ${widget.lezione.docenteNomeCompleto}',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (registro.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Nessuno studente trovato per questa lezione.'),
                  ),
                )
              else
                ...registro.map(
                  (studente) => RegistroStudenteCard(
                    studente: studente,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ReportStudentePage(
                            studenteId: studente.studenteId,
                          ),
                        ),
                      );
                    },
                    onStatoChanged: (nuovoStato) {
                      _aggiornaStatoStudente(studente, nuovoStato);
                    },
                  ),
                ),
            ],
          );
        },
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
