import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/theme_color.dart';

/// Menyesuaikan status bar (warna ikon, dan theme-color di web) dengan warna bagian atas layar.
/// Warna terang -> ikon gelap; warna gelap -> ikon terang.
class SystemBarTint extends StatefulWidget {
  const SystemBarTint({super.key, required this.color, required this.child});
  final Color color;
  final Widget child;
  @override
  State<SystemBarTint> createState() => _SystemBarTintState();
}

class _SystemBarTintState extends State<SystemBarTint> {
  @override
  void initState() {
    super.initState();
    _apply();
  }

  @override
  void didUpdateWidget(SystemBarTint old) {
    super.didUpdateWidget(old);
    if (old.color != widget.color) _apply();
  }

  void _apply() {
    final c = widget.color;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SystemChrome.setApplicationSwitcherDescription(ApplicationSwitcherDescription(label: 'Roomaster', primaryColor: c.toARGB32() & 0xFFFFFFFF));
      // Di web, tulis langsung ke tag meta theme-color (pembaruan dari Flutter tidak selalu sampai).
      setThemeColor('#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}');
    });
  }

  @override
  Widget build(BuildContext context) {
    final darkBg = widget.color.computeLuminance() < 0.5;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: widget.color,
        statusBarIconBrightness: darkBg ? Brightness.light : Brightness.dark,
        statusBarBrightness: darkBg ? Brightness.dark : Brightness.light,
      ),
      child: widget.child,
    );
  }
}
