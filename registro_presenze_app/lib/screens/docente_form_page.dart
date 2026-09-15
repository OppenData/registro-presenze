import 'package:flutter/material.dart';

import '../models/docente.dart';
import '../services/docenti_service.dart';

class DocenteFormPage extends StatefulWidget {
  const DocenteFormPage({super.key, this.docente});

  final Docente? docente;

  @override
  State<DocenteFormPage> createState() => _DocenteFormPageState();
}

class _DocenteFormPageState extends State<DocenteFormPage> {
  final _formKey = GlobalKey<FormState>();

  final DocentiService _docentiService = DocentiService();
  bool _salvataggioInCorso = false;

  late final TextEditingController _nomeController;
  late final TextEditingController _cognomeController;
  late final TextEditingController _emailController;

  bool _attivo = true;

  bool get _isEdit => widget.docente != null;

  @override
  void initState() {
    super.initState();

    final docente = widget.docente;

    _nomeController = TextEditingController(text: docente?.nome ?? '');
    _cognomeController = TextEditingController(text: docente?.cognome ?? '');
    _emailController = TextEditingController(text: docente?.email ?? '');
    _attivo = docente?.attivo ?? true;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _cognomeController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _salva() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final docente = widget.docente;

    setState(() {
      _salvataggioInCorso = true;
    });

    try {
      if (docente == null) {
        await _docentiService.createDocente(
          nome: _nomeController.text.trim(),
          cognome: _cognomeController.text.trim(),
          email: _emailController.text.trim(),
        );
      } else {
        await _docentiService.updateDocente(
          id: docente.id,
          nome: _nomeController.text.trim(),
          cognome: _cognomeController.text.trim(),
          email: _emailController.text.trim(),
          attivo: _attivo,
        );
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            docente == null
                ? 'Docente creato correttamente.'
                : 'Docente salvato correttamente.',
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
        title: Text(_isEdit ? 'Modifica docente' : 'Nuovo docente'),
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
              controller: _cognomeController,
              decoration: const InputDecoration(labelText: 'Cognome'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Inserisci il cognome';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Inserisci l email';
                }

                return null;
              },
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
                title: const Text('Docente attivo'),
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
