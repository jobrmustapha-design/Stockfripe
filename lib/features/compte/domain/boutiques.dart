import 'dart:convert';

/// Profils boutiques locaux (étape 24, V14) : plusieurs boutiques sur
/// l'appareil (nom, ville optionnelle, badge couleur), une active.
/// 100 % local, SharedPreferences, aucune migration Drift : le
/// profil actif sert d'identité sur le reçu, la carte bilan, le
/// rapport PDF et Mon compte ; depuis la V15 (étape 25) les articles
/// peuvent en plus être rattachés à une boutique (voir
/// articles_boutique.dart). Logique pure testée.

/// Clé SharedPreferences des profils boutiques.
const cleBoutiques = 'boutiques_v1';

/// Ancienne clé du nom de boutique unique (avant V14) : la boutique
/// principale en est migrée, et elle reste synchronisée avec le nom
/// de la boutique active (reçu, carte bilan, rapport…).
const cleNomBoutique = 'compte_nom_boutique';

/// Couleurs de badge proposées (valeurs ARGB), palette bleu nuit.
const couleursBadgeBoutique = <int>[
  0xFF1565D8, // royal
  0xFF22D3EE, // cyan
  0xFF0A1F44, // nuit
  0xFF7C3AED, // violet
  0xFFDB2777, // rose
  0xFFD97706, // ambre
  0xFF059669, // émeraude
  0xFFDC2626, // rouge
];

/// Un profil boutique local.
class ProfilBoutique {
  const ProfilBoutique({
    required this.id,
    required this.nom,
    this.ville = '',
    this.couleur = 0xFF1565D8,
  });

  final String id;

  /// Nom affiché. Vide uniquement pour la boutique principale migrée
  /// jamais renommée (affichage « Ma boutique »).
  final String nom;
  final String ville;

  /// Couleur du badge (ARGB).
  final int couleur;

  String get nomAffiche => nom.trim().isEmpty ? 'Ma boutique' : nom.trim();

  ProfilBoutique copier({String? nom, String? ville, int? couleur}) =>
      ProfilBoutique(
        id: id,
        nom: nom ?? this.nom,
        ville: ville ?? this.ville,
        couleur: couleur ?? this.couleur,
      );

  Map<String, Object?> versJson() => {
    'id': id,
    'nom': nom,
    'ville': ville,
    'couleur': couleur,
  };

  static ProfilBoutique? depuisJson(Object? brut) {
    if (brut is! Map) return null;
    final id = brut['id'];
    if (id is! String || id.isEmpty) return null;
    final couleur = brut['couleur'];
    return ProfilBoutique(
      id: id,
      nom: brut['nom'] is String ? brut['nom'] as String : '',
      ville: brut['ville'] is String ? brut['ville'] as String : '',
      couleur: couleur is num ? couleur.toInt() : couleursBadgeBoutique.first,
    );
  }
}

/// État des boutiques : liste (jamais vide) + identifiant actif.
class EtatBoutiques {
  const EtatBoutiques({required this.boutiques, required this.idActive});

  final List<ProfilBoutique> boutiques;
  final String idActive;

  ProfilBoutique get active => boutiques.firstWhere(
    (b) => b.id == idActive,
    orElse: () => boutiques.first,
  );

  /// Migration douce : boutique principale depuis l'ancien nom unique.
  factory EtatBoutiques.depuisNomExistant(String? nomExistant) {
    const principale = ProfilBoutique(id: 'principale', nom: '');
    final boutique = principale.copier(nom: (nomExistant ?? '').trim());
    return EtatBoutiques(boutiques: [boutique], idActive: boutique.id);
  }

  /// Ajoute une boutique (nom requis) et l'active.
  EtatBoutiques ajouter({
    required String nom,
    String ville = '',
    int? couleur,
    required String nouvelId,
  }) {
    final nomNet = nom.trim();
    if (nomNet.isEmpty) return this;
    final boutique = ProfilBoutique(
      id: nouvelId,
      nom: nomNet,
      ville: ville.trim(),
      couleur:
          couleur ??
          couleursBadgeBoutique[boutiques.length %
              couleursBadgeBoutique.length],
    );
    return EtatBoutiques(
      boutiques: [...boutiques, boutique],
      idActive: boutique.id,
    );
  }

  /// Modifie une boutique (nom/ville/couleur). Nom vide refusé sauf
  /// pour la principale jamais renommée (on garde l'ancien).
  EtatBoutiques modifier(
    String id, {
    String? nom,
    String? ville,
    int? couleur,
  }) {
    return EtatBoutiques(
      boutiques: [
        for (final b in boutiques)
          if (b.id == id)
            b.copier(
              nom: nom == null || nom.trim().isEmpty ? b.nom : nom.trim(),
              ville: ville?.trim(),
              couleur: couleur,
            )
          else
            b,
      ],
      idActive: idActive,
    );
  }

  /// Renomme la boutique active (même vide : retour à « Ma boutique »,
  /// comportement historique du champ nom de Mon compte).
  EtatBoutiques renommerActive(String nom) => EtatBoutiques(
    boutiques: [
      for (final b in boutiques)
        if (b.id == active.id) b.copier(nom: nom.trim()) else b,
    ],
    idActive: idActive,
  );

  EtatBoutiques activer(String id) {
    if (!boutiques.any((b) => b.id == id)) return this;
    return EtatBoutiques(boutiques: boutiques, idActive: id);
  }

  /// Supprime une boutique ; il en reste toujours au moins une, et si
  /// l'active part, la première restante devient active.
  EtatBoutiques supprimer(String id) {
    if (boutiques.length <= 1) return this;
    final restantes = [
      for (final b in boutiques)
        if (b.id != id) b,
    ];
    if (restantes.length == boutiques.length) return this;
    return EtatBoutiques(
      boutiques: restantes,
      idActive: restantes.any((b) => b.id == idActive)
          ? idActive
          : restantes.first.id,
    );
  }
}

String encoderBoutiques(EtatBoutiques etat) => jsonEncode({
  'active': etat.idActive,
  'boutiques': [for (final b in etat.boutiques) b.versJson()],
});

/// Lecture tolérante : illisible/vide → null (l'appelant migre alors
/// depuis l'ancien nom unique). Doublons d'id écartés.
EtatBoutiques? decoderBoutiques(String? brut) {
  if (brut == null || brut.isEmpty) return null;
  try {
    final decode = jsonDecode(brut);
    if (decode is! Map) return null;
    final liste = decode['boutiques'];
    if (liste is! List) return null;
    final boutiques = <ProfilBoutique>[];
    final ids = <String>{};
    for (final e in liste) {
      final b = ProfilBoutique.depuisJson(e);
      if (b != null && ids.add(b.id)) boutiques.add(b);
    }
    if (boutiques.isEmpty) return null;
    final active = decode['active'];
    return EtatBoutiques(
      boutiques: boutiques,
      idActive: active is String && ids.contains(active)
          ? active
          : boutiques.first.id,
    );
  } catch (_) {
    return null;
  }
}
