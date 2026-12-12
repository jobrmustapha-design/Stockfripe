# StockFripe

- **Dépôt** : https://github.com/jobrmustapha-design/Stockfripe
- **Démo web (cliquable)** : https://jobrmustapha-design.github.io/Stockfripe/
- **Captures d'écran** : [docs/screenshots/](docs/screenshots/)
- **Suivi d'avancement** : [docs/STATUS.md](docs/STATUS.md) · **Choix techniques** : [docs/DECISIONS.md](docs/DECISIONS.md) · **Étapes manuelles** : [docs/MANUAL_STEPS.md](docs/MANUAL_STEPS.md)

Calculateur de marge et suivi de stock pour les revendeurs d'occasion en
France (Vinted, Leboncoin, Vestiaire Collective…). Application indépendante,
non affiliée à ces plateformes. Interface 100 % en français, données stockées
uniquement sur l'appareil, sans compte utilisateur ni serveur.

## Fonctionnalités

1. **Calcul rapide** : marge nette, marge en % et retour sur investissement
   en quelques secondes, frais par plateforme modifiables.
2. **Stock** : articles avec photo, catégorie, prix et lieu d'achat, statut
   (en stock, en vente, vendu), recherche, filtres et tri.
3. **Ventes** : vente d'un article avec prix et frais réels, marge réelle
   calculée automatiquement.
4. **Tableau de bord** : bénéfices, chiffre d'affaires, meilleures
   catégories, délai moyen de vente, valeur du stock.
5. **Réglages et abonnement** : frais par plateforme, export CSV, thème,
   abonnement (gratuit jusqu'à 20 articles actifs, paywall au-delà avec
   faux fournisseur en attendant RevenueCat).
6. **Outils pro (étape 10)** : marge après cotisations estimées
   (statut/taux réglables, défaut micro-BIC 12,3 %), compteur DAC7 par
   plateforme, prix plancher, prix d'achat maximum, simulateur d'offre,
   stock dormant 30/60/90 jours avec baisse suggérée, objectif mensuel,
   bilan par plateforme, import CSV d'articles et export « livre des
   recettes ». Estimations indicatives, pas un conseil fiscal.

7. **V2 terrain (étape 11)** : photos d'articles (galerie/appareil
   photo, vignettes dans le stock, 100 % locales), achat en lot avec
   répartition du prix (égalitaire ou proportionnelle) et suivi de
   rentabilité par lot au Bilan, mode brocante (session avec budget,
   saisie ultra-rapide, marge potentielle en direct, session reprise
   après redémarrage).

8. **V3 pilotage (étape 12)** : tableau de bord animé (compteurs,
   graphique 6 mois interactif, anneaux objectif/score, jauges DAC7,
   respect des animations réduites), insights automatiques locaux
   (tendance vs mois précédent, meilleure catégorie/plateforme,
   rotation, alertes dormants, projection), score de santé du stock
   0-100 expliqué, rapport mensuel partageable, gestion d'abonnement
   claire (plan, usage du plafond, restauration, annulation via les
   stores) et page « Mon compte » 100 % locale (nom de boutique,
   activité, sauvegarde/restauration JSON, effacement des données) —
   sans compte en ligne ni mot de passe.

9. **V4 plateformes et alertes (étape 13)** : page de démarrage animée
   au logo, plateformes connues pré-insérées avec badges originaux
   (Vinted, Leboncoin, eBay, Vestiaire Collective, Depop, Etsy, Amazon,
   Facebook Marketplace, Rakuten, Back Market, Cdiscount…) et ajout de
   plateformes personnalisées (nom, couleur, icône, initiales, frais),
   centre de notifications local (stock dormant, objectif, seuils DAC7,
   bilan hebdomadaire, réglages par type), bannière publicitaire maison
   en version gratuite, supprimée avec Premium.

10. **V5 vendre plus vite (étape 14)** : présentation de première
   ouverture en 3 écrans (revoir depuis Réglages), filtres stock
   avancés (catégorie, plateforme, dormants) et tris (marge
   potentielle, ancienneté) avec compteur et réinitialisation,
   actions sur articles dormants (baisse de prix suggérée en 1 tap
   avec confirmation, « marquer reposté » qui repousse l'alerte),
   statistiques avancées au bilan (rotation, marge moyenne, tops
   catégories/plateformes, meilleur mois).

11. **V6 annonces qui vendent (étape 15)** : générateur d'annonce
    local (titre borné par plateforme, description structurée selon
    l'état, hashtags, tons simple/vendeur/premium, copier/partager —
    rien n'est publié automatiquement), jusqu'à 4 photos par article
    (première = couverture, ancien format toujours lisible), codes
    inventaire SF-0001 (recherche par code, étiquettes à imprimer),
    calculateur d'envoi indicatif par transporteur FR dans le Calcul
    rapide (tarifs à vérifier, bouton « Utiliser »).

12. **V7 pilote ton business (étape 16)** : calendrier des ventes
    (grille du mois, bénéfice par jour, détail au tap, jamais
    au-delà du mois courant), prévision de trésorerie au bilan
    (revente potentielle, capital immobilisé, bénéfice attendu
    après frais et cotisations, rythme d'écoulement estimé —
    estimation indicative), défis hebdomadaires déterministes
    calculés sur les données réelles de la semaine, couleur
    d'accent personnalisable parmi 4 nuances de bleu (contrastes
    vérifiés par test).

13. **V8 pro et confiance (étape 17)** : reçu de vente honnête
    (boutique, code SF, plateforme, prix et frais, mention « Vente
    entre particuliers — TVA non applicable », numéro
    REC-AAAAMMJJ-id, copier/partager), journal d'activité dérivé
    des données réelles (ajouts, ventes, reposts, lots regroupés,
    par jour), sauvegarde protégée (copie automatique locale datée
    régénérée chaque jour, restauration en 1 tap, rappel doux
    d'export après 7 jours + notification réglable), anti-doublon
    non bloquant à l'ajout d'un article très similaire.

14. **Design pro v2.0 (étape 18)** : identité bleue signature
    (dégradé nuit → royal → indigo, halo cyan, doré Premium),
    surfaces teintées, typographie Roboto + chiffres tabulaires,
    états vides illustrés avec action claire, squelettes de
    chargement, héros dashboard/calcul/paywall, icône finale et
    splash cohérents, captures avant/après dans
    [docs/screenshots/](docs/screenshots/).

15. **V9 rentabilité réelle (étape 19)** : dépenses annexes
    (emballage, déplacements, stand brocante, abonnements — table
    Drift avec migration additive, incluses dans la sauvegarde
    JSON rétrocompatible), bénéfice net réel du mois au tableau de
    bord (ventes − dépenses), rapport mensuel et livre des
    recettes enrichis des dépenses, section « Tes meilleures
    sources » (rentabilité par lieu d'achat, lots rattachés à leur
    lieu), prix psychologiques au Calcul rapide (arrondis vendeur
    19,99 / 20 / 24,99 avec marge recalculée, application en 1 tap).

16. **V10 confiance & aide (étape 20)** : pages légales intégrées
    (CGU et politique de confidentialité hors ligne, liens internes
    depuis paywall, compte et réglages), écran « Aide » avec FAQ
    cherchable et contact support, taille du texte réglable
    (accessibilité, facteur borné), bilan annuel « Mon année »
    (CA, bénéfice net réel, meilleur mois/catégorie/plateforme/
    source, graphique mensuel, partage).

17. **V11 terrain (étape 21)** : mode inventaire (comptage des
    articles actifs, coches persistées reprenables, résumé des
    écarts avec capital concerné, sans modifier le stock),
    recherche globale (articles, ventes, dépenses, plateformes,
    aide — insensible aux accents, requêtes récentes locales),
    actions rapides sur l'écran Calcul (nouvel article, brocante,
    lot, dépense, annonce, inventaire), historique des prix visés
    par article (formulaire, baisse dormant, création ; affiché
    dans les actions de l'article avec variation totale).

18. **V12 intelligence prix (étape 22)** : estimation de prix par
    l'historique dans le formulaire article (médiane des ventes
    comparables au nom proche ou de même catégorie, fourchette,
    délai moyen, message honnête sous 2 comparables, application
    en 1 tap), comparateur de périodes au bilan (mois et année vs
    précédents, deltas € et %), objectif annuel de bénéfice net
    réel (jauge animée, reste et rythme mensuel, réglable dans
    Réglages), QR code sur chaque étiquette inventaire (code, nom,
    prix — texte simple, aucun lien externe).

19. **V13 partage & import (étape 23)** : import CSV de ventes par
    collage (aperçu lignes valides/invalides/doublons avec raisons,
    confirmation avant création des articles vendus, rapport
    importés/ignorés), carte bilan du mois partageable en image
    signature bleu nuit (agrégats seulement, repli texte), journal
    de chaque article (création, prix visé, plateforme, statut,
    vente, repost, photo — fusionné avec l'historique des prix),
    rapport mensuel PDF généré localement (synthèse, ventes,
    dépenses, net réel, DAC7 indicatif, repli texte).

20. **V14 sauvegarde complète & boutiques (étape 24)** : sauvegarde
    JSON au format v2 incluant en plus des articles, ventes,
    dépenses, frais et préférences (objectifs mensuel et annuel,
    couleur d'accent, taille du texte) tout l'état local — dates de
    repost, historique des prix, journal des articles, session
    d'inventaire, recherches récentes, plateformes personnalisées,
    réglages et lues de notifications, profils boutiques — avec
    rétrocompatibilité stricte des sauvegardes v1 et validation
    tout-ou-rien ; sauvegarde automatique locale au nouveau format.
    Profils boutiques locaux multiples (nom, ville, badge couleur,
    boutique active utilisée par le reçu, la carte bilan, le
    rapport PDF et Mon compte ; articles non rattachés). Plan de
    baisses en lot pour les dormants 30 j et + (baisse par
    ancienneté, sélection multiple, aperçu marge, application
    confirmée, articles baissés il y a moins de 14 jours écartés).
    Export CSV complet du stock (actifs et vendus), réimportable
    par l'import d'articles existant.

21. **V15 caisse brocante (étape 25)** : caisse de vente directe en
    main propre (`/caisse`, action rapide et mode brocante) — panier
    d'articles actifs par recherche ou code SF, prix négocié par
    ligne, remise globale en % ou en € répartie au prorata au
    centime près, encaissement espèces (monnaie à rendre) ou carte,
    articles marqués vendus avec journal alimenté, reçu global
    partageable au nom de la boutique active (mention vente entre
    particuliers), annulation du panier sans effet. Articles
    rattachables à une boutique (sélecteur au formulaire, défaut
    boutique active, mapping local sans migration), filtre du stock
    par boutique et statistiques par boutique dans Mon compte
    (articles, en stock, ventes, bénéfice ; non rattachés =
    « Sans boutique »). Rappels de repost planifiés (demain, dans
    3 ou 7 jours, date choisie, depuis les actions de l'article) :
    notification dans le centre à l'échéance, liste des rappels
    échus et à venir, « Fait » enregistre le repost et efface le
    rappel. Mapping boutique et rappels inclus dans la sauvegarde
    complète.

22. **V16 clients & fournisseurs (étape 26)** : carnet de contacts
    100 % local (`/contacts`, tuiles Réglages et Mon compte) —
    acheteurs et fournisseurs (nom, note, coordonnées libres),
    recherche sans accents, filtre par type, statistiques par
    contact. Liaisons : vente liée à son acheteur depuis le reçu
    (interne, jamais sur le reçu partagé) ou la caisse, article lié
    à son fournisseur depuis son formulaire (journal alimenté) ;
    sans liaison explicite, le lieu d'achat rapproche prudemment un
    fournisseur du carnet (la liaison explicite gagne, aucun double
    compte). Sélection multiple du stock : cocher des articles pour
    les rattacher à une boutique en lot ou les marquer repostés en
    lot (vendus écartés, actions restreintes aux articles visibles).
    Dépenses par boutique : rattachement au formulaire dépense
    (défaut boutique active), filtre par boutique sur l'écran
    Dépenses, total des dépenses et bénéfice net après dépenses
    dans les stats par boutique de Mon compte. Carnet, liaisons et
    mapping dépenses inclus dans la sauvegarde complète (format v2
    inchangé).

23. **V17 promotions & objectifs (étape 27)** : campagnes soldes
    (`/soldes`, tuiles Réglages et Mon compte, action rapide,
    création aussi depuis la sélection du stock) — remise en %
    sur une sélection d'articles actifs pendant une fenêtre de
    dates (bornes incluses), badge -X % et prix barré → promo sur
    les cartes du stock, annonce générée au prix promo avec
    mention soldes, dates et hashtag #soldes, listes en cours /
    à venir / terminées, suppression confirmée. Le prix visé
    n'est jamais modifié : la fin de campagne retire le badge
    automatiquement ; un article dans plusieurs campagnes
    actives suit la plus récemment créée. Objectifs mensuels par
    boutique : bénéfice visé optionnel par profil, jauge de
    progression du bénéfice du mois des articles rattachés dans
    les stats par boutique de Mon compte. Accents étendus : 8
    nuances de bleu (turquoise, azur, pervenche, violet bleuté
    en plus), contrastes AA vérifiés par tests, anciennes
    valeurs toujours lues. Finitions : « Tout cocher / Tout
    décocher » dans la sélection du stock, acheteur optionnel
    dans le dialogue « Marquer vendu » (prix promo pré-rempli en
    campagne active). Campagnes et objectifs inclus dans la
    sauvegarde complète (format v2 inchangé).

24. **V18 version 3.0 — accomplissements (étape 28)** : le cap
    majeur **3.0.0**. Écran « Mes trophées » (`/trophees`, tuiles
    tableau de bord et Mon compte) : médailles signature débloquées
    par les jalons réels (première vente, 10/50/100 ventes,
    100/500/1 000 € de bénéfice cumulé, premier lot, première
    brocante, objectif mensuel atteint, 30 jours d'activité,
    première campagne soldes, inventaire sans écart), progression
    vers le prochain trophée, aucun faux déblocage (calculé depuis
    les données, rien de stocké). Écran « Nouveautés »
    (`/nouveautes`, Réglages et Mon compte) : résumé des versions
    2.0 à 3.0, badge discret jusqu'à la première consultation.
    Soldes complètes : notifications in-app de début et de fin de
    campagne (type réglable, dédupliquées), prix promo pré-rempli
    en caisse avec badge sur la ligne du panier, plan de baisses
    excluant les articles en campagne active (pas de double
    remise). Export du carnet de contacts en CSV et récap de la
    semaine partageable enrichi des trophées débloqués.

Les étapes sont livrées jusqu'à l'étape 28 : voir
[docs/STATUS.md](docs/STATUS.md) et l'analyse des concurrents FR
[docs/CONCURRENTS_FR.md](docs/CONCURRENTS_FR.md)
et les textes stores dans [docs/STORES.md](docs/STORES.md).

## Stack technique

- **Flutter** (Dart), une seule base de code pour iOS, Android et web.
- **Riverpod** pour la gestion d'état, **go_router** pour la navigation.
- **Drift** (SQLite) pour la base locale — ajouté à l'étape 3.
- **RevenueCat** (`purchases_flutter`) derrière une interface d'abstraction
  pour l'abonnement — ajouté à l'étape 6.
- CI GitHub Actions : `flutter analyze`, `flutter test`, build web.
- Déploiement de la démo web sur GitHub Pages à chaque push sur `main`.

## Lancer l'application

```bash
flutter pub get        # installer les dépendances
flutter run -d chrome  # démo web locale
flutter test           # lancer les tests
flutter analyze        # vérifier le code
```

## Structure du projet

```
lib/
  app.dart                 # application racine (thème, routeur)
  main.dart                # point d'entrée
  core/
    router/                # navigation par onglets (go_router)
    theme/                 # design tokens + thèmes clair/sombre
    widgets/               # widgets partagés
  features/
    calcul/                # écran Calcul rapide (étape 2)
    stock/                 # écran Stock (étape 3)
    ventes/                # écran Ventes (étape 3)
    dashboard/             # écran Tableau de bord (étape 4)
    reglages/              # écran Réglages et abonnement (étapes 5-6)
test/                      # tests unitaires et de widgets
docs/                      # STATUS, DECISIONS, MANUAL_STEPS, captures
```

## Nom et icône

Le nom « StockFripe » est **provisoire** (voir
[docs/DECISIONS.md](docs/DECISIONS.md)). Trois propositions sans marque
protégée : **StockFripe** (recommandé), **MargeStock**, **FripeMarge**.
L'icône pro (étape 9, version 1.1.0) : [`assets/icon/app_icon.svg`](assets/icon/app_icon.svg)
— étiquette de prix crème inclinée, monogramme S vert forêt, flèche de
marge montante lime, sur dégradé forêt profond `#042C22` → émeraude
`#0A6948` (accent lime `#A3E635`, doré Premium `#D9B45B`). Déclinaisons
iOS, Android (dont icône adaptative) et web régénérées depuis ce master.

## Secrets

Aucun secret dans ce dépôt. Les futures clés publiques du SDK RevenueCat
seront lues depuis un fichier `.env` non commité : voir
[.env.example](.env.example).
