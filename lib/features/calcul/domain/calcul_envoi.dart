/// Calculateur d'envoi (étape 15, V6) : estimation indicative des
/// frais d'expédition en France selon le poids et le type d'envoi.
///
/// ⚠️ Tarifs INDICATIFS (ordres de grandeur constatés fin 2026, à
/// vérifier sur les sites des transporteurs avant de fixer un prix) :
/// ils changent régulièrement et dépendent des options (suivi,
/// assurance, dépôt/retrait). Aucune donnée n'est récupérée en ligne :
/// la grille ci-dessous est un jeu de constantes documentées.
library;

/// Type d'envoi estimé.
enum TypeEnvoi {
  lettre('Lettre'),
  colis('Colis');

  const TypeEnvoi(this.libelle);
  final String libelle;
}

/// Un palier tarifaire : prix applicable jusqu'à [poidsMaxGrammes]
/// inclus.
class PalierEnvoi {
  const PalierEnvoi(this.poidsMaxGrammes, this.prix);
  final int poidsMaxGrammes;
  final double prix;
}

/// Grille indicative d'un transporteur pour un type d'envoi.
class GrilleTransporteur {
  const GrilleTransporteur({
    required this.nom,
    required this.type,
    required this.paliers,
    this.note,
  });

  final String nom;
  final TypeEnvoi type;

  /// Paliers triés par poids croissant.
  final List<PalierEnvoi> paliers;

  /// Précision affichée (dépôt point relais, suivi inclus…).
  final String? note;
}

/// Grilles indicatives FR (fin 2026, à vérifier) : lettre suivie et
/// colis point relais/domicile des transporteurs courants des
/// revendeurs. Mettre à jour ici quand les tarifs bougent.
const grillesEnvoi = <GrilleTransporteur>[
  GrilleTransporteur(
    nom: 'La Poste — Lettre suivie',
    type: TypeEnvoi.lettre,
    note: 'Suivi inclus, boîte aux lettres',
    paliers: [
      PalierEnvoi(20, 1.99),
      PalierEnvoi(100, 2.99),
      PalierEnvoi(250, 3.99),
      PalierEnvoi(500, 5.49),
      PalierEnvoi(1000, 6.99),
      PalierEnvoi(2000, 8.99),
      PalierEnvoi(3000, 10.99),
    ],
  ),
  GrilleTransporteur(
    nom: 'Mondial Relay — Point Relais',
    type: TypeEnvoi.colis,
    note: 'Dépôt et retrait en point relais',
    paliers: [
      PalierEnvoi(500, 4.40),
      PalierEnvoi(1000, 5.40),
      PalierEnvoi(2000, 6.60),
      PalierEnvoi(3000, 7.60),
      PalierEnvoi(5000, 9.60),
      PalierEnvoi(7000, 11.60),
      PalierEnvoi(10000, 14.60),
    ],
  ),
  GrilleTransporteur(
    nom: 'Chronopost — Shop2Shop',
    type: TypeEnvoi.colis,
    note: 'Dépôt et retrait en relais Pickup',
    paliers: [
      PalierEnvoi(500, 4.90),
      PalierEnvoi(1000, 5.90),
      PalierEnvoi(2000, 7.10),
      PalierEnvoi(3000, 8.10),
      PalierEnvoi(5000, 10.10),
      PalierEnvoi(10000, 14.90),
    ],
  ),
  GrilleTransporteur(
    nom: 'La Poste — Colissimo domicile',
    type: TypeEnvoi.colis,
    note: 'Livraison à domicile avec suivi',
    paliers: [
      PalierEnvoi(250, 5.25),
      PalierEnvoi(500, 6.35),
      PalierEnvoi(750, 7.25),
      PalierEnvoi(1000, 8.25),
      PalierEnvoi(2000, 9.55),
      PalierEnvoi(5000, 14.65),
      PalierEnvoi(10000, 21.65),
    ],
  ),
];

/// Estimation pour un transporteur : prix indicatif et palier retenu.
class EstimationEnvoi {
  const EstimationEnvoi({
    required this.transporteur,
    required this.prix,
    required this.poidsMaxGrammes,
    this.note,
  });

  final String transporteur;
  final double prix;
  final int poidsMaxGrammes;
  final String? note;
}

/// Prix d'une grille pour [poidsGrammes], ou null si le poids dépasse
/// le dernier palier (ou est invalide).
PalierEnvoi? palierPourPoids(GrilleTransporteur grille, int poidsGrammes) {
  if (poidsGrammes <= 0) return null;
  for (final palier in grille.paliers) {
    if (poidsGrammes <= palier.poidsMaxGrammes) return palier;
  }
  return null;
}

/// Estimations pour un poids et un type d'envoi, triées du moins cher
/// au plus cher. Liste vide si poids invalide ou hors grille partout.
List<EstimationEnvoi> estimerEnvoi({
  required int poidsGrammes,
  required TypeEnvoi type,
}) {
  final estimations = <EstimationEnvoi>[];
  for (final grille in grillesEnvoi) {
    if (grille.type != type) continue;
    final palier = palierPourPoids(grille, poidsGrammes);
    if (palier == null) continue;
    estimations.add(
      EstimationEnvoi(
        transporteur: grille.nom,
        prix: palier.prix,
        poidsMaxGrammes: palier.poidsMaxGrammes,
        note: grille.note,
      ),
    );
  }
  estimations.sort((a, b) => a.prix.compareTo(b.prix));
  return estimations;
}

/// Convertit une saisie poids en grammes : accepte « 500 », « 500 g »,
/// « 0,5 kg », « 1.2kg ». Retourne null si illisible ou ≤ 0.
/// Sans unité, la valeur est interprétée en grammes.
int? poidsEnGrammes(String saisie) {
  var propre = saisie.trim().toLowerCase().replaceAll(' ', '');
  if (propre.isEmpty) return null;
  var facteur = 1.0;
  if (propre.endsWith('kg')) {
    facteur = 1000;
    propre = propre.substring(0, propre.length - 2);
  } else if (propre.endsWith('g')) {
    propre = propre.substring(0, propre.length - 1);
  }
  final valeur = double.tryParse(propre.replaceAll(',', '.'));
  if (valeur == null || valeur <= 0) return null;
  final grammes = (valeur * facteur).round();
  return grammes <= 0 ? null : grammes;
}

/// Mention affichée partout où les estimations apparaissent.
const mentionTarifsIndicatifs =
    'Tarifs indicatifs (ordres de grandeur fin 2026) : vérifiez le '
    'prix exact sur le site du transporteur avant de fixer votre '
    'prix de vente.';
