import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/data/database.dart';
import '../../../core/data/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../plateformes/application/plateformes_provider.dart';
import '../../promotions/application/promotions_providers.dart';
import '../../promotions/domain/campagnes_soldes.dart';
import '../../plateformes/presentation/badge_plateforme.dart';
import '../../stock/domain/code_inventaire.dart';
import '../../stock/presentation/photo_article_widget.dart';
import '../domain/generateur_annonce.dart';

/// Écran « Créer l'annonce » (étape 15, V6) : génère titre,
/// description et hashtags depuis la fiche article, à copier ou
/// partager. Rien n'est publié automatiquement : l'utilisateur colle
/// le texte sur la plateforme de son choix.
class AnnoncePage extends ConsumerStatefulWidget {
  const AnnoncePage({super.key, required this.articleId});

  final int articleId;

  @override
  ConsumerState<AnnoncePage> createState() => _AnnoncePageState();
}

class _AnnoncePageState extends ConsumerState<AnnoncePage> {
  Article? _article;
  EtatArticle _etat = EtatArticle.tresBonEtat;
  TonAnnonce _ton = TonAnnonce.vendeur;
  String? _plateforme;
  bool _envoiPossible = true;
  bool _mainPropre = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final article = await ref
        .read(baseDeDonneesProvider)
        .articleParId(widget.articleId);
    if (!mounted) return;
    setState(() {
      _article = article;
      _plateforme = article.plateforme.isEmpty ? null : article.plateforme;
    });
  }

  Future<void> _copier(String texte, String message) async {
    await Clipboard.setData(ClipboardData(text: texte));
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _partager(AnnonceGeneree annonce) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: annonce.texteComplet, subject: annonce.titre),
      );
    } catch (_) {
      await _copier(
        annonce.texteComplet,
        'Annonce copiée (partage indisponible).',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final article = _article;
    if (article == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Créer l’annonce')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final actives = ref.watch(plateformesActivesProvider);
    final plateforme =
        _plateforme ??
        (actives.isNotEmpty ? actives.first.nom : 'Autre / en main propre');
    // Campagne soldes active (V17) : l'annonce affiche le prix
    // promo avec la mention soldes et la date de fin.
    final campagne = article.prixVenteVise == null
        ? null
        : campagnePourArticle(
            ref.watch(campagnesSoldesProvider),
            article.id,
            DateTime.now(),
          );
    final annonce = genererAnnonce(
      nom: article.nom,
      categorie: article.categorie,
      plateforme: plateforme,
      etat: _etat,
      ton: _ton,
      prixVise: article.prixVenteVise,
      envoiPossible: _envoiPossible,
      remiseMainPropre: _mainPropre,
      prixPromo: campagne == null
          ? null
          : prixPromo(article.prixVenteVise!, campagne.pourcentage),
      pourcentagePromo: campagne?.pourcentage,
      nomCampagne: campagne?.nom,
      dateFinPromo: campagne?.dateFin,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/stock'),
        ),
        title: const Text('Créer l’annonce'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            Row(
              children: [
                PhotoArticle(photoPath: article.photoPath, taille: 56),
                const SizedBox(width: AppTokens.espaceM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(article.nom, style: theme.textTheme.titleSmall),
                      Text(
                        '${codeInventaire(article.id)} · ${article.categorie}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (campagne != null) ...[
              const SizedBox(height: AppTokens.espaceM),
              Chip(
                key: const Key('annonce_promo'),
                avatar: const Icon(Icons.local_offer_outlined, size: 18),
                label: Text(
                  'Soldes « ${campagne.nom} » : '
                  '-${campagne.pourcentage} % appliqués au prix '
                  'de l’annonce',
                ),
              ),
            ],
            const SizedBox(height: AppTokens.espaceL),
            SelecteurPlateforme(
              key: const Key('annonce_plateforme'),
              label: 'Plateforme cible',
              valeur: plateforme,
              onSelected: (v) => setState(() => _plateforme = v),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text('État de l’article', style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppTokens.espaceS),
            Wrap(
              spacing: AppTokens.espaceS,
              runSpacing: AppTokens.espaceS,
              children: [
                for (final e in EtatArticle.values)
                  ChoiceChip(
                    key: Key('annonce_etat_${e.name}'),
                    label: Text(e.libelle),
                    selected: _etat == e,
                    onSelected: (_) => setState(() => _etat = e),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text('Ton de l’annonce', style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppTokens.espaceS),
            SegmentedButton<TonAnnonce>(
              key: const Key('annonce_ton'),
              segments: [
                for (final t in TonAnnonce.values)
                  ButtonSegment(value: t, label: Text(t.libelle)),
              ],
              selected: {_ton},
              onSelectionChanged: (choix) => setState(() => _ton = choix.first),
            ),
            SwitchListTile(
              key: const Key('annonce_envoi'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Envoi possible'),
              value: _envoiPossible,
              onChanged: (v) => setState(() => _envoiPossible = v),
            ),
            SwitchListTile(
              key: const Key('annonce_main_propre'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Remise en main propre'),
              value: _mainPropre,
              onChanged: (v) => setState(() => _mainPropre = v),
            ),
            const SizedBox(height: AppTokens.espaceM),
            _CarteTexte(
              titre:
                  'Titre (${annonce.titre.length}/'
                  '${longueurTitreMax(plateforme)} caractères)',
              texte: annonce.titre,
              cleTexte: const Key('annonce_titre'),
            ),
            const SizedBox(height: AppTokens.espaceS),
            _CarteTexte(
              titre: 'Description',
              texte: annonce.description,
              cleTexte: const Key('annonce_description'),
            ),
            const SizedBox(height: AppTokens.espaceS),
            _CarteTexte(
              titre: 'Hashtags',
              texte: annonce.ligneHashtags,
              cleTexte: const Key('annonce_hashtags'),
            ),
            const SizedBox(height: AppTokens.espaceL),
            Wrap(
              spacing: AppTokens.espaceS,
              runSpacing: AppTokens.espaceS,
              children: [
                OutlinedButton.icon(
                  key: const Key('annonce_copier_titre'),
                  onPressed: () => _copier(annonce.titre, 'Titre copié.'),
                  icon: const Icon(Icons.title_outlined),
                  label: const Text('Copier le titre'),
                ),
                OutlinedButton.icon(
                  key: const Key('annonce_copier_description'),
                  onPressed: () =>
                      _copier(annonce.description, 'Description copiée.'),
                  icon: const Icon(Icons.description_outlined),
                  label: const Text('Copier la description'),
                ),
                OutlinedButton.icon(
                  key: const Key('annonce_tout_copier'),
                  onPressed: () =>
                      _copier(annonce.texteComplet, 'Annonce copiée.'),
                  icon: const Icon(Icons.copy_all_outlined),
                  label: const Text('Tout copier'),
                ),
                FilledButton.icon(
                  key: const Key('annonce_partager'),
                  onPressed: () => _partager(annonce),
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Partager'),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceM),
            Text(
              'Texte généré localement depuis votre fiche : relisez-le '
              'avant publication et ajustez l’état si besoin. '
              'StockFripe ne publie rien à votre place.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _CarteTexte extends StatelessWidget {
  const _CarteTexte({
    required this.titre,
    required this.texte,
    required this.cleTexte,
  });

  final String titre;
  final String texte;
  final Key cleTexte;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.espaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titre,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppTokens.espaceS),
            SelectableText(texte, key: cleTexte),
          ],
        ),
      ),
    );
  }
}
