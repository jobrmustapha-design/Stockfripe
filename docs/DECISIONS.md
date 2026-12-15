# StockFripe — décisions techniques

Chaque choix est daté et motivé. Les hypothèses en attente de validation
sont marquées **[à valider]**.

## 2026-12-12 — Étape 1

### D1. Nom de l'application : « StockFripe » (provisoire) **[à valider]**

Trois propositions sans marque protégée, pour lesquelles une recherche web
simple (12/12/2026) n'a trouvé aucune collision évidente. **Attention : ce
n'est pas une recherche d'antériorité de marque** (INPI/EUIPO) ni une
vérification de disponibilité sur l'App Store / Google Play — à prévoir
avant le dépôt du nom (étape 7).

1. **StockFripe** (recommandé) : « fripe » évoque la seconde main, « stock »
   la fonction principale. Aucune collision trouvée.
2. **MargeStock** : descriptif. « Marge » seul est évité : une app
   « Marge : Bénéfice Revendeur » existe sur l'App Store français.
3. **FripeMarge** : variante des deux.

Écartés : **Margeo** (déjà pris par margeoapp.com, une app concurrente
quasi identique) et **BrocStock** (projet existant du Groupe MINASTE).

Le nom du dépôt GitHub (`stockfripe`) suit cette proposition. Renommer
reste possible avant la soumission aux stores ; la décision finale
appartient à Yassir.

### D2. Flutter stable 3.50.3 (Dart 3.14.3)

Dernière version stable au 12/12/2026, conformément au brief.

### D3. Riverpod sans générateur de code

Providers écrits à la main (`Provider`, `ConsumerWidget`). La génération de
code (riverpod_generator + build_runner) n'est ajoutée que si le besoin
apparaît, pour garder la CI simple et rapide.

### D4. Navigation go_router avec `StatefulShellRoute`

Barre de navigation à 5 onglets (un par écran du cahier des charges), état
conservé par onglet. Les écrans provisoires sont navigables dès l'étape 1,
ce qui rend la démo web cliquable immédiatement.

### D5. Drift reporté à l'étape 3

La base locale (Drift/SQLite) n'est pas dans les dépendances de l'étape 1 :
aucune table n'existe encore, et la dépendance exige build_runner. Elle
sera ajoutée avec les écrans Stock et Ventes qui l'utilisent.

### D6. Paramètre d'URL `?theme=clair|sombre`

Force le thème en web (captures d'écran et QA). Sans paramètre, le thème
suit la préférence système. Aucun impact sur l'usage normal.

### D7. Aucun secret dans le dépôt

`.env` est exclu par `.gitignore` ; `.env.example` documente les futures
clés publiques du SDK RevenueCat (clés publiques par conception, étape 6).
Aucune clé API, mot de passe ou fichier de signature ne sera commité.

### D8. Code et documentation en français

Commentaires, documentation et messages de commit en français, comme
demandé dans le brief.

### D9. Déploiement web sur GitHub Pages via GitHub Actions

Le workflow `pages.yml` construit la version web
(`flutter build web --release --base-href "/stockfripe/"`) et la déploie
sur Pages à chaque push sur `main`. La CI (`ci.yml`) lance analyse, tests
et build web à chaque push et pull request.

### D10. Icône provisoire **[à valider]**

Étiquette de prix blanche frappée d'un « € » sur un carré vert arrondi
(dégradé des deux verts de marque) : métaphore « marge sur un article
d'occasion », sans aucune marque citée. Fichier source :
`assets/icon/app_icon.svg`, export PNG 1024 px pour les stores. L'icône
finale (adaptative Android, coins iOS) sera produite à l'étape 7.

### D11. Formules de marge et profils de frais à zéro (étape 2)

- Frais plateforme = prix de vente × taux + fixe.
- Marge nette = prix de vente − prix d'achat − tous les frais.
- Marge % rapportée au **prix de vente** (convention « marge sur vente »).
- ROI rapporté à l'**argent engagé** (achat + frais payés d'avance, hors
  frais de plateforme prélevés sur la vente).
- Les profils de frais par défaut sont **tous à zéro** : le brief interdit
  de coder des taux « officiels ». Un avertissement permanent invite à
  renseigner les frais réels ; ils sont modifiables depuis l'écran Calcul
  rapide (et depuis Réglages à l'étape 5) et seront persistés à l'étape 3.

### D12. Persistance Drift et web wasm (étape 3)

- Drift (SQLite) avec 3 tables : articles, ventes (1 par article, vente
  unique), profils de frais (persistés dès l'étape 3 au lieu de l'étape 5,
  pour que les modifications faites dans Calcul rapide survivent au
  redémarrage).
- Sur le web, Drift fonctionne en WASM : `sqlite3.wasm` (téléchargé depuis
  la release officielle sqlite3.dart 3.9.3, hash SHA-256 vérifié) et
  `drift_worker.js` (copié du paquet drift) sont commités dans `web/`.
- Photo d'article : champ prévu en base (`photoPath`), sélecteur de photo
  repoussé (mobile uniquement, pas persistant sur web) — à reprendre avant
  les stores si souhaité.
- Les tests de widgets ne ferment pas la base en mémoire : les flux Drift
  peuvent émettre pendant la fermeture et bloquer l'exécution de test.

### D13. Statistiques et graphique sans dépendance (étape 4)

- Les statistiques sont calculées en Dart pur à partir des flux Drift
  (`calculerStatistiques`, fonction testée) plutôt qu'en SQL : volumes
  modestes chez un revendeur, logique plus simple à tester.
- « Bénéfice » = somme des marges réelles ; CA = somme des prix de vente ;
  les deux sur l'année civile en cours, avec un focus mois en cours.
- Valeur du stock = somme des prix d'achat des articles non vendus.
- Le graphique des 6 derniers mois est un histogramme maison (widgets +
  Container), sans bibliothèque de graphiques (brief : pas de dépendance
  inutile).

### D14. Réglages, export CSV et thème persisté (étape 5)

- L'édition des profils de frais vit dans Réglages (dialogue par
  plateforme) ; l'édition rapide dans Calcul rapide écrit dans la même base.
- Export CSV : séparateur « ; » et montants à virgule (Excel français),
  texte entre guillemets échappés, fonction pure testée. Envoi via
  share_plus (partage / téléchargement web), repli dialogue + copie presse-
  papiers.
- Thème persisté avec shared_preferences (« système » par défaut) ; le
  paramètre d'URL ?theme= reste prioritaire pour les captures.
- « Application indépendante, non affiliée » affiché dans À propos
  (conformité marques) ; les liens Confidentialité/CGU arrivent à l'étape 7.

### D15. Abonnement derrière une interface, faux fournisseur (étape 6)

- `ServiceAbonnement` est la seule porte : produits, prix, achat,
  restauration. Les prix ne sont JAMAIS codés dans l'interface — ils
  viennent du fournisseur (aujourd'hui `FauxServiceAbonnement`, demain
  RevenueCat sans toucher aux écrans : bascule unique dans
  `serviceAbonnementProvider`).
- Le faux fournisseur persiste l'état dans shared_preferences, ce qui
  simule fidèlement achat + restauration.
- Plafond gratuit : 20 articles ACTIFS (en stock + en vente) ; les articles
  vendus ne comptent pas. Le blocage se fait à l'ouverture du formulaire
  (boutons « Ajouter au stock » et « + Article » mènent au paywall).
- Paywall conforme App Store : prix et durée lus du fournisseur, essai
  affiché, renouvellement automatique explicite, « Restaurer mes achats »,
  liens CGU/confidentialité (pages hébergées, étape 7).
- `purchases_flutter` n'est PAS encore une dépendance : inutile tant que le
  compte RevenueCat n'existe pas (action humaine, voir MANUAL_STEPS).

### D16. Relecture finale (étape 8)

- Noms affichés corrigés partout (Android `android:label`, iOS
  `CFBundleDisplayName/CFBundleName`, titre et manifest web) : le modèle
  Flutter laissait « stockfripe » en minuscules et « A new Flutter
  project. » en description.
- `image_picker` retiré : la photo était repoussée (D12), garder le plugin
  inutilisé aurait exigé des textes de justification photo à la révision
  App Store pour rien.

### D17. Identité « version pro » et durcissement (étape 9, 2026-12-12)

- Logo original : étiquette de prix crème inclinée, monogramme S vert
  forêt, flèche de marge montante lime, sur dégradé forêt profond
  `#042C22` → émeraude `#0A6948`. Master vectoriel
  `assets/icon/app_icon.svg`, PNG générés en supersampling (PIL) :
  iOS toutes tailles, Android mipmap + icône adaptative
  (foreground/background), web maskable + favicon. Lisible en 48 px.
- Palette : primaire clair `#065F46` (contraste blanc 7,7 ; pastille
  `#DFF3E4` 6,6), primaire sombre `#34D399` (encre `#04241B` 8,6 ;
  pastille `#0B3D2E` 6,4), texte/fond 15,9 (clair) et 16,8 (sombre) —
  tous au-dessus des seuils testés (4,5 / 7 / 4,5).
- Style : thème centralisé dans `app_tokens.dart` / `app_theme.dart`
  (aucune nouvelle dépendance, logo en asset PNG), cartes héros en
  dégradé de marque, paywall doré `#D9B45B`. Textes et clés de test
  inchangés.
- Durcissement (audit d'accès du 2026-12-12) : `.gitignore` étendu
  (`*.p8`, `*.p12`, `*.mobileprovision`, `*.pem`, `*.key`, JSON de
  service account, keystores), CI en `permissions: contents: read`.
- Version 1.1.0+2. Validation Flutter déléguée à la CI au push
  (Flutter absent de la machine de préparation).


### D18. Enrichissements V1 concurrents FR (étape 10, 2026-12-12)

- Analyse : `docs/CONCURRENTS_FR.md`. Positionnement retenu : app
  mobile 100 % locale, sans compte, sans bot, multi-plateforme,
  brocante-first. Aucune automatisation contraire aux CGU des
  plateformes (pas de crosslisting ni de négociation automatique :
  les outils de négociation sont des calculateurs manuels).
- Cotisations : estimation = taux × prix de vente (CA), défaut
  micro-BIC vente 12,3 %, statut et taux éditables et persistés
  (shared_preferences). Libellés « indicatif, pas un conseil fiscal »
  dans le Calcul, le Bilan et les Réglages.
- DAC7 : compteurs par plateforme sur l'année civile, seuils
  30 ventes et 2 000 €, avertissement à 80 % d'un seuil.
- Prix plancher : résolution algébrique incluant frais de plateforme
  (% + fixe) et cotisations, cible en € ou en % du prix de vente ;
  prix d'achat maximum et simulateur d'offre en découlent.
- Stock dormant : âge depuis la date d'achat (pas de date de mise en
  ligne en base), paliers 30/60/90 j, baisse indicative
  −10/−15/−20 % bornée par le prix plancher à marge cible 0.
- Objectif mensuel de bénéfice persisté, projection linéaire.
  Bilan par plateforme ; pas de champ marque (pas de migration Drift
  dans cette étape), catégories conservées.
- Import CSV par collage (pas de nouvelle dépendance file_picker) :
  format documenté dans l'UI, erreurs ligne par ligne, ajout seul
  (jamais d'écrasement), plafond gratuit respecté. Export livre des
  recettes via le partage existant.
- Version 1.2.0+3. Logique pure testée dans `test/features/pro/`.

### D19. V2 terrain : photos, lots, mode brocante (étape 11, 2026-12-12)

- Photos : `image_picker` réintroduit (retiré à l'étape 8 faute
  d'usage). Compression à la sélection (maxWidth 1200, qualité 70).
  Stockage 100 % local, sans migration (`photoPath` existait) :
  mobile = copie dans le dossier documents (`photos/`), chemin en
  base, fichier nettoyé au remplacement/suppression ; web = data
  URL base64 en base Drift. Imports conditionnels
  (stub/io/web) pour ne jamais importer `dart:io` sur le web.
  Permissions iOS déclarées en français ; Android passe par le
  sélecteur photo système (aucune permission large).
- Lots : répartition du prix total au centime par la méthode des
  plus grands restes (somme exacte), égalitaire ou proportionnelle
  au prix de vente visé (repli égalitaire sans prix visé). Sans
  migration Drift (pas de codegen dans cette étape) :
  l'appartenance au lot est codée dans `lieuAchat` sous la forme
  « Lot : <nom> — <lieu> », ce qui rend les lots cherchables dans
  Stock et regroupables au Bilan. Limite assumée : renommer un lot
  = modifier le lieu de ses articles ; un vrai champ lot viendra
  avec une migration ultérieure si le besoin se confirme.
- Mode brocante : session (budget, lieu, achats) persistée en
  shared_preferences (JSON), reprise ou clôture au retour ; chaque
  achat part immédiatement dans le stock avec le lieu de session.
  Plafond gratuit vérifié à chaque ajout, session conservée si
  blocage. Aucune automatisation contraire aux CGU des plateformes.
- Version 1.3.0+4. Logique pure testée dans `test/features/v2/`.

### D20. V3 pilotage : dashboard animé, abonnement, compte local (étape 12, 2026-12-12)

- Valeur ajoutée d'après la vérification concurrents du 12/12/2026
  (Suivi Vinted : objectif recalculé + jauge, stats par
  catégorie/marque ; Vestock : dashboard filtrable, projection,
  rotation/capital ; Margeo : exports CSV/JSON, hors ligne ;
  Revendly : CRM + automatisation). Retenu en 100 % local :
  insights par règles transparentes (pas d'IA externe, pas d'envoi
  de données), score de santé du stock 0-100 expliqué
  (rotation/dormance/rentabilité), rapport mensuel texte,
  sauvegarde/restauration JSON appartenant à l'utilisateur.
  Exclus : bot/crosslisting (CGU), import e-mail automatique
  (backend + données personnelles), compte en ligne imposé.
- Dashboard animé en animations implicites uniquement
  (TweenAnimationBuilder) : aucun contrôleur à disposer, aucun
  rebuild en boucle, état final direct si
  `MediaQuery.disableAnimations`. Textes et clés de test inchangés,
  les compteurs aboutissent aux mêmes valeurs formatées FR.
- Abonnement : interface `ServiceAbonnement` inchangée pour les
  écrans existants, méthode `details()` à implémentation par défaut
  (null) pour exposer plan/dates/essai quand le fournisseur les
  connaît ; le faux fournisseur persiste produit et dates.
  Annulation uniquement via les liens officiels des stores.
- Mon compte = profil local (nom de boutique en
  shared_preferences), jamais un compte en ligne. Sauvegarde JSON
  versionnée (v1), validation stricte (vente orpheline et doublons
  rejetés), restauration transactionnelle après confirmation
  explicite, effacement en double confirmation. Les photos en
  chemin local mobile ne sont restaurables que sur le même appareil
  (limite documentée ; les data URL web voyagent dans le JSON).
- Version 1.4.0+5. Logique pure testée dans `test/features/v3/`.


### D21. V4 : badges plateformes, notifications locales, pub maison (étape 13)

- Plateformes : catalogue pré-inséré de 12 plateformes connues avec
  badges ORIGINAUX (couleur + initiales + icône Material). Aucun logo
  officiel n'est reproduit (marques des plateformes, risque stores) ;
  la mention « application indépendante, non affiliée » est conservée.
  Le nom reste la clé en base Drift (articles, ventes, profils de
  frais) ; les métadonnées visuelles et l'activation vivent en
  SharedPreferences JSON (`plateformes_v1`), fusionnées au catalogue
  à chaque lecture pour que les nouveautés d'une mise à jour
  apparaissent sans écraser les choix utilisateur. Renommage réservé
  aux plateformes personnalisées (compatibilité des données).
- Notifications : centre in-app d'abord, génération 100 % locale
  (dormants, objectif, DAC7, bilan hebdo), déduplication par clé de
  période, lues/réglages persistés. Les notifications système
  (flutter_local_notifications) sont derrière l'abstraction
  `ServiceNotificationsSysteme` : à brancher à la publication stores
  avec demande de permission en contexte et repli web, plutôt
  qu'ajouter un plugin natif non testable ici.
- Publicité : bannière maison (promotion Premium) en version
  gratuite, onglets uniquement, fermable pour la session, supprimée
  immédiatement par Premium. Aucun SDK pub pour le moment : widget
  isolé prêt pour AdMob, identifiants futurs en `.env` local jamais
  commité (voir MANUAL_STEPS). Aucun prix codé dans la bannière.
- Démarrage : splash animé ~1,2 s (paramétrable, animations finies
  pour pumpAndSettle, disableAnimations respecté) + fond natif forêt
  Android/iOS. Version 1.5.0+6, logique pure testée
  (`test/features/v4/`).

### D22. V5 « vendre plus vite » : onboarding, filtres, repost sans migration, stats (étape 14, 2026-12-12)

- Onboarding : 3 écrans à la première ouverture seulement, flag
  SharedPreferences `onboarding_vu_v1`. Si le stockage est absent ou
  illisible (tests widget sans prefs), la présentation ne s'affiche
  pas : aucun écran existant ne doit être bloqué par le premier
  lancement. Relecture possible via Réglages (« Revoir la
  présentation », route `/presentation`) sans toucher au flag.
- Repost sans migration Drift : les dates de repost vivent en
  SharedPreferences JSON (`reposts_v1`, id -> date ISO, lecture
  tolérante), comme les métadonnées plateformes (D21). La dormance
  se calcule depuis max(date d'achat, dernier repost) dans le stock,
  le bilan, les insights, le score de santé et les notifications.
  Limite assumée : les dates de repost ne voyagent pas dans la
  sauvegarde JSON V3 (donnée d'alerte, pas donnée métier) ; une
  colonne Drift pourra les reprendre si le besoin se confirme.
- Filtres/tris stock : recherche et statut restent côté base
  (observerArticles) ; catégorie, plateforme, dormants et les tris
  marge potentielle/ancienneté sont appliqués en logique pure
  (`filtrerTrierArticles`) sur la liste affichée, pour ne pas
  perturber les autres consommateurs des providers (bilan, plafond).
- Statistiques avancées : calculs purs sur tout l'historique
  (rotation = vendus/total, tops par bénéfice, meilleur mois),
  section dédiée au bilan sans retirer les sections existantes.
  Version 1.6.0+7, logique pure testée (`test/features/v5/`).

### D23. V6 « annonces qui vendent » : annonce locale, multi-photos sans migration, codes, envoi indicatif (étape 15, 2026-12-12)

- Générateur d'annonce 100 % local et déterministe
  (`generateur_annonce.dart`) : titre borné par plateforme (table de
  longueurs indicatives, repli 80), description selon l'état choisi
  par l'utilisateur avec formulations honnêtes (aucune promesse
  mensongère, aucun « comme neuf » automatique), hashtags sans
  accents dédupliqués, tons simple/vendeur/premium qui changent la
  formulation, jamais les faits. Copier/partager seulement :
  StockFripe ne publie rien à la place de l'utilisateur (pas de bot,
  pas de crosslisting, cohérent D21).
- Multi-photos sans migration Drift : `photoPath` contient une liste
  JSON de chemins (mobile) ou data URLs (web) quand il y a 2 à 4
  photos, et reste en valeur brute pour 0/1 photo. L'ancien format,
  la sauvegarde JSON V3 et la restauration restent donc lisibles
  sans conversion ; la première photo est la couverture. Limite
  assumée : sur le web, 4 data URLs alourdissent la base du
  navigateur et la sauvegarde JSON (photos compressées à la
  sélection, 1200 px / qualité 70) ; sur mobile, les chemins ne sont
  restaurables que sur le même appareil (déjà le cas en V3).
- Codes inventaire dérivés de l'id (`SF-0001`) : aucune donnée à
  stocker ni à migrer, recherche par code appliquée en Dart sur le
  flux d'articles (nom/catégorie/lieu insensibles à la casse + code
  complet/partiel), étiquettes texte prêtes à imprimer.
- Calculateur d'envoi : grille tarifaire FR en constantes
  documentées (`calcul_envoi.dart`, ordres de grandeur fin 2026),
  mention « tarifs indicatifs à vérifier » affichée dans l'UI.
  Aucun appel réseau : les tarifs réels changent et dépendent des
  options ; l'estimation sert à remplir les frais d'envoi du calcul,
  pas à promettre un prix d'expédition. Version 1.7.0+8, logique
  pure testée (`test/features/v6/`).

### D24. V7 « pilote ton business » : calendrier, prévision, défis, nuances de bleu (étape 16, 2026-12-12)

- Calendrier des ventes en logique pure (`calendrier_ventes.dart`) :
  regroupement par jour/mois, grille commençant le lundi, meilleur
  jour déterministe (égalité = jour le plus tôt), navigation bornée
  au mois courant (pas de futur dans un calendrier de ventes
  réalisées).
- Prévision de trésorerie indicative (`prevision_tresorerie.dart`) :
  prix visés, repli documenté à 1,4 × prix d'achat sans prix visé,
  bénéfice attendu après frais de plateforme (profils utilisateur),
  envoi, autres frais et cotisations selon les réglages ; rythme
  calculé sur 28 jours, écoulement inconnu (null) sans vente
  récente plutôt qu'un chiffre inventé. Mention « estimation
  indicative » affichée dans l'UI.
- Défis hebdomadaires sans stockage (`defis_hebdo.dart`) : sélection
  déterministe par rotation selon le numéro de semaine ISO, cibles
  adaptées au rythme des 4 dernières semaines, progression dérivée
  des données de la semaine (lundi-dimanche) — impossible à cocher
  à la main. Le défi dormants n'est proposé que s'il existe des
  dormants, et sa progression compte les reposts réels de la
  semaine.
- Couleur d'accent : 4 nuances de bleu (`couleur_accent.dart`)
  appliquées via `AppTheme.clair/sombre(nuance)` au primaire et aux
  pastilles (navigation, chips) sans refactor des tokens statiques,
  qui restent la base (dégradés héros, logo). Chaque nuance est
  testée en contraste WCAG ≥ 4,5 (primaire/encre et icône/pastille,
  clair et sombre) ; lecture persistée tolérante, défaut bleu
  royal = identité historique. Version 1.8.0+9, logique pure testée
  (`test/features/v7/`).

### D25. V8 « pro et confiance » : reçu, journal, sauvegarde protégée, anti-doublon (étape 17, 2026-12-12)

- Reçu de vente honnête (`recu_vente.dart`) : ce n'est pas une
  facture — mention « Vente entre particuliers — TVA non
  applicable », aucun SIRET ni TVA inventés, prix d'achat et marge
  absents du document acheteur. Numéro dérivé `REC-AAAAMMJJ-id`
  (stable, unique, sans compteur stocké), texte copiable/partageable
  formaté en logique pure.
- Journal d'activité sans table nouvelle (`journal_activite.dart`) :
  événements recalculés depuis articles (`creeLe`), ventes,
  reposts persistés et lots (regroupés par nom de lot + jour de
  création via la convention `lieuAchat` existante). Tri
  déterministe, regroupement par jour avec libellés relatifs.
  Limite assumée : pas d'historique des modifications/baisses de
  prix (non historisées), seuls les événements dérivables existent.
- Sauvegarde protégée (`sauvegarde_auto.dart` +
  `sauvegarde_auto_provider.dart`) : copie automatique locale du
  JSON V3 en SharedPreferences, régénérée au plus 1 fois par jour
  à l'ouverture et seulement si des données existent (jamais
  d'écrasement par un état vide) ; restauration en 1 tap avec la
  même validation stricte et confirmation que la V3 ; rappel
  d'export manuel après 7 jours (bandeau dismissible 7 jours +
  notification in-app réglable « Rappel de sauvegarde »).
  L'effacement total supprime aussi la copie automatique et les
  dates associées. La copie auto reste sur l'appareil : elle ne
  remplace pas l'export hors appareil, d'où le rappel.
- Anti-doublon prudent (`anti_doublon.dart`) : normalisation
  casse/accents/ponctuation, similarité max(édition, mots),
  alerte si similarité ≥ 0,85 et (≥ 0,95 ou prix d'achat proche
  ≤ 20 % / 2 €), articles vendus ignorés, jamais bloquant.
  Version 1.9.0+10, logique pure testée (`test/features/v8/`).

### D26. Design pro v2.0 : identité bleue élevée, composants signature, captures reproductibles (étape 18, 2026-12-12)

- La famille de couleur bleue choisie par l'utilisateur est conservée
  et élevée : dégradé signature nuit → royal → indigo, halo cyan,
  doré réservé Premium, surfaces teintées bleu nuit. Aucune police
  externe payante : Roboto système explicite, chiffres tabulaires
  pour les montants.
- Les états vides illustrés et squelettes sont dessinés en widgets /
  CustomPaint (aucune image externe, aucun package ajouté), avec
  respect de `disableAnimations` et cibles tactiles ≥ 48 dp.
- Captures : harnais golden dédié, ignoré sans
  `--dart-define=CAPTURES=true` pour ne pas rendre la CI sensible
  aux polices de la machine ; anciennes captures conservées dans
  `docs/screenshots/avant/` pour l'avant/après.

### D27. V9 rentabilité réelle : dépenses en table Drift, sources par lieu, prix psychologiques (étape 19, 2026-12-12)

- Dépenses annexes stockées en table Drift `Depenses` plutôt
  qu'en SharedPreferences : données métier requêtables, migration
  additive schemaVersion 1 → 2 (`createTable` uniquement, aucune
  donnée existante touchée, testée avec une base v1 réelle).
  Effacement total et restauration couvrent la table.
- Sauvegarde JSON : clé `depenses` ajoutée sans changer la
  version du format ; les anciennes sauvegardes (sans la clé)
  restent lisibles avec une liste vide, les nouvelles restaurent
  les dépenses. Identifiants en double rejetés comme les articles.
- Bénéfice net réel = bénéfice des ventes du mois − dépenses du
  mois, affiché à côté des indicateurs existants sans les
  modifier ; rapport mensuel et livre des recettes enrichis
  seulement quand des dépenses existent (formats inchangés sinon).
- Sources : regroupement par `lieuAchat` ; un lot avec lieu est
  rattaché à son lieu, un lot sans lieu garde son libellé
  « Lot : nom », lieu vide = « Sans lieu précisé ». Tri par
  bénéfice réalisé décroissant.
- Prix psychologiques : pas selon la magnitude (1/5/10/50/100 €),
  suggestions arrondi − 0,01 / arrondi / palier suivant − 0,01,
  strictement positives, marge recalculée avec les mêmes frais.
  Aucun tarif de plateforme n'est présenté comme officiel.

### D28. V10 confiance & aide : légal intégré, FAQ, taille de texte, bilan annuel (étape 20, 2026-12-12)

- Pages légales intégrées à l'application (routes `/cgu` et
  `/confidentialite`, contenu structuré en données testables)
  plutôt que liens externes : lisibles hors ligne, date de mise à
  jour affichée. Textes honnêtes (local, aucun compte, aucune
  collecte, tarifs indicatifs, non-affiliation) à faire relire
  avant publication stores ; les URL hébergées restent définies
  pour les fiches stores.
- Aide : FAQ en données pures, filtrage insensible aux accents
  (tous les mots doivent correspondre). Support par mailto
  pré-rempli (version incluse), repli copie presse-papiers ;
  adresse `support@stockfripe.app` en constante marquée
  « à personnaliser », aucune adresse personnelle codée.
- Taille du texte : 4 réglages persistés appliqués via un
  TextScaler borné (facteur final 0,8–1,6) multipliant le réglage
  système, pour ne casser aucune mise en page clé.
- Bilan annuel : agrégations par année civile sur les données
  réelles (ventes + dépenses), meilleur mois parmi les mois avec
  ventes, égalités départagées par nom (déterministe), texte
  partageable. Aucun tarif de plateforme présenté comme officiel.

## 2026-12-12 — Étape 21 (V11 « Terrain »)

### D29. Inventaire, recherche globale et historique des prix sans migration

- Mode inventaire : session de comptage persistée en
  SharedPreferences (ids cochés, début, terminée), lecture
  tolérante. Aucune écriture dans le stock : l'inventaire constate
  les écarts, il ne corrige rien tout seul.
- Recherche globale : logique pure sur les données déjà observées
  (articles, ventes, dépenses, plateformes, FAQ), normalisation
  accents/casse réutilisée de l'aide, requêtes récentes locales
  plafonnées à 5. Aucun index ni envoi réseau.
- Historique des prix visés : JSON SharedPreferences par article
  (plafond 30 entrées), sources création / formulaire / baisse
  stock dormant. Les prix psychologiques du Calcul rapide ne sont
  pas historisés : ils ne sont rattachés à aucun article tant que
  l'article n'est pas créé (le prix de création, lui, l'est).
  Aucune migration Drift pour ces données d'appoint locales ;
  elles ne sont pas incluses dans la sauvegarde JSON (comme les
  dates de repost), à reconsidérer si l'usage le demande.
- Actions rapides sur l'écran Calcul plutôt que dashboard : c'est
  l'écran d'accueil et le point de départ terrain ; le plafond
  gratuit réutilise le gating existant.

## 2026-12-12 — Étape 22 (V12 « Intelligence prix »)

### D30. Estimation locale honnête, comparateur, objectif annuel, QR

- Estimation de prix : uniquement l'historique de l'utilisateur.
  Groupe « nom proche » (similarité ≥ 0,55, réutilise la
  normalisation anti-doublon) prioritaire, sinon même catégorie
  normalisée hors « Divers » (trop large). Médiane plutôt que
  moyenne (robuste aux ventes extrêmes), fourchette en quartiles
  dès 4 comparables sinon min–max. Seuil de 2 comparables :
  en dessous, aucun chiffre n'est affiché, juste le constat.
  Aucun tarif ni prix de marché externe présenté comme officiel.
- Comparateur de périodes : mois courant vs précédent (janvier
  regarde décembre) et année en cours — partielle, libellé
  explicite — vs année précédente. Pourcentage null quand la
  référence est à zéro et la valeur non nulle (« nouveau »),
  jamais d'infini ni de division masquée.
- Objectif annuel : bénéfice net réel (ventes − dépenses) de
  l'année courante, persisté en SharedPreferences comme
  l'objectif mensuel, 0 = désactivé. Rythme nécessaire calculé
  sur les mois restants mois courant inclus.
- Étiquettes QR : package libre `qr_flutter` (pur affichage,
  compatible web/mobile, aucun `dart:io`), contenu texte simple
  (code, nom, prix) sans lien externe ni donnée personnelle,
  fond blanc avec marge pour la lisibilité scanner.

### D31. Import ventes, carte bilan, journal article, rapport PDF (2026-12-12)

- Import CSV de ventes : même esprit que l'import d'articles
  (collage, rien d'écrasé), mais avec aperçu et confirmation
  explicite avant création, car une vente importée fausse le
  bilan si elle est en double. Doublon = nom normalisé + jour +
  prix au centime, détecté contre la base et dans le fichier ;
  les lignes écartées sont listées avec leur raison. Prix
  d'achat absent = 0 (marge alors indicative, visible dans
  l'aperçu), date absente = aujourd'hui.
- Carte bilan : image rendue localement (RepaintBoundary,
  pixelRatio 3) partagée en PNG via share_plus, repli texte si
  échec/web. Contenu limité aux agrégats du mois choisis (CA,
  net réel, ventes, meilleure plateforme, objectif) : aucun nom
  d'article, lieu ou prix unitaire.
- Journal article : SharedPreferences JSON borné (50 événements
  par article), sans migration Drift, alimenté par les flux
  existants (formulaire, repost, vente, import CSV). Les prix
  visés restent dans l'historique V11 et sont fusionnés à
  l'affichage pour éviter toute double source. Journal et
  historique ne sont pas inclus dans la sauvegarde JSON (comme
  les dates de repost).
- Rapport PDF : package libre `pdf` (compatible web/mobile,
  aucun `dart:io`), génération 100 % locale, partage fichier
  avec repli texte. DAC7 présenté comme indicatif avec mention
  explicite, jamais comme un conseil fiscal officiel.

### D32. Sauvegarde complète v2, boutiques, plan de baisses, export stock (2026-12-12)

- Sauvegarde v2 : l'état local SharedPreferences (reposts,
  historique des prix, journal, inventaire, recherches récentes,
  plateformes, notifications, boutiques) voyage dans le JSON sous
  `etatLocal`, en liste blanche stricte de clés — un fichier
  restauré ne peut écrire que ces clés, jamais de prefs
  arbitraires. Les sauvegardes v1 restent lisibles (état local
  absent = état actuel conservé, sauf le nom de boutique qui
  réamorce la boutique principale). Validation tout-ou-rien
  inchangée : un type inattendu rejette toute la sauvegarde.
  Les défis hebdomadaires sont déterministes (aucun état à
  sauvegarder). La sauvegarde automatique locale écrit le v2.
- Boutiques : profils locaux SharedPreferences sans migration
  Drift, migration douce depuis le nom unique historique qui
  reste synchronisé avec la boutique active (reçu, carte bilan,
  rapport PDF inchangés). Les articles ne sont pas rattachés à
  une boutique : c'est une identité d'affichage, pas un
  cloisonnement des données.
- Plan de baisses : réutilise les paliers dormants existants,
  écarte les articles baissés il y a moins de 14 jours (d'après
  l'historique des prix V11) pour laisser le nouveau prix faire
  ses preuves ; application en lot après confirmation, chaque
  baisse alimente historique et journal comme la baisse unitaire.
- Export stock CSV : sept premières colonnes alignées sur
  l'import d'articles existant pour un aller-retour sans
  conversion ; statut, code et vente en colonnes informatives
  ignorées à la réimportation (un vendu réimporté repart actif,
  photos exclues du CSV).

### D33. Caisse brocante, articles par boutique, rappels de repost (2026-12-12)

- Caisse : panier en mémoire d'écran seulement (pas de panier
  persisté : une vente directe se conclut sur place, annuler ne
  laisse aucune trace). Quantité 1 par article (pièce unique,
  dédup à l'ajout, article vendu refusé). La remise globale est
  répartie au prorata du prix négocié par la méthode des plus
  grands restes, pour que chaque vente enregistrée porte son prix
  final réel et que la somme vaille exactement le total encaissé
  au centime (marges et bilans restent justes). Ventes enregistrées
  en « Autre / en main propre », frais 0. Le reçu global ne montre
  ni prix d'achat ni marge, comme le reçu unitaire V8. Pas de
  terminal de paiement : « Carte » note le mode, l'encaissement
  réel reste hors app.
- Articles par boutique : mapping SharedPreferences
  articleId -> boutiqueId plutôt qu'une colonne Drift — pas de
  migration, rétrocompatible, et le rattachement reste une
  organisation d'affichage/filtrage, pas un cloisonnement comptable
  (dépenses et objectifs restent globaux). Défaut boutique active
  à la création ; les articles existants restent « Sans boutique »
  tant qu'on ne les rattache pas via le formulaire. Boutique
  supprimée : ses articles retombent en « Sans boutique », jamais
  d'orphelin bloquant. Mapping et rappels ajoutés à la liste
  blanche de la sauvegarde complète v2 (format inchangé).
- Rappels de repost : un seul rappel par article (replanifier
  remplace), échéance au jour près (pas d'heure : un repost se fait
  dans la journée). Notification in-app à l'échéance via un nouveau
  type réglable, comme les autres alertes locales ; pas de
  notification système (toujours en attente des stores). « Fait »
  réutilise exactement le flux « marquer reposté » existant
  (date de repost + journal) puis efface le rappel.

### D34. Clients & fournisseurs, sélection en lot, dépenses par boutique (2026-12-12)

- Carnet de contacts 100 % local (acheteurs et fournisseurs, note et
  coordonnées libres saisies par l'utilisateur, jamais envoyées) en
  SharedPreferences JSON, sans migration Drift. Liaisons par
  mappings articleId -> contactId : acheteur depuis le reçu de
  vente ou la caisse (vente unique par article, donc une seule clé
  suffit), fournisseur depuis le formulaire article (journal
  alimenté au changement). La liaison acheteur est interne : elle
  n'apparaît ni sur le reçu copié/partagé ni sur le reçu global de
  caisse, formats testés inchangés.
- Statistiques par contact : acheteur = ventes liées, CA, bénéfice ;
  fournisseur = articles, capital investi, en stock. Sans liaison
  explicite, un article est rapproché du fournisseur dont le nom
  normalisé (3 caractères minimum) apparaît dans le lieu d'achat
  normalisé, ou l'inverse ; la liaison explicite gagne toujours et
  un article n'est compté que pour un seul fournisseur. Contact
  supprimé : liaisons orphelines ignorées partout, jamais
  bloquantes.
- Sélection multiple du stock : mode dédié (case à cocher, tap =
  cocher), actions restreintes aux articles visibles (une sélection
  ne doit jamais agir sur un article masqué par un filtre).
  Rattachement boutique en lot et repost en lot passent par les
  notifiers existants avec un seul enregistrement ; les vendus sont
  écartés du repost en lot, rappels effacés et journal alimenté
  comme le repost unitaire.
- Dépenses par boutique : mapping SharedPreferences
  depenseId -> boutiqueId, même choix que les articles (V15) — pas
  de migration, défaut boutique active à la création, filtre sur
  l'écran Dépenses (total du mois et catégories suivent le filtre),
  total des dépenses et bénéfice net après dépenses dans les stats
  par boutique de Mon compte. Carnet, liaisons et mapping dépenses
  ajoutés à la liste blanche de la sauvegarde complète v2 (format
  inchangé, anciennes sauvegardes toujours restaurables).

### D35. Promotions & objectifs, accents étendus (2026-12-12)

- Campagnes soldes : remise en % sur une sélection d'articles
  actifs, fenêtre de dates au jour près (bornes incluses),
  SharedPreferences JSON sans migration Drift. Choix central : le
  prix promo est calculé à l'affichage (cartes stock, annonce
  générée, prix pré-rempli de « Marquer vendu »), le prix visé
  n'est jamais modifié — la fin de campagne retire donc le badge
  automatiquement, sans tâche de nettoyage ni risque d'écraser un
  prix. Chevauchements : un article peut être dans plusieurs
  campagnes, une seule s'applique, la plus récemment créée parmi
  les actives (« dernière gagne », documenté dans l'écran).
  Remise bornée 1–90 %. L'annonce promo est honnête : prix promo,
  pourcentage, date de fin et prix d'origine affichés, hashtag
  #soldes ; hors campagne, le texte généré est inchangé.
- Objectifs par boutique : mapping SharedPreferences
  boutiqueId -> objectif mensuel €, progression sur la marge
  réelle des ventes du mois courant des articles rattachés.
  Organisation/motivation, pas un cloisonnement comptable :
  objectif mensuel global et bénéfice net réel inchangés ;
  « Sans boutique » n'a pas d'objectif.
- Accents : passage de 4 à 8 nuances, toujours famille bleue
  (turquoise bleu-vert, azur, pervenche, violet bleuté), chaque
  nuance vérifiée AA ≥ 4,5 par le test de contraste existant
  (primaire/encre et icône/pastille, clair et sombre). Les noms
  persistés historiques sont inchangés : aucune migration.
- Finitions : « Tout cocher » bascule sur les seuls articles
  visibles (même règle que les actions en lot V16) ; acheteur
  optionnel dès le dialogue « Marquer vendu », liaison interne
  comme depuis le reçu (jamais sur le reçu partagé). Campagnes
  et objectifs ajoutés à la liste blanche de la sauvegarde
  complète v2 (format inchangé, anciennes sauvegardes toujours
  restaurables) et nettoyés par l'effacement total.

### D36. Version 3.0 — trophées, nouveautés, soldes complètes (2026-12-12)

- Cap majeur 3.0.0+21 après les V9 à V17 : les accomplissements
  célèbrent les jalons réels de l'utilisateur. Les trophées sont
  calculés à la volée depuis les données locales (articles, ventes,
  campagnes, session brocante, inventaire) et jamais stockés :
  aucun faux déblocage, et une restauration de sauvegarde recalcule
  les badges fidèlement. Seuils : ventes 1/10/50/100, bénéfice
  cumulé 100/500/1 000 € (marge réelle, borné à 0 si négatif),
  premier lot (lieu « Lot : … »), première brocante (lieu
  brocante/vide-grenier ou session brocante avec achats), objectif
  mensuel atteint sur un mois calendaire donné (pas en cumul),
  30 jours d'activité distincts (ajouts + ventes), première
  campagne soldes créée, inventaire terminé sans écart (tous les
  articles actifs actuels trouvés — si le stock change ensuite, le
  badge suit les données, choix assumé et documenté). Prochain
  trophée = non débloqué à la progression la plus haute.
- Nouveautés in-app : contenu en données (2.0 à 3.0, résumé FR),
  badge discret sur les tuiles Réglages/Mon compte tant que la
  version actuelle n'a pas été consultée (clé
  `nouveautes_vue_version`), jamais bloquant ni modal ; une
  nouvelle installation voit donc le badge une fois, ce qui sert de
  découverte des fonctions récentes.
- Soldes complètes : nouveau type de notification réglable
  « Campagnes soldes » — début pendant la première semaine de la
  campagne active, fin proche les 3 derniers jours, terminée
  pendant la semaine suivante ; clés dédupliquées par campagne
  (et par date de fin), comme les autres types. En caisse, la
  ligne de panier d'un article en campagne active démarre au prix
  promo (badge « Soldes -X % »), le prix négocié reste librement
  modifiable et le prix visé n'est toujours jamais écrasé. Le plan
  de baisses exclut les articles en campagne active pour éviter
  une double remise ; ils reviennent automatiquement dans le plan
  après la fin de campagne.
- Export contacts CSV (nom, type, coordonnées, note ; séparateur
  « ; », valeurs protégées) partagé uniquement sur action explicite
  de l'utilisateur. Récap hebdo partageable depuis Mes trophées :
  agrégats des 7 derniers jours + trophées débloqués, aucun détail
  sensible.

## Nouveau nom : Margeo (logo « M + flèche de marge »)

- **Ce qui change** : le nom affiché partout (écrans, textes d'aide,
  partages, PDF, exports, étiquette Android, nom iOS, titre web,
  fiche des stores) et le logo (un « M » dont la dernière jambe devient une
  flèche de marge qui monte). Le master est `assets/icon/app_icon.svg` ; les
  PNG Android, iOS et web sont rendus depuis ce fichier.
- **Ce qui ne change PAS (volontairement)** : le nom du paquet Dart
  (`stockfripe`) et des classes (`StockFripeApp`…), l'identifiant d'application
  (`fr.stockfripe.stockfripe`), le nom du fichier de base de données, les codes
  articles `SF-0001` et l'adresse de support `support@stockfripe.app`.
  Les renommer casserait les données existantes ou demande des comptes
  (domaine, boîte mail) qui n'existent pas encore.
- **Compatibilité** : les sauvegardes créées sous l'ancien nom (« application »
  = `StockFripe`) se restaurent toujours ; les nouvelles portent `Margeo`.
- **Avant publication** : vérifier la disponibilité du nom (stores, INPI/EUIPO),
  choisir l'identifiant d'application définitif (non modifiable après la
  première publication), créer le domaine et l'adresse de support.

## Réglages réorganisés en hub (refonte pro)

- **Problème** : Réglages était une liste plate de ~20 blocs (frais par
  plateforme en tête, puis exports, thème, compte, abonnement, aide…), et
  « Mon compte » dupliquait une partie des mêmes entrées.
- **Nouvelle organisation** : une carte profil (→ Mon compte), une carte
  abonnement (statut + gestion), puis des groupes : Personnalisation,
  Ma boutique, Données et administration, Aide et informations.
- **Pages de section** (sous `/reglages/…`, barre de navigation conservée,
  retour vers le hub) : Frais par plateforme, Cotisations et objectifs,
  Données et administration, Apparence (avec aperçu en direct).
- **Pas de connexion / compte en ligne** : l'application fonctionne sans
  serveur (données sur l'appareil). Un vrai login demande un service
  d'authentification et de synchronisation ; il n'est pas simulé.
