import 'package:flutter/material.dart';

import '../core/design_tokens.dart';

/// Confirmation légère après une modification : un rond « OK » et une coche
/// d'approbation arrondie, affichés brièvement par-dessus l'interface.
void showConfirmLoop(BuildContext context, {String message = ''}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _ConfirmLoopView(
      message: message,
      onFinished: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _ConfirmLoopView extends StatefulWidget {
  const _ConfirmLoopView({required this.message, required this.onFinished});

  final String message;
  final VoidCallback onFinished;

  @override
  State<_ConfirmLoopView> createState() => _ConfirmLoopViewState();
}

class _ConfirmLoopViewState extends State<_ConfirmLoopView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _life = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  bool _finished = false;
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  @override
  void initState() {
    super.initState();
    _life.addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  double get _fade {
    if (_reduceMotion) return _life.value > 0.86 ? 0 : 1;
    final t = _life.value;
    if (t < 0.12) return t / 0.12;
    if (t > 0.86) return (1 - t) / 0.14;
    return 1;
  }

  double get _scale {
    if (_reduceMotion) return 1;
    final t = _life.value;
    if (t < 0.2) return 0.82 + 0.18 * Curves.easeOutBack.transform(t / 0.2);
    if (t > 0.86) return 1 - 0.08 * ((t - 0.86) / 0.14);
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _life,
      builder: (context, _) {
        return Opacity(
          opacity: _fade.clamp(0.0, 1.0),
          child: GestureDetector(
            onTap: _finish,
            behavior: HitTestBehavior.opaque,
            child: Container(
              color: DesignTokens.ink.withValues(alpha: 0.18),
              alignment: Alignment.center,
              child: Transform.scale(
                scale: _scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 108,
                      height: 108,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Center(
                            child: Container(
                              key: const Key('confirm-ok'),
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: DesignTokens.card,
                                border: Border.all(
                                    color: DesignTokens.sky, width: 2),
                                boxShadow: DesignTokens.softShadow,
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'OK',
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: DesignTokens.primaryDeep,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 6,
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: DesignTokens.primary,
                                border: Border.all(
                                    color: DesignTokens.card, width: 3),
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                size: 22,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.message.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          widget.message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
