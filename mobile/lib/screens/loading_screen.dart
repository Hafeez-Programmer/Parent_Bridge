import 'dart:async';
import 'package:flutter/material.dart';
import '../navigation/app_router.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

/// 0. Loading — Startup splash screen matching Stitch design.
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({
    super.key,
    this.autoNavigateDelay = const Duration(milliseconds: 2200),
  });

  final Duration autoNavigateDelay;

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _progressController;
  bool _navigated = false;
  bool _initializedStarted = false;
  Timer? _autoTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedStarted) return;
    _initializedStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _bootstrapAndNavigate();
      }
    });
  }

  Future<void> _bootstrapAndNavigate() async {
    final appState = AppStateScope.of(context);
    final delayCompleter = Completer<void>();
    if (widget.autoNavigateDelay > Duration.zero) {
      _autoTimer = Timer(widget.autoNavigateDelay, () {
        if (!delayCompleter.isCompleted) {
          delayCompleter.complete();
        }
      });
    } else {
      delayCompleter.complete();
    }

    try {
      await Future.wait([
        appState.initialize(),
        delayCompleter.future,
      ]);
    } catch (_) {
      await delayCompleter.future;
    }

    if (!mounted || _navigated) return;
    _navigateNext();
  }

  void _navigateNext() {
    if (_navigated || !mounted) return;
    _navigated = true;
    final appState = AppStateScope.of(context);
    final target = appState.hasSession ? AppRoutes.main : AppRoutes.login;
    Navigator.of(context).pushReplacementNamed(target);
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final bg = colors.isDark ? colors.background : colors.primary;
    final fg = colors.isDark ? colors.onBackground : colors.onPrimary;
    final subtleFg = fg.withValues(alpha: 0.85);
    final ringColor = fg.withValues(alpha: 0.14);
    final outerRingColor = fg.withValues(alpha: 0.08);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            children: [
              const Spacer(),
              // Animated concentric rings + floating school card
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = 0.96 + (_pulseController.value * 0.08);
                  final floatY = -4 * _pulseController.value;
                  return SizedBox(
                    width: 144,
                    height: 144,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 144,
                            height: 144,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: outerRingColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        Transform.scale(
                          scale: 1.04 - (_pulseController.value * 0.06),
                          child: Container(
                            width: 118,
                            height: 118,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ringColor,
                            ),
                          ),
                        ),
                        Transform.translate(
                          offset: Offset(0, floatY),
                          child: child,
                        ),
                      ],
                    ),
                  );
                },
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.school,
                    size: 46,
                    color: colors.isDark ? colors.primary : AppColors.lightPrimary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'ParentBridge',
                style: AppTypography.displayMdMobile(color: fg),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Connecting parents, teachers & schools',
                style: AppTypography.bodyLg(color: subtleFg),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              // Progress bar
              SizedBox(
                width: 192,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.full),
                  child: AnimatedBuilder(
                    animation: _progressController,
                    builder: (context, _) {
                      return LinearProgressIndicator(
                        value: null,
                        minHeight: 6,
                        backgroundColor: fg.withValues(alpha: 0.20),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors.isDark
                              ? colors.secondary
                              : AppColors.lightSecondaryContainer,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _BouncingDots(
                    controller: _progressController,
                    color: colors.isDark
                        ? colors.secondary
                        : AppColors.lightSecondaryContainer,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Syncing student updates',
                    style: AppTypography.labelSm(color: subtleFg),
                  ),
                ],
              ),
              const Spacer(),
              // Bottom pill button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _navigateNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor:
                        colors.isDark ? colors.onSurface : AppColors.lightPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.full),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Continue to Portal',
                        style: AppTypography.labelLg(
                          color: colors.isDark
                              ? colors.onSurface
                              : AppColors.lightPrimary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        Icons.arrow_forward,
                        size: 18,
                        color: colors.isDark
                            ? colors.onSurface
                            : AppColors.lightPrimary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BouncingDots extends StatelessWidget {
  const _BouncingDots({
    required this.controller,
    required this.color,
  });

  final AnimationController controller;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final phase = (controller.value + index * 0.25) % 1.0;
            final opacity = 0.4 + (0.6 * (1 - (phase - 0.5).abs() * 2));
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: color.withValues(alpha: opacity.clamp(0.3, 1.0)),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
