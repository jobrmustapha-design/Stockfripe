import '../../calcul/domain/calcul_marge.dart';
import '../../reglages/domain/import_csv.dart';
import '../../stock/domain/anti_doublon.dart';

/// Import CSV de ventes par collage (étape 23, V13 « Partage &
/// import »), même esprit que l'import d'articles existant.
///
/// Format (une ligne par vente, séparateur « ; » ou « , ») :
/// nom;prix_vente;date_vente;plateforme;prix_achat;frais
/// Seuls nom et prix_vente sont obligatoires. Montants au format FR
/// (« 12,50 » avec séparateur « ; », « 12.50 » avec « , »), dates
/// JJ/MM/AAAA ou AAAA-MM-JJ (vide = aujourd'hui). Ligne d'en-tête
/// optionnelle. Les doublons (même nom normalisé + même date + même
/// prix, déjà en base ou répétés dans le fichier) sont détectés et
/// jamais importés deux fois. Logique pure testée.

/// Une vente lue depuis le CSV, prête à créer (article vendu).
class VenteImportee {
  const VenteImportee({
    required this.numeroLigne,
    required this.nom,
    required this.prixVente,
    required this.dateVente,
    required this.plateforme,
    required this.prixAchat,
    required this.frais,
  });

  final int numeroLigne;
  final String nom;
  final double prixVente;
  final DateTime dateVente;
  final String plateforme;

  /// Prix d'achat si renseigné (0 sinon : marge alors indicative).
  final double prixAchat;

  /// Frais réels si renseignés (0 sinon).
  final double frais;

  /// Marge estimée de la vente importée.
  double get marge => prixVente - prixAchat - frais;
}

/// Une ligne écartée avec sa raison (invalide ou doublon).
class LigneEcartee {
  const LigneEcartee({required this.numeroLigne, required this.raison});

  final int numeroLigne;
  final String raison;
}

/// Résultat d'analyse d'un CSV de ventes collé.
class ResultatImportVentes {
  const ResultatImportVentes({
    required this.ventes,
    required this.invalides,
    required this.doublons,
  });

  /// Lignes valides et non doublons, prêtes à importer.
  final List<VenteImportee> ventes;

  /// Lignes invalides avec raisons (« Ligne 3 : … »).
  final List<LigneEcartee> invalides;

  /// Lignes détectées comme doublons (base ou fichier).
  final List<LigneEcartee> doublons;

  int get totalIgnorees => invalides.length + doublons.length;
}

/// Clé de doublon : nom normalisé + jour + prix au centime.
String cleDoublonVente(String nom, DateTime date, double prix) =>
    '${normaliserNom(nom)}|${date.year}-${date.month}-${date.day}|'
    '${(prix * 100).round()}';

bool _estEntete(List<String> champs) {
  final premier = champs.isEmpty ? '' : normaliserNom(champs.first);
  return premier == 'nom' || premier == 'article' || premier == 'titre';
}

/// Analyse le texte CSV collé. [ventesExistantes] sert à détecter les
/// doublons déjà en base (nom de l'article, date et prix de vente).
/// [maintenant] sert de date par défaut quand la colonne est vide.
ResultatImportVentes analyserCsvVentes(
  String texte,
  DateTime maintenant, {
  List<({String nom, DateTime dateVente, double prixVente})> ventesExistantes =
      const [],
}) {
  final ventes = <VenteImportee>[];
  final invalides = <LigneEcartee>[];
  final doublons = <LigneEcartee>[];
  final clesVues = <String>{
    for (final v in ventesExistantes)
      cleDoublonVente(v.nom, v.dateVente, v.prixVente),
  };
  final lignes = texte.split(RegExp(r'\r?\n'));
  for (var i = 0; i < lignes.length; i++) {
    final ligne = lignes[i].trim();
    if (ligne.isEmpty) continue;
    final separateur = ligne.contains(';') ? ';' : ',';
    final champs = decouperLigneCsv(ligne, separateur);
    if (_estEntete(champs)) continue;
    String champ(int index) => index < champs.length ? champs[index] : '';
    final numero = i + 1;

    final nom = champ(0);
    if (nom.isEmpty) {
      invalides.add(
        LigneEcartee(
          numeroLigne: numero,
          raison: 'Ligne $numero : nom manquant, ligne ignorée.',
        ),
      );
      continue;
    }
    final prixVente = parseMontant(champ(1));
    if (prixVente == null || prixVente < 0) {
      invalides.add(
        LigneEcartee(
          numeroLigne: numero,
          raison:
              'Ligne $numero : prix de vente invalide '
              '(« ${champ(1)} »), ligne ignorée.',
        ),
      );
      continue;
    }
    DateTime dateVente = maintenant;
    if (champ(2).isNotEmpty) {
      final parsee = parseDateFr(champ(2));
      if (parsee == null) {
        invalides.add(
          LigneEcartee(
            numeroLigne: numero,
            raison:
                'Ligne $numero : date invalide (« ${champ(2)} »), '
                'ligne ignorée.',
          ),
        );
        continue;
      }
      dateVente = parsee;
    }
    var prixAchat = 0.0;
    if (champ(4).isNotEmpty) {
      final parsee = parseMontant(champ(4));
      if (parsee == null || parsee < 0) {
        invalides.add(
          LigneEcartee(
            numeroLigne: numero,
            raison:
                'Ligne $numero : prix d’achat invalide '
                '(« ${champ(4)} »), ligne ignorée.',
          ),
        );
        continue;
      }
      prixAchat = parsee;
    }
    var frais = 0.0;
    if (champ(5).isNotEmpty) {
      final parsee = parseMontant(champ(5));
      if (parsee == null || parsee < 0) {
        invalides.add(
          LigneEcartee(
            numeroLigne: numero,
            raison:
                'Ligne $numero : frais invalides (« ${champ(5)} »), '
                'ligne ignorée.',
          ),
        );
        continue;
      }
      frais = parsee;
    }

    final cle = cleDoublonVente(nom, dateVente, prixVente);
    if (clesVues.contains(cle)) {
      doublons.add(
        LigneEcartee(
          numeroLigne: numero,
          raison:
              'Ligne $numero : doublon probable (« $nom », même date '
              'et même prix déjà connus), ligne ignorée.',
        ),
      );
      continue;
    }
    clesVues.add(cle);
    ventes.add(
      VenteImportee(
        numeroLigne: numero,
        nom: nom,
        prixVente: prixVente,
        dateVente: dateVente,
        plateforme: champ(3),
        prixAchat: prixAchat,
        frais: frais,
      ),
    );
  }
  return ResultatImportVentes(
    ventes: ventes,
    invalides: invalides,
    doublons: doublons,
  );
}
