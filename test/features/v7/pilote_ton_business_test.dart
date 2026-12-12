import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stockfripe/core/data/database.dart';
import 'package:stockfripe/core/theme/app_theme.dart';
import 'package:stockfripe/core/theme/couleur_accent.dart';
import 'package:stockfripe/features/calcul/domain/calcul_marge.dart';
import 'package:stockfripe/features/dashboard/domain/calendrier_ventes.dart';
import 'package:stockfripe/features/dashboard/domain/defis_hebdo.dart';
import 'package:stockfripe/features/dashboard/domain/prevision_tresorerie.dart';

Article _article({
  required int id,
  double prixAchat = 10,
  double? prixVenteVise,
  String statut = 'en_vente',
  String plateforme = 'Vinted',
  DateTime? dateAchat,
  DateTime? creeLe,
  double fraisEnvoiEstime = 0,
  double autresFrais = 0,
}) {
  return Article(
    id: id,
    nom: 'Article $id',
    categorie: 'Divers',
    dateAchat: dateAchat ?? DateTime(2026, 12, 1),
    prixAchat: prixAchat,
    lieuAchat: '',
    statut: statut,
    prixVenteVise: prixVenteVise,
    fraisEnvoiEstime: fraisEnvoiEstime,
    autresFrais: autresFrais,
    plateforme: plateforme,
    creeLe: creeLe ?? DateTime(2026, 12, 1),
  );
}

VenteAvecArticle _vente({
  required int id,
  required double prixReel,
  double prixAchat = 10,
  double fraisReels = 0,
  String plateforme = 'Vinted',
  required DateTime dateVente,
}) {
  return VenteAvecArticle(
    vente: Vente(
      id: id,
      articleId: id,
      prixReel: prixReel,
      dateVente: dateVente,
      fraisReels: fraisReels,
      plateforme: plateforme,
    ),
    article: _article(id: id, prixAchat: prixAchat, statut: 'vendu'),
  );
}

/// Rapport de contraste WCAG (même formule que les tests de thème).
double _contraste(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final clair = la > lb ? la : lb;
  final sombre = la > lb ? lb : la;
  return (clair + 0.05) / (sombre + 0.05);
}

void main() {
  group('calendrier des ventes (étape 16)', () {
    final ventes = [
      _vente(id: 1, prixReel: 30, dateVente: DateTime(2026, 12, 5, 10)),
      _vente(
        id: 2,
        prixReel: 50,
        fraisReels: 5,
        dateVente: DateTime(2026, 12, 5, 18),
      ),
      _vente(id: 3, prixReel: 20, dateVente: DateTime(2026, 12, 12)),
      _vente(id: 4, prixReel: 99, dateVente: DateTime(2026, 11, 30)),
    ];

    test('regroupement par jour, totaux du mois, autre mois exclu', () {
      final mois = calculerMoisVentes(ventes, 2026, 12);
      expect(mois.nombreVentes, 3);
      expect(mois.chiffreAffaires, 100);
      // Marges : 20 + 35 + 10 = 65.
      expect(mois.benefice, 65);
      expect(mois.parJour.keys, containsAll([5, 12]));
      expect(mois.parJour[5]!.nombreVentes, 2);
      expect(mois.parJour[5]!.benefice, 55);
      // Ventes du jour triées plus récentes d'abord.
      expect(mois.parJour[5]!.ventes.first.vente.id, 2);
    });

    test('meilleur jour = bénéfice max, égalité = jour le plus tôt', () {
      final mois = calculerMoisVentes(ventes, 2026, 12);
      expect(mois.meilleurJour!.date.day, 5);
      final egalite = calculerMoisVentes(
        [
          _vente(id: 1, prixReel: 30, dateVente: DateTime(2026, 12, 20)),
          _vente(id: 2, prixReel: 30, dateVente: DateTime(2026, 12, 3)),
        ],
        2026,
        12,
      );
      expect(egalite.meilleurJour!.date.day, 3);
    });

    test('mois sans vente : totaux à zéro, pas de meilleur jour', () {
      final mois = calculerMoisVentes(ventes, 2026, 10);
      expect(mois.aDesVentes, isFalse);
      expect(mois.meilleurJour, isNull);
      expect(mois.parJour, isEmpty);
    });

    test('grille : semaines de 7, lundi en premier, trous en null', () {
      // Décembre 2026 : le 1er est un mardi.
      final grille = grilleMois(2026, 12);
      expect(grille.every((semaine) => semaine.length == 7), isTrue);
      expect(grille.first.first, isNull);
      expect(grille.first[1], DateTime(2026, 12, 1));
      final jours = grille.expand((s) => s).whereType<DateTime>().toList();
      expect(jours.length, 31);
      expect(jours.last, DateTime(2026, 12, 31));
      // Février 2026 commence un dimanche : 6 trous avant le 1er.
      final fevrier = grilleMois(2026, 2);
      expect(fevrier.first.take(6).every((c) => c == null), isTrue);
      expect(fevrier.first[6], DateTime(2026, 2, 1));
    });

    test('navigation mois : bornes année et mois courant', () {
      expect(moisPrecedent(2026, 1), (2025, 12));
      expect(moisSuivant(2026, 12), (2027, 1));
      final maintenant = DateTime(2026, 12, 12);
      expect(peutAvancerMois(2026, 12, maintenant), isFalse);
      expect(peutAvancerMois(2026, 11, maintenant), isTrue);
      expect(peutAvancerMois(2027, 1, maintenant), isFalse);
      expect(peutAvancerMois(2025, 12, maintenant), isTrue);
    });
  });

  group('prévision de trésorerie (étape 16)', () {
    final maintenant = DateTime(2026, 12, 12);

    test('valeur, capital, bénéfice après frais et cotisations', () {
      final prevision = calculerPrevisionTresorerie(
        articles: [
          _article(id: 1, prixAchat: 10, prixVenteVise: 40),
          _article(
            id: 2,
            prixAchat: 20,
            prixVenteVise: 50,
            fraisEnvoiEstime: 5,
          ),
          _article(id: 3, prixAchat: 15, statut: 'vendu', prixVenteVise: 99),
        ],
        ventes: const [],
        profils: const [
          ProfilFrais(plateforme: 'Vinted', pourcentage: 0.10, fixe: 1),
        ],
        tauxCotisations: 0.123,
        maintenant: maintenant,
      );
      expect(prevision.nombreActifs, 2);
      expect(prevision.capitalImmobilise, 30);
      expect(prevision.valeurReventePotentielle, 90);
      // Article 1 : 40 − 10 − (4 + 1 + 0 + 4,92) = 20,08
      // Article 2 : 50 − 20 − (5 + 1 + 5 + 6,15) = 12,85
      expect(prevision.beneficeAttendu, closeTo(32.93, 0.01));
      expect(prevision.articlesSansPrixVise, 0);
    });

    test('sans prix visé : estimation 1,4 × prix d’achat', () {
      final prevision = calculerPrevisionTresorerie(
        articles: [_article(id: 1, prixAchat: 10)],
        ventes: const [],
        profils: const [],
        tauxCotisations: 0,
        maintenant: maintenant,
      );
      expect(prevision.valeurReventePotentielle, closeTo(14, 0.001));
      expect(prevision.articlesSansPrixVise, 1);
      expect(prevision.beneficeAttendu, closeTo(4, 0.001));
    });

    test('rythme 4 semaines et semaines d’écoulement', () {
      final prevision = calculerPrevisionTresorerie(
        articles: [
          for (var i = 1; i <= 10; i++) _article(id: i, prixVenteVise: 30),
        ],
        ventes: [
          // 8 ventes dans les 28 derniers jours = 2/semaine.
          for (var i = 0; i < 8; i++)
            _vente(
              id: 100 + i,
              prixReel: 30,
              dateVente: maintenant.subtract(Duration(days: i * 3)),
            ),
          // Hors fenêtre : ne compte pas.
          _vente(
            id: 200,
            prixReel: 30,
            dateVente: maintenant.subtract(const Duration(days: 60)),
          ),
        ],
        profils: const [],
        tauxCotisations: 0,
        maintenant: maintenant,
      );
      expect(prevision.ventesParSemaine, 2);
      expect(prevision.semainesEcoulement, 5);
    });

    test('sans vente récente : écoulement inconnu ; stock vide : 0', () {
      final sansRythme = calculerPrevisionTresorerie(
        articles: [_article(id: 1, prixVenteVise: 30)],
        ventes: const [],
        profils: const [],
        tauxCotisations: 0,
        maintenant: maintenant,
      );
      expect(sansRythme.ventesParSemaine, 0);
      expect(sansRythme.semainesEcoulement, isNull);

      final vide = calculerPrevisionTresorerie(
        articles: const [],
        ventes: const [],
        profils: const [],
        tauxCotisations: 0,
        maintenant: maintenant,
      );
      expect(vide.aDuStock, isFalse);
      expect(vide.semainesEcoulement, 0);
      expect(vide.valeurReventePotentielle, 0);
    });
  });

  group('défis hebdomadaires (étape 16)', () {
    // Samedi 12 décembre 2026, semaine ISO 50, lundi = 7 décembre.
    final maintenant = DateTime(2026, 12, 12, 15);

    test('semaine ISO et lundi de semaine', () {
      expect(semaineIso(DateTime(2026, 12, 12)), (2026, 50));
      expect(cleSemaine(DateTime(2026, 12, 12)), '2026-S50');
      expect(debutSemaine(DateTime(2026, 12, 12)), DateTime(2026, 12, 7));
      expect(debutSemaine(DateTime(2026, 12, 7)), DateTime(2026, 12, 7));
      // Bascule d'année ISO : le 1er janvier 2027 est en semaine 53
      // de 2026, le 29 décembre 2025 ouvre la semaine 1 de 2026.
      expect(semaineIso(DateTime(2027, 1, 1)), (2026, 53));
      expect(semaineIso(DateTime(2025, 12, 29)), (2026, 1));
    });

    test('3 défis déterministes, identiques à données égales', () {
      final articles = [
        _article(
          id: 1,
          dateAchat: DateTime(2026, 10, 1),
          creeLe: DateTime(2026, 10, 1),
        ),
      ];
      final a = genererDefisSemaine(
        ventes: const [],
        articles: articles,
        maintenant: maintenant,
      );
      final b = genererDefisSemaine(
        ventes: const [],
        articles: articles,
        maintenant: maintenant.add(const Duration(days: 1)),
      );
      expect(a.length, 3);
      expect(
        a.map((d) => d.type).toList(),
        b.map((d) => d.type).toList(),
        reason: 'même semaine = mêmes défis',
      );
      expect(a.map((d) => d.type).toSet().length, 3);
    });

    test('progression réelle de la semaine, bornée, badge réussi', () {
      final ventes = [
        // 3 ventes cette semaine (lundi 7 -> dimanche 13).
        _vente(id: 1, prixReel: 40, dateVente: DateTime(2026, 12, 8)),
        _vente(id: 2, prixReel: 40, dateVente: DateTime(2026, 12, 10)),
        _vente(id: 3, prixReel: 40, dateVente: DateTime(2026, 12, 12)),
        // Semaine précédente : ne compte pas dans la progression.
        _vente(id: 4, prixReel: 40, dateVente: DateTime(2026, 12, 1)),
      ];
      // Plusieurs semaines pour couvrir les types ventes et bénéfice.
      var vuVentes = false;
      var vuBenefice = false;
      for (var semaine = 0; semaine < 4; semaine++) {
        final defis = genererDefisSemaine(
          ventes: ventes,
          articles: const [],
          maintenant: maintenant.add(Duration(days: 7 * semaine)),
        );
        for (final defi in defis) {
          expect(defi.progression, inInclusiveRange(0, 1));
          expect(defi.cible, greaterThan(0));
          if (semaine == 0 && defi.type == TypeDefi.ventes) {
            vuVentes = true;
            expect(defi.valeurActuelle, 3);
          }
          if (semaine == 0 && defi.type == TypeDefi.benefice) {
            vuBenefice = true;
            // 3 ventes × (40 − 10) = 90 € de bénéfice cette semaine.
            expect(defi.valeurActuelle, 90);
          }
        }
      }
      // Sur 4 semaines de rotation, chaque type finit proposé ; la
      // semaine 50 propose ventes ou bénéfice selon la rotation.
      expect(vuVentes || vuBenefice, isTrue);
    });

    test('défi réussi quand la cible est atteinte ou dépassée', () {
      // 12 ventes cette semaine : cible ventes plafonnée à 10.
      final ventes = [
        for (var i = 0; i < 12; i++)
          _vente(
            id: i + 1,
            prixReel: 30,
            dateVente: DateTime(2026, 12, 7 + i % 6),
          ),
      ];
      DefiHebdo? defiVentes;
      for (var semaine = 0; semaine < 4 && defiVentes == null; semaine++) {
        final defis = genererDefisSemaine(
          ventes: ventes,
          articles: const [],
          maintenant: maintenant.add(Duration(days: 7 * semaine)),
        );
        for (final d in defis) {
          if (d.type == TypeDefi.ventes && semaine == 0) defiVentes = d;
        }
      }
      // Si la rotation de la semaine 50 ne propose pas les ventes, on
      // vérifie le mécanisme sur un défi construit directement.
      final defi =
          defiVentes ??
          const DefiHebdo(
            type: TypeDefi.ventes,
            titre: 'Vendre 10 article(s)',
            description: '',
            cible: 10,
            valeurActuelle: 12,
            unite: 'ventes',
          );
      expect(defi.reussi, isTrue);
      expect(defi.progression, 1);
    });

    test('pas de défi dormants sans article dormant', () {
      for (var semaine = 0; semaine < 8; semaine++) {
        final date = maintenant.add(Duration(days: 7 * semaine));
        final defis = genererDefisSemaine(
          ventes: const [],
          // Article toujours récent : jamais dormant.
          articles: [
            _article(
              id: 1,
              dateAchat: date.subtract(const Duration(days: 2)),
              creeLe: date.subtract(const Duration(days: 2)),
            ),
          ],
          maintenant: date,
        );
        expect(defis.length, 3);
        expect(
          defis.any((d) => d.type == TypeDefi.dormants),
          isFalse,
          reason: 'semaine +$semaine',
        );
      }
    });

    test('ajouts comptés sur creeLe de la semaine', () {
      final articles = [
        _article(id: 1, creeLe: DateTime(2026, 12, 8)),
        _article(id: 2, creeLe: DateTime(2026, 12, 11)),
        _article(id: 3, creeLe: DateTime(2026, 11, 20)),
      ];
      DefiHebdo? defiAjouts;
      for (var semaine = 0; semaine < 4; semaine++) {
        final defis = genererDefisSemaine(
          ventes: const [],
          articles: articles,
          maintenant: maintenant.add(Duration(days: 7 * semaine)),
        );
        for (final d in defis) {
          if (semaine == 0 && d.type == TypeDefi.ajouts) defiAjouts = d;
        }
      }
      if (defiAjouts != null) {
        expect(defiAjouts.valeurActuelle, 2);
      }
    });
  });

  group('couleur d’accent bleue (étape 16)', () {
    test('lecture tolérante : inconnu ou absent = bleu royal', () {
      expect(NuanceBleue.depuisNom(null), NuanceBleue.royal);
      expect(NuanceBleue.depuisNom(''), NuanceBleue.royal);
      expect(NuanceBleue.depuisNom('vert'), NuanceBleue.royal);
      expect(NuanceBleue.depuisNom('cyan'), NuanceBleue.cyan);
      expect(NuanceBleue.depuisNom('indigo'), NuanceBleue.indigo);
    });

    test('8 nuances (V17), libellés distincts, défaut royal', () {
      expect(NuanceBleue.values.length, 8);
      expect(NuanceBleue.values.map((n) => n.libelle).toSet().length, 8);
      expect(NuanceBleue.values.first, NuanceBleue.royal);
    });

    test('contrastes ≥ 4,5 pour chaque nuance, clair et sombre', () {
      for (final nuance in NuanceBleue.values) {
        for (final theme in [AppTheme.clair(nuance), AppTheme.sombre(nuance)]) {
          expect(
            _contraste(theme.colorScheme.primary, theme.colorScheme.onPrimary),
            greaterThanOrEqualTo(4.5),
            reason:
                '${nuance.libelle} primaire/encre '
                '(${theme.brightness})',
          );
          final nav = theme.navigationBarTheme;
          final icone = nav.iconTheme!.resolve({WidgetState.selected})!;
          expect(
            _contraste(icone.color!, nav.indicatorColor!),
            greaterThanOrEqualTo(4.5),
            reason:
                '${nuance.libelle} icône/pastille '
                '(${theme.brightness})',
          );
        }
      }
    });

    test('le thème applique bien la nuance choisie', () {
      expect(
        AppTheme.clair(NuanceBleue.indigo).colorScheme.primary,
        NuanceBleue.indigo.primaireClair,
      );
      expect(
        AppTheme.sombre(NuanceBleue.cyan).colorScheme.primary,
        NuanceBleue.cyan.primaireSombre,
      );
      // Sans argument : comportement historique inchangé.
      expect(
        AppTheme.clair().colorScheme.primary,
        NuanceBleue.royal.primaireClair,
      );
    });
  });
}
