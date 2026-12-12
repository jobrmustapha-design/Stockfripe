import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_tokens.dart';
import '../../compte/application/compte_providers.dart';
import '../../depenses/application/depenses_provider.dart';
import '../../stock/application/stock_providers.dart';
import '../application/rapport_pdf.dart';
import '../domain/rapport_mensuel.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Écran « Rapport mensuel PDF » (étape 23, V13) : synthèse du
/// mois, partage du PDF généré localement (téléchargement selon la
/// plateforme via la feuille de partage), repli texte du rapport
/// existant si le partage de fichier échoue.
class RapportPdfPage extends ConsumerStatefulWidget {
  const RapportPdfPage({super.key});

  @override
  ConsumerState<RapportPdfPage> createState() => _RapportPdfPageState();
}

class _RapportPdfPageState extends ConsumerState<RapportPdfPage> {
  bool _generationEnCours = false;

  String _texteRapport(DonneesRapportMensuel rapport) {
    final lignes = <String>[
      'StockFripe — rapport de ${rapport.titre}'
          '${rapport.nomBoutique.trim().isEmpty ? '' : ' · ${rapport.nomBoutique.trim()}'}',
      'Ventes : ${rapport.nombreVentes}',
      'Chiffre d’affaires : ${_formatEuros.format(rapport.chiffreAffaires)}',
      'Bénéfice des ventes : '
          '${_formatEuros.format(rapport.beneficeVentes)}',
      'Dépenses annexes : −${_formatEuros.format(rapport.totalDepenses)}',
      'Bénéfice net réel : ${_formatEuros.format(rapport.beneficeNetReel)}',
      '',
      DonneesRapportMensuel.mentionDac7,
    ];
    return lignes.join('\n');
  }

  Future<void> _partagerPdf(DonneesRapportMensuel rapport) async {
    if (_generationEnCours) return;
    setState(() => _generationEnCours = true);
    try {
      final octets = await genererRapportPdf(rapport);
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              octets,
              name: rapport.nomFichierPdf,
              mimeType: 'application/pdf',
            ),
          ],
          subject: 'Rapport mensuel StockFripe — ${rapport.titre}',
        ),
      );
    } catch (_) {
      await _partagerTexte(rapport);
    } finally {
      if (mounted) setState(() => _generationEnCours = false);
    }
  }

  Future<void> _partagerTexte(DonneesRapportMensuel rapport) async {
    final texte = _texteRapport(rapport);
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: texte,
          subject: 'Rapport mensuel StockFripe — ${rapport.titre}',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Rapport mensuel'),
          content: SingleChildScrollView(child: SelectableText(texte)),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: texte));
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Copier'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ventes = ref.watch(ventesProvider).value ?? const [];
    final depenses = ref.watch(depensesProvider).value ?? const [];
    final rapport = calculerRapportMensuel(
      ventes: ventes,
      depenses: depenses,
      maintenant: DateTime.now(),
      nomBoutique: ref.watch(nomBoutiqueProvider),
    );
    Widget ligne(String libelle, String valeur, {Key? cle, bool gras = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(libelle),
            Text(
              valeur,
              key: cle,
              style: gras
                  ? theme.textTheme.titleSmall
                  : theme.textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Rapport mensuel PDF')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            Text(
              'Rapport de ${rapport.titre}',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppTokens.espaceS),
            const Text(
              'PDF généré localement : synthèse du mois, ventes '
              'listées, dépenses, bénéfice net réel et compteurs '
              'DAC7 indicatifs.',
            ),
            const SizedBox(height: AppTokens.espaceM),
            Card(
              key: const Key('rapport_pdf_synthese'),
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.espaceM),
                child: Column(
                  children: [
                    ligne('Ventes', '${rapport.nombreVentes}'),
                    ligne(
                      'Chiffre d’affaires',
                      _formatEuros.format(rapport.chiffreAffaires),
                    ),
                    ligne(
                      'Panier moyen',
                      _formatEuros.format(rapport.panierMoyen),
                    ),
                    ligne(
                      'Bénéfice des ventes',
                      _formatEuros.format(rapport.beneficeVentes),
                    ),
                    ligne(
                      'Dépenses annexes',
                      '−${_formatEuros.format(rapport.totalDepenses)}',
                    ),
                    const Divider(),
                    ligne(
                      'Bénéfice net réel',
                      _formatEuros.format(rapport.beneficeNetReel),
                      cle: const Key('rapport_pdf_net_reel'),
                      gras: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text(
              DonneesRapportMensuel.mentionDac7,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppTokens.espaceL),
            FilledButton.icon(
              key: const Key('rapport_pdf_partager'),
              onPressed: _generationEnCours
                  ? null
                  : () => _partagerPdf(rapport),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('Partager le rapport PDF'),
            ),
            const SizedBox(height: AppTokens.espaceS),
            OutlinedButton.icon(
              key: const Key('rapport_pdf_partager_texte'),
              onPressed: () => _partagerTexte(rapport),
              icon: const Icon(Icons.text_snippet_outlined),
              label: const Text('Partager en texte'),
            ),
          ],
        ),
      ),
    );
  }
}
