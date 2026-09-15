import 'package:flutter/material.dart';

import '../models/docente.dart';
import '../models/studente.dart';
import '../models/utente.dart';
import '../services/docenti_service.dart';
import '../services/studenti_service.dart';
import '../services/utenti_service.dart';

class UtenteFormPage extends StatefulWidget {
  const UtenteFormPage({super.key, this.utente});

  final Utente? utente;

  @override
  State<UtenteFormPage> createState() => _UtenteFormPageState();
}

class _UtenteFormPageState extends State<UtenteFormPage> {
  final _formKey = GlobalKey<FormState>();
  final UtentiService _utentiService = UtentiService();
  final DocentiService _docentiService = DocentiService();
  final StudentiService _studentiService = StudentiService();

  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  late Future<void> _futureDatiCollegabili;

  List<Docente> _docenti = [];
  List<Studente> _studenti = [];

  int? _docenteIdSelezionato;
  int? _studenteIdSelezionato;

  late int _ruolo;
  late bool _attivo;

  bool _salvataggioInCorso = false;

  bool get _isModifica => widget.utente != null;

  @override
  void initState() {
    super.initState();

    final utente = widget.utente;

    _emailController = TextEditingController(text: utente?.email ?? '');
    _passwordController = TextEditingController();

    _ruolo = utente?.ruolo ?? 0;
    _attivo = utente?.attivo ?? true;
    _docenteIdSelezionato = utente?.docenteId;
    _studenteIdSelezionato = utente?.studenteId;

    _futureDatiCollegabili = _caricaDatiCollegabili();
  }

  Future<void> _caricaDatiCollegabili() async {
    final docenti = await _docentiService.getDocenti();
    final studenti = await _studentiService.getStudenti();

    _docenti = docenti;
    _studenti = studenti;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _salva() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final docenteId = _ruolo == 1 ? _docenteIdSelezionato : null;
    final studenteId = _ruolo == 2 ? _studenteIdSelezionato : null;

    setState(() {
      _salvataggioInCorso = true;
    });

    try {
      if (_isModifica) {
        await _utentiService.updateUtente(
          id: widget.utente!.id,
          email: email,
          password: password.trim().isEmpty ? null : password,
          ruolo: _ruolo,
          attivo: _attivo,
          docenteId: docenteId,
          studenteId: studenteId,
        );
      } else {
        await _utentiService.createUtente(
          email: email,
          password: password,
          ruolo: _ruolo,
          docenteId: docenteId,
          studenteId: studenteId,
        );
      }

      if (!mounted) {
        return;
      }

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
    final titolo = _isModifica ? 'Modifica utente' : 'Nuovo utente';

    return Scaffold(
      appBar: AppBar(title: Text(titolo)),
      body: FutureBuilder<void>(
        future: _futureDatiCollegabili,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Errore nel caricamento dati: ${snapshot.error}'),
            );
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email),
                  ),
                  validator: (value) {
                    final testo = value?.trim() ?? '';

                    if (testo.isEmpty) {
                      return 'Inserisci l email';
                    }

                    if (!testo.contains('@')) {
                      return 'Inserisci una email valida';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: _isModifica
                        ? 'Nuova password (lascia vuoto per non cambiarla)'
                        : 'Password',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.lock),
                  ),
                  validator: (value) {
                    final testo = value ?? '';

                    if (!_isModifica && testo.trim().isEmpty) {
                      return 'Inserisci la password';
                    }

                    if (testo.isNotEmpty && testo.length < 6) {
                      return 'La password deve avere almeno 6 caratteri';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  initialValue: _ruolo,
                  decoration: const InputDecoration(
                    labelText: 'Ruolo',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.security),
                  ),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Admin')),
                    DropdownMenuItem(value: 1, child: Text('Docente')),
                    DropdownMenuItem(value: 2, child: Text('Studente')),
                  ],
                  onChanged: _salvataggioInCorso
                      ? null
                      : (value) {
                          if (value == null) {
                            return;
                          }

                          setState(() {
                            _ruolo = value;

                            if (_ruolo != 1) {
                              _docenteIdSelezionato = null;
                            }

                            if (_ruolo != 2) {
                              _studenteIdSelezionato = null;
                            }
                          });
                        },
                ),
                if (_ruolo == 1) ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: _docenteIdSelezionato,
                    decoration: const InputDecoration(
                      labelText: 'Docente collegato',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.school),
                    ),
                    items: _docenti
                        .map(
                          (docente) => DropdownMenuItem<int>(
                            value: docente.id,
                            child: Text(docente.nomeCompleto),
                          ),
                        )
                        .toList(),
                    onChanged: _salvataggioInCorso
                        ? null
                        : (value) {
                            setState(() {
                              _docenteIdSelezionato = value;
                            });
                          },
                    validator: (value) {
                      if (value == null) {
                        return 'Seleziona un docente';
                      }

                      return null;
                    },
                  ),
                ],
                if (_ruolo == 2) ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: _studenteIdSelezionato,
                    decoration: const InputDecoration(
                      labelText: 'Studente collegato',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: _studenti
                        .map(
                          (studente) => DropdownMenuItem<int>(
                            value: studente.id,
                            child: Text(studente.nomeCompleto),
                          ),
                        )
                        .toList(),
                    onChanged: _salvataggioInCorso
                        ? null
                        : (value) {
                            setState(() {
                              _studenteIdSelezionato = value;
                            });
                          },
                    validator: (value) {
                      if (value == null) {
                        return 'Seleziona uno studente';
                      }

                      return null;
                    },
                  ),
                ],
                if (_isModifica) ...[
                  const SizedBox(height: 16),
                  SwitchListTile(
                    value: _attivo,
                    onChanged: _salvataggioInCorso
                        ? null
                        : (value) {
                            setState(() {
                              _attivo = value;
                            });
                          },
                    title: const Text('Utente attivo'),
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
          );
        },
      ),
    );
  }
}
