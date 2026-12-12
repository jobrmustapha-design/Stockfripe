import '../../../core/data/database.dart';

/// Dépenses annexes (étape 19, V9 « Rentabilité réelle ») : les frais
/// qui ne sont rattachés à aucun article — emballage, déplacements en
/// brocante, stand, abonnements — mais qui mangent le bénéfice.
/// Logique pure testée ; stockage Drift (table `Depenses`, migration
/// additive v1 → v2), inclus dans la sauvegarde JSON.

/// Catégories de dépenses annexes.
enum CategorieDepense {
  emballage('emballage', 'Emballage'),
  deplacement('deplacement', 'Déplacement'),
  standBrocante('stand_brocante', 'Stand brocante'),
  abonnement('abonnement', 'Abonnement'),
  autre('autre', 'Autre');

  const CategorieDepense(this.code, this.libelle);

  /// Valeur stockée en base / sauvegarde.
  final String code;

  /// Libellé affiché en français.
  final String libelle;

  static CategorieDepense depuisCode(String code) =>
      CategorieDepense.values.firstWhere(
        (c) => c.code == code,
        orElse: () => CategorieDepense.autre,
      );
}

/// Total des dépenses d'un mois calendaire donné.
double totalDepensesMois(List<Depense> depenses, DateTime mois) => depenses
    .where((d) => d.date.year == mois.year && d.date.month == mois.month)
    .fold<double>(0, (t, d) => t + d.montant);

/// Total des dépenses d'une année calendaire donnée.
double totalDepensesAnnee(List<Depense> depenses, int annee) => depenses
    .where((d) => d.date.year == annee)
    .fold<double>(0, (t, d) => t + d.montant);

/// Bénéfice net réel du mois : bénéfice des ventes du mois moins les
/// dépenses annexes du même mois. C'est le chiffre qui compte
/// vraiment pour un revendeur.
double beneficeNetReelMois({
  required double beneficeVentesMois,
  required List<Depense> depenses,
  required DateTime maintenant,
}) => beneficeVentesMois - totalDepensesMois(depenses, maintenant);

/// Totaux par catégorie sur un mois, triés du plus gros au plus petit.
/// Les catégories sans dépense du mois sont omises.
List<({CategorieDepense categorie, double total, int nombre})>
totauxDepensesParCategorie(List<Depense> depenses, DateTime mois) {
  final parCategorie = <CategorieDepense, ({double total, int nombre})>{};
  for (final d in depenses) {
    if (d.date.year != mois.year || d.date.month != mois.month) continue;
    final categorie = CategorieDepense.depuisCode(d.categorie);
    final actuel = parCategorie[categorie];
    parCategorie[categorie] = (
      total: (actuel?.total ?? 0) + d.montant,
      nombre: (actuel?.nombre ?? 0) + 1,
    );
  }
  final lignes = [
    for (final e in parCategorie.entries)
      (categorie: e.key, total: e.value.total, nombre: e.value.nombre),
  ]..sort((a, b) => b.total.compareTo(a.total));
  return lignes;
}

/// Validation d'une saisie de dépense : libellé non vide et montant
/// strictement positif. Retourne le message d'erreur ou null si OK.
String? validerDepense({required String libelle, required double? montant}) {
  if (libelle.trim().isEmpty) return 'Donnez un libellé à la dépense.';
  if (montant == null || montant <= 0) {
    return 'Le montant doit être supérieur à 0 €.';
  }
  return null;
}
