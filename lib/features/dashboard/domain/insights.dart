import '../../../core/data/database.dart';
import '../../depenses/domain/depense.dart';
import 'bilan_pro.dart';

/// Insights automatiques et score de santé du stock (étape 12, V3).
///
/// Valeur ajoutée retenue d'après les concurrents FR (Suivi Vinted,
/// Vestock, Margeo : objectif recalculé, stats par catégorie/plateforme,
/// rotation, projection) mais en règles locales transparentes, sans IA
/// externe ni envoi de données. Fonctions pures testées.

/// Tendance du bénéfice du mois en cours vs mois précédent.
class TendanceMois {
  const TendanceMois({
    required this.beneficeMois,
    required this.beneficeMoisPrecedent,
    required this.ecartEuros,
    required this.ecartPourcent,
  });

  final double beneficeMois;
  final double beneficeMoisPrecedent;
  final double ecartEuros;

  /// Écart relatif (0,25 = +25 %). Null si le mois précédent est à 0
  /// (pourcentage non significatif).
  final double? ecartPourcent;

  bool get enHausse => ecartEuros > 0;
  bool get enBaisse => ecartEuros < 0;
  bool get stable => ecartEuros == 0;
}

TendanceMois tendanceMois(List<VenteAvecArticle> ventes, DateTime maintenant) {
  final precedent = DateTime(maintenant.year, maintenant.month - 1);
  var mois = 0.0;
  var moisPrecedent = 0.0;
  for (final v in ventes) {
    final d = v.vente.dateVente;
    if (d.year == maintenant.year && d.month == maintenant.month) {
      mois += v.margeReelle;
    } else if (d.year == precedent.year && d.month == precedent.month) {
      moisPrecedent += v.margeReelle;
    }
  }
  final ecart = mois - moisPrecedent;
  return TendanceMois(
    beneficeMois: mois,
    beneficeMoisPrecedent: moisPrecedent,
    ecartEuros: ecart,
    ecartPourcent: moisPrecedent == 0 ? null : ecart / moisPrecedent.abs(),
  );
}

/// Type d'insight, pour choisir icône et couleur dans l'UI.
enum TypeInsight { positif, attention, info }

/// Un conseil automatique affiché dans le tableau de bord.
class Insight {
  const Insight({
    required this.titre,
    required this.detail,
    required this.type,
  });

  final String titre;
  final String detail;
  final TypeInsight type;
}

String _euros(double v) => '${v.toStringAsFixed(2).replaceAll('.', ',')} €';

/// Génère les insights du moment à partir des données locales :
/// tendance, meilleure catégorie/plateforme, rotation, dormants,
/// projection d'objectif. Liste vide si pas encore de données.
List<Insight> genererInsights({
  required List<VenteAvecArticle> ventes,
  required List<Article> articles,
  required DateTime maintenant,
  double objectifMensuel = 0,
  Map<int, DateTime> reposts = const {},
}) {
  final insights = <Insight>[];
  if (ventes.isEmpty && articles.isEmpty) return insights;

  final tendance = tendanceMois(ventes, maintenant);
  if (ventes.isNotEmpty) {
    if (tendance.enHausse) {
      insights.add(
        Insight(
          titre: 'Bénéfice en hausse ce mois-ci',
          detail:
              '${_euros(tendance.beneficeMois)} contre '
              '${_euros(tendance.beneficeMoisPrecedent)} le mois dernier'
              '${tendance.ecartPourcent == null ? '' : ' (+${(tendance.ecartPourcent! * 100).round()} %)'}'
              '. Continuez sur cette lancée.',
          type: TypeInsight.positif,
        ),
      );
    } else if (tendance.enBaisse) {
      insights.add(
        Insight(
          titre: 'Bénéfice en baisse ce mois-ci',
          detail:
              '${_euros(tendance.beneficeMois)} contre '
              '${_euros(tendance.beneficeMoisPrecedent)} le mois dernier. '
              'Baisser quelques prix ou sourcer des pièces à plus forte '
              'marge peut relancer le mois.',
          type: TypeInsight.attention,
        ),
      );
    }
  }

  // Meilleure catégorie (bénéfice cumulé).
  final parCategorie = <String, double>{};
  final parPlateforme = <String, double>{};
  for (final v in ventes) {
    parCategorie.update(
      v.article.categorie,
      (t) => t + v.margeReelle,
      ifAbsent: () => v.margeReelle,
    );
    final plateforme = v.vente.plateforme.trim().isEmpty
        ? 'Non renseignée'
        : v.vente.plateforme;
    parPlateforme.update(
      plateforme,
      (t) => t + v.margeReelle,
      ifAbsent: () => v.margeReelle,
    );
  }
  if (parCategorie.isNotEmpty) {
    final meilleure = parCategorie.entries.reduce(
      (a, b) => b.value > a.value ? b : a,
    );
    if (meilleure.value > 0) {
      insights.add(
        Insight(
          titre: 'Votre catégorie qui rapporte : ${meilleure.key}',
          detail:
              '${_euros(meilleure.value)} de bénéfice cumulé. '
              'C’est là que votre sourcing paie le plus.',
          type: TypeInsight.positif,
        ),
      );
    }
  }
  if (parPlateforme.length > 1) {
    final meilleure = parPlateforme.entries.reduce(
      (a, b) => b.value > a.value ? b : a,
    );
    if (meilleure.value > 0) {
      insights.add(
        Insight(
          titre: 'Plateforme la plus rentable : ${meilleure.key}',
          detail:
              '${_euros(meilleure.value)} de bénéfice cumulé sur '
              'cette plateforme.',
          type: TypeInsight.info,
        ),
      );
    }
  }

  // Rotation moyenne.
  if (ventes.isNotEmpty) {
    final delaiMoyen =
        ventes.map((v) => v.delaiVenteJours).reduce((a, b) => a + b) /
        ventes.length;
    insights.add(
      Insight(
        titre: 'Rotation moyenne : ${delaiMoyen.round()} jours',
        detail: delaiMoyen <= 21
            ? 'Votre stock tourne vite : vos prix sont bien calibrés.'
            : 'Vos articles mettent du temps à partir : des prix '
                  'légèrement plus bas ou de meilleures photos peuvent '
                  'accélérer la rotation.',
        type: delaiMoyen <= 21 ? TypeInsight.positif : TypeInsight.info,
      ),
    );
  }

  // Stock dormant.
  final dormant = stockDormant(articles, maintenant, reposts: reposts);
  if (dormant.articles.isNotEmpty) {
    insights.add(
      Insight(
        titre: '${dormant.articles.length} article(s) dormant(s)',
        detail:
            '${_euros(dormant.capitalImmobilise)} immobilisés depuis '
            'plus de 30 jours. Une baisse de prix ciblée peut libérer '
            'cette trésorerie.',
        type: TypeInsight.attention,
      ),
    );
  }

  // Projection d'objectif.
  if (objectifMensuel > 0) {
    final progression = progressionObjectif(
      objectif: objectifMensuel,
      beneficeMois: tendance.beneficeMois,
      maintenant: maintenant,
    );
    insights.add(
      Insight(
        titre: progression.atteint
            ? 'Objectif du mois atteint'
            : 'Projection fin de mois : '
                  '${_euros(progression.projectionFinDeMois)}',
        detail: progression.atteint
            ? 'Bravo, objectif de ${_euros(objectifMensuel)} dépassé.'
            : 'Au rythme actuel, vous finiriez à '
                  '${_euros(progression.projectionFinDeMois)} pour un '
                  'objectif de ${_euros(objectifMensuel)}'
                  '${progression.projectionFinDeMois >= objectifMensuel ? ' : vous êtes sur la bonne trajectoire.' : ' : il reste ${_euros(progression.reste)} à aller chercher.'}',
        type:
            progression.atteint ||
                progression.projectionFinDeMois >= objectifMensuel
            ? TypeInsight.positif
            : TypeInsight.attention,
      ),
    );
  }

  return insights;
}

/// Score de santé du stock (0 à 100) et son détail, pour expliquer le
/// chiffre dans l'UI. Règles locales transparentes, pas une boîte noire.
class ScoreSanteStock {
  const ScoreSanteStock({
    required this.score,
    required this.libelle,
    required this.details,
  });

  /// 0 (stock figé) à 100 (stock qui tourne vite, sans dormant).
  final int score;

  /// « Excellent », « Bon », « À surveiller » ou « Critique ».
  final String libelle;

  /// Lignes d'explication du calcul.
  final List<String> details;
}

/// Calcule le score à partir de trois composantes :
/// - rotation (40 pts) : délai moyen de vente ≤ 14 j = plein, ≥ 60 j = 0 ;
/// - dormance (40 pts) : part d'articles actifs dormants (≥ 30 j) ;
/// - rentabilité (20 pts) : part de ventes bénéficiaires.
/// Sans article actif ni vente, score neutre de 50 (« À surveiller »)
/// avec explication.
ScoreSanteStock scoreSanteStock({
  required List<VenteAvecArticle> ventes,
  required List<Article> articles,
  required DateTime maintenant,
  Map<int, DateTime> reposts = const {},
}) {
  final actifs = articles
      .where((a) => a.statut != StatutArticle.vendu.code)
      .toList();
  if (actifs.isEmpty && ventes.isEmpty) {
    return const ScoreSanteStock(
      score: 50,
      libelle: 'À surveiller',
      details: [
        'Pas encore de données : ajoutez des articles et des ventes '
            'pour calculer un score significatif.',
      ],
    );
  }

  final details = <String>[];

  // Rotation : 40 points.
  double pointsRotation;
  if (ventes.isEmpty) {
    pointsRotation = 20;
    details.add('Rotation : aucune vente, note neutre (20/40).');
  } else {
    final delaiMoyen =
        ventes.map((v) => v.delaiVenteJours).reduce((a, b) => a + b) /
        ventes.length;
    // 14 j ou moins = 40, 60 j ou plus = 0, linéaire entre les deux.
    final ratio = ((60 - delaiMoyen) / (60 - 14)).clamp(0.0, 1.0);
    pointsRotation = 40 * ratio;
    details.add(
      'Rotation : délai moyen de ${delaiMoyen.round()} jours '
      '(${pointsRotation.round()}/40).',
    );
  }

  // Dormance : 40 points.
  double pointsDormance;
  if (actifs.isEmpty) {
    pointsDormance = 40;
    details.add('Dormance : aucun article actif, rien ne dort (40/40).');
  } else {
    final dormants = stockDormant(
      articles,
      maintenant,
      reposts: reposts,
    ).articles.length;
    final part = dormants / actifs.length;
    pointsDormance = 40 * (1 - part);
    details.add(
      'Dormance : $dormants article(s) dormant(s) sur ${actifs.length} '
      'actif(s) (${pointsDormance.round()}/40).',
    );
  }

  // Rentabilité : 20 points.
  double pointsRentabilite;
  if (ventes.isEmpty) {
    pointsRentabilite = 10;
    details.add('Rentabilité : aucune vente, note neutre (10/20).');
  } else {
    final benefiaires = ventes.where((v) => v.margeReelle > 0).length;
    pointsRentabilite = 20 * benefiaires / ventes.length;
    details.add(
      'Rentabilité : $benefiaires vente(s) bénéficiaire(s) sur '
      '${ventes.length} (${pointsRentabilite.round()}/20).',
    );
  }

  final score = (pointsRotation + pointsDormance + pointsRentabilite)
      .round()
      .clamp(0, 100);
  final libelle = switch (score) {
    >= 80 => 'Excellent',
    >= 60 => 'Bon',
    >= 40 => 'À surveiller',
    _ => 'Critique',
  };
  return ScoreSanteStock(score: score, libelle: libelle, details: details);
}

/// Rapport mensuel partageable en texte (mois de [maintenant]).
/// Généré localement, prêt à partager/copier.
String rapportMensuelTexte({
  required List<VenteAvecArticle> ventes,
  required List<Article> articles,
  required DateTime maintenant,
  double tauxCotisations = 0,
  double objectifMensuel = 0,
  String nomBoutique = '',
  List<Depense> depenses = const [],
}) {
  const moisNoms = [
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
  final ventesMois = ventes
      .where(
        (v) =>
            v.vente.dateVente.year == maintenant.year &&
            v.vente.dateVente.month == maintenant.month,
      )
      .toList();
  final ca = ventesMois.fold<double>(0, (t, v) => t + v.vente.prixReel);
  final benefice = ventesMois.fold<double>(0, (t, v) => t + v.margeReelle);
  final apresCotisations = benefice - ca * tauxCotisations;
  final tendance = tendanceMois(ventes, maintenant);
  final actifs = articles
      .where((a) => a.statut != StatutArticle.vendu.code)
      .length;
  final valeurStock = articles
      .where((a) => a.statut != StatutArticle.vendu.code)
      .fold<double>(0, (t, a) => t + a.prixAchat);
  final score = scoreSanteStock(
    ventes: ventes,
    articles: articles,
    maintenant: maintenant,
  );

  final lignes = <String>[
    'StockFripe — rapport de ${moisNoms[maintenant.month - 1]} '
        '${maintenant.year}'
        '${nomBoutique.trim().isEmpty ? '' : ' · ${nomBoutique.trim()}'}',
    'Ventes : ${ventesMois.length}',
    'Chiffre d’affaires : ${_euros(ca)}',
    'Bénéfice : ${_euros(benefice)}',
    if (depenses.isNotEmpty) ...[
      'Dépenses annexes du mois : '
          '−${_euros(totalDepensesMois(depenses, maintenant))}',
      'Bénéfice net réel : '
          '${_euros(beneficeNetReelMois(beneficeVentesMois: benefice, depenses: depenses, maintenant: maintenant))}',
    ],
    if (tauxCotisations > 0)
      'Après cotisations estimées : ${_euros(apresCotisations)}',
    'Tendance vs mois précédent : '
        '${tendance.ecartEuros >= 0 ? '+' : ''}${_euros(tendance.ecartEuros)}',
    if (objectifMensuel > 0)
      'Objectif : ${_euros(benefice)} / ${_euros(objectifMensuel)}',
    'Stock actif : $actifs article(s), valeur d’achat '
        '${_euros(valeurStock)}',
    'Score de santé du stock : ${score.score}/100 (${score.libelle})',
  ];

  final parCategorie = <String, double>{};
  for (final v in ventesMois) {
    parCategorie.update(
      v.article.categorie,
      (t) => t + v.margeReelle,
      ifAbsent: () => v.margeReelle,
    );
  }
  if (parCategorie.isNotEmpty) {
    final triees = parCategorie.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    lignes.add('Meilleures catégories :');
    for (final e in triees.take(3)) {
      lignes.add('- ${e.key} : ${_euros(e.value)}');
    }
  }
  return lignes.join('\n');
}
