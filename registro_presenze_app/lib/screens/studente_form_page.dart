import 'package:flutter/material.dart';

import '../models/classe.dart';
import '../models/corso.dart';
import '../models/studente.dart';
import '../services/classi_service.dart';
import '../services/corsi_service.dart';
import '../services/studenti_service.dart';

class StudenteFormPage extends StatefulWidget {
  const StudenteFormPage({super.key, this.studente, this.classeId});

  final Studente? studente;
  final int? classeId;

  @override
  State<StudenteFormPage> createState() => _StudenteFormPageState();
}

class _StudenteFormPageState extends State<StudenteFormPage> {
  final _formKey = GlobalKey<FormState>();

  final StudentiService _studentiService = StudentiService();
  final CorsiService _corsiService = CorsiService();
  final ClassiService _classiService = ClassiService();

  late Future<List<Corso>> _futureCorsi;
  late Future<List<Classe>> _futureClassi;

  int? _corsoIdSelezionato;
  int? _classeIdSelezionata;
  int? _classeIdOriginale;
  bool _caricamentoClasseAttiva = false;
  bool _salvataggioInCorso = false;

  late final TextEditingController _nomeController;
  late final TextEditingController _cognomeController;
  late final TextEditingController _emailController;
  late final TextEditingController _telefonoController;
  late final TextEditingController _matricolaController;
  late final TextEditingController _codiceFiscaleController;
  late final TextEditingController _dataNascitaController;

  bool get _isEdit => widget.studente != null;

  @override
  void initState() {
    super.initState();

    final studente = widget.studente;

    _nomeController = TextEditingController(text: studente?.nome ?? '');
    _cognomeController = TextEditingController(text: studente?.cognome ?? '');
    _emailController = TextEditingController(text: studente?.email ?? '');
    _telefonoController = TextEditingController(text: studente?.telefono ?? '');
    _matricolaController = TextEditingController(
      text: studente?.matricola ?? '',
    );
    _codiceFiscaleController = TextEditingController(
      text: studente?.codiceFiscale ?? '',
    );
    _dataNascitaController = TextEditingController(
      text: _formatData(studente?.dataNascita),
    );

    _futureCorsi = _corsiService.getCorsi();
    _futureClassi = _classiService.getClassi();
    _classeIdSelezionata = widget.classeId;

    if (studente != null && widget.classeId == null) {
      _caricaClasseAttiva(studente.id);
    }
  }

  Future<void> _caricaClasseAttiva(int studenteId) async {
    setState(() {
      _caricamentoClasseAttiva = true;
    });

    try {
      final classe = await _studentiService.getClasseAttivaStudente(studenteId);

      if (!mounted) {
        return;
      }

      setState(() {
        _classeIdOriginale = classe?.id;
        _classeIdSelezionata = classe?.id;
        _corsoIdSelezionato = classe?.corsoId;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Errore caricamento classe dello studente: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _caricamentoClasseAttiva = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _cognomeController.dispose();
    _emailController.dispose();
    _telefonoController.dispose();
    _matricolaController.dispose();
    _codiceFiscaleController.dispose();
    _dataNascitaController.dispose();
    super.dispose();
  }

  String _formatData(DateTime? data) {
    if (data == null) {
      return '';
    }

    return '${data.year.toString().padLeft(4, '0')}-'
        '${data.month.toString().padLeft(2, '0')}-'
        '${data.day.toString().padLeft(2, '0')}';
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

    final classeIdDaUsare = widget.classeId ?? _classeIdSelezionata;

    if (classeIdDaUsare == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleziona una classe.')),
      );
      return;
    }

    final studente = widget.studente;

    setState(() {
      _salvataggioInCorso = true;
    });

    try {
      if (studente == null) {
        await _studentiService.createStudenteInClasse(
          classeId: classeIdDaUsare,
          nome: _nomeController.text.trim(),
          cognome: _cognomeController.text.trim(),
          email: _emptyToNull(_emailController.text),
          telefono: _emptyToNull(_telefonoController.text),
          matricola: _emptyToNull(_matricolaController.text),
          codiceFiscale: _emptyToNull(_codiceFiscaleController.text),
          dataNascita: _emptyToNull(_dataNascitaController.text),
        );
      } else {
        await _studentiService.updateStudente(
          id: studente.id,
          nome: _nomeController.text.trim(),
          cognome: _cognomeController.text.trim(),
          email: _emptyToNull(_emailController.text),
          telefono: _emptyToNull(_telefonoController.text),
          matricola: _emptyToNull(_matricolaController.text),
          codiceFiscale: _emptyToNull(_codiceFiscaleController.text),
          dataNascita: _emptyToNull(_dataNascitaController.text),
        );

        if (classeIdDaUsare != _classeIdOriginale) {
          await _studentiService.cambiaClasseStudente(
            id: studente.id,
            classeId: classeIdDaUsare,
          );
        }
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            studente == null
                ? 'Studente creato correttamente.'
                : 'Studente salvato correttamente.',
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
        title: Text(_isEdit ? 'Modifica studente' : 'Nuovo studente'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.classeId == null) ...[
              if (_caricamentoClasseAttiva) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 12),
              ],
              FutureBuilder<List<Corso>>(
                future: _futureCorsi,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LinearProgressIndicator();
                  }

                  if (snapshot.hasError) {
                    return Text('Errore caricamento corsi: ${snapshot.error}');
                  }

                  final corsi = (snapshot.data ?? [])
                      .where(
                        (corso) =>
                            corso.attivo || corso.id == _corsoIdSelezionato,
                      )
                      .toList();

                  return DropdownButtonFormField<int>(
                    key: ValueKey('corso-$_corsoIdSelezionato'),
                    initialValue: _corsoIdSelezionato,
                    decoration: const InputDecoration(labelText: 'Corso'),
                    isExpanded: true,
                    items: corsi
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
                        _classeIdSelezionata = null;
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
              FutureBuilder<List<Classe>>(
                future: _futureClassi,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LinearProgressIndicator();
                  }

                  if (snapshot.hasError) {
                    return Text(
                      'Errore caricamento classi: ${snapshot.error}',
                    );
                  }

                  final classi = (snapshot.data ?? [])
                      .where(
                        (classe) =>
                            classe.corsoId == _corsoIdSelezionato &&
                            (classe.attiva ||
                                classe.id == _classeIdSelezionata),
                      )
                      .toList();

                  return DropdownButtonFormField<int>(
                    key: ValueKey(_corsoIdSelezionato),
                    initialValue: _classeIdSelezionata,
                    decoration: const InputDecoration(labelText: 'Classe'),
                    isExpanded: true,
                    items: classi
                        .map(
                          (classe) => DropdownMenuItem<int>(
                            value: classe.id,
                            child: Text(
                              '${classe.nome} - ${classe.annoFormativo}',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: _corsoIdSelezionato == null
                        ? null
                        : (value) {
                            setState(() {
                              _classeIdSelezionata = value;
                            });
                          },
                    validator: (value) {
                      if (value == null) {
                        return 'Seleziona una classe';
                      }

                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 12),
            ],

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
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _telefonoController,
              decoration: const InputDecoration(labelText: 'Telefono'),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _matricolaController,
              decoration: const InputDecoration(labelText: 'Matricola'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _codiceFiscaleController,
              decoration: const InputDecoration(labelText: 'Codice fiscale'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dataNascitaController,
              decoration: const InputDecoration(
                labelText: 'Data nascita',
                hintText: 'YYYY-MM-DD',
              ),
              keyboardType: TextInputType.datetime,
            ),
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
