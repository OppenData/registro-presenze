import 'package:flutter/material.dart';

class ReportRiga extends StatelessWidget {
  const ReportRiga({super.key, required this.label, required this.valore});

  final String label;
  final int valore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            valore.toString(),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
