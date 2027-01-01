import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/theme/pouchy_semantic_colors.dart';
import '../../../core/widgets/paper_grain_overlay.dart';
import '../../../core/widgets/pouchy_avatar.dart';
import '../../../l10n/app_localizations.dart';

/// Warm Organic startup splash screen showcasing the Pouchy mascot while
/// resolving onboarding state, then routing to `/home` or `/onboarding`.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({
    super.key,
    this.minDisplayDuration = const Duration(milliseconds: 900),
  });

  final Duration minDisplayDuration;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    unawaited(_controller.forward());
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    final results = await Future.wait<Object?>([
      Future<void>.delayed(widget.minDisplayDuration),
      ref.read(onboardingCompletedProvider.future).catchError((_) => false),
    ]);

    if (!mounted) return;
    final completed = results[1] == true;
    context.go(completed ? '/home' : '/onboarding');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final semantics = PouchySemanticColors.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    const avatar = PouchyAvatar(size: 132, showGlow: true);
    final titleBlock = Column(
      children: [
        Text(
          l10n.appName,
          style: theme.textTheme.headlineLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.splashTagline,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    return Scaffold(
      body: PaperGrainOverlay(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [theme.colorScheme.surface, semantics.creamPanel],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (reduceMotion)
                  avatar
                else
                  ScaleTransition(scale: _scale, child: avatar),
                const SizedBox(height: 24),
                if (reduceMotion)
                  titleBlock
                else
                  FadeTransition(opacity: _fade, child: titleBlock),
                const SizedBox(height: 36),
                SizedBox(
                  width: 120,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      minHeight: 5,
                      backgroundColor: theme.colorScheme.surfaceContainerHigh,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
