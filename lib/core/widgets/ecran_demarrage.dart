import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'logo_marque.dart';

/// Écran de démarrage animé (étape 13, V4) : logo, nom et slogan sur
/// dégradé forêt, fondu + zoom doux, puis l'app apparaît.
///
/// Durée courte et paramétrable ([duree]) pour ne pas gêner les tests
/// (pumpAndSettle l'attend) ; animations désactivées si
/// MediaQuery.disableAnimations. Ne s'affiche qu'une fois par lancement.
class EcranDemarrage extends StatefulWidget {
  const EcranDemarrage({
    super.key,
    required this.child,
    this.duree = const Duration(milliseconds: 1200),
  });

  final Widget child;
  final Duration duree;

  @override
  State<EcranDemarrage> createState() => _EcranDemarrageState();
}

class _EcranDemarrageState extends State<EcranDemarrage> {
  // Phases : affiché -> fondu de sortie -> retiré de l'arbre.
  // Piloté par les animations elles-mêmes (pas de minuteur) : l'écran
  // ne bloque jamais les taps une fois le fondu terminé.
  bool _visible = true;
  bool _retire = false;

  @override
  Widget build(BuildContext context) {
    final sansAnimation = MediaQuery.disableAnimationsOf(context);
    if (_retire) return widget.child;
    return Stack(
      children: [
        widget.child,
        IgnorePointer(
          ignoring: !_visible,
          child: AnimatedOpacity(
            opacity: _visible ? 1 : 0,
            duration: sansAnimation
                ? Duration.zero
                : const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            onEnd: () {
              if (!_visible && mounted) setState(() => _retire = true);
            },
            child: _ContenuDemarrage(
              sansAnimation: sansAnimation,
              duree: widget.duree,
              onTermine: () {
                if (_visible && mounted) {
                  setState(() => _visible = false);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ContenuDemarrage extends StatelessWidget {
  const _ContenuDemarrage({
    required this.sansAnimation,
    required this.duree,
    required this.onTermine,
  });

  final bool sansAnimation;
  final Duration duree;
  final VoidCallback onTermine;

  @override
  Widget build(BuildContext context) {
    final contenu = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const LogoMarque(taille: 128),
        const SizedBox(height: AppTokens.espaceL),
        const Text(
          'StockFripe',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: AppTokens.creme,
            fontSize: 40,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: AppTokens.espaceS),
        const Text(
          'Marge et stock pour revendeurs',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: AppTokens.limeAccent,
            fontSize: AppTokens.texteL,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppTokens.espaceXl),
        // Barre de chargement finie (pas d'animation infinie : les
        // tests pumpAndSettle doivent pouvoir se terminer).
        SizedBox(
          width: 120,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: sansAnimation ? Duration.zero : duree,
            onEnd: onTermine,
            curve: Curves.easeOutCubic,
            builder: (context, valeur, _) => LinearProgressIndicator(
              value: sansAnimation ? 1 : valeur,
              color: AppTokens.limeAccent,
              backgroundColor: AppTokens.creme.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
      ],
    );

    return Material(
      child: Container(
        decoration: const BoxDecoration(gradient: AppTokens.degradeSignature),
        child: Center(
          child: sansAnimation
              ? contenu
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.88, end: 1),
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.easeOutCubic,
                  builder: (context, echelle, enfant) => Transform.scale(
                    scale: echelle,
                    child: Opacity(
                      opacity: ((echelle - 0.88) / 0.12).clamp(0, 1),
                      child: enfant,
                    ),
                  ),
                  child: contenu,
                ),
        ),
      ),
    );
  }
}

/// Micro-effet tactile : léger rétrécissement au tap, pour une UX
/// vivante mais douce. Respecte disableAnimations.
class EffetTap extends StatefulWidget {
  const EffetTap({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<EffetTap> createState() => _EffetTapState();
}

class _EffetTapState extends State<EffetTap> {
  bool _appuye = false;

  @override
  Widget build(BuildContext context) {
    final sansAnimation = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _appuye = true),
      onTapUp: (_) => setState(() => _appuye = false),
      onTapCancel: () => setState(() => _appuye = false),
      child: AnimatedScale(
        scale: _appuye && !sansAnimation ? 0.97 : 1,
        duration: sansAnimation ? Duration.zero : AppTokens.dureeRapide,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
