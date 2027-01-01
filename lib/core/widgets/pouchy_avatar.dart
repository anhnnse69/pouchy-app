import 'package:flutter/material.dart';

import '../theme/pouchy_semantic_colors.dart';

/// Clean circular Pouchy mascot avatar (no harsh outer dark ring) with optional
/// soft glow and subtle floating/breathing motion that honors reduced motion.
class PouchyAvatar extends StatefulWidget {
  const PouchyAvatar({
    super.key,
    this.size = 40,
    this.showGlow = false,
    this.breathe = false,
  });

  final double size;
  final bool showGlow;
  final bool breathe;

  static const assetPath = 'assets/images/pouchy_logo.png';

  @override
  State<PouchyAvatar> createState() => _PouchyAvatarState();
}

class _PouchyAvatarState extends State<PouchyAvatar>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.breathe) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2600),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final semantics = PouchySemanticColors.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final avatar = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: semantics.creamPanel,
        boxShadow: widget.showGlow
            ? [
                BoxShadow(
                  color: semantics.mintPanel.withValues(alpha: 0.45),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: ClipOval(
        child: Image.asset(
          PouchyAvatar.assetPath,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
        ),
      ),
    );

    if (!widget.breathe || reduceMotion || _controller == null) {
      return avatar;
    }

    return AnimatedBuilder(
      animation: _controller!,
      child: avatar,
      builder: (context, child) {
        final t = Curves.easeInOutSine.transform(_controller!.value);
        final offsetY = (t - 0.5) * 6.0;
        return Transform.translate(offset: Offset(0, offsetY), child: child);
      },
    );
  }
}
