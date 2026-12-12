import '../../../core/data/database.dart';
import '../../stock/domain/code_inventaire.dart';
import '../../stock/domain/lots.dart';

/// Journal d'activité (étape 17, V8) : événements dérivés des
/// données réelles (articles, ventes, reposts, lots), sans aucune
/// table nouvelle. Logique pure testée.

/// Types d'événements du journal.
enum TypeEvenement {
  articleAjoute('Article ajouté'),
  vente('Vente'),
  repost('Repost'),
  lotCree('Lot créé');

  const TypeEvenement(this.libelle);
  final String libelle;
}

/// Un événement du journal.
class EvenementActivite {
  const EvenementActivite({
    required this.type,
    required this.date,
    required this.titre,
    required this.detail,
    this.route,
    this.articleId,
  });

  final TypeEvenement type;
  final DateTime date;
  final String titre;
  final String detail;

  /// Écran cible au tap (null = pas de navigation).
  final String? route;
  final int? articleId;
}

/// Un groupe d'événements d'un même jour, avec son libellé
/// (« Aujourd'hui », « Hier », « 12/12/2026 »).
class GroupeJourActivite {
  const GroupeJourActivite({
    required this.jour,
    required this.libelle,
    required this.evenements,
  });

  /// Jour (heure ramenée à minuit).
  final DateTime jour;
  final String libelle;
  final List<EvenementActivite> evenements;
}

String _euros(double v) => '${v.toStringAsFixed(2).replaceAll('.', ',')} €';

DateTime _jourSeul(DateTime d) => DateTime(d.year, d.month, d.day);

/// Libellé d'un jour par rapport à [maintenant].
String libelleJourActivite(DateTime jour, DateTime maintenant) {
  final j = _jourSeul(jour);
  final aujourdhui = _jourSeul(maintenant);
  if (j == aujourdhui) return "Aujourd'hui";
  if (j == aujourdhui.subtract(const Duration(days: 1))) return 'Hier';
  return '${j.day.toString().padLeft(2, '0')}/'
      '${j.month.toString().padLeft(2, '0')}/'
      '${j.year.toString().padLeft(4, '0')}';
}

/// Construit le journal complet, du plus récent au plus ancien.
///
/// - Articles ajoutés : date de création (`creeLe`), sauf articles
///   de lot regroupés en un seul événement « Lot créé » par lot et
///   par jour de création.
/// - Ventes : date de vente, bénéfice réel en détail, tap = reçu.
/// - Reposts : dates persistées (id article -> date), article
///   encore présent uniquement.
List<EvenementActivite> construireJournal({
  required List<Article> articles,
  required List<VenteAvecArticle> ventes,
  required Map<int, DateTime> reposts,
}) {
  final evenements = <EvenementActivite>[];
  final parId = {for (final a in articles) a.id: a};

  // Lots : regroupés par nom de lot + jour de création.
  final lots = <String, List<Article>>{};
  for (final a in articles) {
    final nomLot = nomLotDepuisLieu(a.lieuAchat);
    if (nomLot == null) {
      evenements.add(
        EvenementActivite(
          type: TypeEvenement.articleAjoute,
          date: a.creeLe,
          titre: 'Article ajouté : ${a.nom}',
          detail:
              '${codeInventaire(a.id)} · ${a.categorie} · '
              'acheté ${_euros(a.prixAchat)}',
          route: '/stock/${a.id}/modifier',
          articleId: a.id,
        ),
      );
    } else {
      final jour = _jourSeul(a.creeLe);
      lots.putIfAbsent('$nomLot|${jour.toIso8601String()}', () => []).add(a);
    }
  }
  for (final entree in lots.entries) {
    final membres = entree.value..sort((a, b) => a.creeLe.compareTo(b.creeLe));
    final nomLot = nomLotDepuisLieu(membres.first.lieuAchat)!;
    final cout = membres.fold<double>(0, (s, a) => s + a.prixAchat);
    evenements.add(
      EvenementActivite(
        type: TypeEvenement.lotCree,
        date: membres.last.creeLe,
        titre: 'Lot créé : $nomLot',
        detail: '${membres.length} article(s) · coût total ${_euros(cout)}',
        route: '/stock',
      ),
    );
  }

  for (final v in ventes) {
    final plateforme = v.vente.plateforme.trim();
    evenements.add(
      EvenementActivite(
        type: TypeEvenement.vente,
        date: v.vente.dateVente,
        titre: 'Vendu : ${v.article.nom}',
        detail:
            '${_euros(v.vente.prixReel)}'
            '${plateforme.isEmpty ? '' : ' · $plateforme'}'
            ' · bénéfice ${v.margeReelle >= 0 ? '+' : ''}'
            '${_euros(v.margeReelle)}',
        route: '/ventes/recu/${v.vente.id}',
        articleId: v.article.id,
      ),
    );
  }

  for (final e in reposts.entries) {
    final article = parId[e.key];
    if (article == null) continue;
    evenements.add(
      EvenementActivite(
        type: TypeEvenement.repost,
        date: e.value,
        titre: 'Reposté : ${article.nom}',
        detail: '${codeInventaire(article.id)} · annonce relancée',
        route: '/stock/${article.id}/modifier',
        articleId: article.id,
      ),
    );
  }

  // Tri décroissant, égalités départagées de façon déterministe
  // (type puis titre) pour un affichage stable.
  evenements.sort((a, b) {
    final parDate = b.date.compareTo(a.date);
    if (parDate != 0) return parDate;
    final parType = a.type.index.compareTo(b.type.index);
    if (parType != 0) return parType;
    return a.titre.compareTo(b.titre);
  });
  return evenements;
}

/// Regroupe les événements par jour (jours décroissants, ordre
/// interne conservé), avec libellés relatifs à [maintenant].
List<GroupeJourActivite> regrouperParJour(
  List<EvenementActivite> evenements, {
  required DateTime maintenant,
}) {
  final parJour = <DateTime, List<EvenementActivite>>{};
  for (final e in evenements) {
    parJour.putIfAbsent(_jourSeul(e.date), () => []).add(e);
  }
  final jours = parJour.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final jour in jours)
      GroupeJourActivite(
        jour: jour,
        libelle: libelleJourActivite(jour, maintenant),
        evenements: parJour[jour]!,
      ),
  ];
}
