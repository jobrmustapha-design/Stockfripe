/// Contenus « Confiance & aide » (étape 20, V10) : pages légales
/// intégrées et FAQ, en données structurées testables.
///
/// Textes honnêtes et adaptés à StockFripe : données 100 % locales,
/// aucun compte, aucune collecte. À faire relire avant publication
/// stores (voir docs/MANUAL_STEPS.md).
library;

/// Date de dernière mise à jour des textes légaux affichée dans l'app.
const dateMajLegale = '12 décembre 2026';

/// Adresse de support affichée dans l'app.
///
/// ⚠️ À PERSONNALISER avant publication : remplacer par la vraie
/// adresse de support de l'éditeur (aucune adresse personnelle
/// n'est codée ici).
const adresseSupport = 'support@stockfripe.app';

/// Section d'une page légale : titre + paragraphes.
class SectionLegale {
  const SectionLegale({required this.titre, required this.paragraphes});

  final String titre;
  final List<String> paragraphes;
}

/// Page légale complète (CGU ou confidentialité).
class PageLegale {
  const PageLegale({
    required this.titre,
    required this.introduction,
    required this.sections,
  });

  final String titre;
  final String introduction;
  final List<SectionLegale> sections;
}

/// Conditions générales d'utilisation intégrées à l'application.
const pageCgu = PageLegale(
  titre: 'Conditions d’utilisation',
  introduction:
      'Bienvenue dans StockFripe. En utilisant l’application, vous '
      'acceptez les présentes conditions. Elles sont rédigées en '
      'langage clair : prenez le temps de les lire.',
  sections: [
    SectionLegale(
      titre: '1. Le service',
      paragraphes: [
        'StockFripe est un outil de calcul de marge et de suivi de '
            'stock destiné aux revendeurs d’objets d’occasion '
            '(plateformes de revente, brocantes, vide-greniers). '
            'L’application fonctionne entièrement sur votre appareil : '
            'aucun compte n’est nécessaire et aucune donnée n’est '
            'envoyée à un serveur.',
        'StockFripe est une application indépendante. Elle n’est '
            'affiliée, sponsorisée ni approuvée par Vinted, Leboncoin, '
            'eBay, Vestiaire Collective, Depop, Etsy, Amazon, Facebook '
            'Marketplace, Rakuten, Back Market, Cdiscount ou toute '
            'autre plateforme citée. Les noms cités appartiennent à '
            'leurs propriétaires respectifs et ne servent qu’à '
            'identifier vos canaux de vente.',
      ],
    ),
    SectionLegale(
      titre: '2. Vos données, votre responsabilité',
      paragraphes: [
        'Les articles, ventes, dépenses et réglages que vous saisissez '
            'restent stockés localement sur votre appareil. Vous êtes '
            'responsable de leur exactitude et de leur sauvegarde : '
            'utilisez l’export de sauvegarde proposé dans « Mon '
            'compte », notamment avant de changer ou de réinitialiser '
            'votre téléphone. En cas de perte de l’appareil ou de '
            'suppression de l’application sans sauvegarde exportée, '
            'les données ne pourront pas être récupérées.',
      ],
    ),
    SectionLegale(
      titre: '3. Estimations et tarifs indicatifs',
      paragraphes: [
        'Les marges, prix planchers, prévisions, compteurs (dont le '
            'compteur dit « DAC7 ») et estimations de cotisations '
            'affichés sont des aides au calcul, pas des conseils '
            'fiscaux, comptables ou juridiques. Les frais de plateforme '
            'et tarifs d’envoi pré-remplis ou suggérés sont indicatifs '
            'et peuvent différer des tarifs réellement appliqués par '
            'les plateformes et transporteurs : vérifiez-les et '
            'ajustez vos profils de frais avant de prendre une '
            'décision. Pour vos obligations fiscales et sociales, '
            'référez-vous aux sources officielles ou à un '
            'professionnel.',
      ],
    ),
    SectionLegale(
      titre: '4. Version gratuite, publicité et Premium',
      paragraphes: [
        'La version gratuite peut afficher une bannière publicitaire '
            'interne promouvant StockFripe Premium. L’abonnement '
            'Premium supprime cette publicité et lève le plafond '
            'd’articles actifs de la version gratuite.',
        'Les abonnements sont vendus et gérés par l’App Store '
            '(Apple) ou Google Play, selon votre appareil : prix, '
            'durée, essai gratuit éventuel et renouvellement '
            'automatique sont affichés avant l’achat et régis par les '
            'conditions du store concerné. Vous pouvez annuler à tout '
            'moment dans les réglages de votre store ; l’annulation '
            'prend effet à la fin de la période déjà payée. Les '
            'demandes de remboursement relèvent également du store.',
      ],
    ),
    SectionLegale(
      titre: '5. Usage acceptable',
      paragraphes: [
        'Vous vous engagez à utiliser StockFripe conformément à la '
            'loi et aux conditions des plateformes sur lesquelles vous '
            'vendez. L’application ne se connecte pas à vos comptes de '
            'plateformes et ne publie rien à votre place : les textes '
            'd’annonces générés sont des brouillons que vous relisez '
            'et publiez vous-même.',
      ],
    ),
    SectionLegale(
      titre: '6. Disponibilité et responsabilité',
      paragraphes: [
        'L’application est fournie « en l’état ». Nous faisons de '
            'notre mieux pour qu’elle soit fiable, sans garantir '
            'l’absence d’erreurs ni l’exactitude des estimations. '
            'Dans les limites permises par la loi, notre responsabilité '
            'ne saurait être engagée pour les décisions d’achat, de '
            'prix ou de vente prises à partir des calculs affichés, ni '
            'pour la perte de données non sauvegardées.',
      ],
    ),
    SectionLegale(
      titre: '7. Évolution des conditions',
      paragraphes: [
        'Ces conditions peuvent évoluer avec l’application. La date '
            'de mise à jour est affichée en haut de cette page ; la '
            'poursuite de l’utilisation après une mise à jour vaut '
            'acceptation de la nouvelle version.',
      ],
    ),
    SectionLegale(
      titre: '8. Contact',
      paragraphes: [
        'Pour toute question sur ces conditions, écrivez à '
            '$adresseSupport.',
      ],
    ),
  ],
);

/// Politique de confidentialité intégrée à l'application.
const pageConfidentialite = PageLegale(
  titre: 'Politique de confidentialité',
  introduction:
      'Le principe de StockFripe est simple : vos données restent '
      'sur votre appareil. Cette page explique précisément ce que '
      'cela signifie.',
  sections: [
    SectionLegale(
      titre: '1. Aucune collecte de données',
      paragraphes: [
        'StockFripe ne crée aucun compte, ne demande ni adresse '
            'e-mail ni mot de passe, et n’envoie aucune donnée à un '
            'serveur. Vos articles, photos, ventes, dépenses, '
            'plateformes, réglages et sauvegardes automatiques sont '
            'stockés uniquement dans l’espace local de l’application '
            'sur votre appareil.',
        'L’application n’intègre ni outil de mesure d’audience, ni '
            'traceur publicitaire, ni identifiant publicitaire. La '
            'bannière affichée en version gratuite est interne à '
            'StockFripe (promotion de Premium) et ne transmet rien à '
            'des tiers.',
      ],
    ),
    SectionLegale(
      titre: '2. Photos et fichiers',
      paragraphes: [
        'Si vous ajoutez des photos d’articles, l’application accède '
            'à votre galerie ou à l’appareil photo uniquement lorsque '
            'vous le demandez, et conserve les images localement. Les '
            'exports que vous déclenchez (sauvegarde, CSV, reçu, '
            'rapport) passent par les fonctions de partage de votre '
            'appareil : vous choisissez toujours le destinataire.',
      ],
    ),
    SectionLegale(
      titre: '3. Abonnements et paiements',
      paragraphes: [
        'Les abonnements Premium sont traités par l’App Store '
            '(Apple) ou Google Play. StockFripe ne reçoit ni ne '
            'conserve vos coordonnées bancaires. Le store peut '
            'transmettre à l’application le statut de votre abonnement '
            '(actif ou non) afin de débloquer les fonctions Premium, '
            'conformément à sa propre politique de confidentialité.',
      ],
    ),
    SectionLegale(
      titre: '4. Notifications',
      paragraphes: [
        'Les rappels affichés dans l’application (stock dormant, '
            'objectif, seuils, sauvegarde) sont calculés localement à '
            'partir de vos données. Aucune notification n’est envoyée '
            'par un serveur.',
      ],
    ),
    SectionLegale(
      titre: '5. Vos droits et contrôle',
      paragraphes: [
        'Vous gardez le contrôle total : exportez votre sauvegarde à '
            'tout moment depuis « Mon compte », ou effacez '
            'définitivement toutes vos données depuis le même écran. '
            'Comme aucune donnée n’est collectée sur un serveur, il '
            'n’y a rien à demander ni à supprimer côté éditeur.',
      ],
    ),
    SectionLegale(
      titre: '6. Évolution de cette politique',
      paragraphes: [
        'Si une future version devait introduire une fonction en '
            'ligne (par exemple une synchronisation optionnelle), '
            'cette politique serait mise à jour avant son activation '
            'et la fonction resterait désactivée sans votre accord. '
            'La date de mise à jour est affichée en haut de cette '
            'page.',
      ],
    ),
    SectionLegale(
      titre: '7. Contact',
      paragraphes: [
        'Pour toute question sur la confidentialité, écrivez à '
            '$adresseSupport.',
      ],
    ),
  ],
);

/// Question/réponse de la FAQ d'aide.
class QuestionFaq {
  const QuestionFaq({required this.question, required this.reponse});

  final String question;
  final String reponse;
}

/// FAQ intégrée à l'écran « Aide » (étape 20, V10).
const faqStockFripe = <QuestionFaq>[
  QuestionFaq(
    question: 'Par où commencer ?',
    reponse:
        'Ajoutez un premier article dans l’onglet Stock (photo, prix '
        'd’achat, plateforme), ou testez un prix dans l’onglet '
        'Calcul. Quand l’article est vendu, marquez-le vendu : la '
        'marge réelle apparaît dans Ventes et le tableau de bord se '
        'remplit tout seul.',
  ),
  QuestionFaq(
    question: 'Comment est calculée la marge nette ?',
    reponse:
        'Marge = prix de vente − prix d’achat − frais de plateforme '
        '− frais d’envoi − autres frais. Le bilan peut aussi estimer '
        'les cotisations (par exemple micro-BIC) selon le statut '
        'choisi dans Réglages, et le bénéfice net réel déduit en '
        'plus vos dépenses annexes (emballage, déplacements…). '
        'Ce sont des estimations : ajustez vos profils de frais '
        'avec les valeurs réelles de vos plateformes.',
  ),
  QuestionFaq(
    question: 'Que signifie le compteur DAC7 ?',
    reponse:
        'C’est un repère indicatif du nombre de ventes et du montant '
        'encaissé par plateforme sur l’année, en lien avec les '
        'seuils de déclaration des plateformes (30 ventes ou '
        '2 000 €). Il ne remplace pas les informations officielles : '
        'vérifiez vos obligations sur les sites des administrations.',
  ),
  QuestionFaq(
    question: 'Comment sauvegarder et restaurer mes données ?',
    reponse:
        'Dans « Mon compte », exportez votre sauvegarde et '
        'conservez-la hors du téléphone (e-mail à vous-même, cloud '
        'personnel…). Pour restaurer, collez le contenu de la '
        'sauvegarde dans le même écran. Une copie automatique locale '
        'est aussi conservée sur l’appareil, mais elle ne survit '
        'pas à la perte du téléphone : l’export reste indispensable.',
  ),
  QuestionFaq(
    question: 'Que comprend Premium et comment annuler ?',
    reponse:
        'Premium lève le plafond d’articles actifs de la version '
        'gratuite et supprime la bannière publicitaire interne. '
        'L’abonnement est géré par l’App Store ou Google Play : '
        'annulez-le dans les réglages de votre store, il restera '
        'actif jusqu’à la fin de la période payée. Vos données '
        'restent sur votre appareil dans tous les cas.',
  ),
  QuestionFaq(
    question: 'Puis-je vendre sur plusieurs plateformes ?',
    reponse:
        'Oui : 12 plateformes sont pré-insérées avec leurs badges, '
        'et vous pouvez en ajouter d’autres avec votre propre '
        'couleur et vos frais dans « Mes plateformes ». StockFripe '
        'ne se connecte à aucun compte de plateforme : vous publiez '
        'vos annonces vous-même, l’application prépare les textes '
        'et les calculs.',
  ),
  QuestionFaq(
    question: 'À quoi sert le mode brocante ?',
    reponse:
        'Sur le terrain, il permet de saisir très vite un achat '
        '(nom, prix, revente estimée) avec la marge instantanée, de '
        'suivre un budget de session et d’ajouter l’article au stock '
        'en un geste. Les achats en lot répartissent le prix total '
        'entre les articles.',
  ),
  QuestionFaq(
    question: 'Mes données sont-elles envoyées quelque part ?',
    reponse:
        'Non. Tout reste sur votre appareil : aucun compte, aucun '
        'serveur, aucun traceur. Les seuls envois sont ceux que '
        'vous déclenchez vous-même (partage d’un reçu, d’un rapport '
        'ou d’une sauvegarde).',
  ),
  QuestionFaq(
    question: 'Un article ne se vend pas, que faire ?',
    reponse:
        'L’application signale le stock dormant (30, 60, 90 jours) '
        'avec une baisse de prix suggérée et le prix plancher. '
        'Vous pouvez appliquer la baisse en un geste, marquer '
        'l’article « reposté » après l’avoir remis en avant, ou '
        'régénérer une annonce avec un autre ton.',
  ),
];

/// Normalise un texte pour la recherche FAQ : minuscules, sans
/// accents ni ponctuation superflue.
String normaliserRecherche(String texte) {
  const accents = {
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'á': 'a',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'é': 'e',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'í': 'i',
    'ò': 'o',
    'ô': 'o',
    'ö': 'o',
    'ó': 'o',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ú': 'u',
    'ç': 'c',
    'ÿ': 'y',
    'ñ': 'n',
    'œ': 'oe',
    'æ': 'ae',
  };
  final tampon = StringBuffer();
  for (final caractere in texte.toLowerCase().split('')) {
    tampon.write(accents[caractere] ?? caractere);
  }
  return tampon.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Filtre la FAQ par mots-clés (tous les mots doivent apparaître
/// dans la question ou la réponse, insensible aux accents/casse).
/// Requête vide = toute la FAQ.
List<QuestionFaq> filtrerFaq(List<QuestionFaq> faq, String requete) {
  final mots = normaliserRecherche(requete)
      .split(' ')
      .where((m) => m.isNotEmpty)
      .toList();
  if (mots.isEmpty) return List.of(faq);
  return [
    for (final q in faq)
      if (mots.every(
        (m) =>
            normaliserRecherche(q.question).contains(m) ||
            normaliserRecherche(q.reponse).contains(m),
      ))
        q,
  ];
}

/// Lien mailto du support, objet et corps pré-remplis avec la
/// version de l'application.
Uri lienSupport({required String versionApplication}) {
  return Uri(
    scheme: 'mailto',
    path: adresseSupport,
    queryParameters: {
      'subject': 'StockFripe — demande d’aide (version $versionApplication)',
      'body':
          'Bonjour,\n\n'
          'Décrivez votre question ou le problème rencontré :\n\n\n'
          '—\n'
          'Application : StockFripe $versionApplication\n'
          'Appareil : (modèle et système, si vous le connaissez)',
    },
  );
}
