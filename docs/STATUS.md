# StockFripe — état d'avancement

Dernière mise à jour : 12 décembre 2026 (étape 1).

## Étape 1 — Initialisation : EN COURS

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

Étape 2 : écran « Calcul rapide » (formulaire + résultats instantanés) et
tests unitaires des formules de marge. **Démarrage uniquement après
validation explicite de l'étape 1.**
