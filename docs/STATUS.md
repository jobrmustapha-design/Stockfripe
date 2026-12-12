# StockFripe — état d'avancement

Dernière mise à jour : 12 décembre 2026 (étape 8).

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
