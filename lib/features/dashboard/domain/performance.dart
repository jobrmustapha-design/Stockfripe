/// Performance par période du tableau de bord « pro ».
///
/// Fonctions pures, sans dépendance à Flutter ni à Drift : tout est
/// calculé à partir de [LigneVente] et d'une date « maintenant » injectée,
/// ce qui rend les tests déterministes.
library;

/// Période d'analyse choisie par l'utilisateur.
enum Periode {
  mois('Mois', 'Ce mois-ci'),
  troisMois('3 mois', 'Les 3 derniers mois'),
  annee('Année', 'Cette année'),
  tout('Tout', 'Depuis le début');

  const Periode(this.libelleCourt, this.libelleLong);

  /// Texte du sélecteur.
  final String libelleCourt;

  /// Texte descriptif de la période.
  final String libelleLong;
}

/// Une vente réduite aux données utiles au calcul de performance.
class LigneVente {
  const LigneVente({
    required this.date,
    required this.prixVente,
    required this.coutAchat,
    required this.frais,
  });

  /// Date de la vente.
  final DateTime date;

  /// Prix réellement encaissé.
  final double prixVente;

  /// Prix d'achat de l'article.
  final double coutAchat;

  /// Frais réels de la vente (plateforme, envoi…).
  final double frais;

  /// Marge réelle : prix de vente − achat − frais.
  double get marge => prixVente - coutAchat - frais;
}

/// Totaux d'une période.
class ResumePeriode {
  const ResumePeriode({
    required this.nombreVentes,
    required this.chiffreAffaires,
    required this.coutAchats,
    required this.frais,
  });

  /// Résumé d'une période sans vente.
  static const ResumePeriode vide = ResumePeriode(
    nombreVentes: 0,
    chiffreAffaires: 0,
    coutAchats: 0,
    frais: 0,
  );

  final int nombreVentes;
  final double chiffreAffaires;
  final double coutAchats;
  final double frais;

  /// Bénéfice net : CA − achats − frais.
  double get benefice => chiffreAffaires - coutAchats - frais;

  /// Marge nette en fraction du CA (0,25 = 25 %). Null sans CA.
  double? get margeNette =>
      chiffreAffaires > 0 ? benefice / chiffreAffaires : null;

  /// Retour sur investissement : bénéfice / coût d'achat. Null sans achat.
  double? get roi => coutAchats > 0 ? benefice / coutAchats : null;

  /// Panier moyen : CA / nombre de ventes. Null sans vente.
  double? get panierMoyen =>
      nombreVentes > 0 ? chiffreAffaires / nombreVentes : null;
}

/// Sens d'une variation.
enum SensVariation { hausse, baisse, stable }

/// Écart entre la période courante et la précédente.
class Variation {
  const Variation({required this.ecart, required this.ratio});

  /// Écart absolu (courant − précédent), dans l'unité de la mesure.
  final double ecart;

  /// Écart relatif au précédent (0,12 = +12 %). Null si le précédent
  /// vaut zéro (pas de base de comparaison).
  final double? ratio;

  /// Seuil sous lequel un écart est considéré comme nul.
  static const double seuilStable = 0.005;

  SensVariation get sens {
    if (ecart > seuilStable) return SensVariation.hausse;
    if (ecart < -seuilStable) return SensVariation.baisse;
    return SensVariation.stable;
  }
}

/// Variation entre [actuel] et [precedent]. Retourne null si l'une des
/// deux valeurs est inconnue.
Variation? calculerVariation(double? actuel, double? precedent) {
  if (actuel == null || precedent == null) return null;
  final ecart = actuel - precedent;
  final ratio = precedent.abs() > 1e-9 ? ecart / precedent.abs() : null;
  return Variation(ecart: ecart, ratio: ratio);
}

/// Fenêtre temporelle [debut, finExclue).
class FenetrePeriode {
  const FenetrePeriode({required this.debut, required this.finExclue});

  final DateTime debut;
  final DateTime finExclue;

  bool contient(DateTime date) =>
      !date.isBefore(debut) && date.isBefore(finExclue);
}

/// Performance complète d'une période : totaux, comparaison à la période
/// précédente et séries pour les mini-graphiques.
class PerformancePeriode {
  const PerformancePeriode({
    required this.periode,
    required this.courant,
    required this.precedent,
    required this.serieBenefice,
    required this.serieChiffreAffaires,
    required this.serieVentes,
  });

  final Periode periode;
  final ResumePeriode courant;

  /// Période précédente de même durée écoulée. Null pour [Periode.tout].
  final ResumePeriode? precedent;

  /// Bénéfice par intervalle (jour, semaine ou mois selon la période).
  final List<double> serieBenefice;

  /// Chiffre d'affaires par intervalle.
  final List<double> serieChiffreAffaires;

  /// Nombre de ventes par intervalle.
  final List<double> serieVentes;

  Variation? get variationBenefice =>
      calculerVariation(courant.benefice, precedent?.benefice);

  Variation? get variationChiffreAffaires =>
      calculerVariation(courant.chiffreAffaires, precedent?.chiffreAffaires);

  Variation? get variationVentes => calculerVariation(
    courant.nombreVentes.toDouble(),
    precedent?.nombreVentes.toDouble(),
  );

  Variation? get variationMargeNette =>
      calculerVariation(courant.margeNette, precedent?.margeNette);

  Variation? get variationRoi => calculerVariation(courant.roi, precedent?.roi);

  Variation? get variationPanierMoyen =>
      calculerVariation(courant.panierMoyen, precedent?.panierMoyen);

  Variation? get variationFrais =>
      calculerVariation(courant.frais, precedent?.frais);
}

DateTime _jour(DateTime d) => DateTime(d.year, d.month, d.day);

/// Fenêtre courante : du début de la période jusqu'à la fin de la journée
/// « maintenant » (les ventes du jour sont incluses).
FenetrePeriode fenetreCourante(Periode periode, DateTime maintenant) {
  final fin = DateTime(maintenant.year, maintenant.month, maintenant.day + 1);
  switch (periode) {
    case Periode.mois:
      return FenetrePeriode(
        debut: DateTime(maintenant.year, maintenant.month),
        finExclue: fin,
      );
    case Periode.troisMois:
      return FenetrePeriode(
        debut: DateTime(maintenant.year, maintenant.month - 2),
        finExclue: fin,
      );
    case Periode.annee:
      return FenetrePeriode(debut: DateTime(maintenant.year), finExclue: fin);
    case Periode.tout:
      return FenetrePeriode(debut: DateTime(1970), finExclue: fin);
  }
}

/// Fenêtre précédente, **à durée écoulée égale** : le 12 du mois est
/// comparé aux 12 premiers jours du mois précédent, pas au mois complet.
/// Null pour [Periode.tout].
FenetrePeriode? fenetrePrecedente(Periode periode, DateTime maintenant) {
  if (periode == Periode.tout) return null;
  final courante = fenetreCourante(periode, maintenant);
  final joursEcoules = courante.finExclue.difference(courante.debut).inDays;
  final DateTime debut;
  switch (periode) {
    case Periode.mois:
      debut = DateTime(maintenant.year, maintenant.month - 1);
    case Periode.troisMois:
      debut = DateTime(maintenant.year, maintenant.month - 5);
    case Periode.annee:
      debut = DateTime(maintenant.year - 1);
    case Periode.tout:
      return null;
  }
  var fin = DateTime(debut.year, debut.month, debut.day + joursEcoules);
  // Jamais au-delà du début de la période courante.
  if (fin.isAfter(courante.debut)) fin = courante.debut;
  return FenetrePeriode(debut: debut, finExclue: fin);
}

ResumePeriode _resumer(Iterable<LigneVente> lignes) {
  var nombre = 0;
  var ca = 0.0;
  var achats = 0.0;
  var frais = 0.0;
  for (final l in lignes) {
    nombre++;
    ca += l.prixVente;
    achats += l.coutAchat;
    frais += l.frais;
  }
  return ResumePeriode(
    nombreVentes: nombre,
    chiffreAffaires: ca,
    coutAchats: achats,
    frais: frais,
  );
}

/// Débuts des intervalles de la série pour une période donnée.
List<DateTime> _bornesSerie(
  Periode periode,
  DateTime debut,
  DateTime finExclue,
) {
  final bornes = <DateTime>[];
  DateTime suivant(DateTime d) {
    switch (periode) {
      case Periode.mois:
        return DateTime(d.year, d.month, d.day + 1);
      case Periode.troisMois:
        return DateTime(d.year, d.month, d.day + 7);
      case Periode.annee:
      case Periode.tout:
        return DateTime(d.year, d.month + 1);
    }
  }

  var courant = debut;
  while (courant.isBefore(finExclue)) {
    bornes.add(courant);
    courant = suivant(courant);
  }
  return bornes;
}

/// Calcule la performance d'une [periode] à partir des [lignes].
///
/// [maintenant] est injecté pour rendre les tests déterministes.
PerformancePeriode calculerPerformance(
  List<LigneVente> lignes,
  Periode periode,
  DateTime maintenant,
) {
  var courante = fenetreCourante(periode, maintenant);

  // « Tout » : la fenêtre démarre au premier mois contenant une vente
  // (24 mois maximum), pour des séries lisibles.
  if (periode == Periode.tout) {
    if (lignes.isEmpty) {
      return const PerformancePeriode(
        periode: Periode.tout,
        courant: ResumePeriode.vide,
        precedent: null,
        serieBenefice: [],
        serieChiffreAffaires: [],
        serieVentes: [],
      );
    }
    var premiere = lignes.first.date;
    for (final l in lignes) {
      if (l.date.isBefore(premiere)) premiere = l.date;
    }
    var debut = DateTime(premiere.year, premiere.month);
    final plancher = DateTime(maintenant.year, maintenant.month - 23);
    if (debut.isBefore(plancher)) debut = plancher;
    courante = FenetrePeriode(debut: debut, finExclue: courante.finExclue);
  }

  final dansCourante = lignes.where((l) => courante.contient(l.date)).toList();
  final resumeCourant = periode == Periode.tout
      ? _resumer(lignes.where((l) => l.date.isBefore(courante.finExclue)))
      : _resumer(dansCourante);

  final fenetreAvant = fenetrePrecedente(periode, maintenant);
  final resumePrecedent = fenetreAvant == null
      ? null
      : _resumer(lignes.where((l) => fenetreAvant.contient(l.date)));

  // Séries pour les mini-graphiques.
  final bornes = _bornesSerie(periode, courante.debut, courante.finExclue);
  final benefice = List<double>.filled(bornes.length, 0);
  final ca = List<double>.filled(bornes.length, 0);
  final ventes = List<double>.filled(bornes.length, 0);
  for (final l in dansCourante) {
    final jour = _jour(l.date);
    var index = bornes.length - 1;
    for (var i = 0; i < bornes.length; i++) {
      final suite = i + 1 < bornes.length ? bornes[i + 1] : courante.finExclue;
      if (!jour.isBefore(bornes[i]) && jour.isBefore(suite)) {
        index = i;
        break;
      }
    }
    if (index < 0) continue;
    benefice[index] += l.marge;
    ca[index] += l.prixVente;
    ventes[index] += 1;
  }

  return PerformancePeriode(
    periode: periode,
    courant: resumeCourant,
    precedent: resumePrecedent,
    serieBenefice: benefice,
    serieChiffreAffaires: ca,
    serieVentes: ventes,
  );
}
