# StockFripe — étapes manuelles (à faire par un humain)

Tout ce que l'assistant ne peut pas faire à votre place, avec le détail
pas à pas. Les sections sont dans l'ordre où elles deviennent nécessaires.

## 1. GitHub (étape 1, tout de suite)

### 1.1 Créer le dépôt public vide

1. Ouvrir https://github.com/new (connecté au compte `jobrmustapha-design`).
2. **Repository name** : `Stockfripe` (nom réellement créé).
3. Visibilité : **Public**.
4. Ne cocher **ni** « Add a README », **ni** « Add .gitignore », **ni**
   « Choose a license » (le dépôt doit être vide pour le premier envoi).
5. Cliquer **Create repository**.

### 1.2 Ajouter la clé de déploiement (accès en écriture limité à ce dépôt)

1. Ouvrir https://github.com/jobrmustapha-design/Stockfripe/settings/keys/new
2. **Title** : `stockfripe-deploy`.
3. **Key** : coller la clé publique fournie dans la conversation WhatsApp
   (une seule ligne commençant par `ssh-ed25519`).
4. Cocher **Allow write access**.
5. Cliquer **Add key**.

Cette clé ne donne accès qu'au dépôt `stockfripe` (lecture/écriture), à
aucun autre dépôt ni réglage du compte. Révocable à tout moment dans
Settings → Deploy keys.

### 1.3 Activer GitHub Pages

1. Ouvrir https://github.com/jobrmustapha-design/Stockfripe/settings/pages
2. Sous **Build and deployment** → **Source** : choisir **GitHub Actions**.
3. C'est tout : le site se déploiera automatiquement au premier push sur
   `main`, à l'adresse https://jobrmustapha-design.github.io/Stockfripe/

## 2. Comptes développeur (étape 7, avant soumission)

### 2.1 Apple Developer Program — 99 $/an

1. Créer ou réutiliser un Apple ID sur https://appleid.apple.com.
2. S'inscrire sur https://developer.apple.com/enroll (compte individuel,
   nom légal, carte de paiement).
3. Après acceptation : demander l'adhésion au **Small Business Program**
   sur https://developer.apple.com/app-store/small-business-program/
   (commission réduite à 15 % sous 1 M$ de revenus annuels).

### 2.2 Google Play Console — 25 $ une fois

1. Ouvrir https://play.google.com/console et payer les 25 $.
2. Vérifier l'identité (compte personnel : pièce d'identité).
3. **Compte personnel récent** : Google impose un **test fermé avec au
   moins 12 testeurs pendant 14 jours** avant toute publication en
   production. Prévoir une liste de testeurs (famille, amis) et le délai.

## 3. Abonnements (étape 6)

### 3.1 Créer les produits d'abonnement

- **App Store Connect** : groupe d'abonnements, mensuel (~4,99 €) et annuel
  (~39,99 €) avec **essai gratuit**, textes en français.
- **Google Play Console** : mêmes produits (base plans + offre d'essai).

### 3.2 Créer le compte RevenueCat

1. S'inscrire sur https://app.revenuecat.com (gratuit sous 2 500 $ de
   revenus mensuels suivis).
2. Créer un projet, y lier l'app iOS (clé partagée App Store Connect) et
   l'app Android (credentials Play Console).
3. Créer les produits et l'offering par défaut ; récupérer les **clés
   publiques du SDK** et les mettre dans `.env` (voir `.env.example`) —
   jamais dans le dépôt.

## 4. Signature et soumission (étape 7)

### 4.1 Android

1. Générer un **keystore d'upload** local (`keytool`), le conserver en lieu
   sûr (sa perte bloque les mises à jour). Il ne sera **jamais** commité.
2. Activer **Play App Signing** dans la console (Google garde la clé
   finale).
3. Construire l'AAB (`flutter build appbundle`) et le téléverser.

### 4.2 iOS

1. Certificat de distribution + profil de provisionnement (via Xcode ou
   App Store Connect).
2. Construire l'IPA (`flutter build ipa`) et le téléverser via Xcode ou
   Transporter.

### 4.3 Fiches store

- Titre, sous-titre, description, mots-clés en français (rédigés à
  l'étape 7).
- Captures d'écran aux formats exigés (iPhone 6,9″/6,5″, Android…).
- Réponses **App Privacy** (Apple) et **Data safety** (Google) : données
  stockées uniquement sur l'appareil, aucun suivi publicitaire, aucune
  collecte (achats intégrés via les stores uniquement).
- URL de la politique de confidentialité et des conditions (hébergées sur
  GitHub Pages, rédigées à l'étape 7, **à faire relire par un humain**).

## 5. Relectures humaines prévues

- Politique de confidentialité et conditions d'utilisation (étape 7).
- Relecture du code par une autre IA à tout moment (dépôt public).
- Validation explicite de chaque étape avant la suivante.


## 6. Publicité AdMob et notifications système (étape 13, optionnel)

### 6.1 AdMob (remplacer la bannière maison par de vraies pubs)

1. Créer un compte sur https://admob.google.com et une application
   Android + une iOS, puis un bloc d'annonce « Bannière » par plateforme.
2. Mettre les identifiants dans le `.env` local (jamais commités) :
   `ADMOB_ANDROID_APP_ID`, `ADMOB_IOS_APP_ID`,
   `ADMOB_BANNER_ANDROID_ID`, `ADMOB_BANNER_IOS_ID` (voir
   `.env.example`).
3. Brancher `google_mobile_ads` dans le widget isolé
   `lib/features/publicite/presentation/banniere_publicite.dart` en
   gardant la logique d'affichage existante (gratuit uniquement,
   Premium = zéro pub, jamais paywall/brocante). Prévoir le
   consentement RGPD (UMP) avant toute pub personnalisée en Europe.

### 6.2 Notifications système

Le centre in-app fonctionne déjà. Pour pousser aussi sur le
téléphone : ajouter `flutter_local_notifications` + `timezone`,
implémenter `ServiceNotificationsSysteme`
(`lib/features/notifications/application/notifications_systeme.dart`),
demander la permission depuis l'écran Notifications (en contexte,
jamais au premier lancement), déclarer les permissions Android 13+
et iOS, et garder le repli centre in-app sur le web.
