import 'calcul_marge.dart';

/// Prix psychologiques (étape 19, V9) : suggestions d'arrondi
/// « vendeur » autour du prix visé (19,99 € plutôt que 20,40 €),
/// avec la marge recalculée pour chaque suggestion.
///
/// Règles déterministes :
/// - pas selon la magnitude du prix visé : 1 € sous 10 €, 5 € sous
///   50 €, 10 € sous 200 €, 50 € sous 1 000 €, 100 € au-delà ;
/// - palier = plus grand multiple du pas inférieur ou égal au prix
///   visé (les suggestions encadrent le prix visé) ;
/// - suggestions : palier − 0,01 (prix « charme » juste sous le
///   seuil), palier (prix rond), palier + pas − 0,01 (charme du
///   palier suivant) ;
/// - suggestions strictement positives, dédupliquées, triées.
/// Un prix visé nul, négatif ou non fini ne donne aucune suggestion.

/// Pas d'arrondi selon la magnitude du prix.
double pasPrixPsychologique(double prix) {
  if (prix < 10) return 1;
  if (prix < 50) return 5;
  if (prix < 200) return 10;
  if (prix < 1000) return 50;
  return 100;
}

/// Prix suggérés autour de [prixVise], triés croissants.
List<double> prixPsychologiques(double prixVise) {
  if (!prixVise.isFinite || prixVise <= 0) return const [];
  final pas = pasPrixPsychologique(prixVise);
  final arrondi = (prixVise / pas).floor() * pas;
  final candidats = <double>[arrondi - 0.01, arrondi, arrondi + pas - 0.01];
  final suggestions = <double>[];
  for (final candidat in candidats) {
    // Arrondi au centime pour éviter les flottants du type 19.989999.
    final prix = (candidat * 100).round() / 100;
    if (prix > 0 && !suggestions.contains(prix)) suggestions.add(prix);
  }
  suggestions.sort();
  return suggestions;
}

/// Une suggestion de prix avec sa marge recalculée.
class SuggestionPrix {
  const SuggestionPrix({
    required this.prix,
    required this.margeNette,
    required this.ecartAvecVise,
  });

  final double prix;

  /// Marge nette si l'article se vend à ce prix (mêmes frais que
  /// l'entrée de calcul, seul le prix de vente change).
  final double margeNette;

  /// Écart avec le prix visé initial (négatif = moins cher).
  final double ecartAvecVise;
}

/// Suggestions autour du prix de vente de [entree], marge recalculée
/// pour chacune avec les mêmes frais et profil de plateforme.
List<SuggestionPrix> suggestionsPrixPsychologiques(EntreeCalcul entree) {
  return [
    for (final prix in prixPsychologiques(entree.prixVente))
      SuggestionPrix(
        prix: prix,
        margeNette: calculerMarge(
          EntreeCalcul(
            prixAchat: entree.prixAchat,
            prixVente: prix,
            fraisEnvoi: entree.fraisEnvoi,
            autresFrais: entree.autresFrais,
            profil: entree.profil,
          ),
        ).margeNette,
        ecartAvecVise: prix - entree.prixVente,
      ),
  ];
}
