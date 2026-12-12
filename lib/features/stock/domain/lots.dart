import '../../../core/data/database.dart';

/// Lots d'achat (étape 11) : répartition du prix d'un lot entre ses
/// articles et suivi de rentabilité par lot. Logique pure testée.
///
/// Sans migration Drift : l'appartenance à un lot est codée dans
/// `lieuAchat` sous la forme « Lot : nom » (suivi éventuellement de
/// « — lieu »). La recherche du Stock retrouve donc les lots par
/// leur nom, et le regroupement ci-dessous les reconstruit.

/// Préfixe de `lieuAchat` marquant un article acheté en lot.
const prefixeLot = 'Lot : ';

/// Mode de répartition du prix total d'un lot.
enum ModeRepartitionLot {
  egalitaire('Égalitaire'),
  proportionnel('Proportionnel au prix visé');

  const ModeRepartitionLot(this.libelle);
  final String libelle;
}

/// Valeur `lieuAchat` pour un article de lot.
String lieuAchatLot(String nomLot, {String lieu = ''}) {
  final base = '$prefixeLot${nomLot.trim()}';
  return lieu.trim().isEmpty ? base : '$base — ${lieu.trim()}';
}

/// Nom du lot d'un article, ou null s'il n'a pas été acheté en lot.
String? nomLotDepuisLieu(String lieuAchat) {
  final valeur = lieuAchat.trim();
  if (!valeur.startsWith(prefixeLot)) return null;
  final reste = valeur.substring(prefixeLot.length).trim();
  if (reste.isEmpty) return null;
  return reste.split(' — ').first.trim();
}

/// Répartit [prixTotal] entre les articles du lot, au centime près,
/// avec une somme exactement égale au prix du lot (méthode des plus
/// grands restes).
///
/// - Égalitaire : part identique pour chaque article.
/// - Proportionnel : part proportionnelle au prix de vente visé ;
///   repli égalitaire si aucun prix visé positif n'est renseigné,
///   et part minimale (centimes restants) pour les articles sans
///   prix visé quand d'autres en ont un.
List<double> repartirPrixLot({
  required double prixTotal,
  required List<double?> prixVenteVises,
  required ModeRepartitionLot mode,
}) {
  final nombre = prixVenteVises.length;
  if (nombre == 0) return const [];
  final totalCentimes = (prixTotal * 100).round();
  if (totalCentimes <= 0) return List.filled(nombre, 0);

  var poids = List<double>.filled(nombre, 1);
  if (mode == ModeRepartitionLot.proportionnel) {
    final vises = [
      for (final v in prixVenteVises) (v != null && v > 0) ? v : 0.0,
    ];
    if (vises.any((v) => v > 0)) poids = vises;
  }
  final sommePoids = poids.fold<double>(0, (s, p) => s + p);
  if (sommePoids <= 0) poids = List<double>.filled(nombre, 1);
  final somme = poids.fold<double>(0, (s, p) => s + p);

  final partsExactes = [for (final p in poids) totalCentimes * p / somme];
  final centimes = [for (final part in partsExactes) part.floor()];
  var reste = totalCentimes - centimes.fold<int>(0, (s, c) => s + c);
  final ordre = List<int>.generate(nombre, (i) => i)
    ..sort(
      (a, b) => (partsExactes[b] - centimes[b]).compareTo(
        partsExactes[a] - centimes[a],
      ),
    );
  var i = 0;
  while (reste > 0 && ordre.isNotEmpty) {
    centimes[ordre[i % ordre.length]]++;
    reste--;
    i++;
  }
  return [for (final c in centimes) c / 100];
}

/// Suivi d'un lot : coût, ventes réalisées et potentiel restant.
class ResumeLot {
  const ResumeLot({
    required this.nom,
    required this.nombreArticles,
    required this.nombreVendus,
    required this.coutTotal,
    required this.chiffreAffairesRealise,
    required this.beneficeRealise,
    required this.margePotentielleRestante,
  });

  final String nom;
  final int nombreArticles;
  final int nombreVendus;

  /// Somme des coûts répartis (= prix du lot à l'achat).
  final double coutTotal;

  /// CA des articles du lot déjà vendus.
  final double chiffreAffairesRealise;

  /// Bénéfice réel des articles vendus (prix réel − coût − frais réels).
  final double beneficeRealise;

  /// Marge espérée des articles restants au prix visé
  /// (prix visé − coût − frais estimés), 0 si aucun prix visé.
  final double margePotentielleRestante;

  int get nombreRestants => nombreArticles - nombreVendus;

  /// Le lot est-il déjà rentabilisé par ses ventes ?
  bool get rentabilise => chiffreAffairesRealise >= coutTotal;
}

/// Regroupe les articles achetés en lot et calcule le suivi de
/// chaque lot, triés par nom.
List<ResumeLot> resumerLots(
  List<Article> articles,
  List<VenteAvecArticle> ventes,
) {
  final venteParArticle = {for (final v in ventes) v.article.id: v};
  final parLot = <String, List<Article>>{};
  for (final article in articles) {
    final nom = nomLotDepuisLieu(article.lieuAchat);
    if (nom == null) continue;
    parLot.putIfAbsent(nom, () => []).add(article);
  }
  final resumes = <ResumeLot>[];
  for (final entree in parLot.entries) {
    var vendus = 0;
    var ca = 0.0;
    var benefice = 0.0;
    var potentiel = 0.0;
    for (final article in entree.value) {
      final vente = venteParArticle[article.id];
      if (article.statut == StatutArticle.vendu.code && vente != null) {
        vendus++;
        ca += vente.vente.prixReel;
        benefice += vente.margeReelle;
      } else if (article.prixVenteVise != null) {
        potentiel +=
            article.prixVenteVise! -
            article.prixAchat -
            article.fraisEnvoiEstime -
            article.autresFrais;
      }
    }
    resumes.add(
      ResumeLot(
        nom: entree.key,
        nombreArticles: entree.value.length,
        nombreVendus: vendus,
        coutTotal: entree.value.fold<double>(0, (s, a) => s + a.prixAchat),
        chiffreAffairesRealise: ca,
        beneficeRealise: benefice,
        margePotentielleRestante: potentiel,
      ),
    );
  }
  resumes.sort((a, b) => a.nom.compareTo(b.nom));
  return resumes;
}
