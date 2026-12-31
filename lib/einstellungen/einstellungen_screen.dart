import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/sound_effects.dart';
import '../dev/dev_controller.dart';
import '../dev/dev_screen.dart';
import '../save/widgets/save_transfer_card.dart';
import '../ui/holz.dart';
import '../ui/palette.dart';
import '../ui/schild_leiste.dart';
import 'einstellungen.dart';
import '../ui/umgebung.dart';

/// **Die Einstellungen** (13.11.2026): Lautstärke und die Seite der
/// Fähigkeiten im Kampf. Geöffnet über das Zahnrad auf der Startseite
/// und mitten im Kampf (23.12.2026, `LaufZahnrad`).
class EinstellungenScreen extends ConsumerWidget {
  const EinstellungenScreen({this.imLauf = false, super.key});

  /// Ob darunter ein Lauf wartet. Dann fehlt der Entwicklermodus: Dort
  /// liesse sich der Spielstand wechseln, und der Lauf buchte am Ende in
  /// den falschen.
  final bool imLauf;

  static const Key lautstaerkeKey = ValueKey<String>('einstellung-laut');
  static const Key linksKey = ValueKey<String>('einstellung-links');
  static const Key rechtsKey = ValueKey<String>('einstellung-rechts');
  static const Key entwicklerKey = ValueKey<String>('einstellung-entwickler');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(einstellungenProvider);
    final steuer = ref.read(einstellungenProvider.notifier);

    return Umgebung(
      ort: Ort.halle,
      child: Scaffold(
        appBar: SchildLeiste(titel: 'Einstellungen'),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                children: <Widget>[
                  HolzKarte(
                    child: Row(
                      children: <Widget>[
                        Icon(
                          e.lautstaerke <= 0
                              ? Icons.volume_off
                              : Icons.volume_down,
                          color: Palette.textDim,
                          semanticLabel: 'leise',
                        ),
                        Expanded(
                          child: Slider(
                            key: lautstaerkeKey,
                            value: e.lautstaerke,
                            divisions: 10,
                            label: '${(e.lautstaerke * 100).round()} %',
                            semanticFormatterCallback: (v) =>
                                'Lautstärke ${(v * 100).round()} Prozent',
                            onChanged: steuer.setzeLautstaerke,
                            // Probe: einmal hören, wie laut es jetzt ist.
                            onChangeEnd: (_) => ref
                                .read(soundPlayerProvider)
                                .play(SoundEffect.ton3),
                          ),
                        ),
                        SizedBox(
                          width: 44,
                          child: Text(
                            '${(e.lautstaerke * 100).round()} %',
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Palette.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  HolzKarte(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const _Kopf(
                          icon: Icons.auto_awesome,
                          text: 'Fähigkeiten im Kampf',
                        ),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _Seite(
                                key: linksKey,
                                icon: Icons.west,
                                text: 'Links',
                                gewaehlt: e.faehigkeitenLinks,
                                onTap: () =>
                                    steuer.setzeFaehigkeitenLinks(true),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _Seite(
                                key: rechtsKey,
                                icon: Icons.east,
                                text: 'Rechts',
                                gewaehlt: !e.faehigkeitenLinks,
                                onTap: () =>
                                    steuer.setzeFaehigkeitenLinks(false),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Den Stand als Text sichern (ADR-0054) — seit dem
                  // 27.12.2026 hier statt im Charakter; nicht mitten im
                  // Kampf, sonst tauschte ein Einfügen den Stand unter dem
                  // laufenden Lauf aus.
                  if (!imLauf) ...<Widget>[
                    const SizedBox(height: 16),
                    const SaveTransferCard(),
                  ],
                  if (devModeAvailable && !imLauf) ...<Widget>[
                    const SizedBox(height: 16),
                    const _Entwicklermodus(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Der Weg in den Entwicklermodus — **nur, wo es ihn gibt**
/// (`devModeAvailable`): im Debug-Build und in der Entwicklerfassung
/// (ADR-0038). Die Store-Fassung kennt ihn nicht.
class _Entwicklermodus extends ConsumerWidget {
  const _Entwicklermodus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HolzKarte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _Kopf(icon: Icons.science_outlined, text: 'Entwicklermodus'),
          OutlinedButton.icon(
            key: EinstellungenScreen.entwicklerKey,
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const DevScreen())),
            icon: const Icon(Icons.science_outlined, color: Palette.accent),
            label: Text(
              ref.watch(activeSlotProvider).label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Palette.text),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ],
      ),
    );
  }
}

class _Kopf extends StatelessWidget {
  const _Kopf({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: Palette.accent),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Palette.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Eine Seite zum Wählen; die gewählte ist golden umrandet.
class _Seite extends StatelessWidget {
  const _Seite({
    required this.icon,
    required this.text,
    required this.gewaehlt,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String text;
  final bool gewaehlt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: gewaehlt,
      button: true,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: gewaehlt ? Palette.accent : Palette.textDim),
        label: Text(
          text,
          style: TextStyle(
            fontWeight: gewaehlt ? FontWeight.bold : FontWeight.normal,
            color: gewaehlt ? Palette.text : Palette.textDim,
          ),
        ),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(
            color: gewaehlt ? Palette.accent : Palette.muted,
            width: gewaehlt ? 2 : 1,
          ),
        ),
      ),
    );
  }
}
