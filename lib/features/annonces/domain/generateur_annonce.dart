/// Générateur d'annonce (étape 15, V6) : titre optimisé, description
/// structurée et hashtags, générés 100 % en local depuis la fiche
/// article. Logique pure et déterministe, testée : aucun appel réseau,
/// aucune promesse mensongère (pas de « comme neuf » si l'état choisi
/// dit le contraire, pas de garantie inventée).
library;

/// État de l'article, choisi par l'utilisateur avant génération.
enum EtatArticle {
  neuf('Neuf', 'neuf, jamais porté/utilisé'),
  tresBonEtat('Très bon état', 'en très bon état'),
  bonEtat('Bon état', 'en bon état'),
  satisfaisant('Satisfaisant', 'en état satisfaisant, avec traces d’usage');

  const EtatArticle(this.libelle, this.mention);

  /// Libellé affiché dans le sélecteur.
  final String libelle;

  /// Formulation honnête reprise dans la description.
  final String mention;
}

/// Ton de l'annonce générée.
enum TonAnnonce {
  simple('Simple'),
  vendeur('Vendeur'),
  premium('Premium');

  const TonAnnonce(this.libelle);
  final String libelle;
}

/// Longueur maximale de titre par plateforme (caractères). Valeurs
/// indicatives issues des formulaires connus ; plateforme inconnue ou
/// personnalisée : [longueurTitreDefaut].
const longueursTitrePlateformes = <String, int>{
  'Vinted': 80,
  'Leboncoin': 50,
  'eBay': 140,
  'Vestiaire Collective': 80,
  'Depop': 80,
  'Etsy': 140,
  'Amazon': 200,
  'Facebook Marketplace': 100,
  'Rakuten': 100,
  'Back Market': 80,
  'Cdiscount': 100,
  'Autre / en main propre': 80,
};

/// Longueur de titre par défaut (plateforme personnalisée/inconnue).
const longueurTitreDefaut = 80;

/// Longueur maximale de titre pour [plateforme].
int longueurTitreMax(String plateforme) =>
    longueursTitrePlateformes[plateforme.trim()] ?? longueurTitreDefaut;

/// Mots-clés vendeurs par catégorie (minuscules, sans accent dans les
/// hashtags). La recherche se fait par inclusion insensible à la casse.
const motsClesCategories = <String, List<String>>{
  'vêtement': ['mode', 'tendance', 'dressing', 'seconde main'],
  'vetement': ['mode', 'tendance', 'dressing', 'seconde main'],
  'chaussure': ['sneakers', 'chaussures', 'streetwear'],
  'sac': ['sac', 'accessoire', 'mode'],
  'montre': ['montre', 'accessoire', 'élégant'],
  'bijou': ['bijou', 'accessoire', 'cadeau'],
  'électronique': ['high-tech', 'électronique', 'occasion testée'],
  'electronique': ['high-tech', 'électronique', 'occasion testée'],
  'console': ['gaming', 'jeux vidéo', 'rétro'],
  'jeu': ['jeux', 'collection', 'cadeau'],
  'livre': ['lecture', 'livre', 'collection'],
  'meuble': ['déco', 'maison', 'vintage'],
  'déco': ['déco', 'maison', 'vintage'],
  'deco': ['déco', 'maison', 'vintage'],
  'sport': ['sport', 'fitness', 'outdoor'],
  'enfant': ['enfant', 'bébé', 'famille'],
  'bébé': ['enfant', 'bébé', 'famille'],
  'beauté': ['beauté', 'soin'],
  'beaute': ['beauté', 'soin'],
};

/// Mots-clés associés à une catégorie (repli générique si inconnue).
List<String> motsClesPourCategorie(String categorie) {
  final cle = categorie.trim().toLowerCase();
  for (final entree in motsClesCategories.entries) {
    if (cle.contains(entree.key)) return entree.value;
  }
  return const ['occasion', 'seconde main', 'bon plan'];
}

/// Annonce générée : titre, description et hashtags prêts à copier.
class AnnonceGeneree {
  const AnnonceGeneree({
    required this.titre,
    required this.description,
    required this.hashtags,
  });

  final String titre;
  final String description;

  /// Hashtags sans le « # » (ex. `mode`), dédupliqués.
  final List<String> hashtags;

  /// Ligne de hashtags prête à coller (« #mode #tendance »).
  String get ligneHashtags => hashtags.map((h) => '#$h').join(' ');

  /// Tout le texte de l'annonce (titre + description + hashtags).
  String get texteComplet => '$titre\n\n$description\n\n$ligneHashtags';
}

/// Tronque [texte] à [max] caractères en coupant au dernier espace
/// (jamais au milieu d'un mot si un espace existe dans la fenêtre).
String tronquerTitre(String texte, int max) {
  final propre = texte.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (propre.length <= max) return propre;
  final coupe = propre.substring(0, max);
  final dernierEspace = coupe.lastIndexOf(' ');
  if (dernierEspace > max ~/ 2) return coupe.substring(0, dernierEspace).trim();
  return coupe.trim();
}

String _sansAccents(String texte) {
  const avec = 'àâäéèêëîïôöùûüçÿñæœ';
  const sans = 'aaaeeeeiioouuucynaeoe';
  final buffer = StringBuffer();
  for (final caractere in texte.toLowerCase().split('')) {
    final i = avec.indexOf(caractere);
    buffer.write(i >= 0 ? sans[i] : caractere);
  }
  return buffer.toString();
}

/// Hashtags depuis le nom, la catégorie et les mots-clés : minuscules,
/// sans accents ni espaces, dédupliqués, 8 maximum.
List<String> hashtagsAnnonce({required String nom, required String categorie}) {
  final candidats = <String>[
    ...nom.split(RegExp(r'[^A-Za-zÀ-ÿ0-9]+')),
    categorie,
    ...motsClesPourCategorie(categorie),
  ];
  final vus = <String>{};
  final resultat = <String>[];
  for (final candidat in candidats) {
    final propre = _sansAccents(candidat).replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (propre.length < 3 || !vus.add(propre)) continue;
    resultat.add(propre);
    if (resultat.length >= 8) break;
  }
  return resultat;
}

/// Génère une annonce déterministe pour un article.
///
/// [prixVise] peut être null (le prix n'est alors pas mentionné),
/// [envoiPossible] ajoute la mention d'envoi soigné, [remiseMainPropre]
/// la remise en main propre. Le titre respecte la longueur maximale de
/// la plateforme ; le ton change l'accroche et la formulation, jamais
/// les faits (état, prix).
///
/// Campagne soldes active (V17) : [prixPromo] remplace le prix
/// affiché, avec mention honnête « Soldes -X % jusqu'au JJ/MM/AAAA
/// (au lieu de Y €) » et hashtag #soldes. Sans campagne, le texte
/// est strictement celui d'avant.
AnnonceGeneree genererAnnonce({
  required String nom,
  required String categorie,
  required String plateforme,
  required EtatArticle etat,
  required TonAnnonce ton,
  double? prixVise,
  bool envoiPossible = true,
  bool remiseMainPropre = false,
  double? prixPromo,
  int? pourcentagePromo,
  String? nomCampagne,
  DateTime? dateFinPromo,
}) {
  final nomPropre = nom.trim().isEmpty ? 'Article' : nom.trim();
  final categoriePropre = categorie.trim().isEmpty
      ? 'Divers'
      : categorie.trim();
  final motsCles = motsClesPourCategorie(categoriePropre);
  String formaterPrix(double prix) =>
      '${prix.toStringAsFixed(2).replaceAll('.', ',')} €';
  final enPromo = prixPromo != null && pourcentagePromo != null;
  final prixAffiche = enPromo ? prixPromo : prixVise;
  final prixTexte = prixAffiche == null ? null : formaterPrix(prixAffiche);
  String deuxChiffres(int n) => n.toString().padLeft(2, '0');
  final mentionPromo = !enPromo
      ? null
      : '• Soldes${nomCampagne == null || nomCampagne.trim().isEmpty ? '' : ' « ${nomCampagne.trim()} »'} : '
            '-$pourcentagePromo %'
            '${dateFinPromo == null ? '' : ' jusqu’au ${deuxChiffres(dateFinPromo.day)}/${deuxChiffres(dateFinPromo.month)}/${dateFinPromo.year}'}'
            '${prixVise == null ? '' : ' (au lieu de ${formaterPrix(prixVise)})'}.';

  final titreBrut = switch (ton) {
    TonAnnonce.simple => '$nomPropre – ${etat.libelle}',
    TonAnnonce.vendeur =>
      '$nomPropre ${etat.libelle.toLowerCase()} – ${motsCles.first}',
    TonAnnonce.premium => '$nomPropre | $categoriePropre | ${etat.libelle}',
  };
  final titre = tronquerTitre(titreBrut, longueurTitreMax(plateforme));

  final accroche = switch (ton) {
    TonAnnonce.simple => 'À vendre : $nomPropre.',
    TonAnnonce.vendeur =>
      'Belle occasion à saisir : $nomPropre, prêt à partir !',
    TonAnnonce.premium => 'Pièce soigneusement sélectionnée : $nomPropre.',
  };

  final lignes = <String>[
    accroche,
    '',
    '• État : ${etat.mention}.',
    '• Catégorie : $categoriePropre.',
    if (prixTexte != null)
      enPromo ? '• Prix promo : $prixTexte.' : '• Prix : $prixTexte.',
    ?mentionPromo,
    if (envoiPossible) '• Envoi possible, colis préparé avec soin.',
    if (remiseMainPropre) '• Remise en main propre possible.',
    '',
    switch (ton) {
      TonAnnonce.simple =>
        'Article vendu en l’état décrit ci-dessus. '
            'N’hésitez pas à poser vos questions avant l’achat.',
      TonAnnonce.vendeur =>
        'Premier arrivé, premier servi : les belles pièces partent vite. '
            'Une question ? Écrivez-moi, je réponds rapidement.',
      TonAnnonce.premium =>
        'Chaque article est vérifié avant envoi et décrit en toute '
            'transparence. Achat en confiance, réponse soignée à '
            'toutes vos questions.',
    },
  ];

  final hashtags = hashtagsAnnonce(nom: nomPropre, categorie: categoriePropre);
  return AnnonceGeneree(
    titre: titre,
    description: lignes.join('\n'),
    hashtags: enPromo && !hashtags.contains('soldes')
        ? [...hashtags.take(7), 'soldes']
        : hashtags,
  );
}
