import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/database.dart';
import '../../../core/data/providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../stock/application/stock_providers.dart';
import '../application/partage_providers.dart';
import '../domain/import_ventes_csv.dart';
import '../domain/journal_article.dart';

final _formatEuros = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
final _formatDate = DateFormat('dd/MM/yyyy', 'fr_FR');

/// Écran « Importer des ventes (CSV) » (étape 23, V13) : collage,
/// aperçu lignes valides / invalides / doublons avec raisons, puis
/// confirmation avant création des articles vendus. Rien n'est
/// importé sans confirmation explicite.
class ImportVentesPage extends ConsumerStatefulWidget {
  const ImportVentesPage({super.key});

  @override
  ConsumerState<ImportVentesPage> createState() => _ImportVentesPageState();
}

class _ImportVentesPageState extends ConsumerState<ImportVentesPage> {
  final _texte = TextEditingController();
  ResultatImportVentes? _resultat;
  bool _importEnCours = false;

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  void _analyser() {
    final existantes = ref.read(ventesProvider).value ?? const [];
    setState(() {
      _resultat = analyserCsvVentes(
        _texte.text,
        DateTime.now(),
        ventesExistantes: [
          for (final v in existantes)
            (
              nom: v.article.nom,
              dateVente: v.vente.dateVente,
              prixVente: v.vente.prixReel,
            ),
        ],
      );
    });
  }

  Future<void> _confirmerImport() async {
    final resultat = _resultat;
    if (resultat == null || resultat.ventes.isEmpty || _importEnCours) {
      return;
    }
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Importer ces ventes ?'),
        content: Text(
          '${resultat.ventes.length} vente(s) seront créées comme '
          'articles vendus. ${resultat.totalIgnorees} ligne(s) '
          'ignorée(s) (invalides ou doublons). Cette action ajoute '
          'des données sans rien écraser.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('import_ventes_confirmer'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Importer'),
          ),
        ],
      ),
    );
    if (!(confirme ?? false) || !mounted) return;
    setState(() => _importEnCours = true);
    final base = ref.read(baseDeDonneesProvider);
    var importees = 0;
    for (final v in resultat.ventes) {
      final id = await base.ajouterArticle(
        ArticlesCompanion(
          nom: Value(v.nom),
          dateAchat: Value(v.dateVente),
          prixAchat: Value(v.prixAchat),
          plateforme: Value(v.plateforme),
        ),
      );
      await base.marquerVendu(
        articleId: id,
        prixReel: v.prixVente,
        dateVente: v.dateVente,
        fraisReels: v.frais,
        plateforme: v.plateforme,
      );
      await ref
          .read(journalArticleProvider.notifier)
          .enregistrer(
            articleId: id,
            type: TypeEvenementArticle.vente,
            detail:
                'Vente importée (CSV) : ${_formatEuros.format(v.prixVente)}'
                '${v.plateforme.isEmpty ? '' : ' sur ${v.plateforme}'}',
          );
      importees++;
    }
    if (!mounted) return;
    setState(() {
      _importEnCours = false;
      _resultat = null;
      _texte.clear();
    });
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import des ventes terminé'),
        content: Text(
          '$importees vente(s) importée(s), '
          '${resultat.totalIgnorees} ligne(s) ignorée(s) '
          '(${resultat.invalides.length} invalide(s), '
          '${resultat.doublons.length} doublon(s)).',
          key: const Key('import_ventes_rapport'),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resultat = _resultat;
    return Scaffold(
      appBar: AppBar(title: const Text('Importer des ventes (CSV)')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            const Text(
              'Une ligne par vente, séparateur « ; » ou « , » :\n'
              'nom;prix_vente;date_vente;plateforme;prix_achat;frais\n'
              'Seuls nom et prix_vente sont obligatoires. Montants au '
              'format 12,50 (avec « ; ») ou 12.50 (avec « , »), dates '
              '12/12/2026 ou 2026-12-12. En-tête optionnel. Les '
              'doublons (même nom, même date, même prix) sont '
              'détectés et ignorés.',
            ),
            const SizedBox(height: AppTokens.espaceM),
            TextField(
              key: const Key('import_ventes_texte'),
              controller: _texte,
              minLines: 6,
              maxLines: 12,
              decoration: const InputDecoration(
                labelText: 'Collez votre CSV ici',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppTokens.espaceM),
            FilledButton.icon(
              key: const Key('import_ventes_analyser'),
              onPressed: _analyser,
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('Analyser avant import'),
            ),
            if (resultat != null) ...[
              const SizedBox(height: AppTokens.espaceL),
              Text(
                'Aperçu : ${resultat.ventes.length} vente(s) à importer, '
                '${resultat.invalides.length} ligne(s) invalide(s), '
                '${resultat.doublons.length} doublon(s)',
                key: const Key('import_ventes_apercu_resume'),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: AppTokens.espaceS),
              Card(
                child: Column(
                  children: [
                    for (final v in resultat.ventes)
                      ListTile(
                        key: Key('import_vente_ligne_${v.numeroLigne}'),
                        leading: const Icon(
                          Icons.check_circle_outline,
                          color: AppTokens.vertSucces,
                        ),
                        title: Text(v.nom),
                        subtitle: Text(
                          '${_formatDate.format(v.dateVente)}'
                          '${v.plateforme.isEmpty ? '' : ' · ${v.plateforme}'}'
                          ' · marge ${_formatEuros.format(v.marge)}',
                        ),
                        trailing: Text(_formatEuros.format(v.prixVente)),
                      ),
                    for (final l in resultat.invalides)
                      ListTile(
                        key: Key('import_vente_invalide_${l.numeroLigne}'),
                        leading: const Icon(
                          Icons.error_outline,
                          color: AppTokens.rougeErreur,
                        ),
                        title: Text(l.raison),
                      ),
                    for (final l in resultat.doublons)
                      ListTile(
                        key: Key('import_vente_doublon_${l.numeroLigne}'),
                        leading: const Icon(
                          Icons.copy_outlined,
                          color: AppTokens.ambreAvertissement,
                        ),
                        title: Text(l.raison),
                      ),
                    if (resultat.ventes.isEmpty &&
                        resultat.invalides.isEmpty &&
                        resultat.doublons.isEmpty)
                      const ListTile(title: Text('Aucune ligne à analyser.')),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.espaceM),
              FilledButton.icon(
                key: const Key('import_ventes_importer'),
                onPressed: resultat.ventes.isEmpty || _importEnCours
                    ? null
                    : _confirmerImport,
                icon: const Icon(Icons.upload_outlined),
                label: Text('Importer ${resultat.ventes.length} vente(s)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
