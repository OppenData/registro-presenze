import 'package:flutter/material.dart';

import '../models/corso.dart';
import '../services/corsi_service.dart';

class CorsoFormPage extends StatefulWidget {
  const CorsoFormPage({super.key, this.corso});

  final Corso? corso;

  @override
  State<CorsoFormPage> createState() => _CorsoFormPageState();
}

class _CorsoFormPageState extends State<CorsoFormPage> {
  final _formKey = GlobalKey<FormState>();

  final CorsiService _corsiService = CorsiService();
  bool _salvataggioInCorso = false;

  late final TextEditingController _nomeController;
  late final TextEditingController _codiceController;
  late final TextEditingController _descrizioneController;

  bool _attivo = true;

  bool get _isEdit => widget.corso != null;

  @override
  void initState() {
    super.initState();

    final corso = widget.corso;

    _nomeController = TextEditingController(text: corso?.nome ?? '');
    _codiceController = TextEditingController(text: corso?.codice ?? '');
    _descrizioneController = TextEditingController(
      text: corso?.descrizione ?? '',
    );
    _attivo = corso?.attivo ?? true;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _codiceController.dispose();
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

    final corso = widget.corso;

    setState(() {
      _salvataggioInCorso = true;
    });

    try {
      if (corso == null) {
        await _corsiService.createCorso(
          nome: _nomeController.text.trim(),
          codice: _emptyToNull(_codiceController.text),
          descrizione: _emptyToNull(_descrizioneController.text),
        );
      } else {
        await _corsiService.updateCorso(
          id: corso.id,
          nome: _nomeController.text.trim(),
          codice: _emptyToNull(_codiceController.text),
          descrizione: _emptyToNull(_descrizioneController.text),
          attivo: _attivo,
        );
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            corso == null
                ? 'Corso creato correttamente.'
                : 'Corso salvato correttamente.',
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
      appBar: AppBar(title: Text(_isEdit ? 'Modifica corso' : 'Nuovo corso')),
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
              controller: _codiceController,
              decoration: const InputDecoration(labelText: 'Codice'),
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
                value: _attivo,
                onChanged: (value) {
                  setState(() {
                    _attivo = value;
                  });
                },
                title: const Text('Corso attivo'),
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
