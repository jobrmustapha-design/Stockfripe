# StockFripe — préparation des stores (étape 7)

Textes et réponses prêts à copier dans App Store Connect et Google Play
Console. **À faire relire avant soumission** (voir MANUAL_STEPS.md).

## Textes de fiche (français)

- **Titre (30 caractères max)** : `StockFripe : Marge et Stock`
- **Sous-titre / description courte (30 / 80)** :
  `Marge et stock pour revendeurs`
- **Mots-clés App Store (100 max)** :
  `marge,stock,revente,occasion,brocante,vide-grenier,calcul,bénéfice,vendeur,fripe`

### Description longue

> StockFripe est le calculateur de marge et le suivi de stock des
> revendeurs d'occasion.
>
> EN 10 SECONDES, EN MAGASIN OU EN VIDE-GRENIER
> Saisissez prix d'achat, prix de revente visé et frais : marge nette,
> marge en % et retour sur investissement s'affichent instantanément.
>
> VOTRE STOCK, À JOUR
> Photo, catégorie, date et prix d'achat, statut (en stock, en vente,
> vendu). Recherche, filtres et tri. Ajoutez un article directement depuis
> le calcul.
>
> VOS MARGES RÉELLES
> Marquez un article vendu avec le prix et les frais réels : la marge se
> calcule automatiquement. Suivez bénéfices du mois et de l'année, chiffre
> d'affaires, meilleures catégories et délai moyen de vente sur le tableau
> de bord.
>
> VOS FRAIS, VOS DONNÉES
> Frais par plateforme entièrement personnalisables (ils changent :
> vérifiez-les). Export CSV des ventes. Mode sombre. Données stockées
> uniquement sur votre appareil, sans compte ni publicité.
>
> Gratuit jusqu'à 20 articles actifs. Premium (mensuel ou annuel, avec
> essai gratuit) lève le plafond.
>
> Application indépendante, non affiliée à Vinted, Leboncoin, Vestiaire
> Collective, eBay ou toute autre plateforme citée.

## Réponses confidentialité

### Apple — App Privacy
- **Collecte de données** : aucune donnée collectée par l'éditeur.
- **Achats** : gérés par l'App Store (pas de donnée de paiement dans
  l'app). Si RevenueCat est activé : déclarer « Purchase History »,
  non lié à l'identité, utilisé pour les fonctionnalités de l'app.
- **Suivi publicitaire** : non.

### Google Play — Data safety
- Aucune donnée partagée avec des tiers.
- Aucune donnée collectée hors de l'appareil (articles, prix et ventes
  restent en local).
- Achats intégrés via Google Play uniquement.
- Chiffrement en transit : sans objet (pas de transmission).

## URLs requises

- Politique de confidentialité :
  https://jobrmustapha-design.github.io/Stockfripe/legal/confidentialite.html
- Conditions d'utilisation :
  https://jobrmustapha-design.github.io/Stockfripe/legal/cgu.html

## Captures d'écran

Les 5 écrans en clair et sombre sont dans `docs/screenshots/`
(format 390×844). À refaire sur simulateur aux tailles exigées au moment
de la soumission (iPhone 6,9″ et 6,5″, tablette Android 10″), avec les
écrans remplis de données d'exemple.

## Checklist de publication

1. Comptes Apple Developer (99 $/an) et Google Play (25 $) — manuel.
2. Small Business Program Apple demandé — manuel.
3. Produits d'abonnement créés dans les deux consoles + compte
   RevenueCat, clés dans `.env` — manuel.
4. Pages Confidentialité/CGU relues, champs [à compléter] remplis.
5. Icône finale (adaptative Android, coins iOS) à partir de
   `assets/icon/app_icon.svg`.
6. Keystore Android généré et sauvegardé (hors dépôt) ; Play App Signing.
7. `flutter build appbundle` et `flutter build ipa`, téléversements.
8. Fiches remplies (textes ci-dessus), captures aux bonnes tailles.
9. Google Play : test fermé 12 testeurs / 14 jours si compte personnel
   récent — manuel.
10. Réponses App Privacy / Data safety recopiées.
11. Soumission en révision des deux stores.
