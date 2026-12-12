/// Plateformes de vente (étape 13, V4) : catalogue pré-inséré,
/// badges originaux (couleur + initiales + icône Material, aucun logo
/// officiel copié — application indépendante, non affiliée) et
/// plateformes personnalisées choisies par l'utilisateur.
///
/// Le nom reste la clé utilisée partout (base Drift, profils de frais,
/// ventes) : les métadonnées visuelles vivent en SharedPreferences.
class PlateformeInfo {
  const PlateformeInfo({
    required this.nom,
    required this.couleur,
    required this.initiales,
    this.icone = 'storefront',
    this.personnalisee = false,
    this.active = true,
  });

  /// Nom affiché et clé en base (ex. « Vinted »).
  final String nom;

  /// Couleur du badge (ARGB, ex. 0xFF007782).
  final int couleur;

  /// 1 à 3 caractères affichés dans le badge.
  final String initiales;

  /// Clé d'icône Material (voir badge_plateforme.dart).
  final String icone;

  /// Vrai si créée par l'utilisateur (modifiable/supprimable).
  final bool personnalisee;

  /// Vrai si proposée dans les sélecteurs.
  final bool active;

  PlateformeInfo copyWith({
    String? nom,
    int? couleur,
    String? initiales,
    String? icone,
    bool? active,
  }) {
    return PlateformeInfo(
      nom: nom ?? this.nom,
      couleur: couleur ?? this.couleur,
      initiales: initiales ?? this.initiales,
      icone: icone ?? this.icone,
      personnalisee: personnalisee,
      active: active ?? this.active,
    );
  }

  Map<String, Object?> toJson() => {
        'nom': nom,
        'couleur': couleur,
        'initiales': initiales,
        'icone': icone,
        'personnalisee': personnalisee,
        'active': active,
      };

  /// Lecture tolérante : retourne null si l'entrée est inexploitable.
  static PlateformeInfo? fromJson(Object? json) {
    if (json is! Map) return null;
    final nom = json['nom'];
    if (nom is! String || nom.trim().isEmpty) return null;
    final couleur = json['couleur'];
    final initiales = json['initiales'];
    final icone = json['icone'];
    return PlateformeInfo(
      nom: nom.trim(),
      couleur: couleur is int ? couleur : 0xFF065F46,
      initiales: initiales is String && initiales.trim().isNotEmpty
          ? initiales.trim()
          : initialesDepuisNom(nom),
      icone: icone is String && iconesPlateformes.contains(icone)
          ? icone
          : 'storefront',
      personnalisee: json['personnalisee'] == true,
      active: json['active'] != false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PlateformeInfo &&
      other.nom == nom &&
      other.couleur == couleur &&
      other.initiales == initiales &&
      other.icone == icone &&
      other.personnalisee == personnalisee &&
      other.active == active;

  @override
  int get hashCode =>
      Object.hash(nom, couleur, initiales, icone, personnalisee, active);
}

/// Icônes Material proposées pour les badges (clés stables persistées).
const iconesPlateformes = <String>[
  'storefront',
  'shopping_bag',
  'sell',
  'diamond',
  'devices',
  'palette',
  'local_shipping',
  'groups',
  'recycling',
  'handshake',
  'public',
  'favorite',
];

/// Palette de couleurs proposée pour les plateformes personnalisées.
const palettePlateformes = <int>[
  0xFF065F46, // vert marque
  0xFF007782, // sarcelle
  0xFFB45309, // ambre
  0xFFB91C1C, // rouge
  0xFF6D28D9, // violet
  0xFF1D4ED8, // bleu
  0xFFDB2777, // rose
  0xFF0F172A, // encre
  0xFFEA580C, // orange
  0xFF0891B2, // cyan
];

/// Catalogue pré-inséré : plateformes connues des revendeurs en France.
/// Couleurs évocatrices mais badges 100 % originaux (initiales + icône).
const cataloguePlateformes = <PlateformeInfo>[
  PlateformeInfo(
    nom: 'Vinted',
    couleur: 0xFF007782,
    initiales: 'Vi',
    icone: 'shopping_bag',
  ),
  PlateformeInfo(
    nom: 'Leboncoin',
    couleur: 0xFFEA580C,
    initiales: 'Lb',
    icone: 'sell',
  ),
  PlateformeInfo(
    nom: 'eBay',
    couleur: 0xFF1D4ED8,
    initiales: 'eB',
    icone: 'public',
  ),
  PlateformeInfo(
    nom: 'Vestiaire Collective',
    couleur: 0xFF0F172A,
    initiales: 'VC',
    icone: 'diamond',
  ),
  PlateformeInfo(
    nom: 'Depop',
    couleur: 0xFFB91C1C,
    initiales: 'De',
    icone: 'favorite',
  ),
  PlateformeInfo(
    nom: 'Etsy',
    couleur: 0xFFC2410C,
    initiales: 'Et',
    icone: 'palette',
  ),
  PlateformeInfo(
    nom: 'Amazon',
    couleur: 0xFF92400E,
    initiales: 'Am',
    icone: 'local_shipping',
  ),
  PlateformeInfo(
    nom: 'Facebook Marketplace',
    couleur: 0xFF2563EB,
    initiales: 'FM',
    icone: 'groups',
  ),
  PlateformeInfo(
    nom: 'Rakuten',
    couleur: 0xFFBE123C,
    initiales: 'Ra',
    icone: 'storefront',
  ),
  PlateformeInfo(
    nom: 'Back Market',
    couleur: 0xFF15803D,
    initiales: 'BM',
    icone: 'recycling',
  ),
  PlateformeInfo(
    nom: 'Cdiscount',
    couleur: 0xFFB45309,
    initiales: 'Cd',
    icone: 'devices',
  ),
  PlateformeInfo(
    nom: 'Autre / en main propre',
    couleur: 0xFF065F46,
    initiales: 'MP',
    icone: 'handshake',
  ),
];

/// Initiales automatiques depuis un nom : 1re lettre des deux premiers
/// mots significatifs, sinon les deux premières lettres.
String initialesDepuisNom(String nom) {
  final mots = nom
      .trim()
      .split(RegExp(r'[\s\-_/]+'))
      .where((m) => m.isNotEmpty)
      .toList();
  if (mots.isEmpty) return '?';
  if (mots.length == 1) {
    final mot = mots.first;
    if (mot.length == 1) return mot.toUpperCase();
    return mot[0].toUpperCase() + mot[1].toLowerCase();
  }
  return mots[0][0].toUpperCase() + mots[1][0].toUpperCase();
}

/// Retrouve une plateforme par nom (insensible à la casse) ; à défaut,
/// badge générique dérivé du nom (anciennes données, import CSV…).
PlateformeInfo trouverPlateforme(List<PlateformeInfo> liste, String nom) {
  final cherche = nom.trim().toLowerCase();
  for (final p in liste) {
    if (p.nom.toLowerCase() == cherche) return p;
  }
  for (final p in cataloguePlateformes) {
    if (p.nom.toLowerCase() == cherche) return p;
  }
  final affiche = nom.trim().isEmpty ? 'Non renseignée' : nom.trim();
  return PlateformeInfo(
    nom: affiche,
    couleur: 0xFF475569,
    initiales: initialesDepuisNom(affiche),
  );
}

/// Fusionne une liste persistée avec le catalogue : les plateformes
/// connues absentes (ajoutées par une mise à jour) réapparaissent,
/// l'ordre et les choix utilisateur sont conservés.
List<PlateformeInfo> fusionnerCatalogue(List<PlateformeInfo> persistee) {
  if (persistee.isEmpty) return List.of(cataloguePlateformes);
  final noms = {for (final p in persistee) p.nom.toLowerCase()};
  return [
    ...persistee,
    for (final p in cataloguePlateformes)
      if (!noms.contains(p.nom.toLowerCase())) p,
  ];
}

/// Validation d'un nom de plateforme personnalisée : non vide, unique
/// (insensible à la casse), longueur raisonnable. Retourne le message
/// d'erreur, ou null si le nom est accepté. [nomActuel] permet de
/// modifier une plateforme sans se heurter à son propre nom.
String? validerNomPlateforme(
  List<PlateformeInfo> liste,
  String nom, {
  String? nomActuel,
}) {
  final propre = nom.trim();
  if (propre.isEmpty) return 'Le nom est obligatoire.';
  if (propre.length > 40) return '40 caractères maximum.';
  final doublon = liste.any(
    (p) =>
        p.nom.toLowerCase() == propre.toLowerCase() &&
        p.nom.toLowerCase() != (nomActuel ?? '').toLowerCase(),
  );
  if (doublon) return 'Une plateforme porte déjà ce nom.';
  return null;
}

/// Plateformes proposées dans les sélecteurs : actives, plus la valeur
/// courante si elle a été désactivée (pour ne pas perdre la donnée).
List<PlateformeInfo> plateformesProposees(
  List<PlateformeInfo> liste, {
  String? valeurCourante,
}) {
  final actives = [for (final p in liste) if (p.active) p];
  if (valeurCourante != null &&
      valeurCourante.trim().isNotEmpty &&
      !actives.any((p) => p.nom == valeurCourante)) {
    actives.add(trouverPlateforme(liste, valeurCourante));
  }
  return actives.isEmpty ? List.of(cataloguePlateformes) : actives;
}
