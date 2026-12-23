import 'package:flutter/material.dart';

/// Die Knopfzeile unter beiden Blättern am Ende eines Laufs: links klein
/// das Haus zur Startseite, daneben der eine große Knopf (Frederik,
/// 23.12.2026: keine Wahl zwischen zwei gleich gemeinten Wörtern).
class LaufKnopfZeile extends StatelessWidget {
  const LaufKnopfZeile({required this.onStart, required this.haupt, super.key});

  final VoidCallback onStart;

  /// Der große Knopf, füllt den Rest der Zeile.
  final Widget haupt;

  /// Woran Tests den Weg zur Startseite finden.
  static const Key startKey = ValueKey<String>('lauf-startseite');

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        IconButton(
          key: startKey,
          tooltip: 'Zur Startseite',
          onPressed: onStart,
          icon: const Icon(Icons.home_rounded, size: 26),
        ),
        const SizedBox(width: 10),
        Expanded(child: haupt),
      ],
    );
  }
}
