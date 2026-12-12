// Notifications locales (étape 13, V4) : génération 100 % sur
// l'appareil à partir des données réelles, sans serveur ni compte.
// Logique pure testée ; le centre in-app les affiche, l'abstraction
// système (voir application/) pourra les pousser sur le téléphone.

import '../../compte/domain/sauvegarde_auto.dart';
import '../../promotions/domain/campagnes_soldes.dart';
import '../../stock/domain/rappels_repost.dart';

/// Types de notifications, réglables un par un.
enum TypeNotification {
  stockDormant('Stock dormant', 'Articles invendus depuis 30 jours et plus'),
  objectif('Objectif mensuel', 'Progression vers votre objectif du mois'),
  dac7('Seuils DAC7', 'Approche des seuils 30 ventes / 2 000 €'),
  bilanHebdo('Bilan hebdomadaire', 'Résumé de vos 7 derniers jours'),
  sauvegarde(
    'Rappel de sauvegarde',
    'Exporter vos données hors de l’appareil de temps en temps',
  ),
  repostPlanifie(
    'Reposts planifiés',
    'Rappel quand un repost planifié arrive à échéance',
  ),
  campagneSoldes('Campagnes soldes', 'Début et fin de vos campagnes de soldes');

  const TypeNotification(this.libelle, this.description);

  final String libelle;
  final String description;

  static TypeNotification? depuisNom(String? nom) {
    for (final t in values) {
      if (t.name == nom) return t;
    }
    return null;
  }
}

/// Réglages par type (tout activé par défaut).
typedef ReglagesNotifications = Map<TypeNotification, bool>;

ReglagesNotifications reglagesNotificationsDefaut() => {
  for (final t in TypeNotification.values) t: true,
};

/// Une notification du centre in-app.
class NotificationLocale {
  const NotificationLocale({
    required this.cle,
    required this.type,
    required this.titre,
    required this.corps,
    required this.date,
    required this.route,
  });

  /// Clé de déduplication (type + période).
  final String cle;
  final TypeNotification type;
  final String titre;
  final String corps;
  final DateTime date;

  /// Écran cible au tap.
  final String route;

  @override
  bool operator ==(Object other) =>
      other is NotificationLocale && other.cle == cle;

  @override
  int get hashCode => cle.hashCode;
}

/// Résumé d'article nécessaire à la génération (découplé de Drift).
class ArticleNotif {
  const ArticleNotif({
    this.id = 0,
    required this.nom,
    required this.dateAchat,
    required this.prixAchat,
    required this.vendu,
    this.dateReference,
  });

  /// Id de l'article (rappels de repost planifiés, V15).
  final int id;
  final String nom;
  final DateTime dateAchat;

  /// Date de référence dormance (dernier repost si plus récent).
  final DateTime? dateReference;
  final double prixAchat;
  final bool vendu;
}

/// Résumé de vente nécessaire à la génération.
class VenteNotif {
  const VenteNotif({
    required this.plateforme,
    required this.dateVente,
    required this.prixReel,
    required this.marge,
  });

  final String plateforme;
  final DateTime dateVente;
  final double prixReel;
  final double marge;
}

String _jour(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String _euros(double v) => '${v.toStringAsFixed(2).replaceAll('.', ',')} €';

/// Génère les notifications du moment selon les réglages. Déduplication
/// par clé (une par type et par période) : régénérer le même jour ne
/// crée pas de doublon dans le centre.
List<NotificationLocale> genererNotifications({
  required List<ArticleNotif> articles,
  required List<VenteNotif> ventes,
  required double objectifMensuel,
  required double beneficeMois,
  required DateTime maintenant,
  required ReglagesNotifications reglages,

  /// Sauvegarde protégée (V8) : dernier export manuel connu et
  /// présence de données. Sans ces infos, pas de rappel.
  DateTime? dernierExportManuel,
  bool aDesDonnees = false,
  DateTime? rappelSauvegardeMasqueLe,

  /// Rappels de repost planifiés (V15) : un rappel échu par article
  /// encore en stock génère une notification.
  List<RappelRepost> rappelsRepost = const [],

  /// Campagnes soldes (V18) : début (première semaine) et fin
  /// (3 jours avant, puis semaine suivant la fin).
  List<CampagneSoldes> campagnes = const [],
}) {
  final notifications = <NotificationLocale>[];
  bool actif(TypeNotification t) => reglages[t] ?? true;

  // --- Stock dormant 30/60/90 jours ---
  if (actif(TypeNotification.stockDormant)) {
    final dormants =
        articles
            .where((a) => !a.vendu)
            .map(
              (a) => (
                article: a,
                age: maintenant
                    .difference(a.dateReference ?? a.dateAchat)
                    .inDays,
              ),
            )
            .where((e) => e.age >= 30)
            .toList()
          ..sort((a, b) => b.age.compareTo(a.age));
    if (dormants.isNotEmpty) {
      final capital = dormants.fold<double>(
        0,
        (t, e) => t + e.article.prixAchat,
      );
      final plusAncien = dormants.first;
      notifications.add(
        NotificationLocale(
          cle: 'dormants_${_jour(maintenant)}',
          type: TypeNotification.stockDormant,
          titre: dormants.length == 1
              ? '1 article dort depuis ${plusAncien.age} jours'
              : '${dormants.length} articles dormants',
          corps:
              'Capital immobilisé : ${_euros(capital)}. '
              'Le plus ancien : « ${plusAncien.article.nom} » '
              '(${plusAncien.age} jours). Une baisse de prix peut '
              'relancer la vente.',
          date: maintenant,
          route: '/stock',
        ),
      );
    }
  }

  // --- Objectif mensuel ---
  if (actif(TypeNotification.objectif) && objectifMensuel > 0) {
    final progression = beneficeMois / objectifMensuel;
    if (progression >= 1) {
      notifications.add(
        NotificationLocale(
          cle: 'objectif_atteint_${maintenant.year}-${maintenant.month}',
          type: TypeNotification.objectif,
          titre: 'Objectif du mois atteint 🎉',
          corps:
              'Bénéfice du mois : ${_euros(beneficeMois)} '
              'pour un objectif de ${_euros(objectifMensuel)}.',
          date: maintenant,
          route: '/tableau-de-bord',
        ),
      );
    } else if (progression >= 0.8) {
      notifications.add(
        NotificationLocale(
          cle: 'objectif_proche_${maintenant.year}-${maintenant.month}',
          type: TypeNotification.objectif,
          titre: 'Objectif presque atteint',
          corps:
              'Plus que ${_euros(objectifMensuel - beneficeMois)} '
              'pour atteindre votre objectif du mois '
              '(${_euros(objectifMensuel)}).',
          date: maintenant,
          route: '/tableau-de-bord',
        ),
      );
    }
  }

  // --- Seuils DAC7 par plateforme (année en cours) ---
  if (actif(TypeNotification.dac7)) {
    final parPlateforme = <String, ({int ventes, double ca})>{};
    for (final v in ventes) {
      if (v.dateVente.year != maintenant.year) continue;
      final nom = v.plateforme.trim().isEmpty
          ? 'Non renseignée'
          : v.plateforme.trim();
      final actuel = parPlateforme[nom] ?? (ventes: 0, ca: 0.0);
      parPlateforme[nom] = (
        ventes: actuel.ventes + 1,
        ca: actuel.ca + v.prixReel,
      );
    }
    for (final e in parPlateforme.entries) {
      final progressionVentes = e.value.ventes / 30;
      final progressionCa = e.value.ca / 2000;
      final max = progressionVentes > progressionCa
          ? progressionVentes
          : progressionCa;
      final depasses = e.value.ventes > 30 && e.value.ca > 2000;
      if (!depasses && max < 0.8) continue;
      notifications.add(
        NotificationLocale(
          cle: 'dac7_${e.key}_${maintenant.year}',
          type: TypeNotification.dac7,
          titre: depasses
              ? 'Seuils DAC7 dépassés sur ${e.key}'
              : 'Seuils DAC7 en approche sur ${e.key}',
          corps:
              '${e.value.ventes} ventes et ${_euros(e.value.ca)} '
              'de CA cette année (seuils : 30 ventes et 2 000 €). '
              'Estimation indicative, pas un conseil fiscal.',
          date: maintenant,
          route: '/tableau-de-bord',
        ),
      );
    }
  }

  // --- Bilan hebdomadaire (7 derniers jours) ---
  if (actif(TypeNotification.bilanHebdo)) {
    final debut = maintenant.subtract(const Duration(days: 7));
    final recentes = ventes.where((v) => v.dateVente.isAfter(debut)).toList();
    if (recentes.isNotEmpty) {
      final benefice = recentes.fold<double>(0, (t, v) => t + v.marge);
      final lundi = maintenant.subtract(
        Duration(days: maintenant.weekday - DateTime.monday),
      );
      notifications.add(
        NotificationLocale(
          cle: 'bilan_hebdo_${_jour(lundi)}',
          type: TypeNotification.bilanHebdo,
          titre: 'Votre semaine en résumé',
          corps:
              '${recentes.length} vente(s) ces 7 derniers jours, '
              'bénéfice ${_euros(benefice)}.',
          date: maintenant,
          route: '/tableau-de-bord',
        ),
      );
    }
  }

  // --- Rappel de sauvegarde (V8) ---
  if (actif(TypeNotification.sauvegarde) &&
      doitRappelerExport(
        dernierExportManuel: dernierExportManuel,
        maintenant: maintenant,
        aDesDonnees: aDesDonnees,
        rappelMasqueLe: rappelSauvegardeMasqueLe,
      )) {
    final lundi = maintenant.subtract(
      Duration(days: maintenant.weekday - DateTime.monday),
    );
    notifications.add(
      NotificationLocale(
        cle: 'sauvegarde_rappel_${_jour(lundi)}',
        type: TypeNotification.sauvegarde,
        titre: 'Pensez à exporter votre sauvegarde',
        corps: dernierExportManuel == null
            ? 'Vos données vivent sur cet appareil. Exportez une '
                  'sauvegarde JSON depuis Mon compte pour les garder '
                  'en sécurité si vous changez de téléphone.'
            : 'Dernier export '
                  '${libelleDateSauvegarde(dernierExportManuel, maintenant)}. '
                  'Un nouvel export depuis Mon compte met vos données '
                  'à l’abri.',
        date: maintenant,
        route: '/compte',
      ),
    );
  }

  // --- Reposts planifiés échus (V15) ---
  if (actif(TypeNotification.repostPlanifie)) {
    final parId = {for (final a in articles) a.id: a};
    for (final rappel in rappelsEchus(rappelsRepost, maintenant)) {
      final article = parId[rappel.articleId];
      // Article vendu ou supprimé : plus rien à reposter.
      if (article == null || article.vendu) continue;
      notifications.add(
        NotificationLocale(
          cle:
              'repost_rappel_${rappel.articleId}_'
              '${_jour(rappel.echeance)}',
          type: TypeNotification.repostPlanifie,
          titre: 'Repost à faire : « ${article.nom} »',
          corps:
              'Vous aviez planifié ce repost pour '
              '${libelleEcheanceRappel(rappel.echeance, maintenant)}. '
              'Repostez l’annonce puis marquez-la repostée dans le '
              'stock : le rappel s’effacera.',
          date: maintenant,
          route: '/stock',
        ),
      );
    }
  }

  // --- Campagnes soldes : début et fin (V18) ---
  if (actif(TypeNotification.campagneSoldes)) {
    final jour = jourSeul(maintenant);
    String dateFr(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
    for (final campagne in campagnes) {
      final debut = jourSeul(campagne.dateDebut);
      final fin = jourSeul(campagne.dateFin);
      final statut = statutCampagne(campagne, maintenant);
      // Début : pendant la première semaine de la campagne active.
      if (statut == StatutCampagne.active &&
          jour.difference(debut).inDays <= 6) {
        notifications.add(
          NotificationLocale(
            cle: 'campagne_debut_${campagne.id}',
            type: TypeNotification.campagneSoldes,
            titre: 'Soldes « ${campagne.nom} » en cours',
            corps:
                '-${campagne.pourcentage} % sur '
                '${campagne.articleIds.length} article(s) jusqu’au '
                '${dateFr(fin)}. Pensez à reposter vos annonces !',
            date: maintenant,
            route: '/soldes',
          ),
        );
      }
      // Fin proche : 3 derniers jours (jour de fin inclus).
      if (statut == StatutCampagne.active && fin.difference(jour).inDays <= 3) {
        final restants = fin.difference(jour).inDays;
        notifications.add(
          NotificationLocale(
            cle: 'campagne_fin_proche_${campagne.id}_${_jour(fin)}',
            type: TypeNotification.campagneSoldes,
            titre: 'Soldes « ${campagne.nom} » bientôt terminées',
            corps: restants == 0
                ? 'Dernier jour aujourd’hui pour profiter de '
                      '-${campagne.pourcentage} %.'
                : 'Plus que $restants jour(s) de '
                      '-${campagne.pourcentage} % (jusqu’au '
                      '${dateFr(fin)}).',
            date: maintenant,
            route: '/soldes',
          ),
        );
      }
      // Terminée : pendant la semaine qui suit la fin.
      if (statut == StatutCampagne.terminee &&
          jour.difference(fin).inDays <= 7) {
        notifications.add(
          NotificationLocale(
            cle: 'campagne_terminee_${campagne.id}_${_jour(fin)}',
            type: TypeNotification.campagneSoldes,
            titre: 'Soldes « ${campagne.nom} » terminées',
            corps:
                'La campagne s’est achevée le ${dateFr(fin)} : les '
                'prix promo ont été retirés automatiquement.',
            date: maintenant,
            route: '/soldes',
          ),
        );
      }
    }
  }

  // Déduplication par clé, ordre stable (plus récentes d'abord).
  final vues = <String>{};
  return [
    for (final n in notifications)
      if (vues.add(n.cle)) n,
  ];
}
