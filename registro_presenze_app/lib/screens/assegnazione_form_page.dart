import 'package:flutter/material.dart';

import '../models/assegnazione_docente_classe.dart';
import '../models/classe.dart';
import '../models/docente.dart';
import '../models/materia.dart';
import '../services/assegnazioni_docenti_classi_service.dart';
import '../services/classi_service.dart';
import '../services/docenti_service.dart';
import '../services/materie_service.dart';

class AssegnazioneFormPage extends StatefulWidget {
  const AssegnazioneFormPage({super.key, this.assegnazione});

  final AssegnazioneDocenteClasse? assegnazione;

  @override
  State<AssegnazioneFormPage> createState() => _AssegnazioneFormPageState();
}

class _AssegnazioneFormPageState extends State<AssegnazioneFormPage> {
  final _formKey = GlobalKey<FormState>();

  final AssegnazioniDocentiClassiService _assegnazioniService =
      AssegnazioniDocentiClassiService();
  final DocentiService _docentiService = DocentiService();
  final ClassiService _classiService = ClassiService();
  final MaterieService _materieService = MaterieService();

  bool _caricamentoInCorso = true;
  bool _salvataggioInCorso = false;

  List<Docente> _docenti = [];
  List<Classe> _classi = [];
  List<Materia> _materie = [];

  int? _docenteId;
  int? _classeId;
  int? _materiaId;

  DateTime? _dataInizio;
  DateTime? _dataFine;

  bool _attiva = true;

  bool get _isEdit => widget.assegnazione != null;

  @override
  void initState() {
    super.initState();
    _caricaDati();
  }

  Future<void> _caricaDati() async {
    try {
      final risultati = await Future.wait([
        _docentiService.getDocenti(),
        _classiService.getClassi(),
        _materieService.getMaterie(),
      ]);

      final assegnazione = widget.assegnazione;

      setState(() {
        _docenti = risultati[0] as List<Docente>;
        _classi = risultati[1] as List<Classe>;
        _materie = risultati[2] as List<Materia>;

        _docenteId = assegnazione?.docenteId;
        _classeId = assegnazione?.classeId;
        _materiaId = assegnazione?.materiaId;

        _dataInizio = assegnazione?.dataInizio;
        _dataFine = assegnazione?.dataFine;
        _attiva = assegnazione?.attiva ?? true;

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

  String? _dateToApi(DateTime? data) {
    if (data == null) {
      return null;
    }

    return '${data.year}-'
        '${data.month.toString().padLeft(2, '0')}-'
        '${data.day.toString().padLeft(2, '0')}';
  }

  String _formatData(DateTime? data) {
    if (data == null) {
      return 'Non impostata';
    }

    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  Future<void> _selezionaData({
    required DateTime? valoreAttuale,
    required void Function(DateTime?) onChanged,
  }) async {
    final oggi = DateTime.now();

    final dataSelezionata = await showDatePicker(
      context: context,
      initialDate: valoreAttuale ?? oggi,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (dataSelezionata != null) {
      onChanged(dataSelezionata);
    }
  }

  Future<void> _salva() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _salvataggioInCorso = true;
    });

    try {
      final assegnazione = widget.assegnazione;

      if (assegnazione == null) {
        await _assegnazioniService.createAssegnazione(
          docenteId: _docenteId!,
          classeId: _classeId!,
          materiaId: _materiaId!,
          dataInizio: _dateToApi(_dataInizio),
          dataFine: _dateToApi(_dataFine),
        );
      } else {
        await _assegnazioniService.updateAssegnazione(
          id: assegnazione.id,
          materiaId: _materiaId!,
          dataInizio: _dateToApi(_dataInizio),
          dataFine: _dateToApi(_dataFine),
          attiva: _attiva,
        );
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            assegnazione == null
                ? 'Assegnazione creata correttamente.'
                : 'Assegnazione salvata correttamente.',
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
          title: Text(_isEdit ? 'Modifica assegnazione' : 'Nuova assegnazione'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Modifica assegnazione' : 'Nuova assegnazione'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<int>(
              initialValue: _docenteId,
              decoration: const InputDecoration(labelText: 'Docente'),
              items: _docenti.map((docente) {
                return DropdownMenuItem(
                  value: docente.id,
                  child: Text(docente.nomeCompleto),
                );
              }).toList(),
              onChanged: _isEdit
                  ? null
                  : (value) {
                      setState(() {
                        _docenteId = value;
                      });
                    },
              validator: (value) {
                if (value == null) {
                  return 'Seleziona il docente';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _classeId,
              decoration: const InputDecoration(labelText: 'Classe'),
              items: _classi.map((classe) {
                return DropdownMenuItem(
                  value: classe.id,
                  child: Text(classe.nome),
                );
              }).toList(),
              onChanged: _isEdit
                  ? null
                  : (value) {
                      setState(() {
                        _classeId = value;
                      });
                    },
              validator: (value) {
                if (value == null) {
                  return 'Seleziona la classe';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _materiaId,
              decoration: const InputDecoration(labelText: 'Materia'),
              items: _materie.map((materia) {
                return DropdownMenuItem(
                  value: materia.id,
                  child: Text(materia.nome),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _materiaId = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Seleziona la materia';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Data inizio'),
              subtitle: Text(_formatData(_dataInizio)),
              trailing: const Icon(Icons.calendar_month),
              onTap: () {
                _selezionaData(
                  valoreAttuale: _dataInizio,
                  onChanged: (value) {
                    setState(() {
                      _dataInizio = value;
                    });
                  },
                );
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Data fine'),
              subtitle: Text(_formatData(_dataFine)),
              trailing: const Icon(Icons.calendar_month),
              onTap: () {
                _selezionaData(
                  valoreAttuale: _dataFine,
                  onChanged: (value) {
                    setState(() {
                      _dataFine = value;
                    });
                  },
                );
              },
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
                title: const Text('Assegnazione attiva'),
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
