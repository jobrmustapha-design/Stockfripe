/// Nouveautés in-app (étape 28, V18) : résumé en français des
/// versions 2.0 à 3.0, consultable dans Réglages / Mon compte.
/// Un badge discret signale la version 3.0 tant que l'écran n'a
/// pas été ouvert (flag SharedPreferences, jamais bloquant).
/// Contenu en données, testable.
library;

/// Version actuelle de l'app (alignée sur pubspec / Mon compte).
const versionActuelle = '3.0.0';

/// Clé SharedPreferences de la dernière version de nouveautés vue.
const cleVersionNouveautesVue = 'nouveautes_vue_version';

/// Le badge « Nouveautés » s'affiche tant que la version actuelle
/// n'a pas été consultée. Il disparaît dès l'ouverture de l'écran.
bool doitAfficherBadgeNouveautes(String? versionVue) =>
    versionVue != versionActuelle;

/// Résumé d'une version.
class NouveauteVersion {
  const NouveauteVersion({
    required this.version,
    required this.titre,
    required this.points,
  });

  final String version;
  final String titre;
  final List<String> points;
}

/// Nouveautés de la plus récente à la plus ancienne.
const nouveautesVersions = <NouveauteVersion>[
  NouveauteVersion(
    version: '3.0.0',
    titre: 'Accomplissements',
    points: [
      'Mes trophées : badges débloqués par vos jalons réels '
          '(ventes, bénéfice, lots, brocantes, inventaire parfait…)',
      'Soldes complètes : rappels de début et de fin de campagne, '
          'prix promo appliqué en caisse',
      'Export du carnet de contacts en CSV',
      'Récap de la semaine partageable, trophées inclus',
    ],
  ),
  NouveauteVersion(
    version: '2.9.0',
    titre: 'Promotions & objectifs',
    points: [
      'Campagnes de soldes : badge, prix promo et annonce générée',
      'Objectifs mensuels par boutique',
      '8 nuances d’accent bleu, contrastes vérifiés',
    ],
  ),
  NouveauteVersion(
    version: '2.8.0',
    titre: 'Clients & fournisseurs',
    points: [
      'Carnet de contacts avec statistiques par acheteur et '
          'fournisseur',
      'Sélection multiple du stock : actions en lot',
      'Dépenses suivies par boutique',
    ],
  ),
  NouveauteVersion(
    version: '2.7.0',
    titre: 'Caisse brocante',
    points: [
      'Panier de vente directe : remise, monnaie à rendre, reçu '
          'global',
      'Articles rattachés à vos boutiques, statistiques par '
          'boutique',
      'Rappels de repost planifiés',
    ],
  ),
  NouveauteVersion(
    version: '2.6.0',
    titre: 'Sauvegarde complète & boutiques',
    points: [
      'Sauvegarde complète : tout votre état local, anciennes '
          'sauvegardes toujours lisibles',
      'Profils de boutiques multiples',
      'Plan de baisses de prix en lot pour le stock dormant',
      'Export complet du stock en CSV réimportable',
    ],
  ),
  NouveauteVersion(
    version: '2.5.0',
    titre: 'Partage & import',
    points: [
      'Import de vos ventes passées en CSV, doublons détectés',
      'Carte bilan du mois partageable en image',
      'Journal de chaque article',
      'Rapport mensuel en PDF',
    ],
  ),
  NouveauteVersion(
    version: '2.4.0',
    titre: 'Intelligence prix',
    points: [
      'Estimation de prix d’après vos ventes passées similaires',
      'Comparateur de périodes et objectif annuel',
      'Étiquettes avec QR code par article',
    ],
  ),
  NouveauteVersion(
    version: '2.3.0',
    titre: 'Terrain',
    points: [
      'Mode inventaire : comptage du stock et écarts',
      'Recherche globale dans toute l’app',
      'Actions rapides et historique des prix',
    ],
  ),
  NouveauteVersion(
    version: '2.2.0',
    titre: 'Confiance & aide',
    points: [
      'CGU et confidentialité intégrées, aide et FAQ cherchable',
      'Taille du texte réglable',
      'Bilan annuel « Mon année »',
    ],
  ),
  NouveauteVersion(
    version: '2.1.0',
    titre: 'Rentabilité réelle',
    points: [
      'Dépenses annexes et bénéfice net réel du mois',
      'Vos meilleures sources d’achat',
      'Suggestions de prix psychologiques',
    ],
  ),
  NouveauteVersion(
    version: '2.0.0',
    titre: 'Design pro',
    points: [
      'Nouvelle identité bleu nuit et cyan, écrans repensés',
      'États vides illustrés, squelettes de chargement, '
          'animations douces',
      'Icône et écran de démarrage finalisés',
    ],
  ),
];
