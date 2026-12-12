import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/design_pro.dart';
import '../../../core/widgets/logo_marque.dart';
import '../../compte/presentation/compte_page.dart' show versionApplication;
import '../domain/contenu_aide.dart';

/// Écran « Aide » (étape 20, V10) : FAQ cherchable en accordéon,
/// accès aux pages légales et contact support.
class AidePage extends StatefulWidget {
  const AidePage({super.key});

  @override
  State<AidePage> createState() => _AidePageState();
}

class _AidePageState extends State<AidePage> {
  String _requete = '';

  Future<void> _contacterSupport() async {
    final lien = lienSupport(versionApplication: versionApplication);
    var ouvert = false;
    try {
      ouvert = await launchUrl(lien);
    } catch (_) {
      ouvert = false;
    }
    if (!ouvert && mounted) {
      await Clipboard.setData(const ClipboardData(text: adresseSupport));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Adresse du support copiée : $adresseSupport'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final questions = filtrerFaq(faqStockFripe, _requete);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/reglages'),
        ),
        title: const TitreMarque('Aide'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.espaceM),
          children: [
            TextField(
              key: const Key('aide_recherche'),
              decoration: const InputDecoration(
                hintText: 'Rechercher dans l’aide…',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _requete = v),
            ),
            const SizedBox(height: AppTokens.espaceM),
            if (questions.isEmpty)
              EtatVideIllustre(
                icone: Icons.help_outline,
                titre: 'Aucune réponse trouvée',
                message:
                    'Essayez d’autres mots-clés, ou contactez le '
                    'support ci-dessous.',
                actionLibelle: 'Tout afficher',
                onAction: () => setState(() => _requete = ''),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < questions.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      ExpansionTile(
                        key: Key('faq_${questions[i].question}'),
                        title: Text(questions[i].question),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          AppTokens.espaceM,
                          0,
                          AppTokens.espaceM,
                          AppTokens.espaceM,
                        ),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            questions[i].reponse,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: AppTokens.espaceL),
            Text('Nous contacter', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppTokens.espaceS),
            Card(
              child: Column(
                children: [
                  ListTile(
                    key: const Key('aide_support'),
                    leading: const Icon(Icons.mail_outline),
                    title: const Text('Contacter le support'),
                    subtitle: const Text(adresseSupport),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _contacterSupport,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('aide_cgu'),
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Conditions d’utilisation'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/cgu'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('aide_confidentialite'),
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Politique de confidentialité'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/confidentialite'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
