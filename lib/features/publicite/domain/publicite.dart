// Publicité maison (étape 13, V4) : bannière élégante pour la
// version gratuite, supprimée immédiatement avec Premium.
//
// Aucun SDK publicitaire n'est intégré pour le moment : le widget est
// isolé (presentation/banniere_publicite.dart) et prêt à accueillir
// AdMob le jour où le compte et les identifiants existeront
// (voir docs/MANUAL_STEPS.md — identifiants en .env, jamais commités).

/// Écrans où la bannière peut apparaître. Jamais sur le paywall ni en
/// mode brocante (saisie rapide sur le terrain).
enum EcranPublicite { onglets, paywall, brocante, autre }

/// Décision d'affichage, logique pure testée.
bool doitAfficherPublicite({
  required bool premium,
  required bool fermeePourSession,
  required EcranPublicite ecran,
}) {
  if (premium) return false;
  if (fermeePourSession) return false;
  return ecran == EcranPublicite.onglets;
}

/// Messages de la bannière maison (promotion Premium, sans prix codé :
/// les prix restent lus depuis le fournisseur d'abonnement).
const messagesPublicite = <String>[
  'Passez à Premium : articles illimités et zéro publicité.',
  'StockFripe Premium supprime cette publicité, pour toujours.',
  'Votre stock grandit ? Premium lève le plafond gratuit.',
  'Premium : sans pub, sans plafond, sans compte.',
];

/// Message du jour (rotation quotidienne stable).
String messagePubliciteDuJour(DateTime maintenant) {
  final jour = DateTime(
    maintenant.year,
    maintenant.month,
    maintenant.day,
  ).difference(DateTime(2026)).inDays;
  return messagesPublicite[jour.abs() % messagesPublicite.length];
}
