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

- [ ] Création du dépôt public par Yassir (voir ci-dessous).
- [ ] Ajout de la clé de déploiement par Yassir, puis premier push.
- [ ] Activation de GitHub Pages par Yassir, puis vérification du site en ligne.
- [ ] Validation de l'étape 1 par Yassir.

## Blocages

1. **Publication GitHub** : la création du dépôt et l'ajout de la clé de
   déploiement sont des actions manuelles de Yassir (détail dans
   [MANUAL_STEPS.md](MANUAL_STEPS.md), section GitHub). Aucun secret dans
   le dépôt ni dans les conversations.

## Prochaine étape

Étape 2 : écran « Calcul rapide » (formulaire + résultats instantanés) et
tests unitaires des formules de marge. **Démarrage uniquement après
validation explicite de l'étape 1.**
