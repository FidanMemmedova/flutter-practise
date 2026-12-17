import 'package:material_ui/material_ui.dart';

/// Uşaq widget-i aşağıdan yuxarı sürüşdürüb görünən edir.
/// `index` gecikmə yaradır ki, kartlar ardıcıl (staggered) çıxsın.
class FadeInUp extends StatefulWidget {
  const FadeInUp({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<FadeInUp> createState() => _FadeInUpState();
}

class _FadeInUpState extends State<FadeInUp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    final delayMs = (widget.index % 6) * 70;
    const runMs = 450;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: delayMs + runMs),
    )..forward();
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(delayMs / (delayMs + runMs), 1, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
            .animate(_animation),
        child: widget.child,
      ),
    );
  }
}
