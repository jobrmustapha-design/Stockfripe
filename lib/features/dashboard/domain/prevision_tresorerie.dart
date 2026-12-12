import '../../../core/data/database.dart';
import '../../calcul/domain/calcul_marge.dart';

/// Prévision de trésorerie (étape 16, V7) : ce que le stock actif
/// peut rapporter s'il se vend entièrement, et en combien de temps
/// au rythme récent. Estimation indicative, calcul pur testé.

/// Coefficient d'estimation quand aucun prix visé n'est renseigné :
/// revente supposée à 1,4 × le prix d'achat. Hypothèse prudente et
/// documentée, affichée comme estimation dans l'UI.
const coefficientEstimationRevente = 1.4;

/// Fenêtre du rythme de vente récent, en jours (4 semaines).
const fenetreRythmeJours = 28;

class PrevisionTresorerie {
  const PrevisionTresorerie({
    required this.nombreActifs,
    required this.capitalImmobilise,
    required this.valeurReventePotentielle,
    required this.beneficeAttendu,
    required this.fraisEstimes,
    required this.articlesSansPrixVise,
    required this.ventesParSemaine,
    required this.semainesEcoulement,
  });

  /// Articles non vendus.
  final int nombreActifs;

  /// Somme des prix d'achat des articles actifs.
  final double capitalImmobilise;

  /// Somme des prix visés (estimation si absent) des articles actifs.
  final double valeurReventePotentielle;

  /// Bénéfice attendu si tout se vend aux prix visés, après frais de
  /// plateforme, envoi, autres frais et cotisations estimées.
  final double beneficeAttendu;

  /// Total des frais estimés déduits (plateforme + envoi + autres +
  /// cotisations).
  final double fraisEstimes;

  /// Articles actifs sans prix visé (valeur estimée).
  final int articlesSansPrixVise;

  /// Ventes par semaine sur les 4 dernières semaines.
  final double ventesParSemaine;

  /// Semaines estimées pour écouler le stock au rythme récent.
  /// Null si le rythme est nul (aucune vente récente) ; 0 si le stock
  /// est déjà vide.
  final double? semainesEcoulement;

  bool get aDuStock => nombreActifs > 0;
}

/// Calcule la prévision à partir du stock actif, des profils de frais
/// par plateforme et du taux de cotisations réglé par l'utilisateur.
PrevisionTresorerie calculerPrevisionTresorerie({
  required List<Article> articles,
  required List<VenteAvecArticle> ventes,
  required List<ProfilFrais> profils,
  required double tauxCotisations,
  required DateTime maintenant,
}) {
  final actifs = articles
      .where((a) => a.statut != StatutArticle.vendu.code)
      .toList();

  var capital = 0.0;
  var valeur = 0.0;
  var benefice = 0.0;
  var frais = 0.0;
  var sansPrixVise = 0;

  for (final a in actifs) {
    capital += a.prixAchat;
    final prixVise = a.prixVenteVise;
    final double prixRevente;
    if (prixVise != null && prixVise > 0) {
      prixRevente = prixVise;
    } else {
      prixRevente = a.prixAchat * coefficientEstimationRevente;
      sansPrixVise++;
    }
    valeur += prixRevente;

    final profil = profils.firstWhere(
      (p) => p.plateforme == a.plateforme,
      orElse: () => const ProfilFrais(plateforme: '', pourcentage: 0, fixe: 0),
    );
    final fraisArticle =
        prixRevente * profil.pourcentage +
        profil.fixe +
        a.fraisEnvoiEstime +
        a.autresFrais +
        prixRevente * tauxCotisations;
    frais += fraisArticle;
    benefice += prixRevente - a.prixAchat - fraisArticle;
  }

  final debutFenetre = maintenant.subtract(
    const Duration(days: fenetreRythmeJours),
  );
  final ventesRecentes = ventes.where((v) {
    final d = v.vente.dateVente;
    return d.isAfter(debutFenetre) && !d.isAfter(maintenant);
  }).length;
  final rythme = ventesRecentes / (fenetreRythmeJours / 7);

  final double? semaines;
  if (actifs.isEmpty) {
    semaines = 0;
  } else if (rythme > 0) {
    semaines = actifs.length / rythme;
  } else {
    semaines = null;
  }

  return PrevisionTresorerie(
    nombreActifs: actifs.length,
    capitalImmobilise: capital,
    valeurReventePotentielle: valeur,
    beneficeAttendu: benefice,
    fraisEstimes: frais,
    articlesSansPrixVise: sansPrixVise,
    ventesParSemaine: rythme,
    semainesEcoulement: semaines,
  );
}
