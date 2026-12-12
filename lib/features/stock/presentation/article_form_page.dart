import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/database.dart';
import '../../../core/data/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../calcul/domain/calcul_marge.dart';
import '../../plateformes/presentation/badge_plateforme.dart';
import '../application/photo_stockage.dart';
import '../domain/anti_doublon.dart';
import '../domain/code_inventaire.dart';
import '../domain/photo_article.dart';
import '../../terrain/application/terrain_providers.dart';
import '../../terrain/domain/historique_prix.dart';
import '../../compte/application/articles_boutique_provider.dart';
import '../../compte/application/boutiques_provider.dart';
import '../../contacts/application/contacts_provider.dart';
import '../../contacts/domain/contacts.dart';
import '../../contacts/presentation/choix_contact.dart';
import '../../partage/application/partage_providers.dart';
import '../../partage/domain/journal_article.dart';
import 'estimation_prix_card.dart';
import 'photo_article_widget.dart';

final _formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');

/// Formulaire d'ajout ou de modification d'un article du stock.
class ArticleFormPage extends ConsumerStatefulWidget {
  const ArticleFormPage({super.key, this.articleId, this.prefill = const {}});

  /// Identifiant de l'article à modifier (null = nouvel article).
  final int? articleId;

  /// Valeurs préremplies (depuis le Calcul rapide) : prixAchat, prixVente,
  /// envoi, autres, plateforme.
  final Map<String, String> prefill;

  @override
  ConsumerState<ArticleFormPage> createState() => _ArticleFormPageState();
}

class _ArticleFormPageState extends ConsumerState<ArticleFormPage> {
  final _nom = TextEditingController();
  final _categorie = TextEditingController(text: 'Divers');
  final _lieuAchat = TextEditingController();
  final _prixAchat = TextEditingController();
  final _prixVenteVise = TextEditingController();
  final _fraisEnvoi = TextEditingController();
  final _autresFrais = TextEditingController();
  DateTime _dateAchat = DateTime.now();
  StatutArticle _statut = StatutArticle.enStock;
  String? _plateforme;

  /// Boutique rattachée (V15) : défaut boutique active à la création,
  /// rattachement existant en modification, null = sans boutique.
  String? _boutiqueId;

  /// Fournisseur lié (V16) : rattachement existant en modification,
  /// null = aucun (le lieu d'achat peut alors rapprocher un
  /// fournisseur du carnet dans les statistiques).
  String? _fournisseurId;
  String? _fournisseurInitial;
  bool _charge = false;

  /// Prix visé d'origine (édition) pour l'historique des prix (V11).
  double? _prixViseInitial;

  /// Plateforme et statut d'origine (édition) pour le journal de
  /// l'article (étape 23, V13).
  String? _plateformeInitiale;
  StatutArticle? _statutInitial;

  /// Photos courantes (jusqu'à 4, première = couverture) et photos
  /// d'origine, pour nettoyer les fichiers retirés après
  /// enregistrement seulement (étape 15, V6).
  List<String> _photos = [];
  List<String> _photosInitiales = [];

  @override
  void initState() {
    super.initState();
    // Préremplissage depuis le Calcul rapide.
    _prixAchat.text = widget.prefill['prixAchat'] ?? '';
    _prixVenteVise.text = widget.prefill['prixVente'] ?? '';
    _fraisEnvoi.text = widget.prefill['envoi'] ?? '';
    _autresFrais.text = widget.prefill['autres'] ?? '';
    _plateforme = widget.prefill['plateforme'];
    _boutiqueId = widget.articleId == null
        ? ref.read(boutiquesProvider).active.id
        : ref.read(articlesBoutiqueProvider)[widget.articleId];
    _fournisseurId = widget.articleId == null
        ? null
        : ref.read(liaisonsFournisseurProvider)[widget.articleId];
    _fournisseurInitial = _fournisseurId;
    // Estimation par historique (V12) : recalculée à la saisie du
    // nom et de la catégorie.
    _nom.addListener(() => setState(() {}));
    _categorie.addListener(() => setState(() {}));
    if (widget.articleId != null) _chargerArticle();
  }

  Future<void> _chargerArticle() async {
    final article = await ref
        .read(baseDeDonneesProvider)
        .articleParId(widget.articleId!);
    if (!mounted) return;
    setState(() {
      _nom.text = article.nom;
      _categorie.text = article.categorie;
      _lieuAchat.text = article.lieuAchat;
      _prixAchat.text = article.prixAchat
          .toStringAsFixed(2)
          .replaceAll('.', ',');
      _prixVenteVise.text = article.prixVenteVise == null
          ? ''
          : article.prixVenteVise!.toStringAsFixed(2).replaceAll('.', ',');
      _fraisEnvoi.text = article.fraisEnvoiEstime == 0
          ? ''
          : article.fraisEnvoiEstime.toStringAsFixed(2).replaceAll('.', ',');
      _autresFrais.text = article.autresFrais == 0
          ? ''
          : article.autresFrais.toStringAsFixed(2).replaceAll('.', ',');
      _dateAchat = article.dateAchat;
      _statut = StatutArticle.depuisCode(article.statut);
      _plateforme = article.plateforme.isEmpty ? null : article.plateforme;
      _prixViseInitial = article.prixVenteVise;
      _plateformeInitiale = _plateforme;
      _statutInitial = _statut;
      _photos = decoderPhotos(article.photoPath);
      _photosInitiales = List.of(_photos);
      _charge = true;
    });
  }

  @override
  void dispose() {
    for (final c in [
      _nom,
      _categorie,
      _lieuAchat,
      _prixAchat,
      _prixVenteVise,
      _fraisEnvoi,
      _autresFrais,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _choisirPhoto(ImageSource source) async {
    if (_photos.length >= nombrePhotosMax) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('4 photos maximum par article.')),
      );
      return;
    }
    try {
      final choisie = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 70,
      );
      if (choisie == null) return;
      final octets = await choisie.readAsBytes();
      final stockee = await enregistrerPhotoArticle(octets);
      if (!mounted || stockee == null) return;
      setState(() => _photos = ajouterPhoto(_photos, stockee));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo indisponible sur cet appareil.')),
      );
    }
  }

  void _supprimerPhoto(int index) {
    setState(() => _photos = retirerPhoto(_photos, index));
  }

  Future<void> _enregistrer() async {
    final nom = _nom.text.trim();
    final prixAchat = parseMontant(_prixAchat.text);
    if (nom.isEmpty || prixAchat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le nom et le prix d’achat sont obligatoires.'),
        ),
      );
      return;
    }
    final base = ref.read(baseDeDonneesProvider);
    // Anti-doublon (V8) : avertissement non bloquant à l'ajout si un
    // article actif très similaire existe déjà.
    if (widget.articleId == null) {
      final doublons = trouverDoublons(
        nom: nom,
        prixAchat: prixAchat,
        articles: await base.tousArticles(),
      );
      if (doublons.isNotEmpty && mounted) {
        final existant = doublons.first.article;
        final continuer = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            key: const Key('doublon_dialogue'),
            title: const Text('Article similaire déjà en stock'),
            content: Text(
              'Article similaire déjà en stock : ${existant.nom} '
              '(${codeInventaire(existant.id)}).\n\n'
              'Ajouter quand même un nouvel article ?',
            ),
            actions: [
              TextButton(
                key: const Key('doublon_annuler'),
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              FilledButton(
                key: const Key('doublon_continuer'),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Continuer quand même'),
              ),
            ],
          ),
        );
        if (!(continuer ?? false)) return;
      }
    }
    final compagnon = ArticlesCompanion(
      nom: Value(nom),
      categorie: Value(
        _categorie.text.trim().isEmpty ? 'Divers' : _categorie.text.trim(),
      ),
      dateAchat: Value(_dateAchat),
      prixAchat: Value(prixAchat),
      lieuAchat: Value(_lieuAchat.text.trim()),
      statut: Value(_statut.code),
      prixVenteVise: Value(parseMontant(_prixVenteVise.text)),
      fraisEnvoiEstime: Value(parseMontant(_fraisEnvoi.text) ?? 0),
      autresFrais: Value(parseMontant(_autresFrais.text) ?? 0),
      plateforme: Value(_plateforme ?? ''),
      photoPath: Value(encoderPhotos(_photos)),
    );
    final nouveauPrixVise = parseMontant(_prixVenteVise.text);
    final boutiqueEffective =
        ref.read(boutiquesProvider).boutiques.any((b) => b.id == _boutiqueId)
        ? _boutiqueId
        : null;
    final fournisseurEffectif =
        contactParId(
              ref.read(contactsProvider),
              _fournisseurId,
              type: TypeContact.fournisseur,
            ) !=
            null
        ? _fournisseurId
        : null;
    if (widget.articleId == null) {
      final id = await base.ajouterArticle(compagnon);
      await ref
          .read(articlesBoutiqueProvider.notifier)
          .rattacher(id, boutiqueEffective);
      await ref
          .read(liaisonsFournisseurProvider.notifier)
          .lier(id, fournisseurEffectif);
      await ref
          .read(journalArticleProvider.notifier)
          .enregistrer(
            articleId: id,
            type: TypeEvenementArticle.creation,
            detail:
                'Article créé (${_statut.libelle}'
                '${(_plateforme ?? '').isEmpty ? '' : ', $_plateforme'})',
          );
      if (_photos.isNotEmpty) {
        await ref
            .read(journalArticleProvider.notifier)
            .enregistrer(
              articleId: id,
              type: TypeEvenementArticle.photo,
              detail: '${_photos.length} photo(s) ajoutée(s)',
            );
      }
      await ref
          .read(historiquePrixProvider.notifier)
          .enregistrer(
            articleId: id,
            ancienPrix: null,
            nouveauPrix: nouveauPrixVise,
            source: SourceChangementPrix.creation,
          );
    } else {
      await base.modifierArticle(
        compagnon.copyWith(id: Value(widget.articleId!)),
      );
      await ref
          .read(articlesBoutiqueProvider.notifier)
          .rattacher(widget.articleId!, boutiqueEffective);
      await ref
          .read(liaisonsFournisseurProvider.notifier)
          .lier(widget.articleId!, fournisseurEffectif);
      await ref
          .read(historiquePrixProvider.notifier)
          .enregistrer(
            articleId: widget.articleId!,
            ancienPrix: _prixViseInitial,
            nouveauPrix: nouveauPrixVise,
            source: SourceChangementPrix.formulaire,
          );
      final journal = ref.read(journalArticleProvider.notifier);
      if ((_plateforme ?? '') != (_plateformeInitiale ?? '')) {
        await journal.enregistrer(
          articleId: widget.articleId!,
          type: TypeEvenementArticle.plateforme,
          detail: '${_plateformeInitiale ?? '—'} → ${_plateforme ?? '—'}',
        );
      }
      if (_statutInitial != null && _statut != _statutInitial) {
        await journal.enregistrer(
          articleId: widget.articleId!,
          type: TypeEvenementArticle.statut,
          detail: '${_statutInitial!.libelle} → ${_statut.libelle}',
        );
      }
      if (fournisseurEffectif != _fournisseurInitial) {
        final nomFournisseur = contactParId(
          ref.read(contactsProvider),
          fournisseurEffectif,
          type: TypeContact.fournisseur,
        )?.nom;
        await journal.enregistrer(
          articleId: widget.articleId!,
          type: TypeEvenementArticle.modification,
          detail: nomFournisseur == null
              ? 'Fournisseur délié'
              : 'Fournisseur : $nomFournisseur',
        );
      }
      if (_photos.length != _photosInitiales.length) {
        await journal.enregistrer(
          articleId: widget.articleId!,
          type: TypeEvenementArticle.photo,
          detail: '${_photosInitiales.length} → ${_photos.length} photo(s)',
        );
      }
    }
    // Nettoyage des fichiers photo retirés (mobile uniquement).
    for (final ancienne in _photosInitiales) {
      if (!_photos.contains(ancienne)) {
        await supprimerPhotoArticle(ancienne);
      }
    }
    if (mounted) context.go('/stock');
  }

  @override
  Widget build(BuildContext context) {
    if (widget.articleId != null && !_charge) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.articleId == null ? 'Nouvel article' : 'Modifier l’article',
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            Row(
              children: [
                Text('Photos', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(width: AppTokens.espaceS),
                Text(
                  '${_photos.length}/$nombrePhotosMax',
                  key: const Key('article_photos_compteur'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (_photos.isNotEmpty)
                  Text(
                    ' · la première est la couverture',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceS),
            if (_photos.isEmpty)
              const Center(
                child: PhotoArticle(
                  key: Key('article_photo_apercu'),
                  photoPath: null,
                  taille: 96,
                  rayon: AppTokens.rayonL,
                ),
              )
            else
              Wrap(
                spacing: AppTokens.espaceS,
                runSpacing: AppTokens.espaceS,
                children: [
                  for (var i = 0; i < _photos.length; i++)
                    Stack(
                      children: [
                        PhotoArticle(
                          key: Key(
                            i == 0
                                ? 'article_photo_apercu'
                                : 'article_photo_$i',
                          ),
                          photoPath: _photos[i],
                          taille: 84,
                          rayon: AppTokens.rayonL,
                        ),
                        if (i == 0)
                          Positioned(
                            left: 4,
                            bottom: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTokens.foretProfond,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: const Text(
                                'Couverture',
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  color: AppTokens.limeAccent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: IconButton.filledTonal(
                            key: Key('article_photo_supprimer_$i'),
                            tooltip: 'Retirer cette photo',
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: () => _supprimerPhoto(i),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            const SizedBox(height: AppTokens.espaceS),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppTokens.espaceS,
              children: [
                OutlinedButton.icon(
                  key: const Key('article_photo_galerie'),
                  onPressed: _photos.length >= nombrePhotosMax
                      ? null
                      : () => _choisirPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galerie'),
                ),
                OutlinedButton.icon(
                  key: const Key('article_photo_camera'),
                  onPressed: _photos.length >= nombrePhotosMax
                      ? null
                      : () => _choisirPhoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Appareil photo'),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceM),
            TextField(
              key: const Key('article_nom'),
              controller: _nom,
              autofocus: widget.articleId == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nom de l’article'),
            ),
            const SizedBox(height: AppTokens.espaceM),
            TextField(
              key: const Key('article_categorie'),
              controller: _categorie,
              decoration: const InputDecoration(
                labelText: 'Catégorie',
                hintText: 'Vêtements, Chaussures, Électronique…',
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('article_prix_achat'),
                    controller: _prixAchat,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Prix d’achat',
                      suffixText: '€',
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.espaceM),
                Expanded(
                  child: TextField(
                    key: const Key('article_prix_vente'),
                    controller: _prixVenteVise,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Prix de revente visé',
                      suffixText: '€',
                    ),
                  ),
                ),
              ],
            ),
            if (_nom.text.trim().length >= 3 ||
                (_categorie.text.trim().isNotEmpty &&
                    _categorie.text.trim() != 'Divers')) ...[
              const SizedBox(height: AppTokens.espaceM),
              EstimationPrixCard(
                nom: _nom.text,
                categorie: _categorie.text,
                exclureArticleId: widget.articleId,
                onAppliquer: (prix) {
                  _prixVenteVise.text = prix
                      .toStringAsFixed(2)
                      .replaceAll('.', ',');
                },
              ),
            ],
            const SizedBox(height: AppTokens.espaceM),
            ListTile(
              key: const Key('article_date'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Date d’achat'),
              subtitle: Text(_formatDate.format(_dateAchat)),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: () async {
                final choisie = await showDatePicker(
                  context: context,
                  initialDate: _dateAchat,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  locale: const Locale('fr', 'FR'),
                );
                if (choisie != null) setState(() => _dateAchat = choisie);
              },
            ),
            TextField(
              key: const Key('article_lieu'),
              controller: _lieuAchat,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Lieu d’achat (vide-grenier, boutique…)',
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('article_envoi'),
                    controller: _fraisEnvoi,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Frais d’envoi estimés',
                      suffixText: '€',
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.espaceM),
                Expanded(
                  child: TextField(
                    key: const Key('article_autres'),
                    controller: _autresFrais,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Autres frais',
                      suffixText: '€',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.espaceM),
            SelecteurPlateforme(
              key: const Key('article_plateforme'),
              label: 'Plateforme de vente',
              valeur: _plateforme,
              onSelected: (v) => setState(() => _plateforme = v),
            ),
            const SizedBox(height: AppTokens.espaceM),
            Builder(
              builder: (context) {
                final boutiques = ref.watch(boutiquesProvider);
                final valeur =
                    boutiques.boutiques.any((b) => b.id == _boutiqueId)
                    ? _boutiqueId
                    : null;
                return DropdownButtonFormField<String?>(
                  key: const Key('article_boutique'),
                  initialValue: valeur,
                  decoration: const InputDecoration(labelText: 'Boutique'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Sans boutique'),
                    ),
                    for (final boutique in boutiques.boutiques)
                      DropdownMenuItem<String?>(
                        value: boutique.id,
                        child: Text(boutique.nomAffiche),
                      ),
                  ],
                  onChanged: (v) => setState(() => _boutiqueId = v),
                );
              },
            ),
            const SizedBox(height: AppTokens.espaceM),
            ChoixContact(
              key: const Key('article_fournisseur'),
              type: TypeContact.fournisseur,
              valeur: _fournisseurId,
              onSelected: (v) => setState(() => _fournisseurId = v),
            ),
            const SizedBox(height: AppTokens.espaceL),
            Text('Statut', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppTokens.espaceS),
            SegmentedButton<StatutArticle>(
              key: const Key('article_statut'),
              segments: [
                for (final s in StatutArticle.values)
                  ButtonSegment(value: s, label: Text(s.libelle)),
              ],
              selected: {_statut},
              onSelectionChanged: (choix) =>
                  setState(() => _statut = choix.first),
            ),
            const SizedBox(height: AppTokens.espaceXl),
            FilledButton.icon(
              key: const Key('article_enregistrer'),
              onPressed: _enregistrer,
              icon: const Icon(Icons.check),
              label: Text(
                widget.articleId == null ? 'Ajouter au stock' : 'Enregistrer',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
