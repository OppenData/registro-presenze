import 'package:flutter/material.dart';

import '../models/materia.dart';
import '../services/materie_service.dart';

class MateriaFormPage extends StatefulWidget {
  const MateriaFormPage({super.key, this.materia});

  final Materia? materia;

  @override
  State<MateriaFormPage> createState() => _MateriaFormPageState();
}

class _MateriaFormPageState extends State<MateriaFormPage> {
  final _formKey = GlobalKey<FormState>();

  final MaterieService _materieService = MaterieService();
  bool _salvataggioInCorso = false;

  late final TextEditingController _nomeController;
  late final TextEditingController _descrizioneController;

  bool _attiva = true;

  bool get _isEdit => widget.materia != null;

  @override
  void initState() {
    super.initState();

    final materia = widget.materia;

    _nomeController = TextEditingController(text: materia?.nome ?? '');
    _descrizioneController = TextEditingController(
      text: materia?.descrizione ?? '',
    );
    _attiva = materia?.attiva ?? true;
  }

  @override
  void dispose() {
    _nomeController.dispose();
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

    final materia = widget.materia;

    setState(() {
      _salvataggioInCorso = true;
    });

    try {
      if (materia == null) {
        await _materieService.createMateria(
          nome: _nomeController.text.trim(),
          descrizione: _emptyToNull(_descrizioneController.text),
        );
      } else {
        await _materieService.updateMateria(
          id: materia.id,
          nome: _nomeController.text.trim(),
          descrizione: _emptyToNull(_descrizioneController.text),
          attiva: _attiva,
        );
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            materia == null
                ? 'Materia creata correttamente.'
                : 'Materia salvata correttamente.',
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
      appBar: AppBar(
        title: Text(_isEdit ? 'Modifica materia' : 'Nuova materia'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
                title: const Text('Materia attiva'),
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
