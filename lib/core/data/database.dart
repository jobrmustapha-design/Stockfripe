import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/stock/domain/code_inventaire.dart';

part 'database.g.dart';

/// Statuts possibles d'un article du stock.
enum StatutArticle {
  enStock('en_stock', 'En stock'),
  enVente('en_vente', 'En vente'),
  vendu('vendu', 'Vendu');

  const StatutArticle(this.code, this.libelle);

  /// Valeur stockée en base.
  final String code;

  /// Libellé affiché en français.
  final String libelle;

  static StatutArticle depuisCode(String code) => StatutArticle.values
      .firstWhere((s) => s.code == code, orElse: () => StatutArticle.enStock);
}

/// Articles du stock.
class Articles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nom => text()();
  TextColumn get categorie => text().withDefault(const Constant('Divers'))();
  DateTimeColumn get dateAchat => dateTime()();
  RealColumn get prixAchat => real()();
  TextColumn get lieuAchat => text().withDefault(const Constant(''))();
  TextColumn get statut =>
      text().withDefault(Constant(StatutArticle.enStock.code))();
  RealColumn get prixVenteVise => real().nullable()();
  RealColumn get fraisEnvoiEstime => real().withDefault(const Constant(0))();
  RealColumn get autresFrais => real().withDefault(const Constant(0))();
  TextColumn get plateforme => text().withDefault(const Constant(''))();
  TextColumn get photoPath => text().nullable()();
  DateTimeColumn get creeLe => dateTime().withDefault(currentDateAndTime)();
}

/// Ventes réalisées : une vente par article vendu.
class Ventes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get articleId => integer().unique().references(
    Articles,
    #id,
    onDelete: KeyAction.cascade,
  )();
  RealColumn get prixReel => real()();
  DateTimeColumn get dateVente => dateTime()();
  RealColumn get fraisReels => real().withDefault(const Constant(0))();
  TextColumn get plateforme => text().withDefault(const Constant(''))();
}

/// Profils de frais par plateforme (modifiables, persistés).
class ProfilsFraisTable extends Table {
  TextColumn get plateforme => text()();
  RealColumn get pourcentage => real()();
  RealColumn get fixe => real()();

  @override
  Set<Column<Object>> get primaryKey => {plateforme};
}

/// Dépenses annexes (étape 19, V9) : emballage, déplacements, stand
/// de brocante, abonnements… pour un bénéfice net réellement net.
/// La catégorie est stockée en code texte (voir
/// features/depenses/domain/depense.dart).
class Depenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get libelle => text()();
  RealColumn get montant => real()();
  DateTimeColumn get date => dateTime()();
  TextColumn get categorie => text().withDefault(const Constant('autre'))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get creeLe => dateTime().withDefault(currentDateAndTime)();
}

/// Base de données locale StockFripe (Drift / SQLite).
///
/// Les données restent sur l'appareil : aucun compte, aucun serveur.
@DriftDatabase(tables: [Articles, Ventes, ProfilsFraisTable, Depenses])
class BaseDeDonnees extends _$BaseDeDonnees {
  BaseDeDonnees([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'stockfripe',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  /// Base en mémoire pour les tests.
  BaseDeDonnees.pourTests(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // V9 (étape 19) : ajout de la table des dépenses annexes.
    // Migration additive uniquement : les données existantes
    // (articles, ventes, profils) ne sont pas touchées.
    onUpgrade: (m, depuis, vers) async {
      if (depuis < 2) {
        await m.createTable(depenses);
      }
    },
    onCreate: (m) async {
      await m.createAll();
      // Profils de frais par défaut : tous à zéro (aucun tarif
      // « officiel »), modifiables par l'utilisateur.
      await batch((b) {
        b.insertAll(profilsFraisTable, [
          for (final nom in const [
            'Vinted',
            'Leboncoin',
            'eBay',
            'Vestiaire Collective',
            'Depop',
            'Etsy',
            'Amazon',
            'Facebook Marketplace',
            'Rakuten',
            'Back Market',
            'Cdiscount',
            'Autre / en main propre',
          ])
            ProfilsFraisTableCompanion.insert(
              plateforme: nom,
              pourcentage: 0,
              fixe: 0,
            ),
        ]);
      });
    },
  );

  // ------------------------------------------------------------------
  // Articles
  // ------------------------------------------------------------------

  /// Observe les articles selon recherche, statut et tri.
  Stream<List<Article>> observerArticles({
    String recherche = '',
    StatutArticle? statut,
    TriArticles tri = TriArticles.dateRecente,
  }) {
    final requete = select(articles);
    if (statut != null) {
      requete.where((a) => a.statut.equals(statut.code));
    }
    // Recherche appliquée en Dart sur le flux : nom/catégorie/lieu
    // (insensible à la casse) + code inventaire SF-0001 (étape 15),
    // impossible à exprimer proprement en SQL sur l'id.
    final recherchePropre = recherche.trim().toLowerCase();
    switch (tri) {
      case TriArticles.dateRecente:
        requete.orderBy([(a) => OrderingTerm.desc(a.dateAchat)]);
      case TriArticles.dateAncienne:
        requete.orderBy([(a) => OrderingTerm.asc(a.dateAchat)]);
      case TriArticles.prixCroissant:
        requete.orderBy([(a) => OrderingTerm.asc(a.prixAchat)]);
      case TriArticles.prixDecroissant:
        requete.orderBy([(a) => OrderingTerm.desc(a.prixAchat)]);
      case TriArticles.nom:
        requete.orderBy([(a) => OrderingTerm.asc(a.nom)]);
      case TriArticles.margePotentielle:
      case TriArticles.anciennete:
        // Tri fin appliqué côté domaine (filtres_stock.dart) ;
        // la base fournit un ordre de base par date croissante.
        requete.orderBy([(a) => OrderingTerm.asc(a.dateAchat)]);
    }
    final flux = requete.watch();
    if (recherchePropre.isEmpty) return flux;
    return flux.map(
      (liste) => [
        for (final a in liste)
          if (a.nom.toLowerCase().contains(recherchePropre) ||
              a.categorie.toLowerCase().contains(recherchePropre) ||
              a.lieuAchat.toLowerCase().contains(recherchePropre) ||
              rechercheCorrespondAuCode(recherche, a.id))
            a,
      ],
    );
  }

  Future<int> ajouterArticle(ArticlesCompanion article) =>
      into(articles).insert(article);

  Future<bool> modifierArticle(ArticlesCompanion article) =>
      update(articles).replace(article);

  Future<int> supprimerArticle(int id) =>
      (delete(articles)..where((a) => a.id.equals(id))).go();

  Future<Article> articleParId(int id) =>
      (select(articles)..where((a) => a.id.equals(id))).getSingle();

  // ------------------------------------------------------------------
  // Ventes
  // ------------------------------------------------------------------

  /// Marque un article comme vendu : insère la vente et met à jour le
  /// statut, dans une transaction.
  Future<void> marquerVendu({
    required int articleId,
    required double prixReel,
    required DateTime dateVente,
    required double fraisReels,
    required String plateforme,
  }) {
    return transaction(() async {
      await into(ventes).insert(
        VentesCompanion.insert(
          articleId: articleId,
          prixReel: prixReel,
          dateVente: dateVente,
          fraisReels: Value(fraisReels),
          plateforme: Value(plateforme),
        ),
      );
      await (update(articles)..where((a) => a.id.equals(articleId))).write(
        ArticlesCompanion(statut: Value(StatutArticle.vendu.code)),
      );
    });
  }

  /// Observe les ventes avec leur article, plus récentes d'abord.
  Stream<List<VenteAvecArticle>> observerVentes() {
    final requete = select(ventes).join([
      innerJoin(articles, articles.id.equalsExp(ventes.articleId)),
    ])..orderBy([OrderingTerm.desc(ventes.dateVente)]);
    return requete.watch().map(
      (lignes) => [
        for (final ligne in lignes)
          VenteAvecArticle(
            vente: ligne.readTable(ventes),
            article: ligne.readTable(articles),
          ),
      ],
    );
  }

  Future<int> supprimerVente(int id) =>
      (delete(ventes)..where((v) => v.id.equals(id))).go();

  // ------------------------------------------------------------------
  // Profils de frais
  // ------------------------------------------------------------------

  Stream<List<ProfilsFraisTableData>> observerProfils() =>
      select(profilsFraisTable).watch();

  Future<void> majProfil(String plateforme, double pourcentage, double fixe) {
    return into(profilsFraisTable).insertOnConflictUpdate(
      ProfilsFraisTableCompanion.insert(
        plateforme: plateforme,
        pourcentage: pourcentage,
        fixe: fixe,
      ),
    );
  }

  // ------------------------------------------------------------------
  // Dépenses annexes (étape 19, V9)
  // ------------------------------------------------------------------

  /// Observe les dépenses, plus récentes d'abord.
  Stream<List<Depense>> observerDepenses() {
    final requete = select(depenses)
      ..orderBy([
        (d) => OrderingTerm.desc(d.date),
        (d) => OrderingTerm.desc(d.id),
      ]);
    return requete.watch();
  }

  Future<int> ajouterDepense(DepensesCompanion depense) =>
      into(depenses).insert(depense);

  Future<bool> modifierDepense(DepensesCompanion depense) =>
      update(depenses).replace(depense);

  Future<int> supprimerDepense(int id) =>
      (delete(depenses)..where((d) => d.id.equals(id))).go();

  /// Toutes les dépenses brutes (pour la sauvegarde JSON).
  Future<List<Depense>> toutesDepenses() => select(depenses).get();

  // ------------------------------------------------------------------
  // Sauvegarde / restauration / effacement (étape 12, V3)
  // ------------------------------------------------------------------

  /// Toutes les ventes brutes (pour la sauvegarde JSON).
  Future<List<Vente>> toutesVentes() => select(ventes).get();

  /// Tous les articles bruts (pour la sauvegarde JSON).
  Future<List<Article>> tousArticles() => select(articles).get();

  /// Efface toutes les données métier (articles, ventes, profils).
  /// Les profils par défaut sont recréés à zéro pour garder l'app
  /// utilisable immédiatement.
  Future<void> toutEffacer() {
    return transaction(() async {
      await delete(ventes).go();
      await delete(articles).go();
      await delete(depenses).go();
      await delete(profilsFraisTable).go();
      await batch((b) {
        b.insertAll(profilsFraisTable, [
          for (final nom in const [
            'Vinted',
            'Leboncoin',
            'eBay',
            'Vestiaire Collective',
            'Depop',
            'Etsy',
            'Amazon',
            'Facebook Marketplace',
            'Rakuten',
            'Back Market',
            'Cdiscount',
            'Autre / en main propre',
          ])
            ProfilsFraisTableCompanion.insert(
              plateforme: nom,
              pourcentage: 0,
              fixe: 0,
            ),
        ]);
      });
    });
  }

  /// Remplace toutes les données par celles d'une sauvegarde validée,
  /// dans une transaction (tout ou rien). N'appeler qu'après
  /// confirmation explicite de l'utilisateur.
  Future<void> restaurerSauvegarde({
    required List<Article> articlesRestaures,
    required List<Vente> ventesRestaurees,
    required List<({String plateforme, double pourcentage, double fixe})>
    profilsRestaures,
    List<Depense> depensesRestaurees = const [],
  }) {
    return transaction(() async {
      await delete(ventes).go();
      await delete(articles).go();
      await delete(depenses).go();
      await delete(profilsFraisTable).go();
      await batch((b) {
        b.insertAll(articles, [
          for (final a in articlesRestaures)
            ArticlesCompanion.insert(
              id: Value(a.id),
              nom: a.nom,
              categorie: Value(a.categorie),
              dateAchat: a.dateAchat,
              prixAchat: a.prixAchat,
              lieuAchat: Value(a.lieuAchat),
              statut: Value(a.statut),
              prixVenteVise: Value(a.prixVenteVise),
              fraisEnvoiEstime: Value(a.fraisEnvoiEstime),
              autresFrais: Value(a.autresFrais),
              plateforme: Value(a.plateforme),
              photoPath: Value(a.photoPath),
              creeLe: Value(a.creeLe),
            ),
        ]);
        b.insertAll(ventes, [
          for (final v in ventesRestaurees)
            VentesCompanion.insert(
              id: Value(v.id),
              articleId: v.articleId,
              prixReel: v.prixReel,
              dateVente: v.dateVente,
              fraisReels: Value(v.fraisReels),
              plateforme: Value(v.plateforme),
            ),
        ]);
        b.insertAll(profilsFraisTable, [
          for (final p in profilsRestaures)
            ProfilsFraisTableCompanion.insert(
              plateforme: p.plateforme,
              pourcentage: p.pourcentage,
              fixe: p.fixe,
            ),
        ]);
        b.insertAll(depenses, [
          for (final d in depensesRestaurees)
            DepensesCompanion.insert(
              id: Value(d.id),
              libelle: d.libelle,
              montant: d.montant,
              date: d.date,
              categorie: Value(d.categorie),
              note: Value(d.note),
              creeLe: Value(d.creeLe),
            ),
        ]);
      });
    });
  }
}

/// Tris disponibles sur la liste d'articles.
enum TriArticles {
  dateRecente('Date (récent)'),
  dateAncienne('Date (ancien)'),
  prixCroissant('Prix croissant'),
  prixDecroissant('Prix décroissant'),
  nom('Nom A-Z'),
  margePotentielle('Marge potentielle'),
  anciennete('Ancienneté (plus vieux)');

  const TriArticles(this.libelle);
  final String libelle;
}

/// Une vente jointe à son article.
class VenteAvecArticle {
  const VenteAvecArticle({required this.vente, required this.article});

  final Vente vente;
  final Article article;

  /// Marge réelle : prix réel − prix d'achat − frais réels.
  double get margeReelle =>
      vente.prixReel - article.prixAchat - vente.fraisReels;

  /// Délai de vente en jours.
  int get delaiVenteJours =>
      vente.dateVente.difference(article.dateAchat).inDays;
}
