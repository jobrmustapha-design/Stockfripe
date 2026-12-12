/// Aides pures (sans SDK) pour transformer les produits d'un store en
/// produits StockFripe. Testées sans plateforme ; le service RevenueCat
/// s'en sert pour garder sa propre logique minimale.
library;

/// Unité de durée d'une période d'essai.
enum UnitePeriode { jour, semaine, mois, an }

/// Type de forfait d'un produit d'abonnement.
enum TypeForfait { mensuel, annuel, hebdomadaire, autre }

/// Nombre de jours d'un essai gratuit : [nombre] × durée de [unite]
/// (un mois compte 30 jours, un an 365).
int joursEssai(int nombre, UnitePeriode unite) {
  if (nombre <= 0) return 0;
  return switch (unite) {
    UnitePeriode.jour => nombre,
    UnitePeriode.semaine => nombre * 7,
    UnitePeriode.mois => nombre * 30,
    UnitePeriode.an => nombre * 365,
  };
}

/// Période affichée sur le paywall (« 4,99 € / mois »).
String libellePeriode(TypeForfait type) => switch (type) {
  TypeForfait.mensuel => 'mois',
  TypeForfait.annuel => 'an',
  TypeForfait.hebdomadaire => 'semaine',
  TypeForfait.autre => 'période',
};

/// Titre affiché : fixe pour les forfaits connus (les titres des stores
/// contiennent souvent le nom de l'app, ex. « Premium (StockFripe) »),
/// sinon le titre du store nettoyé de ce suffixe.
String titreProduit(TypeForfait type, String titreStore) {
  switch (type) {
    case TypeForfait.mensuel:
      return 'Premium mensuel';
    case TypeForfait.annuel:
      return 'Premium annuel';
    case TypeForfait.hebdomadaire:
      return 'Premium hebdomadaire';
    case TypeForfait.autre:
      final propre = titreStore.replaceFirst(RegExp(r'\s*\([^)]*\)\s*$'), '');
      return propre.trim().isEmpty ? 'Premium' : propre.trim();
  }
}

/// Retrouve l'identifiant de produit correspondant à l'identifiant donné
/// par un droit actif.
///
/// Sur Android, un produit s'identifie « abonnement:offre-de-base »
/// (ex. `premium_mensuel:mensuel`) alors que le droit actif ne porte que
/// `premium_mensuel` : on rapproche les deux. Sans correspondance,
/// l'identifiant du droit est rendu tel quel.
String rapprocherIdProduit(String idDroit, Iterable<String> idsProduits) {
  for (final id in idsProduits) {
    if (id == idDroit) return id;
  }
  for (final id in idsProduits) {
    if (id.startsWith('$idDroit:')) return id;
  }
  return idDroit;
}
