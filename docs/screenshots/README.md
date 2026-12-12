# Captures d'écran

- `*.png` : captures actuelles (design pro v2.0, étape 18), écrans
  accueil (calcul), stock, formulaire article, ventes, bilan,
  réglages et paywall, en clair et en sombre, avec données de
  démonstration réalistes.
- `avant/*.png` : captures précédentes, conservées pour
  l'avant/après.

## Régénérer

```bash
flutter test test/captures_test.dart --update-goldens \
  --dart-define=CAPTURES=true
```

Le harnais (`test/captures_test.dart`) sème une base de
démonstration en mémoire, charge les polices Roboto/Noto et
MaterialIcons, puis capture chaque écran au format téléphone
(390 × 844, ratio 2). Sans le `--dart-define`, le test est ignoré :
la CI ne compare pas les goldens, sensibles aux polices de la
machine.
