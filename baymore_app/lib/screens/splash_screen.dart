import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import 'main_nav_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _textSlideAnimation;

  bool _minDurationElapsed = false;

  @override
  void initState() {
    super.initState();

    // Animation rapide et fluide (800ms) pour un ressenti "populaire" et réactif
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Fondu d'ensemble
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );

    // Effet de rebond élégant (elastic) sur le logo
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
    );

    // Le texte arrive légèrement en décalé avec un glissement vers le haut
    _textSlideAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
    );

    _controller.forward();

    // Délai minimal réduit à 800ms. L'app naviguera dès que ce délai ET
    // le chargement de l'authentification seront terminés.
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _minDurationElapsed = true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // On attend que l'animation minimale soit passée ET que le chargement auth soit terminé
    if (auth.loading || !_minDurationElapsed) {
      return Scaffold(
        backgroundColor: AppColors.ink,
        body: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Monogramme central avec effet de scale et fade élégant
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.ink,
                          border: Border.all(color: AppColors.gold, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.gold.withOpacity(0.25),
                              blurRadius: 24,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'BM',
                          style: GoogleFonts.fraunces(
                            color: AppColors.gold,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Texte "Buy More" qui apparaît en glissant légèrement vers le haut
                  FadeTransition(
                    opacity: _textSlideAnimation,
                    child: Transform.translate(
                      offset: Offset(0, 16 * (1 - _textSlideAnimation.value)),
                      child: Text(
                        'Buy More',
                        style: GoogleFonts.fraunces(
                          color: AppColors.ivory,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          shadows: [
                            Shadow(
                              color: AppColors.gold.withOpacity(0.4),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
    }

    // Transition vers l'écran principal
    return const MainNavScreen();
  }
}