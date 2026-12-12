import '../../../core/data/database.dart';
import '../../depenses/domain/depense.dart';

/// Carte bilan partageable (étape 23, V13) : contenu agrégé du mois
/// en cours, rendu en image signature bleu nuit ou partagé en texte
/// en repli. Aucune donnée sensible au-delà des agrégats choisis :
/// pas de nom d'article, pas de lieu, pas de prix d'achat unitaire.
/// Logique pure testée.

const nomsMoisFr = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

String _euros(double v) => '${v.toStringAsFixed(2).replaceAll('.', ',')} €';

/// Contenu de la carte bilan du mois.
class ContenuCarteBilan {
  const ContenuCarteBilan({
    required this.titre,
    required this.nomBoutique,
    required this.chiffreAffaires,
    required this.beneficeVentes,
    required this.depensesMois,
    required this.beneficeNetReel,
    required this.nombreVentes,
    required this.meilleurePlateforme,
    required this.beneficeMeilleurePlateforme,
    required this.objectifMensuel,
    required this.progressionObjectif,
  });

  /// « décembre 2026 ».
  final String titre;
  final String nomBoutique;
  final double chiffreAffaires;
  final double beneficeVentes;
  final double depensesMois;

  /// Bénéfice des ventes − dépenses annexes du mois.
  final double beneficeNetReel;
  final int nombreVentes;

  /// Plateforme la plus rentable du mois (null sans vente).
  final String? meilleurePlateforme;
  final double beneficeMeilleurePlateforme;

  /// Objectif mensuel (0 = aucun objectif défini).
  final double objectifMensuel;

  /// Progression vers l'objectif (0 à 1+, null sans objectif).
  final double? progressionObjectif;

  bool get aDesVentes => nombreVentes > 0;

  /// Version texte de la carte (repli si le partage d'image échoue).
  String get textePartage {
    final lignes = <String>[
      'StockFripe — mon bilan de $titre'
          '${nomBoutique.trim().isEmpty ? '' : ' · ${nomBoutique.trim()}'}',
      'Ventes : $nombreVentes',
      'Chiffre d’affaires : ${_euros(chiffreAffaires)}',
      'Bénéfice net réel : ${_euros(beneficeNetReel)}',
      if (meilleurePlateforme != null)
        'Meilleure plateforme : $meilleurePlateforme '
            '(${_euros(beneficeMeilleurePlateforme)})',
      if (objectifMensuel > 0)
        'Objectif du mois : ${_euros(beneficeVentes)} / '
            '${_euros(objectifMensuel)} '
            '(${((progressionObjectif ?? 0) * 100).round()} %)',
    ];
    return lignes.join('\n');
  }
}

/// Calcule le contenu de la carte pour le mois de [maintenant].
ContenuCarteBilan calculerCarteBilan({
  required List<VenteAvecArticle> ventes,
  required List<Depense> depenses,
  required DateTime maintenant,
  double objectifMensuel = 0,
  String nomBoutique = '',
}) {
  final ventesMois = ventes
      .where(
        (v) =>
            v.vente.dateVente.year == maintenant.year &&
            v.vente.dateVente.month == maintenant.month,
      )
      .toList();
  final ca = ventesMois.fold<double>(0, (t, v) => t + v.vente.prixReel);
  final benefice = ventesMois.fold<double>(0, (t, v) => t + v.margeReelle);
  final depensesMois = totalDepensesMois(depenses, maintenant);

  final parPlateforme = <String, double>{};
  for (final v in ventesMois) {
    final plateforme = v.vente.plateforme.trim().isEmpty
        ? 'Non renseignée'
        : v.vente.plateforme.trim();
    parPlateforme.update(
      plateforme,
      (t) => t + v.margeReelle,
      ifAbsent: () => v.margeReelle,
    );
  }
  MapEntry<String, double>? meilleure;
  for (final e in parPlateforme.entries) {
    if (meilleure == null || e.value > meilleure.value) meilleure = e;
  }

  return ContenuCarteBilan(
    titre: '${nomsMoisFr[maintenant.month - 1]} ${maintenant.year}',
    nomBoutique: nomBoutique,
    chiffreAffaires: ca,
    beneficeVentes: benefice,
    depensesMois: depensesMois,
    beneficeNetReel: benefice - depensesMois,
    nombreVentes: ventesMois.length,
    meilleurePlateforme: meilleure?.key,
    beneficeMeilleurePlateforme: meilleure?.value ?? 0,
    objectifMensuel: objectifMensuel,
    progressionObjectif: objectifMensuel > 0
        ? benefice / objectifMensuel
        : null,
  );
}
