import 'dart:async';

import 'package:flutter/material.dart';

class ProfilMuncul extends StatefulWidget {
  const ProfilMuncul({super.key, required this.child, this.urutan = 0});

  final Widget child;
  final int urutan;

  @override
  State<ProfilMuncul> createState() => _ProfilMunculState();
}

class _ProfilMunculState extends State<ProfilMuncul> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutCubic,
  );
  Timer? _jeda;

  @override
  void initState() {
    super.initState();
    _jeda = Timer(Duration(milliseconds: 80 * widget.urutan), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _jeda?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _a,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.06), end: Offset.zero)
            .animate(_a),
        child: widget.child,
      ),
    );
  }
}
