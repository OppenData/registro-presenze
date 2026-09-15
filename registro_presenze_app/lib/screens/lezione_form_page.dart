import 'package:flutter/material.dart';

import '../models/assegnazione_docente_classe.dart';
import '../models/lezione.dart';
import '../services/assegnazioni_docenti_classi_service.dart';
import '../services/lezioni_service.dart';

class LezioneFormPage extends StatefulWidget {
  const LezioneFormPage({super.key, this.lezione});

  final Lezione? lezione;

  @override
  State<LezioneFormPage> createState() => _LezioneFormPageState();
}

class _LezioneFormPageState extends State<LezioneFormPage> {
  final _formKey = GlobalKey<FormState>();

  final LezioniService _lezioniService = LezioniService();
  final AssegnazioniDocentiClassiService _assegnazioniService =
      AssegnazioniDocentiClassiService();

  bool _caricamentoInCorso = true;
  bool _salvataggioInCorso = false;

  List<AssegnazioneDocenteClasse> _assegnazioni = [];

  int? _assegnazioneDocenteClasseId;
  DateTime? _data;
  TimeOfDay? _oraInizio;
  TimeOfDay? _oraFine;
  bool _attiva = true;

  late final TextEditingController _argomentoController;
  late final TextEditingController _aulaController;

  bool get _isEdit => widget.lezione != null;

  @override
  void initState() {
    super.initState();

    final lezione = widget.lezione;

    _assegnazioneDocenteClasseId = lezione?.assegnazioneDocenteClasseId;
    _data = lezione?.data;
    _oraInizio = _parseOra(lezione?.oraInizio);
    _oraFine = _parseOra(lezione?.oraFine);
    _attiva = lezione?.attiva ?? true;

    _argomentoController = TextEditingController(
      text: lezione?.argomento ?? '',
    );
    _aulaController = TextEditingController(text: lezione?.aula ?? '');

    _caricaDati();
  }

  @override
  void dispose() {
    _argomentoController.dispose();
    _aulaController.dispose();
    super.dispose();
  }

  Future<void> _caricaDati() async {
    try {
      final assegnazioni = await _assegnazioniService.getAssegnazioni();
      final lezione = widget.lezione;

      setState(() {
        _assegnazioni = assegnazioni.where((assegnazione) {
          if (assegnazione.attiva) {
            return true;
          }

          if (lezione == null) {
            return false;
          }

          return assegnazione.id == lezione.assegnazioneDocenteClasseId;
        }).toList();

        _caricamentoInCorso = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _caricamentoInCorso = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Errore: $error')));
    }
  }

  TimeOfDay? _parseOra(String? value) {
    if (value == null || value.length < 5) {
      return null;
    }

    final parti = value.split(':');

    return TimeOfDay(hour: int.parse(parti[0]), minute: int.parse(parti[1]));
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();

    if (trimmed.isEmpty) {
      return null;
    }

    return trimmed;
  }

  String _dateToApi(DateTime data) {
    return '${data.year}-'
        '${data.month.toString().padLeft(2, '0')}-'
        '${data.day.toString().padLeft(2, '0')}';
  }

  String _timeToApi(TimeOfDay ora) {
    return '${ora.hour.toString().padLeft(2, '0')}:'
        '${ora.minute.toString().padLeft(2, '0')}:00';
  }

  String _formatData(DateTime? data) {
    if (data == null) {
      return 'Seleziona data';
    }

    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  String _formatOra(TimeOfDay? ora) {
    if (ora == null) {
      return 'Seleziona ora';
    }

    return '${ora.hour.toString().padLeft(2, '0')}:'
        '${ora.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _selezionaData() async {
    final oggi = DateTime.now();

    final dataSelezionata = await showDatePicker(
      context: context,
      initialDate: _data ?? oggi,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (dataSelezionata != null) {
      setState(() {
        _data = dataSelezionata;
      });
    }
  }

  Future<void> _selezionaOraInizio() async {
    final oraSelezionata = await showTimePicker(
      context: context,
      initialTime: _oraInizio ?? const TimeOfDay(hour: 9, minute: 0),
    );

    if (oraSelezionata != null) {
      setState(() {
        _oraInizio = oraSelezionata;
      });
    }
  }

  Future<void> _selezionaOraFine() async {
    final oraSelezionata = await showTimePicker(
      context: context,
      initialTime: _oraFine ?? const TimeOfDay(hour: 13, minute: 0),
    );

    if (oraSelezionata != null) {
      setState(() {
        _oraFine = oraSelezionata;
      });
    }
  }

  bool _orarioValido() {
    if (_oraInizio == null || _oraFine == null) {
      return true;
    }

    final inizio = _oraInizio!.hour * 60 + _oraInizio!.minute;
    final fine = _oraFine!.hour * 60 + _oraFine!.minute;

    return fine > inizio;
  }

  Future<void> _salva() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_data == null || _oraInizio == null || _oraFine == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleziona data, ora inizio e ora fine.')),
      );
      return;
    }

    if (!_orarioValido()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'L ora di fine deve essere successiva all ora di inizio.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _salvataggioInCorso = true;
    });

    try {
      final lezione = widget.lezione;

      if (lezione == null) {
        await _lezioniService.createLezione(
          assegnazioneDocenteClasseId: _assegnazioneDocenteClasseId!,
          data: _dateToApi(_data!),
          oraInizio: _timeToApi(_oraInizio!),
          oraFine: _timeToApi(_oraFine!),
          argomento: _emptyToNull(_argomentoController.text),
          aula: _emptyToNull(_aulaController.text),
        );
      } else {
        await _lezioniService.updateLezione(
          id: lezione.id,
          assegnazioneDocenteClasseId: _assegnazioneDocenteClasseId!,
          data: _dateToApi(_data!),
          oraInizio: _timeToApi(_oraInizio!),
          oraFine: _timeToApi(_oraFine!),
          argomento: _emptyToNull(_argomentoController.text),
          aula: _emptyToNull(_aulaController.text),
          attiva: _attiva,
        );
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            lezione == null
                ? 'Lezione creata correttamente.'
                : 'Lezione salvata correttamente.',
          ),
        ),
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Errore: $error')));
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
    if (_caricamentoInCorso) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_isEdit ? 'Modifica lezione' : 'Nuova lezione'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Modifica lezione' : 'Nuova lezione'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<int>(
              initialValue: _assegnazioneDocenteClasseId,
              decoration: const InputDecoration(labelText: 'Assegnazione'),
              items: _assegnazioni.map((assegnazione) {
                return DropdownMenuItem(
                  value: assegnazione.id,
                  child: Text(
                    '${assegnazione.materiaNome} - ${assegnazione.classeNome} - ${assegnazione.docenteNomeCompleto}',
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _assegnazioneDocenteClasseId = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Seleziona l assegnazione';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Data'),
              subtitle: Text(_formatData(_data)),
              trailing: const Icon(Icons.calendar_month),
              onTap: _selezionaData,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ora inizio'),
              subtitle: Text(_formatOra(_oraInizio)),
              trailing: const Icon(Icons.schedule),
              onTap: _selezionaOraInizio,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ora fine'),
              subtitle: Text(_formatOra(_oraFine)),
              trailing: const Icon(Icons.schedule),
              onTap: _selezionaOraFine,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _argomentoController,
              decoration: const InputDecoration(labelText: 'Argomento'),
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _aulaController,
              decoration: const InputDecoration(labelText: 'Aula'),
            ),
            if (_isEdit) ...[
              const SizedBox(height: 12),
              SwitchListTile(
                value: _attiva,
                onChanged: (value) {
                  setState(() {
                    _attiva = value;
                  });
                },
                title: const Text('Lezione attiva'),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _salvataggioInCorso ? null : _salva,
              icon: _salvataggioInCorso
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_salvataggioInCorso ? 'Salvataggio...' : 'Salva'),
            ),
          ],
        ),
      ),
    );
  }
}
