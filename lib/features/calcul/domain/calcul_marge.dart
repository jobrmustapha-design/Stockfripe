/// Logique métier du calcul de marge (étape 2).
///
/// Aucune valeur « officielle » de frais de plateforme n'est codée ici :
/// les profils de frais sont des données modifiables par l'utilisateur.
library;

/// Profil de frais d'une plateforme de revente.
///
/// [pourcentage] est un taux appliqué sur le prix de vente (0,05 = 5 %),
/// [fixe] un montant fixe en euros. Les deux sont modifiables : les frais
/// des plateformes changent, aucune valeur par défaut n'est une affirmation
/// de tarif réel.
class ProfilFrais {
  const ProfilFrais({
    required this.plateforme,
    required this.pourcentage,
    required this.fixe,
  });

  final String plateforme;

  /// Taux appliqué sur le prix de vente (0,05 = 5 %).
  final double pourcentage;

  /// Montant fixe en euros ajouté aux frais.
  final double fixe;

  ProfilFrais copyWith({double? pourcentage, double? fixe}) => ProfilFrais(
        plateforme: plateforme,
        pourcentage: pourcentage ?? this.pourcentage,
        fixe: fixe ?? this.fixe,
      );

  @override
  bool operator ==(Object other) =>
      other is ProfilFrais &&
      other.plateforme == plateforme &&
      other.pourcentage == pourcentage &&
      other.fixe == fixe;

  @override
  int get hashCode => Object.hash(plateforme, pourcentage, fixe);
}

/// Entrées du calcul rapide.
class EntreeCalcul {
  const EntreeCalcul({
    required this.prixAchat,
    required this.prixVente,
    required this.fraisEnvoi,
    required this.autresFrais,
    required this.profil,
  });

  /// Prix d'achat de l'article (€).
  final double prixAchat;

  /// Prix de revente visé (€).
  final double prixVente;

  /// Frais d'envoi estimés (€).
  final double fraisEnvoi;

  /// Autres frais : nettoyage, réparation, emballage… (€).
  final double autresFrais;

  /// Profil de frais de la plateforme choisie.
  final ProfilFrais profil;
}

/// Résultat du calcul rapide.
class ResultatCalcul {
  const ResultatCalcul({
    required this.fraisPlateforme,
    required this.totalFrais,
    required this.margeNette,
    required this.margePourcent,
    required this.retourSurInvestissement,
  });

  /// Frais de plateforme estimés (€) : taux × prix de vente + fixe.
  final double fraisPlateforme;

  /// Frais plateforme + envoi + autres (€).
  final double totalFrais;

  /// Marge nette (€) : prix de vente − prix d'achat − total des frais.
  final double margeNette;

  /// Marge en % du prix de vente. Null si le prix de vente est nul.
  final double? margePourcent;

  /// Retour sur investissement en % : marge nette rapportée à l'argent
  /// engagé (prix d'achat + frais payés d'avance, hors frais de plateforme
  /// prélevés sur la vente). Null si rien n'est engagé.
  final double? retourSurInvestissement;
}

/// Calcule la marge nette, la marge en % et le retour sur investissement.
///
/// Formules (voir docs/DECISIONS.md, D11) :
/// - frais plateforme = prixVente × taux + fixe
/// - marge nette = prixVente − prixAchat − frais plateforme − envoi − autres
/// - marge % = marge nette / prix de vente
/// - ROI = marge nette / (prixAchat + envoi + autres)
ResultatCalcul calculerMarge(EntreeCalcul entree) {
  final fraisPlateforme =
      entree.prixVente * entree.profil.pourcentage + entree.profil.fixe;
  final totalFrais =
      fraisPlateforme + entree.fraisEnvoi + entree.autresFrais;
  final margeNette = entree.prixVente - entree.prixAchat - totalFrais;
  final margePourcent =
      entree.prixVente > 0 ? margeNette / entree.prixVente * 100 : null;
  final engage = entree.prixAchat + entree.fraisEnvoi + entree.autresFrais;
  final roi = engage > 0 ? margeNette / engage * 100 : null;

  return ResultatCalcul(
    fraisPlateforme: fraisPlateforme,
    totalFrais: totalFrais,
    margeNette: margeNette,
    margePourcent: margePourcent,
    retourSurInvestissement: roi,
  );
}

/// Convertit une saisie française (« 12,50 », « 12.50 », « 1 250,99 € »)
/// en montant. Renvoie null si la saisie est vide ou invalide.
double? parseMontant(String saisie) {
  var texte = saisie.trim();
  if (texte.isEmpty) return null;
  texte = texte
      .replaceAll('€', '')
      .replaceAll(' ', '')
      .replaceAll(' ', '')
      .replaceAll(' ', '')
      .replaceAll(',', '.');
  final valeur = double.tryParse(texte);
  if (valeur == null || valeur.isNaN || valeur.isInfinite) return null;
  return valeur;
}
