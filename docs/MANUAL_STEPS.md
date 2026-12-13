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

Utiliser **exactement** ces identifiants de produit (ce sont ceux du faux
fournisseur de développement, les écrans n'en dépendent pas mais les tests
et la démo oui) :

| Produit | Identifiant | Prix indicatif | Essai |
|---|---|---|---|
| Mensuel | `premium_mensuel` | ~4,99 € | 7 jours |
| Annuel | `premium_annuel` | ~39,99 € | 7 jours |

- **App Store Connect** : un groupe d'abonnements « StockFripe Premium »
  contenant les deux produits, avec offre d'essai gratuit de 7 jours,
  textes en français.
- **Google Play Console** : deux abonnements (`premium_mensuel`,
  `premium_annuel`), chacun avec un *base plan* et une offre d'essai gratuit
  de 7 jours.

### 3.2 Créer le compte RevenueCat et brancher l'app

1. S'inscrire sur https://app.revenuecat.com (gratuit sous 2 500 $ de
   revenus mensuels suivis).
2. Créer un projet, y lier l'app iOS (clé partagée App Store Connect) et
   l'app Android (identifiants de service Play Console).
3. **Entitlement** : créer un droit nommé exactement `premium` et lui
   rattacher les deux produits.
4. **Offering** : créer l'offering `default` (à marquer *Current*) avec deux
   packages : **Monthly** → `premium_mensuel` et **Annual** → `premium_annuel`.
5. Copier les deux **clés publiques du SDK** (`goog_…` pour Android,
   `appl_…` pour iOS). Ce sont des clés *publiques*, faites pour être
   embarquées dans l'app ; ne jamais utiliser la clé secrète.
6. Les passer **à la compilation** (rien n'est commité) :

   ```bash
   flutter build appbundle --dart-define=REVENUECAT_API_KEY_ANDROID=goog_xxx
   flutter build ipa       --dart-define=REVENUECAT_API_KEY_IOS=appl_xxx
   ```

7. Dans Xcode, ajouter la capacité **In-App Purchase** à la cible Runner.
8. Tester en *sandbox* (testeurs App Store / testeurs de licence Google Play)
   **avant** de publier : achat, annulation de la fenêtre d'achat,
   restauration, expiration.

**Garde-fou** : une application publiée sur iOS/Android *sans* clé
RevenueCat n'affiche aucun abonnement et ne donne jamais Premium (au lieu
d'activer le faux fournisseur, qui accorde Premium sans paiement). Pour
tester un build release avec le faux fournisseur, ajouter
`--dart-define=ABONNEMENT_SIMULE=true` (jamais pour un build soumis aux
stores). La démo web et les tests gardent le faux fournisseur.

## 4. Signature et soumission (étape 7)

### 4.1 Android

1. Générer un **keystore d'upload** local, le conserver en lieu sûr (sa
   perte bloque les mises à jour). Il ne sera **jamais** commité :

   ```bash
   keytool -genkey -v -keystore ~/stockfripe-upload.jks -keyalg RSA \
     -keysize 2048 -validity 10000 -alias upload
   ```

2. Créer `android/key.properties` (ignoré par git) :

   ```properties
   storePassword=<mot de passe du keystore>
   keyPassword=<mot de passe de la clé>
   keyAlias=upload
   storeFile=/chemin/absolu/vers/stockfripe-upload.jks
   ```

   Sans ce fichier, le build release est signé avec la clé de debug (un
   avertissement s'affiche) et le Play Store le refusera.
3. Activer **Play App Signing** dans la console (Google garde la clé
   finale).
4. Construire l'AAB (voir 3.2 pour la clé RevenueCat) et le téléverser.
   Google Play exige, pour un compte personnel récent, un **test fermé**
   (12 testeurs, 14 jours) avant la production.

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
