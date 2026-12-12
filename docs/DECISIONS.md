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
