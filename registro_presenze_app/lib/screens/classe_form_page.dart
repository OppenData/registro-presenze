import 'package:flutter/material.dart';

import '../models/classe.dart';
import '../services/classi_service.dart';
import '../models/corso.dart';
import '../services/corsi_service.dart';

class ClasseFormPage extends StatefulWidget {
  const ClasseFormPage({super.key, this.classe});

  final Classe? classe;

  @override
  State<ClasseFormPage> createState() => _ClasseFormPageState();
}

class _ClasseFormPageState extends State<ClasseFormPage> {
  final _formKey = GlobalKey<FormState>();

  final ClassiService _classiService = ClassiService();
  bool _salvataggioInCorso = false;

  final CorsiService _corsiService = CorsiService();

  late Future<List<Corso>> _futureCorsi;
  int? _corsoIdSelezionato;

  late final TextEditingController _nomeController;
  late final TextEditingController _annoFormativoController;
  late final TextEditingController _descrizioneController;

  bool _attiva = true;

  bool get _isEdit => widget.classe != null;

  @override
  void initState() {
    super.initState();

    final classe = widget.classe;

    _nomeController = TextEditingController(text: classe?.nome ?? '');
    _annoFormativoController = TextEditingController(
      text: classe?.annoFormativo ?? '',
    );
    _descrizioneController = TextEditingController(
      text: classe?.descrizione ?? '',
    );
    _attiva = classe?.attiva ?? true;
    _corsoIdSelezionato = classe?.corsoId;
    _futureCorsi = _corsiService.getCorsi();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _annoFormativoController.dispose();
    _descrizioneController.dispose();
    super.dispose();
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();

    if (trimmed.isEmpty) {
      return null;
    }

    return trimmed;
  }

  Future<void> _salva() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_corsoIdSelezionato == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Seleziona un corso.')));
      return;
    }

    final classe = widget.classe;

    setState(() {
      _salvataggioInCorso = true;
    });

    try {
      if (classe == null) {
        await _classiService.createClasse(
          nome: _nomeController.text.trim(),
          annoFormativo: _annoFormativoController.text.trim(),
          descrizione: _emptyToNull(_descrizioneController.text),
          corsoId: _corsoIdSelezionato!,
        );
      } else {
        await _classiService.updateClasse(
          id: classe.id,
          nome: _nomeController.text.trim(),
          annoFormativo: _annoFormativoController.text.trim(),
          descrizione: _emptyToNull(_descrizioneController.text),
          attiva: _attiva,
          corsoId: _corsoIdSelezionato!,
        );
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            classe == null
                ? 'Classe creata correttamente.'
                : 'Classe salvata correttamente.',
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
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Modifica classe' : 'Nuova classe')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FutureBuilder<List<Corso>>(
              future: _futureCorsi,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text('Errore caricamento corsi: ${snapshot.error}'),
                  );
                }

                final corsi = snapshot.data ?? [];
                final corsiAttivi = corsi
                    .where((corso) => corso.attivo)
                    .toList();

                return DropdownButtonFormField<int>(
                  initialValue: _corsoIdSelezionato,
                  decoration: const InputDecoration(labelText: 'Corso'),
                  items: corsiAttivi
                      .map(
                        (corso) => DropdownMenuItem<int>(
                          value: corso.id,
                          child: Text(corso.nome),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _corsoIdSelezionato = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Seleziona un corso';
                    }

                    return null;
                  },
                );
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nomeController,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Inserisci il nome';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _annoFormativoController,
              decoration: const InputDecoration(
                labelText: 'Anno formativo',
                hintText: '2025/2026',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Inserisci l anno formativo';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descrizioneController,
              decoration: const InputDecoration(labelText: 'Descrizione'),
              minLines: 2,
              maxLines: 4,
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
                title: const Text('Classe attiva'),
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
