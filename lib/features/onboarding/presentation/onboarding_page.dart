import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/logo_marque.dart';
import '../application/onboarding_provider.dart';
import '../domain/onboarding.dart';

/// Présentation de première ouverture (étape 14, V5) : 3 écrans
/// animés, swipe ou boutons, « Passer » et « Commencer ».
/// Respecte MediaQuery.disableAnimations.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.onTermine});

  /// Appelé à la fin (« Commencer » ou « Passer »).
  final VoidCallback onTermine;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controleur = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  void _allerA(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controleur.jumpToPage(index);
    } else {
      _controleur.animateToPage(
        index,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dernier = estDernierEcran(_index);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTokens.degradeSignature),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const Key('onboarding_passer'),
                  onPressed: widget.onTermine,
                  child: const Text(
                    'Passer',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: AppTokens.creme,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controleur,
                  onPageChanged: (i) => setState(() => _index = i),
                  children: const [
                    _EcranPresentation(
                      visuel: LogoMarque(taille: 128),
                      titre: 'Bienvenue sur StockFripe',
                      texte:
                          'Marge et stock pour revendeurs : achetez '
                          'malin, vendez plus vite, sans compte et sans '
                          'serveur. Vos données restent sur votre '
                          'appareil.',
                    ),
                    _EcranPresentation(
                      visuel: _PastilleIcone(Icons.calculate_outlined),
                      titre: 'Votre marge nette, en vrai',
                      texte:
                          'Frais de plateforme, envoi et cotisations '
                          'estimées sont déduits avant l’achat : vous '
                          'savez ce qu’il vous restera vraiment, prix '
                          'plancher inclus.',
                    ),
                    _EcranPresentation(
                      visuel: _PastilleIcone(Icons.storefront_outlined),
                      titre: 'Stock, brocante et alertes',
                      texte:
                          'Suivez votre stock, achetez en mode '
                          'brocante, et recevez des alertes locales : '
                          'articles dormants, objectif du mois, seuils '
                          'DAC7.',
                    ),
                  ],
                ),
              ),
              _PointsProgression(index: _index),
              const SizedBox(height: AppTokens.espaceL),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.espaceL,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: Key(
                      dernier ? 'onboarding_commencer' : 'onboarding_suivant',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTokens.limeAccent,
                      foregroundColor: AppTokens.foretProfond,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppTokens.espaceM,
                      ),
                    ),
                    onPressed: dernier
                        ? widget.onTermine
                        : () => _allerA(ecranSuivant(_index)),
                    child: Text(dernier ? 'Commencer' : 'Suivant'),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.espaceL),
            ],
          ),
        ),
      ),
    );
  }
}

class _EcranPresentation extends StatelessWidget {
  const _EcranPresentation({
    required this.visuel,
    required this.titre,
    required this.texte,
  });

  final Widget visuel;
  final String titre;
  final String texte;

  @override
  Widget build(BuildContext context) {
    final sansAnimation = MediaQuery.disableAnimationsOf(context);
    final contenu = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.espaceL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          visuel,
          const SizedBox(height: AppTokens.espaceL),
          Text(
            titre,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Roboto',
              color: AppTokens.creme,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppTokens.espaceM),
          Text(
            texte,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Roboto',
              color: AppTokens.creme,
              fontSize: AppTokens.texteL,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
    if (sansAnimation) return contenu;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, valeur, enfant) => Opacity(
        opacity: valeur,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - valeur)),
          child: enfant,
        ),
      ),
      child: contenu,
    );
  }
}

class _PastilleIcone extends StatelessWidget {
  const _PastilleIcone(this.icone);

  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 128,
      height: 128,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTokens.creme.withValues(alpha: 0.14),
        border: Border.all(
          color: AppTokens.limeAccent.withValues(alpha: 0.6),
          width: 2,
        ),
      ),
      child: Icon(icone, size: 60, color: AppTokens.limeAccent),
    );
  }
}

class _PointsProgression extends StatelessWidget {
  const _PointsProgression({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final sansAnimation = MediaQuery.disableAnimationsOf(context);
    return Row(
      key: const Key('onboarding_points'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < nombreEcransOnboarding; i++)
          AnimatedContainer(
            duration: sansAnimation
                ? Duration.zero
                : const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == index ? 28 : 10,
            height: 10,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              color: i == index
                  ? AppTokens.limeAccent
                  : AppTokens.creme.withValues(alpha: 0.35),
            ),
          ),
      ],
    );
  }
}

/// Porte d'entrée : affiche la présentation à la première ouverture,
/// sinon laisse passer l'app. N'empêche jamais les écrans existants
/// quand le stockage est absent (tests).
class OnboardingGate extends ConsumerWidget {
  const OnboardingGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final afficher = ref.watch(onboardingProvider);
    if (!afficher) return child;
    return OnboardingPage(
      onTermine: () => ref.read(onboardingProvider.notifier).marquerVu(),
    );
  }
}
