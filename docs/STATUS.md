# StockFripe — état d'avancement

Dernière mise à jour : 12 décembre 2026 (étape 28, V18
version 3.0 — accomplissements, version 3.0.0+21).

## Chantier prod + UX expert (branche `feature/design-pro`) : À VÉRIFIER PAR LA CI

**Écrit sans pouvoir lancer Flutter** (ni `flutter analyze`, ni
`flutter test`, ni build) : la logique pure (performance, verdict de
marge, aides d'abonnement, service indisponible : 35 tests) a été exécutée
avec le SDK Dart et passe ; tout le reste (écrans, thème, Gradle) n'a été
que relu. Si la CI échoue, c'est ce lot qu'il faut regarder en premier.

Prod :

- [x] Vrais achats : `RevenueCatServiceAbonnement` (`purchases_flutter`
      12.2.0), activé seulement si une clé est passée à la compilation
      (`--dart-define=REVENUECAT_API_KEY_ANDROID/IOS`). Voir
      MANUAL_STEPS 3.2.
- [x] Garde-fou : build mobile publié sans clé → `ServiceAbonnementIndisponible`
      (jamais de Premium gratuit via le faux fournisseur).
- [x] Paywall : achat annulé ≠ « activé », erreurs réseau expliquées,
      catalogue vide expliqué, restauration honnête (« Aucun achat à
      restaurer »).
- [x] Signature Android de publication via `android/key.properties`.

Design / UX :

- [x] Calcul : marge en direct fixée en haut (verdict icône + mot,
      lue par les lecteurs d'écran), avertissement discret, touche
      « Suivant » du clavier, le défilement ferme le clavier.
- [x] Stock : filtres sur 2 rangées défilantes (au lieu de 4-5 lignes),
      repli de photo neutre (le logo de l'app laissait croire que tous
      les articles avaient la même photo).
- [x] Bannière : entièrement cliquable, message complet, dégradé AA.
- [x] Bilan : section Performance (Mois / 3 mois / Année / Tout),
      graphiques animés, anneau par plateforme, contrastes AA corrigés
      (carte héros : cyan 2,3 et rouge 1,5 → ≥ 6,2).

## Étape 28 — V18 : version 3.0 — accomplissements : TERMINÉE

Fait :

- [x] Mes trophées (`/trophees`, tuiles tableau de bord et Mon
      compte) : médailles CustomPaint signature (dorées débloquées,
      grisées sinon), jalons réels calculés depuis les données —
      premier article, première vente, 10/50/100 ventes,
      100/500/1 000 € de bénéfice cumulé, premier lot, première
      brocante (lieu d'achat ou session brocante), objectif
      mensuel atteint (un mois donné), 30 jours d'activité
      distincts, première campagne soldes, inventaire terminé sans
      écart. Progression par trophée et prochain objectif (le plus
      proche). Aucun état stocké, aucun faux déblocage.
- [x] Nouveautés in-app (`/nouveautes`, tuiles Réglages et Mon
      compte) : résumé FR des versions 2.0 à 3.0 en données
      testables, badge discret tant que la 3.0 n'a pas été
      consultée (flag SharedPreferences, jamais bloquant,
      disparaît à l'ouverture de l'écran).
- [x] Soldes complètes : notifications in-app début de campagne
      (première semaine), fin proche (3 derniers jours) et
      campagne terminée (semaine suivante), nouveau type réglable
      « Campagnes soldes », clés dédupliquées ; prix promo
      pré-rempli en caisse (ligne du panier badgée « Soldes -X % »,
      prix promo aussi dans la liste des articles disponibles,
      prix négocié toujours modifiable) ; plan de baisses excluant
      les articles en campagne active (pas de double remise,
      retour automatique après la fin).
- [x] Export du carnet de contacts en CSV (bouton dans Contacts,
      partage fichier, repli copie) et récap de la semaine
      partageable depuis Mes trophées (7 derniers jours, CA,
      bénéfice, trophées débloqués).
- [x] Logique pure testée (`test/features/v18/`).
      Version 3.0.0+21.

## Étape 27 — V17 : promotions & objectifs : TERMINÉE

Fait :

- [x] Campagnes soldes (`/soldes`, tuiles Réglages et Mon compte,
      action rapide Calcul, création depuis la sélection du
      stock avec articles pré-cochés) : nom, remise 1–90 %,
      dates début/fin au jour près (bornes incluses), sélection
      d'articles actifs, listes en cours / à venir / terminées,
      suppression confirmée. Badge -X %, prix promo et prix visé
      barré sur les cartes du stock ; annonce générée au prix
      promo avec mention « Soldes -X % jusqu'au JJ/MM/AAAA (au
      lieu de Y €) » et hashtag #soldes. Le prix visé n'est
      jamais modifié : la fin de campagne retire le badge
      automatiquement. Chevauchement : une seule campagne active
      par article, la plus récemment créée gagne. SharedPreferences,
      sauvegarde complète incluse (format v2 inchangé).
- [x] Objectifs mensuels par boutique : bénéfice visé optionnel
      par profil (dialogue depuis les stats par boutique de Mon
      compte, vide/0 = retirer), jauge de progression sur le
      bénéfice du mois courant des articles rattachés vendus,
      pourcentage et mention « atteint ». Sauvegarde incluse.
- [x] Accents étendus : 8 nuances de bleu (royal, cyan, nuit,
      indigo + turquoise, azur, pervenche, violet bleuté),
      pastilles en grille dans Réglages, contrastes AA ≥ 4,5
      vérifiés par tests en clair et sombre, persistance
      compatible (anciens noms inchangés).
- [x] Finitions UX : « Tout cocher / Tout décocher » dans la
      sélection du stock (articles visibles seulement), bouton
      « Campagne soldes… » depuis la sélection, sélecteur
      acheteur optionnel dans le dialogue « Marquer vendu »
      (liaison interne, prix promo pré-rempli en campagne active).
- [x] Logique pure testée (`test/features/v17/`).
      Version 2.9.0+20.

## Étape 26 — V16 : clients & fournisseurs : TERMINÉE

Fait :

- [x] Carnet de contacts (`/contacts`, tuiles Réglages et Mon
      compte) : acheteurs et fournisseurs (nom, type, note,
      coordonnées libres), CRUD avec suppression confirmée,
      recherche sans accents (nom, note, coordonnées), filtre par
      type, état vide illustré. SharedPreferences JSON, inclus dans
      la sauvegarde complète (liste blanche, format v2 inchangé).
- [x] Liaisons et statistiques par contact : vente liée à un
      acheteur depuis le reçu (liaison interne, absente du reçu
      copié/partagé) ou la caisse (acheteur optionnel du panier,
      lié à chaque vente encaissée) ; article lié à un fournisseur
      depuis son formulaire, journal alimenté au changement. Stats
      acheteur (ventes liées, CA, bénéfice) et fournisseur
      (articles, capital investi, en stock) ; sans liaison
      explicite, rapprochement prudent par le lieu d'achat (nom
      normalisé ≥ 3 caractères, explicite prioritaire, aucun double
      compte). Contact supprimé : liaisons orphelines ignorées.
- [x] Sélection multiple du stock : mode dédié (icône AppBar,
      cases à cocher, compteur), rattachement à une boutique en
      lot (ou détachement) et repost en lot (vendus écartés,
      rappels effacés, journal alimenté), un seul enregistrement
      par action, actions restreintes aux articles visibles.
- [x] Dépenses par boutique : sélecteur au formulaire dépense
      (défaut boutique active, « Sans boutique » possible), mapping
      SharedPreferences sans migration, filtre par boutique sur
      l'écran Dépenses (total du mois et catégories suivent le
      filtre), mention de la boutique sur la carte dépense, total
      des dépenses et bénéfice net après dépenses dans les stats
      par boutique de Mon compte. Mapping inclus dans la
      sauvegarde complète.
- [x] Logique pure testée (`test/features/v16/`).
      Version 2.8.0+19.

## Étape 25 — V15 : caisse brocante : TERMINÉE

Fait :

- [x] Caisse / panier de vente directe (`/caisse`, action rapide
      Calcul et icône du mode brocante) : ajout d'articles actifs
      par recherche (nom/catégorie sans accents) ou code SF,
      quantité 1 par article (pièce unique, dédup), prix négocié
      modifiable par ligne (départ prix visé sinon prix d'achat),
      remise globale en % ou en € bornée au sous-total et répartie
      au prorata par plus grands restes (somme des prix finaux =
      total encaissé, au centime), encaissement espèces (montant
      reçu, monnaie à rendre ou manque affiché, blocage si
      insuffisant) ou carte, confirmation puis articles marqués
      vendus en main propre au prix final réparti, journal de
      chaque article alimenté, reçu global partageable/copiable
      (boutique active, lignes, sous-total, remise, total,
      paiement, reçu/monnaie, mention vente entre particuliers,
      aucun prix d'achat côté acheteur). Annulation du panier sans
      aucun effet sur le stock.
- [x] Articles par boutique : sélecteur au formulaire article
      (défaut boutique active à la création, « Sans boutique »
      possible), mapping SharedPreferences articleId -> boutiqueId
      sans migration Drift, filtre du stock par boutique (toutes /
      sans boutique / boutique), mention de la boutique sur la
      carte article, statistiques par boutique dans Mon compte
      (articles, en stock, ventes, bénéfice ; groupe « Sans
      boutique » si non vide ; boutique supprimée = non rattaché).
      Mapping inclus dans la sauvegarde complète (liste blanche).
- [x] Rappels de repost planifiés : depuis les actions de
      l'article (demain, dans 3 ou 7 jours, date choisie, annuler),
      un rappel par article (replanifier remplace), notification
      dans le centre quand échu (type réglable « Reposts
      planifiés », article vendu/supprimé ignoré), liste des
      rappels échus et à venir dans le centre avec « Fait »
      (repost enregistré, dormance repoussée, journal, rappel
      effacé) et annulation ; marquer reposté depuis le stock
      efface aussi le rappel. SharedPreferences, inclus dans la
      sauvegarde complète.
- [x] Logique pure testée (`test/features/v15/`).
      Version 2.7.0+18.

## Étape 24 — V14 : sauvegarde complète & boutiques : TERMINÉE

Fait :

- [x] Sauvegarde complète v2 : le JSON inclut désormais, en plus
      des articles, ventes, dépenses, profils de frais et
      préférences (objectifs mensuel et annuel, couleur d'accent,
      taille du texte), tout l'état local en liste blanche — dates
      de repost, historique des prix, journal des articles, session
      d'inventaire, recherches récentes, plateformes
      personnalisées, réglages et lues de notifications, profils
      boutiques. Rétrocompatibilité stricte : les sauvegardes v1
      restent restaurables (état local alors conservé), validation
      tout-ou-rien, clés hors liste blanche ignorées. La sauvegarde
      automatique locale utilise le nouveau format.
- [x] Profils boutiques locaux (Mon compte) : créer, renommer,
      supprimer (toujours au moins une), ville optionnelle, badge
      couleur, boutique active utilisée par le reçu, la carte
      bilan, le rapport PDF et Mon compte. Migration douce depuis
      l'ancien nom unique, SharedPreferences, sans migration
      Drift ; les articles ne sont pas rattachés à une boutique.
- [x] Plan de baisses en lot (`/plan-baisses`, icône Stock) :
      dormants 30 j et + avec baisse suggérée par ancienneté
      (−10/−15/−20 %), sélection multiple, aperçu nouveau prix et
      marge estimée, application confirmée alimentant historique
      des prix et journal ; articles baissés il y a moins de
      14 jours écartés.
- [x] Export CSV complet du stock (Mon compte) : articles actifs
      et vendus, séparateur « ; », décimales FR, dates ISO,
      partage/copie ; les sept premières colonnes reprennent
      l'import d'articles, le fichier est réimportable tel quel
      (colonnes code/statut/vente informatives, photos exclues).
- [x] Logique pure testée (`test/features/v14/`).
      Version 2.6.0+17.

## Étape 23 — V13 : partage & import : TERMINÉE

Fait :

- [x] Import CSV de ventes par collage (`/import-ventes`, tuile
      Réglages) : colonnes nom, prix de vente, date, plateforme,
      prix d'achat et frais optionnels ; séparateurs « ; » ou « , »,
      décimales virgule/point, dates FR/ISO ; aperçu lignes
      valides/invalides/doublons avec raisons (doublon = même nom
      normalisé + même date + même prix, en base ou dans le
      fichier), confirmation avant création des articles vendus,
      rapport importés/ignorés.
- [x] Carte bilan partageable (`/carte-bilan`, tuile bilan) :
      carte signature bleu nuit du mois (CA, bénéfice net réel,
      ventes, meilleure plateforme, objectif), aperçu, partage en
      image via RepaintBoundary (XFile bytes), repli texte.
      Agrégats seulement, aucune donnée d'article.
- [x] Journal de chaque article : création, plateforme, statut,
      vente, repost, photo enregistrés en SharedPreferences JSON
      borné (50/article), fusionnés à l'affichage avec
      l'historique des prix visés V11 (aucun doublon), visible
      dans la feuille d'actions du stock.
- [x] Rapport mensuel PDF (`/rapport-pdf`, tuile bilan, package
      libre `pdf` compatible web) : en-tête StockFripe, synthèse,
      ventes listées, dépenses, bénéfice net réel, compteurs
      DAC7 indicatifs ; partage fichier, repli texte.
- [x] Logique pure testée (`test/features/v13/`).
      Version 2.5.0+16.

## Étape 22 — V12 : intelligence prix : TERMINÉE

Fait :

- [x] Estimation de prix par l'historique (formulaire article) :
      ventes comparables au nom proche (similarité ≥ 0,55) sinon
      même catégorie (hors « Divers »), prix médian vendu suggéré,
      fourchette quartiles dès 4 ventes (sinon min–max), délai
      moyen de vente, bouton Appliquer. Sous 2 ventes
      comparables : message honnête, aucun prix inventé.
- [x] Comparateur de périodes au bilan : ce mois vs mois
      précédent et année en cours vs année précédente (CA,
      bénéfice, net réel avec dépenses, ventes, panier moyen),
      deltas € et % colorés avec flèches, pourcentage non
      calculable affiché « nouveau » plutôt qu'infini.
- [x] Objectif annuel de bénéfice net réel : réglage dans
      Réglages (0 = désactivé, persisté), jauge animée au tableau
      de bord (réalisé net réel de l'année, reste à faire,
      rythme net nécessaire par mois restant).
- [x] QR code sur chaque étiquette inventaire (`qr_flutter`,
      compatible web/mobile) : texte simple code SF + nom + prix,
      aucun lien externe, fond blanc lisible en clair et sombre.
- [x] Logique pure testée (`test/features/v12/`).
      Version 2.4.0+15.

## Étape 21 — V11 : terrain : TERMINÉE

Fait :

- [x] Mode inventaire (`/inventaire`, icône dans l'AppBar Stock +
      action rapide Calcul) : comptage des articles actifs, coches
      persistées en SharedPreferences (reprendre plus tard),
      recherche nom/catégorie/lieu/code SF, filtres
      tous/restants/trouvés, progression animée x/y, terminer =
      résumé des écarts (manquants listés, capital concerné),
      réinitialiser avec confirmation. Le stock n'est jamais
      modifié par l'inventaire.
- [x] Recherche globale (`/recherche`, loupe dans les AppBars
      Calcul et Stock) : une requête cherche articles
      (nom/catégorie/code/lieu), ventes, dépenses, plateformes et
      aide FAQ, insensible aux accents/casse, résultats groupés
      par type avec navigation au tap, état vide illustré,
      requêtes récentes locales (max 5, effaçables).
- [x] Actions rapides sur l'écran Calcul : nouvel article
      (plafond gratuit respecté), mode brocante, acheter un lot,
      ajouter une dépense, créer une annonce (dernier article
      actif), inventaire — tuiles signature défilantes.
- [x] Historique des prix visés : changements enregistrés en
      SharedPreferences JSON par article (date, ancien, nouveau,
      source : création, formulaire, baisse stock dormant),
      plafond 30 entrées, affiché dans la feuille d'actions de
      l'article avec variation totale en %. Aucune migration
      Drift. Les prix psychologiques du Calcul rapide ne sont pas
      rattachés à un article (pas de contexte article) : non
      historisés.
- [x] Logique pure testée (`test/features/v11/`).
      Version 2.3.0+14.

## Étape 20 — V10 : confiance & aide : TERMINÉE

Fait :

- [x] Pages légales intégrées : écrans CGU (`/cgu`) et politique
      de confidentialité (`/confidentialite`) hors ligne, textes
      honnêtes (données 100 % locales, aucun compte, aucune
      collecte, publicité maison/Premium, abonnements via stores,
      tarifs indicatifs, application indépendante non affiliée),
      date de mise à jour affichée ; liens du paywall, de la
      gestion d'abonnement, du compte et des réglages pointent
      vers ces écrans (clés de test conservées). Textes à faire
      relire avant publication stores.
- [x] Écran « Aide » (`/aide`, tuiles Réglages et Mon compte) :
      FAQ accordéon cherchable (insensible aux accents), accès
      aux pages légales, bouton « Contacter le support » (mailto
      pré-rempli avec la version, repli copie de l'adresse).
      Adresse `support@stockfripe.app` en constante clairement
      marquée à personnaliser.
- [x] Taille du texte (Réglages) : Compacte / Standard / Grande /
      Très grande, persistée, appliquée via un TextScaler borné
      (0,8–1,6) dans toute l'application, aperçu immédiat.
- [x] Bilan annuel « Mon année » (`/bilan-annuel`, tuile au
      tableau de bord) : navigation par année, CA, bénéfice,
      bénéfice net réel (dépenses déduites), articles vendus,
      meilleure catégorie/plateforme/source, meilleur mois,
      graphique mensuel, partage du bilan en texte.
- [x] Logique pure testée (`test/features/v10/`).
      Version 2.2.0+13.

## Étape 19 — V9 : rentabilité réelle : TERMINÉE

Fait :

- [x] Dépenses annexes : table Drift `Depenses`, migration
      additive schemaVersion 1 → 2 (données existantes intactes,
      testée), CRUD complet, écran « Dépenses » (total du mois,
      chips par catégorie, ajout rapide, modification, suppression
      confirmée), accès depuis le bilan et les Réglages.
- [x] Bénéfice net réel du mois au tableau de bord (bénéfice des
      ventes − dépenses du mois), rapport mensuel et livre des
      recettes enrichis des dépenses, sauvegarde JSON incluant les
      dépenses de façon rétrocompatible (anciennes sauvegardes
      lisibles, dépenses vides).
- [x] « Tes meilleures sources » au bilan : rentabilité par lieu
      d'achat (achetés, vendus, capital investi, bénéfice réalisé,
      taux de vente, barres animées) ; les lots sont rattachés à
      leur lieu quand il est renseigné, sinon au libellé du lot.
- [x] Prix psychologiques au Calcul rapide : suggestions
      d'arrondi vendeur selon la magnitude (19,99 / 20 / 24,99…),
      marge recalculée pour chacune, application en 1 tap.
- [x] Logique pure + migration testées (`test/features/v9/`).
      Version 2.1.0+12.

## Étape 18 — Design pro v2.0 : TERMINÉE (branche feature/design-pro)

Fait :

- [x] Design system signature : dégradé nuit → royal → indigo,
      halo cyan, surfaces teintées bleu nuit (suppression des
      restes verts du schéma), ombres teintées, typographie Roboto
      explicite + chiffres tabulaires, thèmes de composants
      complets (chips, segmentés, feuilles, menus, badges…).
- [x] Composants partagés (`core/widgets/design_pro.dart`) :
      carte héros, titre de section, état vide illustré
      (CustomPaint original + action claire), squelette de
      chargement maison, apparition douce échelonnée, pastille de
      tendance. Appliqués : stock, ventes, notifications,
      activité, dashboard, calcul, paywall, onboarding, splash,
      bannière pub.
- [x] Icône finale v2 régénérée toutes tailles (Android adaptative
      zone sûre, iOS, web, maskable), splash natif bleu nuit
      partout (le splash iOS était encore vert : corrigé).
- [x] Captures avant/après : anciennes dans
      `docs/screenshots/avant/`, nouvelles régénérées par harnais
      reproductible (`test/captures_test.dart`, données de démo,
      clair + sombre, voir `docs/screenshots/README.md`).
- [x] Tests design (`test/features/design_pro/`) : contrastes AA
      des tokens signature, composants signature, squelette et
      état vide. Version 2.0.0+11.

## Étape 17 — V8 : pro et confiance : TERMINÉE

Fait :

- [x] Reçu de vente (tap sur une vente, route `/ventes/recu/:id`) :
      boutique (Mon compte), article + code SF, badge plateforme,
      date, prix, frais, numéro REC-AAAAMMJJ-id dérivé, mention
      « Vente entre particuliers — TVA non applicable » (pas de
      fausse facture), copier/partager le texte formaté.
- [x] Journal d'activité (Réglages et Mon compte, route
      `/activite`) : événements dérivés des données réelles sans
      table nouvelle — articles ajoutés, ventes (tap = reçu),
      reposts, lots regroupés par lot et par jour — regroupés par
      jour (Aujourd'hui/Hier/date), icônes par type.
- [x] Sauvegarde protégée : copie automatique locale datée du JSON
      V3 en SharedPreferences, régénérée au plus 1 fois par jour à
      l'ouverture si des données existent ; Mon compte enrichi
      (date de la copie, restauration en 1 tap avec confirmation,
      bouton « Exporter ma sauvegarde », bandeau de rappel
      dismissible si aucun export manuel depuis plus de 7 jours) ;
      nouveau type de notification réglable « Rappel de
      sauvegarde » ; effacement total supprime aussi la copie auto.
- [x] Anti-doublon à l'ajout : nom normalisé (casse/accents/
      espaces) + similarité et prix d'achat proche, avertissement
      non bloquant « Article similaire déjà en stock : X (SF-…) »,
      Continuer quand même / Annuler ; articles vendus ignorés.
- [x] Tests unitaires V8 (`test/features/v8/`) : reçu (numéro,
      formatage, replis), journal (tri, lots, regroupement),
      sauvegarde protégée (décisions régénérer/rappeler, libellés,
      notification), anti-doublon (normalisation, seuils, faux
      positifs). Version 1.9.0+10.

## Étape 16 — V7 : pilote ton business : TERMINÉE (en attente de push)

Fait :

- [x] Calendrier des ventes (tuile au bilan, route `/calendrier`) :
      grille du mois commençant le lundi, navigation mois par mois
      sans dépasser le mois courant, pastille + bénéfice du jour,
      tap sur un jour = ventes du jour (badge plateforme, bénéfice),
      résumé du mois (ventes, CA, bénéfice, meilleur jour).
- [x] Prévision de trésorerie (section Bilan) : revente potentielle
      du stock actif (prix visés, estimation 1,4 × prix d'achat si
      absent), capital immobilisé, bénéfice attendu après frais de
      plateforme, envoi et cotisations selon les réglages, rythme
      de vente sur 4 semaines et écoulement estimé en semaines,
      jauge animée capital/bénéfice, mention « estimation
      indicative ».
- [x] Défis hebdomadaires (section Bilan) : 3 défis déterministes
      selon la semaine ISO (ventes, repost de dormants, ajouts,
      bénéfice), cibles adaptées au rythme récent, progression
      animée dérivée des données de la semaine, badge « Réussi ✓ »,
      renouvelés chaque lundi sans rien stocker.
- [x] Couleur d'accent (Réglages) : 4 nuances de bleu (royal par
      défaut, cyan électrique, bleu nuit, indigo) persistées,
      appliquées au primaire et aux pastilles des deux thèmes,
      contrastes ≥ 4,5 vérifiés par test pour chaque nuance.
- [x] Tests unitaires V7 (`test/features/v7/`) : calendrier
      (regroupement, grille lundi, navigation), prévision (frais,
      estimation, rythme), défis (semaine ISO, déterminisme,
      progression), nuances (lecture tolérante, contrastes).
      Version 1.8.0+9.

## Étape 15 — V6 : annonces qui vendent : TERMINÉE (en attente de push)

Fait :

- [x] Générateur d'annonce local (actions article → « Créer
      l'annonce », route `/stock/:id/annonce`) : titre borné par la
      longueur maximale de la plateforme active choisie, description
      structurée selon l'état choisi (neuf/très bon état/bon
      état/satisfaisant, formulation honnête), prix visé, envoi/main
      propre, hashtags dédupliqués, tons simple/vendeur/premium
      déterministes, copier titre/description/tout, partager.
      Aucune publication automatique.
- [x] Multi-photos : jusqu'à 4 photos par article (galerie/caméra,
      suppression individuelle, compteur x/4, première = couverture
      affichée dans le stock). Stockage sans migration Drift : liste
      JSON dans `photoPath` au-delà d'une photo, valeur brute pour
      une seule (ancien format et sauvegarde JSON toujours lisibles),
      nettoyage des fichiers retirés sur mobile, data URLs sur web.
- [x] Codes inventaire `SF-0001` dérivés de l'id : affichés sur la
      carte article et l'écran annonce, recherche stock par code
      (complet, partiel ou « sf 1 »), écran « Étiquettes inventaire »
      (Réglages, route `/etiquettes`) listant les articles actifs
      avec code/nom/prix, copie/partage texte prêt à imprimer.
- [x] Calculateur d'envoi dans le Calcul rapide (section
      repliable) : poids g/kg + lettre/colis -> estimations
      indicatives La Poste, Mondial Relay, Chronopost Shop2Shop,
      Colissimo, mention « tarifs indicatifs à vérifier », bouton
      « Utiliser » qui remplit les frais d'envoi du calcul. Grille en
      constantes documentées (`calcul_envoi.dart`), aucune donnée en
      ligne.
- [x] Tests unitaires V6 (`test/features/v6/`) : annonce (longueurs,
      contenu, tons), encodage multi-photos rétrocompatible, codes
      inventaire/étiquettes, paliers d'envoi et conversion de poids.
      Version 1.7.0+8.

## Étape 14 — V5 : vendre plus vite : TERMINÉE (en attente de push)

Fait :

- [x] Onboarding première ouverture : 3 écrans animés (logo/slogan,
      marge nette après frais et cotisations, stock/brocante/alertes),
      swipe + boutons, « Passer », « Commencer », points de
      progression, animations réduites respectées. Flag
      SharedPreferences `onboarding_vu_v1` ; sans stockage (tests),
      jamais bloquant. « Revoir la présentation » dans Réglages
      (route `/presentation`).
- [x] Stock avancé : filtres catégorie et plateforme (chips-menu,
      valeurs présentes dans le stock), dormants seulement, compteur
      de résultats, réinitialisation complète (recherche incluse).
      Tris ajoutés : marge potentielle et ancienneté. Logique pure
      `filtrerTrierArticles` testée ; recherche et statut inchangés.
- [x] Actions dormants (30 j et +) depuis la fiche article :
      « Baisser le prix » applique la baisse suggérée existante
      (−10/−15/−20 % selon palier, bornée plancher) au prix visé
      après confirmation ancien → nouveau prix ; « Marquer reposté »
      enregistre la date (SharedPreferences `reposts_v1`, aucune
      migration Drift) et repousse l'alerte de dormance partout
      (stock, bilan, insights, score, notifications). Badge
      « Reposté le … » si repost de moins de 30 jours.
- [x] Statistiques avancées au bilan : taux de rotation, délai
      moyen, marge moyenne par vente, top 3 catégories et
      plateformes par bénéfice avec barres animées, meilleur mois.
      État vide propre, calculs purs testés.
- [x] Tests unitaires V5 (`test/features/v5/`) : logique
      d'affichage onboarding, filtres/tris, dormance/repost/JSON,
      statistiques avancées. Version 1.6.0+7.

## Étape 13 — V4 : démarrage, plateformes, notifications, pub : TERMINÉE (en attente de push)

Fait :

- [x] Page de démarrage animée (logo, nom, slogan, dégradé forêt,
      fondu/zoom ~1,2 s, animations réduites respectées) + splash
      natif Android/iOS fond forêt.
- [x] Plateformes connues pré-insérées (Vinted, Leboncoin, eBay,
      Vestiaire Collective, Depop, Etsy, Amazon, Facebook Marketplace,
      Rakuten, Back Market, Cdiscount, Autre / en main propre) avec
      badges originaux couleur + initiales + icône (aucun logo
      officiel copié, mention non affiliée conservée). Écran
      « Mes plateformes » (Réglages/Mon compte) : activation, frais
      %/fixe, ajout personnalisé avec choix du badge, modification et
      suppression des personnalisées. Métadonnées en
      SharedPreferences JSON, noms compatibles avec la base existante,
      profils de frais semés pour les nouvelles plateformes.
      Sélecteurs Calcul/article/vente : badge + plateformes actives.
      Bilan/DAC7/Réglages : badges.
- [x] Notifications : centre in-app (cloche + badge non-lues),
      génération locale depuis les données réelles (stock dormant
      30/60/90, objectif proche/atteint, DAC7, bilan hebdomadaire),
      déduplication par clé, lues et réglages par type persistés.
      Notifications système : abstraction documentée
      (ServiceNotificationsSysteme), plugin à brancher à la
      publication stores (permissions en contexte, repli web).
- [x] Publicité maison : bannière élégante en version gratuite
      (onglets uniquement, jamais paywall/brocante, fermable pour la
      session, rotation quotidienne des messages), supprimée
      immédiatement avec Premium, « Sans publicité » au paywall et
      dans le comparatif. Widget isolé prêt pour AdMob (compte et
      identifiants : voir MANUAL_STEPS, .env jamais commité).
- [x] UX animée douce : transitions d'écran fondu/glissement,
      micro-effet tactile, respect de disableAnimations.
- [x] Tests unitaires V4 : catalogue/fusion/validation/JSON
      plateformes, génération/dédup/réglages notifications, logique
      d'affichage pub (`test/features/v4/`). Version 1.5.0+6.

## Étape 12 — V3 : dashboard animé, abonnement, Mon compte : TERMINÉE (en attente de push)

Issus de la vérification concurrents du 12/12/2026 (voir
[CONCURRENTS_FR.md](CONCURRENTS_FR.md) §« V3 : valeur ajoutée
retenue » : Suivi Vinted, Vestock, Margeo, Revendly), en 100 % local.
Bot/crosslisting/import e-mail automatique volontairement exclus.

Fait :

- [x] Tableau de bord animé : compteurs monétaires/entiers animés
      (format FR), héros avec tendance ↑↓ vs mois précédent et
      bénéfice après cotisations, graphique 6 mois animé (barres
      échelonnées, mois courant en lime, tap = détail du mois),
      anneau d'objectif + jauges animées (objectif, DAC7), entrées
      en fondu/glissement échelonnées. Animations implicites
      uniquement, désactivées si `MediaQuery.disableAnimations`.
      Sections et textes existants conservés.
- [x] Insights automatiques locaux : tendance, meilleure
      catégorie/plateforme, rotation moyenne, alerte stock dormant,
      projection d'objectif. Score de santé du stock 0-100
      (rotation 40 + dormance 40 + rentabilité 20), expliqué ligne
      par ligne dans l'UI. Rapport mensuel partageable en texte.
- [x] Gestion d'abonnement (`/abonnement/gerer`, depuis Réglages et
      Mon compte) : plan actuel avec dates/essai si connus du
      fournisseur, jauge d'usage du plafond gratuit, comparatif
      Gratuit/Premium (prix lus du fournisseur), passer Premium /
      changer de plan, restaurer, liens officiels Apple/Google pour
      gérer/annuler, explications renouvellement/essai en langage
      clair. Faux fournisseur étendu (produit + dates persistés)
      sans casser l'interface `ServiceAbonnement`.
- [x] Mon compte (`/compte`, depuis Réglages) : profil local (nom
      de boutique, avatar initiales), résumé d'activité, statut
      fiscal et objectif, abonnement, mes données (sauvegarde JSON
      complète, restauration par collage avec validation +
      confirmation avant remplacement, export CSV, effacement avec
      double confirmation), confidentialité, version. Positionnement
      explicite : compte local, aucune donnée envoyée, pas de mot
      de passe.
- [x] Tests unitaires V3 : tendance/insights/score/rapport,
      sauvegarde JSON aller-retour et rejets, usage abonnement,
      détails faux fournisseur, initiales (`test/features/v3/`).
      Version 1.4.0+5.

## Étape 11 — V2 : photos, lots, mode brocante : TERMINÉE

Fait :

- [x] Photos d'articles : `image_picker` réintroduit, galerie +
      appareil photo, compression (1200 px, qualité 70), aperçu dans
      le formulaire, vignettes dans Stock, repli logo si illisible.
      Stockage local : fichier dans les documents de l'app sur
      mobile (nettoyage au remplacement/suppression), data URL
      base64 en base sur le web (imports conditionnels, aucun
      `dart:io` sur le web). Textes de permission iOS en français ;
      Android via le sélecteur photo système, sans permission large.
- [x] Lots d'achat : « Acheter un lot » depuis Stock, répartition du
      prix total au centime (égalitaire ou proportionnelle au prix
      visé, somme exacte), aperçu des coûts, création en une fois,
      plafond gratuit respecté avec rapport (création partielle ou
      Premium). Suivi par lot au Bilan (vendus/restants, coût, CA,
      bénéfice, marge potentielle, rentabilisé). Sans migration :
      regroupement via `lieuAchat` « Lot : <nom> ».
- [x] Mode brocante (`/brocante`, depuis Stock et Calcul) : session
      budget + lieu, saisie rapide (nom, achat, revente estimée,
      catégorie), marge potentielle instantanée, ajout au stock en
      1 tap, compteurs en direct (dépensé, budget restant, alerte
      dépassement), liste des achats, résumé de fin. Session
      persistée (shared_preferences), reprise après redémarrage.
- [x] Tests unitaires V2 : classification photo/data URL,
      répartition de lot, suivi de lot, session brocante
      (`test/features/v2/`). Version 1.3.0+4.


## Étape 10 — Enrichissements V1 (concurrents FR) : TERMINÉE

Issus de [CONCURRENTS_FR.md](CONCURRENTS_FR.md) (Margeo, Suivi Vinted…),
100 % local, sans backend ni compte, aucune automatisation contraire
aux CGU des plateformes.

Fait :

- [x] Cotisations estimées : statut (particulier / micro-BIC 12,3 % /
      personnalisé) et taux réglables et persistés (Réglages) ; marge
      après cotisations au Calcul et bénéfice après cotisations au Bilan.
- [x] Compteur DAC7 par plateforme (année en cours, seuils 30 ventes /
      2 000 €, jauges, avertissement à l'approche) au Bilan.
- [x] Négociation au Calcul : marge cible (€ ou %), prix de vente
      minimum (plancher), prix d'achat maximum, simulateur d'offre
      reçue avec verdict et contre-proposition.
- [x] Stock dormant 30/60/90 jours : section Bilan (capital immobilisé,
      baisse suggérée bornée par le prix plancher), filtre et badges
      d'âge dans Stock.
- [x] Objectif de bénéfice mensuel (Réglages, persisté) avec
      progression et projection au Bilan ; bilan par plateforme
      (bénéfice, CA, ventes). Pas de champ « marque » en base :
      les meilleures catégories restent l'axe produit.
- [x] Import CSV d'articles par collage (Réglages, séparateur ; ou ,,
      montants FR, erreurs ligne par ligne, rien n'est écrasé, plafond
      gratuit respecté) et export CSV « livre des recettes ».
- [x] Tests unitaires de la logique pure ajoutés
      (test/features/pro/ : prix plancher, bilan pro, import CSV).
- [x] Version 1.2.0+3.
- [ ] Validation `flutter analyze` + `flutter test` : à lancer par la CI
      au push (Flutter non installé sur la machine de préparation).

## Étape 9 — Version pro (style + logo) : TERMINÉE (en attente de push)

Fait :

- [x] Nouvelle identité : forêt profond `#042C22`, émeraude `#065F46`,
      accent lime `#A3E635`, doré Premium `#D9B45B`, crème `#F8FAF4`.
- [x] Logo pro original (étiquette de prix, monogramme S, flèche de
      marge montante) : master SVG + PNG 1024, déclinaisons iOS,
      Android mipmap + adaptative, web (icônes, favicon, manifest).
- [x] Style pro : thème refondu (cartes bordées, champs remplis,
      boutons 52 dp, chips, navigation, dialogues, snackbar),
      en-tête de marque sur les écrans, cartes héros dégradé
      (résultat du Calcul, Bilan), paywall Premium, états vides.
- [x] Contrastes WCAG revérifiés par calcul (primaire/encre, texte/fond,
      icône active/pastille, clair et sombre) — voir DECISIONS D17.
- [x] Durcissement issu de l'audit d'accès : `.gitignore` étendu
      (signature/stores), `permissions: contents: read` en CI.
- [x] Version 1.1.0+2. Aucune fonctionnalité ni texte d'écran modifié.
- [ ] Validation `flutter analyze` + `flutter test` : à lancer par la CI
      au push (Flutter non installé sur la machine de préparation).

## Étape 8 — Relecture finale : TERMINÉE

Fait :

- [x] Analyse statique : 0 problème ; 47/47 tests.
- [x] Nettoyage des restes du modèle Flutter : nom affiché StockFripe
      (Android, iOS, web), descriptions FR dans le manifest et index.html.
- [x] Dépendance inutilisée retirée (image_picker, photo repoussée).
- [x] Conformité : aucune marque dans le nom ni l'icône, mention
      « application indépendante, non affiliée » (À propos, CGU,
      description store), aucun tarif de plateforme codé, données locales.
- [x] App Store : restaurer les achats + liens légaux présents au paywall.
- [x] README et STATUS à jour.

## Étape 7 — Préparation des stores : TERMINÉE

Fait :

- [x] Politique de confidentialité et CGU en français, hébergées sur
      GitHub Pages (web/legal/, déployées avec la démo) — modèles à faire
      relire, champs [à compléter] marqués.
- [x] Textes de fiche FR (titre, sous-titre, mots-clés, description avec
      mention non-affiliation) dans docs/STORES.md.
- [x] Réponses App Privacy et Data safety rédigées.
- [x] Checklist de publication complète (docs/STORES.md §checklist).
- [x] Liens Confidentialité/CGU dans Réglages → À propos.

## Étape 6 — Abonnement et paywall : TERMINÉE (faux fournisseur)

Fait :

- [x] Interface `ServiceAbonnement` (produits, prix, achat, restauration).
- [x] `FauxServiceAbonnement` : 2 produits simulés, état persisté.
- [x] Paywall : prix lus du fournisseur, essai, renouvellement auto,
      « Restaurer mes achats », liens CGU/confidentialité.
- [x] Plafond gratuit de 20 articles actifs, paywall au-delà.
- [x] Statut d'abonnement dans Réglages.
- [x] 5 nouveaux tests (47 au total).
- [ ] RevenueCat réel : nécessite le compte (voir MANUAL_STEPS §3).

## Étape 5 — Réglages, export CSV, thème : TERMINÉE

Fait :

- [x] Édition des profils de frais par plateforme (persistée en base).
- [x] Export CSV des ventes (format Excel FR, share_plus + repli copie).
- [x] Thème système/clair/sombre persisté (shared_preferences).
- [x] Mention « application indépendante, non affiliée » dans À propos.
- [x] Accessibilité : contrastes testés depuis l'étape 1, libellés
      sémantiques des champs et boutons, cibles tactiles 48 dp.
- [x] 5 nouveaux tests (3 CSV, 2 widgets Réglages) : 42 au total.

## Étape 4 — Tableau de bord : TERMINÉE

Fait :

- [x] Indicateurs : bénéfice du mois et de l'année, CA de l'année,
      nombre d'articles vendus, délai moyen de vente, valeur du stock.
- [x] Graphique des bénéfices des 6 derniers mois (sans dépendance).
- [x] Meilleures catégories (bénéfice décroissant, top 3).
- [x] État vide explicite avant la première vente.
- [x] 4 nouveaux tests (37 au total).

## Étape 3 — Base de données, Stock et Ventes : TERMINÉE

Fait :

- [x] Base Drift (SQLite) : articles, ventes, profils de frais persistés.
- [x] Stock : recherche, filtres (statut), 5 tris, ajout, modification,
      suppression avec confirmation.
- [x] Préremplissage du formulaire depuis « Ajouter au stock » (Calcul).
- [x] Ventes : dialogue « Marquer vendu » (prix réel, date, frais réels,
      plateforme) en transaction ; marge réelle et délai de détention.
- [x] Démo web : SQLite en WASM (sqlite3.wasm + drift_worker.js dans web/).
- [x] 9 nouveaux tests (33 au total).

## Étape 2 — Écran Calcul rapide : TERMINÉE

Fait :

- [x] Formules de marge dans `lib/features/calcul/domain/calcul_marge.dart`
      (marge nette, marge % sur prix de vente, ROI sur argent engagé).
- [x] Parsing des montants à la française (virgule, espaces, symbole €).
- [x] Écran Calcul rapide : saisie en direct, résultat instantané (marge €,
      %, ROI, frais totaux), choix de plateforme, modification en place des
      frais (% + fixe), avertissement « les frais changent ».
- [x] Profils de frais par défaut à zéro (aucun tarif « officiel » codé),
      modifiables ; persistance prévue à l'étape 3.
- [x] Bouton « Ajouter au stock » présent, activé à l'étape 3.
- [x] Tests : 6 cas de formules, 4 cas de parsing, 3 tests de widget.

## Étape 1 — Initialisation : TERMINÉE

Fait :

- [x] Projet Flutter créé (Flutter stable 3.50.3, Dart 3.14.3).
- [x] Structure `lib/` par fonctionnalités + `core/` (router, theme, widgets).
- [x] Design tokens dans un fichier unique (`lib/core/theme/app_tokens.dart`).
- [x] Thèmes clair et sombre, contrastes vérifiés par des tests.
- [x] Navigation par onglets (5 écrans provisoires, go_router).
- [x] Tests : navigation entre onglets, mode de thème, contrastes, tokens.
- [x] CI GitHub Actions : analyse, tests, build web (`.github/workflows/ci.yml`).
- [x] Workflow de déploiement GitHub Pages (`.github/workflows/pages.yml`).
- [x] README, `.env.example`, `.gitignore` (exclut `.env`).
- [x] Icône provisoire (`assets/icon/app_icon.svg` + PNG).
- [x] Captures d'écran des 5 écrans en clair et sombre (`docs/screenshots/`).

Reste à faire pour clôturer l'étape 1 :

- [x] Création du dépôt public par Yassir (jobrmustapha-design/Stockfripe).
- [x] Ajout de la clé de déploiement par Yassir, puis premier push (12/12).
- [x] Activation de GitHub Pages (source : GitHub Actions) par Yassir.
- [x] Activation de GitHub Actions sur le dépôt (bouton « Enable Actions »,
      12/12 — Actions était désactivé au niveau du dépôt, d'où l'absence de
      runs au premier push).
- [x] Vérification des runs CI et du déploiement Pages (12/12 : CI #1 et
      Pages #1 verts sur 88ebee1 ; URL publique vérifiée sans compte, écrans
      navigables, clair et sombre).
- [ ] Validation de l'étape 1 par Yassir.

## Blocages

Aucun blocage connu à ce stade. Historique : GitHub Actions était désactivé
sur le dépôt (résolu le 12/12 par activation, sans changer aucun réglage).

## Prochaine étape

Les 8 étapes sont livrées. Restent les actions humaines de
[MANUAL_STEPS.md](MANUAL_STEPS.md) : comptes développeur, produits
d'abonnement + RevenueCat, relecture des pages légales (champs
[à compléter]), icône finale, signature et soumission.
