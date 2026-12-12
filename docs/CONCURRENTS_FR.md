# StockFripe — Analyse concurrentielle France et plan d'enrichissement

*Recherche web réalisée le 12 décembre 2026 (pages publiques des éditeurs et comparatifs datés, relevés fin 2026). Prix = prix publics affichés à cette date, susceptibles d'évoluer. « Vérifié » = lu sur le site de l'éditeur ou une fiche store ; « secondaire » = comparatif tiers daté ; « incertain » = non confirmé.*

## 1) Panorama du marché français

Le marché FR des outils pour revendeurs (surtout Vinted, puis Leboncoin, eBay, Vestiaire) est **déjà encombré et segmenté en 4 familles** :

1. **Gestion/marge sans toucher au compte Vinted** (saisie manuelle, import CSV ou lecture des e-mails de vente) : Margeo, Suivi Vinted, Vestock, You-Sync. Argument central : « aucun mot de passe Vinted, aucun risque pour ton compte ». Prix d'entrée bas : gratuit limité, puis **5,99 € à 9 €/mois**.
2. **CRM + automatisation via extension Chrome / session du vendeur** (republication, relances favoris, négociation auto, annonces IA) : Revendly, Flypr, Flogit, V-Storm, Revyde, FillSell, Vintally. Prix **7,99 € à 59,99 €/mois** selon volume/multi-boutiques. C'est là que se fait la promesse « vendre plus en travaillant moins », mais avec un **risque CGU** assumé par l'utilisateur (voir §4).
3. **Logiciels pros multi-comptes / compta** (sync ventes, factures, bordereaux, crosslisting, collaborateurs) : Vinteer (29–49 €/mois), Revendor (12,99–59,99 €). Cible : vendeurs à fort volume, souvent multi-boutiques.
4. **Substituts gratuits ou quasi gratuits** : tableurs Excel/Google Sheets et templates Notion vendus **2 € à 25 € en achat unique** (Etsy, Notion Marketplace), plus des calculateurs de marge génériques sur l'App Store (1,99–6,99 $/mois ou achat unique ~20–60 $). C'est le vrai concurrent « prix » pour un débutant.

**Contexte qui structure la demande (vérifié, sources §6) :**
- Vinted ne prend **aucune commission vendeur** (particulier et Pro) ; l'acheteur paie la protection (~5 % + 0,70 €). La marge se joue donc sur l'achat, les frais annexes (port offert, emballage, boosts) et les **cotisations** : micro-entreprise achat-revente = **12,3 % du CA** (13,3 % avec versement libératoire ; ACRE réduite). D'où la feature star du marché : **marge nette après cotisations**, que StockFripe ne calcule pas encore.
- **DAC7** : transmission au fisc dès 30 ventes ou 2 000 €/an par plateforme → les concurrents affichent un **compteur DAC7** et un suivi URSSAF/livre des recettes. C'est devenu un attendu de base en FR.
- Leboncoin pro prélève jusqu'à **14 % en Mode** (transaction sécurisée, sans abonnement) et Vestiaire ~**17 % + 3 %** : le multi-plateforme exige des profils de frais différents (StockFripe les a, mais à zéro par défaut et sans valeurs de référence datées).
- Les crosslisters internationaux (Vendoo, Crosslist, List Perfectly, Nifty : 14,99–44,99 $/mois) **ne couvrent pas correctement Vinted UE/France** (Vinted absent ou fermé aux nouveaux comptes UE selon les comparatifs fin 2026) : le crosslisting FR est occupé par les acteurs locaux (Flypr, FillSell, Vinteer), via extension.

**Lecture stratégique :** StockFripe ne peut pas gagner sur l'automatisation ni la sync (backend, extensions, risque CGU, maintenance). Sa place libre : **l'app mobile native, 100 % locale, sans compte, sans bot, multi-plateforme, pensée pour l'achat en brocante/friperie et le pilotage simple** — à condition d'ajouter les 4 attendus FR (marge après cotisations, DAC7, prix plancher, stock dormant) qui sont faisables en local.

## 2) Tableau des concurrents pertinents

| Concurrent | Plateforme / pays | Cible | Fonctionnalités clés | Prix public | Forces / faiblesses | Source |
|---|---|---|---|---|---|---|
| **Margeo** | Web/PWA installable, FR | Revendeurs Vinted/LBC/eBay, micro-entreprise | Simulateur marge nette **avant achat** (lot), stock par lots, fiscalité micro-BIC (ACRE, versement libératoire), seuils DAC7, import CSV Vinted Pro, IA prix, hors ligne | Gratuit 50 articles ; Pro **7,99 €/mois** (69 €/an) ; Business 19,99 € | + Le plus proche de StockFripe, très complet fiscalement, pas de bot. − Web (pas d'app store native mise en avant), compte requis, essai Pro carte requise | margeoapp.com (vérifié) |
| **Suivi Vinted** | Web/PWA + app Android (Google Play, nov. 2026), FR | Vendeurs Vinted | Bénéfice vente par vente, import Gmail des ventes/colis (lecture seule), objectif mensuel, liste « à reposter », compteur DAC7, top marques/catégories, IA en Pro | Essai 7 j (carte) puis **5,99 €** / Pro 12,99 € | + Prix d'entrée le plus bas des SaaS FR, app Android réelle. − Mono-Vinted, compte + Gmail, pas de gratuit permanent | suivivinted.fr (vérifié) |
| **Vestock** | Web, FR | Revendeurs Vinted réguliers | Import auto via e-mails transférés, bordereaux groupés PDF, suivi colis, marge temps réel, objectif mensuel, factures, livre des recettes | Gratuit 50 ventes/mois, 10 articles ; Pro **9 €/mois** illimité | + Gratuit généreux côté ventes, bordereaux = douleur réelle. − Stock gratuit très limité (10), web, compte | vestock.fr (vérifié) |
| **You-Sync** | Web, FR | Vendeurs Vinted | Lecture e-mails Gmail, CA/marge/stock, seuils DAC7, exports compta, « Copilote » objectif financier (Pro), outils gratuits sans compte | Gratuit 20 ventes/mois ; 12,90 € ; Pro 24,90 € | + Prudent (ne touche pas au compte), SEO outils gratuits. − Gmail uniquement, prix élevé vs Suivi Vinted | friptadium.com (secondaire, sept. 2026) |
| **Vintally** | Web + extension Chrome, UK, FR dispo | Vendeurs Vinted | Sync boutique via extension, lots et rentabilité par lot, suggestions accepter/baisser/republier (l'utilisateur agit), suivi seuil 30 ventes/2 000 €, exports CSV | **19 £/mois** ou 129 £/an, essai 7 j | + Suggestions d'action sans bot. − Cher, extension requise, compte | vintally.app (vérifié, CGV) |
| **Flypr** | Web + extension Chrome, FR | Revendeurs multi-plateformes | Stock, profit temps réel, publication 1 clic sur 6 plateformes (Vinted, LBC, eBay, Grailed, Selency, Vestiaire), agent IA messages, fiscalité FR/URSSAF, étiquettes | Gratuit 4 produits ; 6,90 € ; Pro 12,90 € ; Business 29,90 € | + Vrai multi-plateforme FR, prix agressifs. − Gratuit symbolique, extension, automatisation = risque CGU | flypr.app (vérifié) |
| **Revendly** | Web + extension Chrome, FR | Vendeurs Vinted volume | CRM stock/marges/fiscal, annonces IA photo, négociation auto avec prix plancher issu du prix d'achat, republication auto, relances favoris, envoi LBC bêta, multi-boutiques | Essai 7 j sans carte ; **9,99 / 19,99 / 34,99 / 59,99 €** | + Tout-en-un, prix plancher « marge réelle » différenciant. − Bot assumé (risque compte), Vinted-centré | revendly.app (vérifié) |
| **Vinteer** | Web + extension, FR/BE | Pros multi-comptes | Sync ventes/achats horaire, crosslisting Vinted/LBC/eBay, marge après frais/boosts/URSSAF, factures PDF, SKU/lots/bordereaux 4×6, assistant IA, cloud 24/7 en option | Essai 14 j ; **29 €** Starter ; 49 € Pro | + Le plus « pro »/compta, traction revendiquée (4 550 vendeurs, non audité). − Cher pour un débutant, complexité | vinteer.io (vérifié, chiffres éditeur) |
| **FillSell** | Apps iOS/Android + web + extension, FR | Revendeurs multi-plateformes | Annonce depuis photo (IA), publication Vinted/LBC/eBay/Beebs/Depop, stock/ventes/marge, import/export Excel, retrait auto si vendu ailleurs | Gratuit limité ; **12,99 €/mois** | + Vraies apps stores FR multi-plateforme. − Pas de module fiscal, automatisation | fillsell.app (secondaire, comparatif éditeur) |
| **Revyde / Flogit / V-Storm** | Extension + Android (Revyde), FR/intl | Vendeurs Vinted automatisation | Prix de revente conseillé avant achat, annonces IA, republication/baisses auto, négociation auto, bordereaux thermiques | Revyde ~14,99–29,99 € web ; Flogit gratuit puis 7,99/16,99/31,99 € HT ; V-Storm 15/30/59 € | + Aide à l'achat (prix max) et à la publication. − Bots, risque CGU, prix qui grimpent vite | revyde.com, flogit.app, vstorm.fr (vérifiés) |
| **Reseller Profit Tracker** (et calculateurs App Store) | iOS, international (EN) | Revendeurs occasionnels | Photo à l'achat, statuts sourcé→en vente→vendu, presets frais 14 plateformes éditables, « death pile » stock 30/60/90 j, objectif mensuel, export CSV/PDF | Gratuit 30 articles ; Premium **3,99 $/mois**, 34,99 $/an, 59,99 $ à vie | + Modèle pricing mobile de référence, stock dormant bien traité. − EN, pas de fiscalité FR, pubs en gratuit | apps.apple.com (vérifié) |
| **Templates Excel / Notion / Sheets** | Etsy, Notion Marketplace | Débutants | Stock, ventes, marge auto, dashboards, checklists hebdo (baisse de prix/repost), fournisseurs | **~2–25 € achat unique**, parfois gratuit | + Prix imbattable, personnalisable. − Manuel, fragile, pas mobile natif, formules opaques | etsy.com, notion.com (vérifiés) |
| **Vendoo / Crosslist / List Perfectly / Nifty** | Web + extension, US/UK | Crosslisting US | Publication multi-marketplaces, auto-delist, analytics, IA annonces | 14,99–44,99 $/mois | − **Vinted UE/FR mal ou non couvert** fin 2026 : hors sujet direct, mais référence pricing crosslisting | resaleiq.dev, reva.run (secondaires, nov. 2026) |

*Non retenus après vérification : « Margéo » restauration (margeo.agenia.pro, hors sujet), Stockly (logistique e-commerce, hors sujet).*

## 3) Écarts de StockFripe vs marché

**Déjà au niveau :** calcul de marge/ROI rapide, stock avec statuts/recherche/filtres/tris, ventes avec marge réelle et délai de détention, bilan (bénéfice, CA, top catégories, graphique 6 mois), profils de frais par plateforme, export CSV FR, thème clair/sombre accessible, paywall conforme. Et deux atouts rares : **100 % local sans compte** et **multi-plateforme dès le départ**.

**Écarts critiques (attendus FR absents) :**
1. **Pas de marge après cotisations** (micro-BIC 12,3 %, ACRE, versement libératoire) ni de **compteur DAC7** (30 ventes / 2 000 €) — présents chez Margeo, Suivi Vinted, Vestock, You-Sync, Vintally.
2. **Pas de prix plancher / prix de vente conseillé / prix d'achat maximum** — la décision d'achat et de négociation est le cœur de Margeo, Revendly, Revyde, des templates (« buy-below »).
3. **Pas d'alerte stock dormant** (30/60/90 jours, capital immobilisé, suggestion de baisse) — standard chez Reseller Profit Tracker, Suivi Vinted (« à reposter »), Vintally, templates.
4. **Pas d'import** (CSV/tableur, copie de données Vinted) : tout est manuel, alors que même les outils « sans bot » importent. Friction d'adoption majeure face à un tableur existant.
5. **Pas de photos d'articles** (repoussées), pas de marque/taille/état structurés mis en avant, pas de lots/packs d'achat (coût par pièce d'un lot) — Margeo/Vintally/Vinteer en font un argument.
6. **Pas d'objectif mensuel** ni de projection, pas de stats par plateforme/marque, pas de dépenses annexes (emballage, déplacements brocante, boosts) dans le bilan.
7. **Frais par défaut à zéro** sans valeurs de référence datées/sourcées : honnête, mais l'utilisateur débutant ne sait pas quoi saisir (Vinted 0 % vendeur, LBC 14 % Mode pro, Vestiaire ~20 %, eBay variable).
8. **Aucune aide à l'annonce** (titre/description générés localement, modèles de messages) — même sans IA, les templates Notion fournissent des scripts.

## 4) Backlog d'enrichissement priorisé (3 vagues)

Effort : S = ≤1 j, M = 2–5 j, L = >1 sem. (dev solo, tests inclus). Risque conformité : surtout CGU des plateformes (automatisation, scraping, multi-comptes) et fiscal (ne jamais présenter une estimation comme un conseil/déclaration).

### Vague 1 — Avant déploiement stores, sans backend ni compte (100 % local)

| # | Feature | Valeur utilisateur | Effort | Dépendances | Risque conformité |
|---|---|---|---|---|---|
| V1-1 | **Marge nette après cotisations + compteur DAC7** : profil fiscal optionnel (particulier / micro-BIC 12,3 % / ACRE / versement libératoire, taux éditables), bénéfice net après cotisations au bilan et par vente, jauge annuelle 30 ventes / 2 000 € par plateforme | Répond à la question n°1 FR « combien il me reste vraiment », parité avec Margeo/Suivi Vinted | M | Champ plateforme sur ventes (existe), réglages | Faible si libellé « estimation, pas un conseil fiscal », taux datés et éditables |
| V1-2 | **Prix plancher & prix conseillé** : dans Calcul et fiche article, prix de vente minimum pour marge cible (€ ou %), prix d'achat maximum pour un prix de revente visé, simulateur d'offre (« on me propose X € → marge nette, accepter/contrer à Y ») | Décision d'achat en brocante et négociation sans perdre d'argent ; différenciant Revendly/Revyde en version manuelle sûre | M | Formules existantes, profils de frais | Nul (calcul local, aucune action sur la plateforme) |
| V1-3 | **Stock dormant & rotation** : âge en stock, badges 30/60/90 j, capital immobilisé, liste « à relancer » avec baisse suggérée (jamais sous le prix plancher), délai moyen de vente par catégorie | Libère le cash, feature « death pile » qui justifie l'abonnement chez les concurrents mobiles | S–M | Dates d'achat/mise en vente (ajouter date de mise en ligne si absente) | Nul (rappel local, l'utilisateur agit lui-même) |
| V1-4 | **Objectif mensuel + stats par plateforme/marque** : objectif CA/bénéfice net, progression et projection fin de mois ; bilan filtrable par plateforme, top marques, panier moyen, taux de marge | Pilotage motivant, parité Vestock/Suivi Vinted | S–M | Champ marque (ajouter), agrégations Drift | Nul |
| V1-5 | **Import CSV + export enrichi** : import stock/ventes depuis un tableur (mapping colonnes, aperçu, dédoublonnage simple), export CSV stock + ventes + livre des recettes simplifié | Supprime la friction n°1 face aux templates et aux SaaS ; argument anti-verrouillage | M | file_picker/share_plus (déjà là pour export) | Faible (fichier fourni par l'utilisateur ; ne pas promettre un format Vinted officiel) |
| V1-6 | Photos d'articles (galerie/appareil, stockage local, vignettes stock/ventes) + champs marque/taille/état/emplacement | Reconnaissance visuelle du stock, prérequis étiquettes/annonces | M | image_picker (retiré, à ré-ajouter), permissions stores + textes de justification | Faible (déclarer accès photo iOS/Android) |
| V1-7 | Lots d'achat : créer un lot (prix total, nb pièces), répartir le coût par article, rentabilité du lot | Friperies/grossistes/brocante en vrac ; parité Margeo/Vintally | M | Modèle Drift (table lots, migration) | Nul |
| V1-8 | Profils de frais pré-remplis datés et sourcés (Vinted 0 % vendeur, LBC, Vestiaire, eBay indicatif), toujours éditables, avec date de vérification affichée | Démarrage immédiat sans fausse précision | S | Contenu à vérifier à chaque release | Moyen si périmé → afficher source/date, « vérifiez vos conditions » |
| V1-9 | Dépenses annexes (emballage, transport, boosts, abonnements outils) déduites du bilan | Bénéfice vraiment net | S | Table dépenses simple | Nul |
| V1-10 | Mode brocante / achat rapide : saisie express (prix, photo, verdict acheter/passer selon marge cible), liste de courses, fonctionnement hors ligne garanti | Moment d'usage différenciant, mobile-first face aux SaaS web | M | V1-2, V1-6 | Nul |
| V1-11 | Étiquettes QR / SKU imprimables (PDF local) pour boîtes de stock | Retrouver un article vendu en 5 secondes | S–M | Génération PDF/QR locale (dépendance à évaluer) | Nul |
| V1-12 | Générateur d'annonce local (modèles titre/description FR à partir des champs, copie presse-papiers) + modèles de messages | Gain de temps sans IA ni bot | S | Champs marque/taille/état | Faible (texte copié par l'utilisateur, aucune publication auto) |
| V1-13 | Sauvegarde/restauration locale (export/import fichier chiffré ou non) + rappels locaux (baisse de prix, relance, déclaration URSSAF) | Confiance « sans compte » : ne pas perdre ses données en changeant de téléphone | M | Notifications locales (permissions) | Faible |

### Vague 2 — Avec RevenueCat et les stores (monétisation et finition)

| Feature | Valeur | Effort | Dépendances | Risque |
|---|---|---|---|---|
| Abonnement réel RevenueCat (essai 7 j, mensuel/annuel, restauration), plafond gratuit relevé (voir §5) | Revenu, parité pricing mobile | M | Comptes Apple/Google/RevenueCat | Règles stores (prix, essai, résiliation) |
| Widgets écran d'accueil (objectif du mois, stock dormant), raccourcis | Rétention quotidienne | M | iOS/Android natif via Flutter | Faible |
| Scan code-barres/ISBN pour livres/jeux/électronique + recherche manuelle de prix | Saisie rapide hors mode | M | Caméra, base locale | Ne pas scraper les plateformes pour les prix |
| Import de la copie de données Vinted / CSV portefeuille (fichier fourni par l'utilisateur) | Onboarding depuis Vinted sans bot | M | Formats à documenter, tolérance aux variantes | Faible si fichier utilisateur ; ne pas se connecter au compte |
| Rapports PDF mensuels/annuels, export comptable (livre des recettes, registre des achats) | Argument pro/micro-entreprise | M | PDF local | Libellés « estimation » |
| Multi-boutiques local (profils de vente séparés, sans connexion) | Vendeurs LBC+Vinted+brocante | M | Migration Drift | Ne pas encourager le multi-comptes contraire aux CGU |
| Localisation EN (puis ES/IT, marchés Vinted) | Élargir au-delà FR | L | Traduction, frais par pays | Fiscalité par pays à ne pas généraliser |

### Vague 3 — Backend / IA (seulement si traction prouvée)

| Feature | Valeur | Effort | Dépendances | Risque |
|---|---|---|---|---|
| Compte + sync cloud chiffrée, web compagnon | Multi-appareils, parité SaaS | L | Backend, RGPD, hébergement UE, coûts | Élevé (données, sécurité, support) — casse le positionnement « sans compte » si imposé : en option |
| Import automatique des e-mails de vente (transfert Gmail, comme Vestock/You-Sync) | Supprime la saisie des ventes | L | Backend parsing e-mails, consentement | Moyen (données personnelles, délivrabilité) ; pas de mot de passe plateforme |
| IA annonce/prix depuis photo (API vision) | Parité Revendly/FillSell | L | API payante, quotas | Coût par utilisateur, qualité, mentions IA |
| Estimation de prix de marché | Aide à l'achat | L | Source de données licite | **Élevé si scraping Vinted/LBC (CGU)** : uniquement données licenciées ou déclarées par l'utilisateur |
| Crosslisting / automatisation (republication, négociation auto) | Promesse des bots | L | Extensions, maintenance permanente | **Élevé : contraire à l'esprit des CGU Vinted, risque de blocage des comptes utilisateurs — recommandé de ne pas le faire** ; c'est un argument de vente de ne pas le faire |

## 5) Positionnement différenciant recommandé et pricing

**Positionnement :** « **StockFripe, le copilote marge des revendeurs — 100 % sur ton téléphone, sans compte, sans bot, sans risque pour ton compte Vinted.** Calcule ton prix plancher en brocante, suis ton stock et ton bénéfice net après cotisations, sur Vinted, Leboncoin, Vestiaire et eBay. »

- Cible primaire : revendeur débutant à intermédiaire (5–100 ventes/mois), mobile-first, qui ne veut ni tableur ni extension Chrome ni donner accès à son compte. Les pros multi-boutiques à 29–49 €/mois ne sont pas la cible.
- Différenciateurs à mettre en avant : données locales (privacy), multi-plateforme, achat/brocante (prix max, verdict), fiscalité FR simple (cotisations + DAC7), aucun risque CGU. Ne jamais utiliser les marques des plateformes dans le nom/logo ; « compatible avec tes ventes sur… » en texte descriptif prudent.
- Faiblesse assumée à transformer en discours : saisie manuelle → « 10 secondes par article, import CSV, et tes données t'appartiennent (export libre) ».

**Pricing recommandé** (marché : SaaS FR 5,99–9,99 €/mois avec sync/automatisation ; mobile international 3,99 $/mois ; templates 2–25 € unique) :
- **Gratuit** : jusqu'à **30 articles actifs** (au lieu de 20, aligné Reseller Profit Tracker ; Margeo offre 50), calcul illimité, bilan de base, export CSV.
- **Pro : 3,99 €/mois ou 29,99 €/an** (essai 7 jours), illimité + cotisations/DAC7 détaillés, stock dormant, objectif, lots, rapports. Le prix actuel envisagé (4,99 €/39,99 €) reste défendable **si** la Vague 1 est livrée ; sans elle, il est au-dessus de Suivi Vinted (5,99 € avec import Gmail) en valeur perçue.
- Option **achat unique « à vie » ~59,99 €** (modèle Wedge/Reseller Profit Tracker) : très adapté au positionnement local sans coûts serveur — argument fort face aux abonnements SaaS.

## 6) Sources principales

- Margeo : https://margeoapp.com/en/ ; avis/prix FR : https://friptadium.com/blogs/actualites/margeo-avis-prix-calcul-marge-vinted
- Suivi Vinted : https://www.suivivinted.fr/ et https://www.suivivinted.fr/a-propos
- Vestock : https://vestock.fr/
- Revendly : https://revendly.app/
- Flypr : https://flypr.app/
- Vinteer : https://www.vinteer.io/
- Vintally : https://www.vintally.app/fr et CGV https://www.vintally.app/terms
- You-Sync (secondaire) : https://friptadium.com/blogs/actualites/you-sync-avis-prix-copilote-vinted
- FillSell vs Redrip (secondaire, éditeur) : https://fillsell.app/comparatif/fillsell-vs-redrip
- Revyde : https://www.revyde.com/ ; Flogit : https://flogit.app/fr/pricing ; V-Storm : https://www.vstorm.fr/tarifs
- Reseller Profit Tracker : https://apps.apple.com/mu/app/reseller-profit-tracker/id6806553757?l=fr-FR&platform=watch
- Templates : https://www.etsy.com/fr/market/reseller_templates ; https://www.notion.com/en-US/templates/vinted-manager-916
- Crosslisters internationaux (secondaire) : https://resaleiq.dev/compare/vendoo-vs-list-perfectly-vs-crosslist ; https://www.reva.run/site/blog/compare/vendoo-alternatives/
- Frais plateformes FR (secondaire daté) : https://vintedcrm.com/ressources/vinted-leboncoin-vestiaire-collective-comparatif-vendeur/
- Cotisations micro-entreprise (officiel) : https://bpifrance-creation.fr/encyclopedie/statut-social-fiscal-lentrepreneur/regime-social-independants/regime-micro-social

## 7) Les 5 enrichissements V1 à implémenter en premier

1. **Marge nette après cotisations + compteur DAC7** (V1-1) — l'attendu FR n°1, absent aujourd'hui.
2. **Prix plancher, prix d'achat maximum et simulateur d'offre** (V1-2) — la décision d'achat/négociation, cœur de valeur mobile.
3. **Stock dormant 30/60/90 jours + capital immobilisé + baisse suggérée bornée par le prix plancher** (V1-3) — libère le cash, justifie le Pro.
4. **Objectif mensuel + bilan par plateforme/marque** (V1-4) — pilotage et rétention, effort faible.
5. **Import CSV (stock/ventes) + export livre des recettes** (V1-5) — supprime la friction d'adoption face aux tableurs et aux SaaS.

Ces cinq chantiers sont 100 % locaux, sans compte, sans backend, sans risque CGU, et suffisent à passer StockFripe de « calculateur + stock basique » à un produit FR crédible face à Margeo et Suivi Vinted, avec un positionnement que ni les bots ni les SaaS web ne peuvent copier facilement : **local, privé, mobile, multi-plateforme**.

## V3 : valeur ajoutée retenue (12 décembre 2026)

*Ajout du 12 décembre 2026, à l'occasion de StockFripe v1.3.0. La V3 ajoute : un dashboard animé avec insights automatiques et score de santé du stock, une gestion d'abonnement claire, une page « Mon compte » 100 % locale, une sauvegarde/restauration JSON, et un rapport mensuel partageable. Bot et crosslisting restent exclus (CGU). Faits et prix ci-dessous : pages publiques des éditeurs consultées le 12 décembre 2026.*

### 1) Ce que font les concurrents : dashboard/insights, abonnement, compte

**Suivi Vinted** — Dashboard bénéfice / encaissé / investi, objectif du mois recalculé chaque jour avec jauge, stock dormant « à reposter » à 30 jours, statistiques par catégorie, état et marque avec top 5, compteur DAC7. Abonnement : Essentiel 5,99 €/mois, Pro 12,99 €/mois (fonctions IA), essai 7 jours avec carte demandée, annulable en 3 clics. Compte requis, avec import des ventes via Gmail.

**Vestock** — Dashboard filtrable par période et par profil : chiffre d'affaires et marge au jour / semaine / mois avec courbe, panier moyen, taux de marge, ventes par marque, profil et transporteur, objectif mensuel CA + marge avec projection de fin de mois, rotation et capital investi, top articles. Import des ventes par e-mails transférés. Gratuit jusqu'à 50 ventes/mois ; compte requis.

**Margeo** — Marge nette calculée avant achat, statistiques par canal de vente, comptabilité micro-entreprise, exports CSV/JSON, rapports PDF réservés à l'offre Business, fonctionnement hors ligne. Gratuit jusqu'à 50 articles, Pro 7,99 €/mois. Compte requis malgré le mode hors ligne.

**Revendly** — CRM stock / marges / statistiques doublé d'automatisation : republication, négociation et relances via extension Chrome connectée à la session Vinted de l'utilisateur, export CSV. C'est le modèle « vendre plus en travaillant moins », mais il suppose de confier sa session à un outil tiers : **exclu chez StockFripe** pour conformité aux CGU des plateformes et respect de la vie privée.

**Lecture commune :** les concurrents « sans bot » ont fait du dashboard de pilotage (objectif + jauge, marge par période, stock dormant, tops) et de la clarté d'abonnement (essai, annulation simple, palier gratuit) des attendus de base — mais tous passent par un compte en ligne, et souvent par l'accès à la boîte e-mail (Gmail) pour importer les ventes. C'est précisément l'écart que la V3 comble **sans** renoncer au 100 % local.

### 2) Valeur ajoutée retenue en V3

| Différenciant StockFripe V3 | Inspiration concurrente | Pourquoi c'est faisable en 100 % local |
|---|---|---|
| **Dashboard animé + insights automatiques** : bénéfice, objectif du mois avec jauge et recalcul quotidien du rythme nécessaire, alertes stock dormant, tops catégorie/marque, panier moyen et taux de marge | Suivi Vinted (objectif recalculé chaque jour, « à reposter » 30 j, top 5) ; Vestock (CA/marge jour-semaine-mois, projection fin de mois, rotation) | Toutes les données (stock, ventes, dates, prix) sont déjà dans la base locale : les insights sont de simples agrégations et règles (seuils 30/60/90 j, rythme = reste à faire / jours restants), calculées sur l'appareil, sans serveur ni IA externe |
| **Score de santé du stock** : indicateur synthétique (rotation, part de stock dormant, capital immobilisé, marge moyenne) qui rend l'état du stock lisible en un coup d'œil | Vestock (rotation & capital investi) ; Suivi Vinted (stock dormant) — aucun ne le condense en un score unique | Formule déterministe appliquée aux données locales ; transparente et explicable à l'utilisateur, sans données de marché externes |
| **Gestion d'abonnement claire** : état de l'offre, essai, renouvellement et résiliation expliqués dans l'app, sans piège | Suivi Vinted (essai 7 j, annulable en 3 clics) — mais carte demandée dès l'essai ; Vestock (gratuit 50 ventes/mois) ; Margeo (gratuit 50 articles, Pro 7,99 €) | L'abonnement passe par les stores (Apple/Google) et RevenueCat : l'app affiche l'état renvoyé par la plateforme, la résiliation se fait dans les réglages du store. Aucun compte StockFripe n'est nécessaire pour gérer l'offre |
| **Page « Mon compte » locale** : profil, préférences, fiscalité, abonnement et données regroupés, sans inscription | Tous les concurrents cités exigent un compte en ligne (et Suivi Vinted/Vestock, l'accès e-mail) | Le « compte » n'est qu'un écran de réglages sur des données stockées sur le téléphone : même clarté d'usage, zéro donnée personnelle transmise, zéro mot de passe à protéger |
| **Sauvegarde / restauration JSON** : export complet et réimport du stock et des ventes dans un fichier que l'utilisateur garde | Margeo (exports CSV/JSON) ; Revendly (export CSV) | Sérialisation locale de la base vers un fichier, partage via les mécanismes du système : répond à la peur n°1 du « sans compte » (perdre ses données en changeant de téléphone) et prouve l'anti-verrouillage |
| **Rapport mensuel partageable** : bilan du mois (CA, marge, objectif, tops, stock dormant) prêt à partager ou archiver | Margeo (rapports PDF, mais réservés au Business) ; Vestock (objectif CA + marge, projection) | Génération locale à partir des agrégations du dashboard ; aucun envoi automatique, l'utilisateur choisit de partager. Là où Margeo réserve le rapport au palier supérieur, StockFripe en fait un argument du palier standard |

### 3) Ce qui reste volontairement exclu, et pourquoi

- **Bot / automatisation de compte** (republication, négociation, relances automatiques via extension et session Vinted, modèle Revendly) : risque de blocage du compte vendeur au regard des CGU des plateformes, et exposition de la session à un tiers. StockFripe suggère, l'utilisateur agit.
- **Crosslisting** (publication automatique multi-plateformes) : même risque CGU, plus une maintenance permanente des connecteurs ; incompatible avec la promesse « sans risque pour ton compte ».
- **Import automatique des ventes par e-mail** (Gmail chez Suivi Vinted, e-mails transférés chez Vestock) : suppose un backend et l'accès à des données personnelles (boîte mail) ; remplacé en V3 par la sauvegarde/restauration JSON et l'import de fichiers fournis par l'utilisateur, qui gardent la main sur ses données.
- **Compte en ligne et sync cloud imposés** : casseraient le positionnement « 100 % local, sans compte » ; la page « Mon compte » V3 donne la clarté d'un compte sans en créer un. Une sync optionnelle resterait un chantier ultérieur, seulement si la traction le justifie.
- **IA externe** (annonces/prix, Pro IA de Suivi Vinted à 12,99 €) : coût par utilisateur, envoi de photos/données à un tiers, qualité variable ; les insights V3 sont des règles locales transparentes, pas une boîte noire.

### 4) Sources (consultées le 12 décembre 2026)

- Suivi Vinted : https://www.suivivinted.fr/
- Vestock : https://vestock.fr/
- Margeo : https://friptadium.com/blogs/actualites/margeo-avis-prix-calcul-marge-vinted et https://margeoapp.com/en/blog/best-reseller-profit-tracker-apps-2026/
- Revendly : https://revendly.app/
