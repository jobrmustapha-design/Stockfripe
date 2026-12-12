import '../../../core/data/database.dart';
import '../../calcul/domain/calcul_marge.dart';
import '../../dashboard/domain/bilan_pro.dart';
import '../../promotions/domain/campagnes_soldes.dart';
import '../../terrain/domain/historique_prix.dart';
import 'dormants.dart';

/// Plan de baisses en lot (étape 24, V14) : les articles dormants
/// (30 j et +) avec baisse suggérée par palier d'ancienneté
/// (−10/−15/−20 %, règles existantes), sélection multiple et
/// application confirmée en une fois. Un article déjà baissé il y a
/// moins de [joursEntreBaisses] jours est écarté du plan (on laisse
/// le nouveau prix faire ses preuves). Logique pure testée.

/// Délai minimal entre deux baisses d'un même article.
const joursEntreBaisses = 14;

/// Une ligne du plan : article, prix actuel, prix suggéré, marge
/// nette estimée au nouveau prix (frais du profil de sa plateforme).
class LignePlanBaisse {
  const LignePlanBaisse({
    required this.article,
    required this.ageJours,
    required this.palierJours,
    required this.prixActuel,
    required this.prixSuggere,
    required this.margeEstimee,
  });

  final Article article;
  final int ageJours;
  final int palierJours;
  final double prixActuel;
  final double prixSuggere;

  /// Marge nette estimée au prix suggéré (achat + frais plateforme
  /// du profil + envoi + autres frais déduits).
  final double margeEstimee;

  double get baisseEuros => prixActuel - prixSuggere;
  double get baissePourcent =>
      prixActuel > 0 ? baisseEuros / prixActuel * 100 : 0;
}

/// Date de la dernière baisse de prix visé connue (historique V11),
/// ou null si aucune baisse enregistrée.
DateTime? derniereBaisse(List<ChangementPrix>? historique) {
  if (historique == null) return null;
  DateTime? derniere;
  for (final c in historique) {
    final ancien = c.ancienPrix;
    final nouveau = c.nouveauPrix;
    if (ancien != null && nouveau != null && nouveau < ancien - 0.005) {
      if (derniere == null || c.date.isAfter(derniere)) derniere = c.date;
    }
  }
  return derniere;
}

/// Construit le plan : dormants 30 j+ avec prix visé, baisse
/// suggérée strictement inférieure au prix actuel, dernière baisse
/// d'au moins [joursEntreBaisses] jours. Depuis la V18, un article
/// en campagne soldes active est exclu (déjà remisé : pas de double
/// baisse). Triés du plus ancien au plus récent.
List<LignePlanBaisse> construirePlanBaisses({
  required List<Article> articles,
  required DateTime maintenant,
  Map<int, DateTime> reposts = const {},
  HistoriquePrix historiquePrix = const {},
  List<ProfilFrais> profilsFrais = const [],
  List<CampagneSoldes> campagnes = const [],
}) {
  final lignes = <LignePlanBaisse>[];
  for (final a in articles) {
    if (a.statut == StatutArticle.vendu.code) continue;
    if (campagnePourArticle(campagnes, a.id, maintenant) != null) {
      continue;
    }
    final prixActuel = a.prixVenteVise;
    if (prixActuel == null || prixActuel <= 0) continue;
    final age = ageDormance(a, maintenant, reposts[a.id]);
    final palier = palierDormance(age);
    if (palier == null) continue;
    final baisse = derniereBaisse(historiquePrix[a.id]);
    if (baisse != null &&
        maintenant.difference(baisse).inDays < joursEntreBaisses) {
      continue;
    }
    final suggere = prixSuggereDormant(
      prixVenteVise: prixActuel,
      palierJours: palier,
    );
    if (suggere == null || suggere >= prixActuel - 0.005) continue;
    final profil = profilsFrais.firstWhere(
      (p) => p.plateforme == a.plateforme,
      orElse: () =>
          ProfilFrais(plateforme: a.plateforme, pourcentage: 0, fixe: 0),
    );
    final marge = calculerMarge(
      EntreeCalcul(
        prixAchat: a.prixAchat,
        prixVente: suggere,
        fraisEnvoi: a.fraisEnvoiEstime,
        autresFrais: a.autresFrais,
        profil: profil,
      ),
    ).margeNette;
    lignes.add(
      LignePlanBaisse(
        article: a,
        ageJours: age,
        palierJours: palier,
        prixActuel: prixActuel,
        prixSuggere: suggere,
        margeEstimee: marge,
      ),
    );
  }
  lignes.sort((x, y) => y.ageJours.compareTo(x.ageJours));
  return lignes;
}
