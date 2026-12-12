import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_tokens.dart';
import '../../compte/application/compte_providers.dart';
import '../../depenses/application/depenses_provider.dart';
import '../../reglages/application/preferences_pro_provider.dart';
import '../../stock/application/stock_providers.dart';
import '../domain/carte_bilan.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Écran « Carte bilan » (étape 23, V13) : aperçu de la carte
/// signature bleu nuit du mois, partage en image via
/// RepaintBoundary (XFile bytes), repli texte si échec ou web.
class CarteBilanPage extends ConsumerStatefulWidget {
  const CarteBilanPage({super.key});

  @override
  ConsumerState<CarteBilanPage> createState() => _CarteBilanPageState();
}

class _CarteBilanPageState extends ConsumerState<CarteBilanPage> {
  final _cleCarte = GlobalKey();
  bool _partageEnCours = false;

  Future<void> _partagerImage(ContenuCarteBilan contenu) async {
    if (_partageEnCours) return;
    setState(() => _partageEnCours = true);
    try {
      final contexte = _cleCarte.currentContext;
      if (contexte == null) throw StateError('Carte non rendue');
      final frontiere = contexte.findRenderObject()! as RenderRepaintBoundary;
      final image = await frontiere.toImage(pixelRatio: 3);
      final octets = await image.toByteData(format: ui.ImageByteFormat.png);
      if (octets == null) throw StateError('Image illisible');
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              octets.buffer.asUint8List(),
              name: 'bilan_stockfripe.png',
              mimeType: 'image/png',
            ),
          ],
          subject: 'Mon bilan StockFripe — ${contenu.titre}',
          text: contenu.textePartage,
        ),
      );
    } catch (_) {
      // Repli texte (web ou partage d'image indisponible).
      await _partagerTexte(contenu);
    } finally {
      if (mounted) setState(() => _partageEnCours = false);
    }
  }

  Future<void> _partagerTexte(ContenuCarteBilan contenu) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: contenu.textePartage,
          subject: 'Mon bilan StockFripe — ${contenu.titre}',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Carte bilan'),
          content: SingleChildScrollView(
            child: SelectableText(contenu.textePartage),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: contenu.textePartage),
                );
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
    final ventes = ref.watch(ventesProvider).value ?? const [];
    final depenses = ref.watch(depensesProvider).value ?? const [];
    final contenu = calculerCarteBilan(
      ventes: ventes,
      depenses: depenses,
      maintenant: DateTime.now(),
      objectifMensuel: ref.watch(objectifMensuelProvider),
      nomBoutique: ref.watch(nomBoutiqueProvider),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Carte bilan du mois')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            const Text(
              'Aperçu de la carte à partager : seuls les agrégats du '
              'mois y figurent, aucune donnée d’article.',
            ),
            const SizedBox(height: AppTokens.espaceM),
            RepaintBoundary(
              key: _cleCarte,
              child: _CarteBilanVisuelle(contenu: contenu),
            ),
            const SizedBox(height: AppTokens.espaceL),
            FilledButton.icon(
              key: const Key('carte_bilan_partager_image'),
              onPressed: _partageEnCours ? null : () => _partagerImage(contenu),
              icon: const Icon(Icons.image_outlined),
              label: const Text('Partager en image'),
            ),
            const SizedBox(height: AppTokens.espaceS),
            OutlinedButton.icon(
              key: const Key('carte_bilan_partager_texte'),
              onPressed: () => _partagerTexte(contenu),
              icon: const Icon(Icons.text_snippet_outlined),
              label: const Text('Partager en texte'),
            ),
          ],
        ),
      ),
    );
  }
}

/// La carte signature bleu nuit rendue en image.
class _CarteBilanVisuelle extends StatelessWidget {
  const _CarteBilanVisuelle({required this.contenu});

  final ContenuCarteBilan contenu;

  @override
  Widget build(BuildContext context) {
    const blanc = Colors.white;
    final blancDoux = Colors.white.withValues(alpha: 0.78);
    Widget indicateur(String libelle, String valeur, {Key? cle}) {
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(libelle, style: TextStyle(color: blancDoux, fontSize: 12)),
            const SizedBox(height: 2),
            Text(
              valeur,
              key: cle,
              style: const TextStyle(
                color: blanc,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      key: const Key('carte_bilan_visuelle'),
      decoration: const BoxDecoration(
        gradient: AppTokens.degradeSignature,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.sell_outlined, color: AppTokens.cyanElectrique),
              const SizedBox(width: AppTokens.espaceS),
              const Text(
                'StockFripe',
                style: TextStyle(
                  color: blanc,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                contenu.titre,
                style: TextStyle(color: blancDoux, fontSize: 13),
              ),
            ],
          ),
          if (contenu.nomBoutique.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              contenu.nomBoutique.trim(),
              style: TextStyle(color: blancDoux, fontSize: 13),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'Bénéfice net réel du mois',
            style: TextStyle(color: blancDoux, fontSize: 13),
          ),
          Text(
            _formatEuros.format(contenu.beneficeNetReel),
            key: const Key('carte_bilan_net_reel'),
            style: const TextStyle(
              color: blanc,
              fontSize: 40,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              indicateur(
                'Chiffre d’affaires',
                _formatEuros.format(contenu.chiffreAffaires),
                cle: const Key('carte_bilan_ca'),
              ),
              indicateur(
                'Ventes',
                '${contenu.nombreVentes}',
                cle: const Key('carte_bilan_ventes'),
              ),
              indicateur('Dépenses', _formatEuros.format(contenu.depensesMois)),
            ],
          ),
          if (contenu.meilleurePlateforme != null) ...[
            const SizedBox(height: 20),
            Text(
              'Meilleure plateforme : ${contenu.meilleurePlateforme} '
              '(${_formatEuros.format(contenu.beneficeMeilleurePlateforme)})',
              key: const Key('carte_bilan_plateforme'),
              style: const TextStyle(color: blanc, fontSize: 14),
            ),
          ],
          if (contenu.objectifMensuel > 0) ...[
            const SizedBox(height: 16),
            Text(
              'Objectif du mois : '
              '${_formatEuros.format(contenu.beneficeVentes)} / '
              '${_formatEuros.format(contenu.objectifMensuel)} '
              '(${((contenu.progressionObjectif ?? 0) * 100).round()} %)',
              key: const Key('carte_bilan_objectif'),
              style: TextStyle(color: blancDoux, fontSize: 13),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (contenu.progressionObjectif ?? 0).clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                valueColor: const AlwaysStoppedAnimation(
                  AppTokens.cyanElectrique,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
