// Onboarding (étape 14, V5) : présentation en 3 écrans à la première
// ouverture. Logique d'affichage pure et testée.

/// Clé SharedPreferences du flag « présentation déjà vue ».
const cleOnboardingVu = 'onboarding_vu_v1';

/// Nombre d'écrans de la présentation.
const nombreEcransOnboarding = 3;

/// Faut-il afficher la présentation ?
///
/// - [prefsDisponibles] faux (tests sans stockage, erreur de lecture) :
///   jamais d'onboarding, l'app s'ouvre directement — aucun écran
///   existant ne doit être bloqué.
/// - flag absent ou faux avec prefs disponibles : première ouverture,
///   on affiche.
/// - flag vrai : déjà vu, on n'affiche plus (revoir via Réglages).
bool doitAfficherOnboarding({
  required bool? dejaVu,
  required bool prefsDisponibles,
}) {
  if (!prefsDisponibles) return false;
  return dejaVu != true;
}

/// Index suivant borné (bouton « Suivant »).
int ecranSuivant(int index) =>
    index + 1 >= nombreEcransOnboarding ? index : index + 1;

/// Vrai sur le dernier écran (bouton « Commencer »).
bool estDernierEcran(int index) => index >= nombreEcransOnboarding - 1;
