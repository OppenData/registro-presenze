import 'package:flutter/material.dart';

import '../models/registro_lezione_studente.dart';

class RegistroStudenteCard extends StatelessWidget {
  const RegistroStudenteCard({
    super.key,
    required this.studente,
    required this.onTap,
    required this.onStatoChanged,
  });

  final RegistroLezioneStudente studente;
  final VoidCallback onTap;
  final ValueChanged<int> onStatoChanged;

  String _nomeStato(int stato) {
    switch (stato) {
      case 0:
        return 'Presente';
      case 1:
        return 'Assente';
      case 2:
        return 'Ritardo';
      case 3:
        return 'Uscita anticipata';
      case 4:
        return 'Giustificato';
      default:
        return 'Sconosciuto';
    }
  }

  Color _coloreStato(int stato) {
    switch (stato) {
      case 0:
        return Colors.green;
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.purple;
      case 4:
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statoCorrente = studente.stato ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        onTap: onTap,
        title: Text(
          studente.studenteNomeCompleto,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                studente.presenzaRegistrata
                    ? 'Presenza registrata'
                    : 'Presenza non ancora registrata',
              ),
              const SizedBox(height: 4),
              Text(
                _nomeStato(statoCorrente),
                style: TextStyle(
                  color: _coloreStato(statoCorrente),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        trailing: DropdownButton<int>(
          value: statoCorrente,
          items: const [
            DropdownMenuItem(value: 0, child: Text('Presente')),
            DropdownMenuItem(value: 1, child: Text('Assente')),
            DropdownMenuItem(value: 2, child: Text('Ritardo')),
            DropdownMenuItem(value: 3, child: Text('Uscita')),
            DropdownMenuItem(value: 4, child: Text('Giustificato')),
          ],
          onChanged: (value) {
            if (value == null) {
              return;
            }

            onStatoChanged(value);
          },
        ),
      ),
    );
  }
}
