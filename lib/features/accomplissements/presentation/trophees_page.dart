import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../compte/application/compte_providers.dart';
import '../../stock/application/stock_providers.dart';
import '../application/accomplissements_providers.dart';
import '../domain/recap_hebdo.dart';
import '../domain/trophees.dart';

IconData _iconeTrophee(String code) => switch (code) {
  'article' => Icons.inventory_2_outlined,
  'vente' => Icons.sell_outlined,
  'benefice' => Icons.trending_up,
  'lot' => Icons.layers_outlined,
  'brocante' => Icons.storefront_outlined,
  'objectif' => Icons.flag_outlined,
  'calendrier' => Icons.calendar_month_outlined,
  'soldes' => Icons.local_offer_outlined,
  'inventaire' => Icons.fact_check_outlined,
  _ => Icons.emoji_events_outlined,
};

/// Médaille signature (CustomPaint original) : rubans bleu nuit /
/// cyan et disque doré quand le trophée est débloqué, grisée sinon.
class _Medaille extends StatelessWidget {
  const _Medaille({required this.debloque, required this.icone});

  final bool debloque;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 56,
      height: 64,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          CustomPaint(
            size: const Size(56, 64),
            painter: _PeintreMedaille(
              debloque: debloque,
              couleurRubans: debloque
                  ? AppTokens.emeraude
                  : theme.colorScheme.surfaceContainerHighest,
              couleurDisque: debloque
                  ? AppTokens.dorePremium
                  : theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Icon(
              debloque ? icone : Icons.lock_outline,
              size: 22,
              color: debloque
                  ? AppTokens.nuitProfonde
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PeintreMedaille extends CustomPainter {
  const _PeintreMedaille({
    required this.debloque,
    required this.couleurRubans,
    required this.couleurDisque,
  });

  final bool debloque;
  final Color couleurRubans;
  final Color couleurDisque;

  @override
  void paint(Canvas canvas, Size size) {
    final ruban = Paint()..color = couleurRubans;
    // Deux rubans qui descendent derrière le disque.
    final gauche = Path()
      ..moveTo(size.width * 0.32, size.height * 0.45)
      ..lineTo(size.width * 0.48, size.height * 0.45)
      ..lineTo(size.width * 0.40, size.height)
      ..lineTo(size.width * 0.28, size.height * 0.88)
      ..lineTo(size.width * 0.18, size.height)
      ..close();
    final droit = Path()
      ..moveTo(size.width * 0.52, size.height * 0.45)
      ..lineTo(size.width * 0.68, size.height * 0.45)
      ..lineTo(size.width * 0.82, size.height)
      ..lineTo(size.width * 0.72, size.height * 0.88)
      ..lineTo(size.width * 0.60, size.height)
      ..close();
    canvas
      ..drawPath(gauche, ruban)
      ..drawPath(
        droit,
        Paint()
          ..color = debloque
              ? AppTokens.cyanElectrique
              : couleurRubans.withValues(alpha: 0.7),
      );
    // Disque de la médaille + anneau intérieur.
    final centre = Offset(size.width / 2, size.height * 0.38);
    canvas
      ..drawCircle(centre, size.width * 0.34, Paint()..color = couleurDisque)
      ..drawCircle(
        centre,
        size.width * 0.27,
        Paint()
          ..color = debloque
              ? Colors.white.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_PeintreMedaille ancien) =>
      ancien.debloque != debloque ||
      ancien.couleurRubans != couleurRubans ||
      ancien.couleurDisque != couleurDisque;
}

/// Écran « Mes trophées » (étape 28, V18) : badges débloqués par
/// les jalons réels, progression vers le prochain, récap de la
/// semaine partageable. Calculé depuis les données, rien de stocké.
class TropheesPage extends ConsumerWidget {
  const TropheesPage({super.key});

  Future<void> _partagerRecap(BuildContext context, WidgetRef ref) async {
    final texte = texteRecapHebdo(
      ventes: ref.read(ventesProvider).value ?? const [],
      trophees: ref.read(tropheesProvider),
      maintenant: DateTime.now(),
      nomBoutique: ref.read(nomBoutiqueProvider),
    );
    try {
      await SharePlus.instance.share(
        ShareParams(text: texte, subject: 'Ma semaine StockFripe'),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: texte));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Récap copié dans le presse-papiers.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final trophees = ref.watch(tropheesProvider);
    final debloques = tropheesDebloques(trophees);
    final prochain = prochainTrophee(trophees);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/compte'),
        ),
        title: const TitreMarque('Mes trophées'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            CarteHero(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vos accomplissements',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppTokens.creme.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppTokens.espaceXs),
                  Text(
                    '${debloques.length} / ${trophees.length} trophées',
                    key: const Key('trophees_total'),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: AppTokens.limeAccent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: AppTokens.espaceXs),
                  Text(
                    prochain == null
                        ? 'Tout est débloqué : chapeau, champion !'
                        : 'Prochain objectif : ${prochain.titre} '
                              '(${prochain.libelleProgression}).',
                    key: const Key('trophees_prochain'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTokens.creme.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            FilledButton.icon(
              key: const Key('trophees_partager_recap'),
              onPressed: () => _partagerRecap(context, ref),
              icon: const Icon(Icons.share_outlined),
              label: const Text('Partager mon récap de la semaine'),
            ),
            const SizedBox(height: AppTokens.espaceL),
            for (var i = 0; i < trophees.length; i++) ...[
              ApparitionDouce(
                index: i,
                child: Card(
                  key: Key('trophee_${trophees[i].id}'),
                  child: ListTile(
                    leading: _Medaille(
                      debloque: trophees[i].debloque,
                      icone: _iconeTrophee(trophees[i].icone),
                    ),
                    title: Text(trophees[i].titre),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(trophees[i].description),
                        const SizedBox(height: AppTokens.espaceXs),
                        if (trophees[i].debloque)
                          Text(
                            'Débloqué 🏆',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppTokens.vertSucces,
                              fontWeight: FontWeight.w800,
                            ),
                          )
                        else ...[
                          LinearProgressIndicator(
                            value: trophees[i].progression,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          const SizedBox(height: AppTokens.espaceXs),
                          Text(trophees[i].libelleProgression),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.espaceS),
            ],
          ],
        ),
      ),
    );
  }
}
