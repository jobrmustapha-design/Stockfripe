import '../../../core/data/database.dart';
import '../../dashboard/domain/bilan_pro.dart';
import '../../depenses/domain/depense.dart';
import 'carte_bilan.dart';

/// Données du rapport mensuel PDF (étape 23, V13) : synthèse du
/// mois, ventes listées, dépenses, bénéfice net réel et compteurs
/// DAC7 indicatifs de l'année. Logique pure testée ; la génération
/// PDF elle-même vit dans la couche application.

/// Une ligne de vente du rapport.
class LigneVenteRapport {
  const LigneVenteRapport({
    required this.date,
    required this.nom,
    required this.plateforme,
    required this.prixVente,
    required this.frais,
    required this.marge,
  });

  final DateTime date;
  final String nom;
  final String plateforme;
  final double prixVente;
  final double frais;
  final double marge;
}

/// Une ligne de dépense du rapport.
class LigneDepenseRapport {
  const LigneDepenseRapport({
    required this.date,
    required this.libelle,
    required this.categorie,
    required this.montant,
  });

  final DateTime date;
  final String libelle;
  final String categorie;
  final double montant;
}

/// Rapport mensuel complet, prêt à rendre en PDF ou en texte.
class DonneesRapportMensuel {
  const DonneesRapportMensuel({
    required this.titre,
    required this.nomBoutique,
    required this.genereLe,
    required this.nombreVentes,
    required this.chiffreAffaires,
    required this.beneficeVentes,
    required this.totalDepenses,
    required this.beneficeNetReel,
    required this.panierMoyen,
    required this.ventes,
    required this.depenses,
    required this.compteursDac7,
  });

  /// « décembre 2026 ».
  final String titre;
  final String nomBoutique;
  final DateTime genereLe;
  final int nombreVentes;
  final double chiffreAffaires;
  final double beneficeVentes;
  final double totalDepenses;

  /// Bénéfice des ventes − dépenses annexes du mois.
  final double beneficeNetReel;

  /// CA / ventes (0 sans vente).
  final double panierMoyen;

  /// Ventes du mois, plus récentes d'abord.
  final List<LigneVenteRapport> ventes;

  /// Dépenses du mois, plus récentes d'abord.
  final List<LigneDepenseRapport> depenses;

  /// Compteurs DAC7 de l'année en cours, par plateforme.
  /// Indicatifs : seuils 30 ventes et 2 000 € de CA.
  final List<CompteurDac7> compteursDac7;

  /// Nom de fichier PDF proposé au partage.
  String get nomFichierPdf =>
      'rapport_stockfripe_${genereLe.year}_'
      '${genereLe.month.toString().padLeft(2, '0')}.pdf';

  /// Mention DAC7 affichée dans le rapport (indicatif, jamais
  /// présenté comme un conseil fiscal officiel).
  static const mentionDac7 =
      'Compteurs DAC7 indicatifs (seuils : 30 ventes et 2 000 € de '
      'chiffre d’affaires par plateforme et par année civile). '
      'Vérifiez votre situation auprès des sources officielles.';
}

/// Calcule les données du rapport pour le mois de [maintenant].
DonneesRapportMensuel calculerRapportMensuel({
  required List<VenteAvecArticle> ventes,
  required List<Depense> depenses,
  required DateTime maintenant,
  String nomBoutique = '',
}) {
  bool dansLeMois(DateTime d) =>
      d.year == maintenant.year && d.month == maintenant.month;
  final ventesMois = ventes.where((v) => dansLeMois(v.vente.dateVente)).toList()
    ..sort((a, b) => b.vente.dateVente.compareTo(a.vente.dateVente));
  final depensesMois = depenses.where((d) => dansLeMois(d.date)).toList()
    ..sort((a, b) => b.date.compareTo(a.date));
  final ca = ventesMois.fold<double>(0, (t, v) => t + v.vente.prixReel);
  final benefice = ventesMois.fold<double>(0, (t, v) => t + v.margeReelle);
  final totalDep = depensesMois.fold<double>(0, (t, d) => t + d.montant);
  return DonneesRapportMensuel(
    titre: '${nomsMoisFr[maintenant.month - 1]} ${maintenant.year}',
    nomBoutique: nomBoutique,
    genereLe: maintenant,
    nombreVentes: ventesMois.length,
    chiffreAffaires: ca,
    beneficeVentes: benefice,
    totalDepenses: totalDep,
    beneficeNetReel: benefice - totalDep,
    panierMoyen: ventesMois.isEmpty ? 0 : ca / ventesMois.length,
    ventes: [
      for (final v in ventesMois)
        LigneVenteRapport(
          date: v.vente.dateVente,
          nom: v.article.nom,
          plateforme: v.vente.plateforme.trim().isEmpty
              ? 'Non renseignée'
              : v.vente.plateforme.trim(),
          prixVente: v.vente.prixReel,
          frais: v.vente.fraisReels,
          marge: v.margeReelle,
        ),
    ],
    depenses: [
      for (final d in depensesMois)
        LigneDepenseRapport(
          date: d.date,
          libelle: d.libelle,
          categorie: CategorieDepense.depuisCode(d.categorie).libelle,
          montant: d.montant,
        ),
    ],
    compteursDac7: compteursDac7(ventes, maintenant),
  );
}
