# StockFripe — préparation des stores

Textes et réponses prêts à copier dans App Store Connect et Google Play
Console. Fiche validée par Mustapha le 12 décembre 2026, alignée sur
l'état réel de l'app (3.0.0, design pro bleu nuit fusionné dans `main`).
**À faire relire avant soumission** (voir MANUAL_STEPS.md).

## Textes de fiche (français)

- **Titre (30 caractères max)** : `StockFripe : Marge et Stock`
- **Sous-titre / description courte (30 / 80)** :
  `Marge et stock pour revendeurs`
- **Mots-clés App Store (100 max)** :
  `marge,stock,revente,occasion,brocante,vide-grenier,calcul,bénéfice,vendeur,fripe,vinted`

### Description longue

> StockFripe est le calculateur de marge et le suivi de stock des
> revendeurs d'occasion : Vinted, Leboncoin, eBay, brocantes et
> vide-greniers.
>
> EN 10 SECONDES, EN MAGASIN OU EN VIDE-GRENIER
> Prix d'achat, prix de revente visé, frais : marge nette, marge en % et
> retour sur investissement s'affichent instantanément. Prix plancher,
> prix d'achat maximum et simulateur d'offre pour négocier sans perdre
> d'argent. Calculateur d'envoi indicatif selon le poids, prix
> psychologiques.
>
> VOTRE STOCK, À JOUR
> Jusqu'à 4 photos par article, catégorie, plateforme, boutique, codes
> inventaire SF-0001 et étiquettes QR. Filtres, tris, recherche globale,
> mode inventaire. Achat de lots, mode brocante et caisse brocante
> (panier, monnaie, reçu) pour vendre vite sur le terrain. Alertes stock
> dormant avec baisse de prix suggérée et repost en 1 tap, campagnes
> soldes avec prix promo.
>
> VOS MARGES RÉELLES, COTISATIONS COMPRISES
> Marge nette après cotisations micro-BIC réglables, dépenses annexes et
> bénéfice net réel, compteur DAC7 par plateforme, objectif mensuel et
> annuel, bilan par plateforme, catégorie et boutique, calendrier des
> ventes, prévision de trésorerie, défis hebdomadaires et trophées.
>
> DES ANNONCES QUI VENDENT
> Générateur d'annonce par plateforme et par ton (titre, description,
> hashtags) prêt à copier. Rien n'est publié automatiquement : vous
> gardez la main.
>
> CLIENTS, FOURNISSEURS ET PARTAGE
> Carnet de contacts avec statistiques, reçu de vente et rapport PDF
> partageables, carte bilan en image, import et export CSV, livre des
> recettes.
>
> VOS DONNÉES RESTENT CHEZ VOUS
> 100 % local, sans compte, sans bot. Sauvegarde complète et restauration
> JSON, journal d'activité, CGU et politique de confidentialité
> intégrées. Mode sombre bleu nuit.
>
> Gratuit jusqu'à 20 articles actifs (avec une bannière maison
> discrète). Premium (mensuel ou annuel, avec essai gratuit) lève le
> plafond et supprime la publicité.
>
> Application indépendante, non affiliée à Vinted, Leboncoin, Vestiaire
> Collective, eBay ou toute autre plateforme citée. Les frais de
> plateforme et tarifs d'envoi affichés sont indicatifs et
> personnalisables : vérifiez-les avant de vendre.

## Points de conformité

- Ne pas écrire « sans publicité » pour la version gratuite : bannière
  maison en gratuit, supprimée en Premium (cohérent avec le paywall
  « Sans publicité »).
- Aucun tarif de plateforme présenté comme officiel.
- Réponses App Privacy / Data safety ci-dessous valables tant que
  RevenueCat/AdMob ne sont pas branchés ; à mettre à jour si activation
  (déclarer « Purchase History » côté Apple).
- Captures : écrans design pro clair/sombre dans `docs/screenshots/`,
  à refaire aux tailles exigées (iPhone 6,9″ et 6,5″, tablette Android
  10″) au moment de la soumission, avec des données d'exemple.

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

## Checklist de publication

1. Comptes Apple Developer (99 $/an), Google Play (25 $), RevenueCat et
   AdMob — manuel (Mustapha).
2. Small Business Program Apple demandé — manuel.
3. Produits d'abonnement créés dans les deux consoles + compte
   RevenueCat, clés dans `.env` local jamais commité — manuel.
4. Pages Confidentialité/CGU relues, adresse support@stockfripe.app
   personnalisée.
5. Icône finale (adaptative Android, coins iOS) à partir de
   `assets/icon/app_icon.svg`.
6. Keystore Android généré et sauvegardé (hors dépôt) ; Play App Signing.
7. `flutter build appbundle` et `flutter build ipa`, téléversements.
8. Fiches remplies (textes ci-dessus), captures aux bonnes tailles.
9. Google Play : test fermé 12 testeurs / 14 jours si compte personnel
   récent — manuel.
10. Réponses App Privacy / Data safety recopiées.
11. Soumission en révision des deux stores.
