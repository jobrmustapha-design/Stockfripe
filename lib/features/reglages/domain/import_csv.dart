import '../../calcul/domain/calcul_marge.dart';

/// Import CSV d'articles par collage (étape 10, V1-5).
///
/// Format (une ligne par article, séparateur « ; » ou « , ») :
/// nom;categorie;prix_achat;date_achat;prix_vente_vise;plateforme;lieu_achat
/// Seuls nom et prix_achat sont obligatoires. Montants au format FR
/// (« 12,50 »), dates JJ/MM/AAAA ou AAAA-MM-JJ. Ligne d'en-tête
/// optionnelle. Aucun article existant n'est écrasé : tout est ajouté.

/// Un article lu depuis le CSV, prêt à insérer.
class ArticleImporte {
  const ArticleImporte({
    required this.nom,
    required this.categorie,
    required this.prixAchat,
    required this.dateAchat,
    required this.prixVenteVise,
    required this.plateforme,
    required this.lieuAchat,
  });

  final String nom;
  final String categorie;
  final double prixAchat;
  final DateTime dateAchat;
  final double? prixVenteVise;
  final String plateforme;
  final String lieuAchat;
}

/// Résultat d'analyse d'un CSV collé.
class ResultatImportCsv {
  const ResultatImportCsv({required this.articles, required this.erreurs});

  final List<ArticleImporte> articles;

  /// Erreurs ligne par ligne, en français (« Ligne 3 : … »).
  final List<String> erreurs;
}

/// Découpe une ligne CSV en tenant compte des guillemets.
List<String> decouperLigneCsv(String ligne, String separateur) {
  final champs = <String>[];
  final courant = StringBuffer();
  var entreGuillemets = false;
  for (var i = 0; i < ligne.length; i++) {
    final c = ligne[i];
    if (entreGuillemets) {
      if (c == '"') {
        if (i + 1 < ligne.length && ligne[i + 1] == '"') {
          courant.write('"');
          i++;
        } else {
          entreGuillemets = false;
        }
      } else {
        courant.write(c);
      }
    } else if (c == '"') {
      entreGuillemets = true;
    } else if (c == separateur) {
      champs.add(courant.toString().trim());
      courant.clear();
    } else {
      courant.write(c);
    }
  }
  champs.add(courant.toString().trim());
  return champs;
}

/// Parse une date JJ/MM/AAAA ou AAAA-MM-JJ. Null si invalide.
DateTime? parseDateFr(String saisie) {
  final texte = saisie.trim();
  if (texte.isEmpty) return null;
  final iso = DateTime.tryParse(texte);
  if (iso != null && texte.contains('-')) return iso;
  final parties = texte.split('/');
  if (parties.length != 3) return null;
  final jour = int.tryParse(parties[0]);
  final mois = int.tryParse(parties[1]);
  final annee = int.tryParse(parties[2]);
  if (jour == null || mois == null || annee == null) return null;
  final date = DateTime(annee, mois, jour);
  // Rejette les dates impossibles normalisées par DateTime (32/01…).
  if (date.day != jour || date.month != mois || date.year != annee) {
    return null;
  }
  return date;
}

bool _estEntete(List<String> champs) {
  final premier = champs.isEmpty ? '' : champs.first.toLowerCase();
  return premier == 'nom' || premier == 'article' || premier == 'titre';
}

/// Analyse le texte CSV collé. [maintenant] sert de date d'achat par
/// défaut quand la colonne date est vide.
ResultatImportCsv analyserCsvArticles(String texte, DateTime maintenant) {
  final articles = <ArticleImporte>[];
  final erreurs = <String>[];
  final lignes = texte.split(RegExp(r'\r?\n'));
  for (var i = 0; i < lignes.length; i++) {
    final ligne = lignes[i].trim();
    if (ligne.isEmpty) continue;
    final separateur = ligne.contains(';') ? ';' : ',';
    final champs = decouperLigneCsv(ligne, separateur);
    if (_estEntete(champs)) continue;
    String champ(int index) => index < champs.length ? champs[index] : '';

    final nom = champ(0);
    if (nom.isEmpty) {
      erreurs.add('Ligne ${i + 1} : nom manquant, ligne ignorée.');
      continue;
    }
    final prixAchat = parseMontant(champ(2));
    if (prixAchat == null || prixAchat < 0) {
      erreurs.add(
        'Ligne ${i + 1} : prix d’achat invalide (« ${champ(2)} »), '
        'ligne ignorée.',
      );
      continue;
    }
    DateTime dateAchat = maintenant;
    if (champ(3).isNotEmpty) {
      final parsee = parseDateFr(champ(3));
      if (parsee == null) {
        erreurs.add(
          'Ligne ${i + 1} : date invalide (« ${champ(3)} »), '
          'ligne ignorée.',
        );
        continue;
      }
      dateAchat = parsee;
    }
    double? prixVenteVise;
    if (champ(4).isNotEmpty) {
      prixVenteVise = parseMontant(champ(4));
      if (prixVenteVise == null) {
        erreurs.add(
          'Ligne ${i + 1} : prix de vente visé invalide '
          '(« ${champ(4)} »), ligne ignorée.',
        );
        continue;
      }
    }
    articles.add(
      ArticleImporte(
        nom: nom,
        categorie: champ(1).isEmpty ? 'Divers' : champ(1),
        prixAchat: prixAchat,
        dateAchat: dateAchat,
        prixVenteVise: prixVenteVise,
        plateforme: champ(5),
        lieuAchat: champ(6),
      ),
    );
  }
  return ResultatImportCsv(articles: articles, erreurs: erreurs);
}
