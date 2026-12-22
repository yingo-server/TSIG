/// TSIG motion — Material 3 Expressive springs, durations and reveal widgets.
library;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/tsig_tokens.dart';

abstract final class TsigMotion {
  static const Duration instant = TsigDurations.instant;
  static const Duration fast = TsigDurations.fast;
  static const Duration medium = TsigDurations.medium;
  static const Duration long = TsigDurations.long;
  static const Duration extraLong = TsigDurations.extraLong;

  static const Curve standard = Easing.standard;
  static const Curve standardDecelerate = Easing.standardDecelerate;
  static const Curve standardAccelerate = Easing.standardAccelerate;
  static const Curve emphasized = Easing.emphasizedDecelerate;
  static const Curve emphasizedDecelerate = Easing.emphasizedDecelerate;
  static const Curve emphasizedAccelerate = Easing.emphasizedAccelerate;

  static const SpringDescription spatialDefault = Springs.expressiveDefaultSpatial;
  static const SpringDescription spatialFast = Springs.expressiveFastSpatial;
  static const SpringDescription spatialSlow = Springs.expressiveSlowSpatial;
  static const SpringDescription effectsDefault = Springs.expressiveDefaultEffects;
  static const SpringDescription effectsFast = Springs.expressiveFastEffects;
  static const SpringDescription effectsSlow = Springs.expressiveSlowEffects;

  static PageTransitionsTheme pageTransitions() {
    return const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
      },
    );
  }
}

/// Reveals its child with an MD3E expressive spring (fade + rise + scale).
class TsigReveal extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final double rise;
  final bool play;
  final bool scale;

  const TsigReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.rise = 18,
    this.play = true,
    this.scale = true,
  });

  @override
  State<TsigReveal> createState() => _TsigRevealState();
}

class _TsigRevealState extends State<TsigReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: TsigDurations.long);
    if (widget.play) _play();
  }

  Future<void> _play() async {
    if (widget.delay > Duration.zero) {
      await Future<void>.delayed(widget.delay);
      if (!mounted) return;
    }
    if (!mounted) return;
    _controller.animateWith(
      SpringSimulation(TsigMotion.spatialDefault, 0, 1, 0, snapToEnd: true),
    );
  }

  @override
  void didUpdateWidget(covariant TsigReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.play && !oldWidget.play) {
      _controller.value = 0;
      _play();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value.clamp(0.0, 1.0);
        final opacity = Curves.easeOut.transform(t);
        final y = (1 - t) * widget.rise;
        final s = widget.scale ? 0.96 + 0.04 * t : 1.0;
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, y),
            child: Transform.scale(scale: s, child: child),
          ),
        );
      },
    );
  }
}

/// Staggered list reveal for dashboards and galleries.
class TsigStaggeredReveal extends StatelessWidget {
  final List<Widget> children;
  final Duration step;
  final bool play;

  const TsigStaggeredReveal({
    super.key,
    required this.children,
    this.step = const Duration(milliseconds: 55),
    this.play = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++)
          TsigReveal(
            delay: step * i,
            play: play,
            child: children[i],
          ),
      ],
    );
  }
}

/// MD3E pressed-state scale feedback for cards / tiles.
class TsigPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius borderRadius;
  final bool enableFeedback;

  const TsigPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius = TsigShapes.rLg,
    this.enableFeedback = true,
  });

  @override
  State<TsigPressable> createState() => _TsigPressableState();
}

class _TsigPressableState extends State<TsigPressable> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null || widget.onLongPress != null;
    return AnimatedScale(
      scale: _pressed ? 0.985 : 1,
      duration: TsigDurations.fast,
      curve: TsigMotion.standard,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: widget.borderRadius,
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onHighlightChanged: interactive ? _set : null,
          enableFeedback: widget.enableFeedback,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Animated switch tuned to MD3E emphasized motion.
class TsigFadeSwitcher extends StatelessWidget {
  final Widget child;
  final Key? switchKey;
  final Duration duration;

  const TsigFadeSwitcher({
    super.key,
    required this.child,
    this.switchKey,
    this.duration = TsigDurations.medium,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: TsigMotion.emphasizedDecelerate,
      switchOutCurve: TsigMotion.emphasizedAccelerate,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.97, end: 1).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(key: switchKey, child: child),
    );
  }
}
