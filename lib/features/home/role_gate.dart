// ignore_for_file: unused_import
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/nav.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/bars.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/misc.dart';
import '../../core/widgets/page.dart';
import '../../data/models.dart';
import '../../data/auth_providers.dart';
import '../sarpras/sarpras_dashboard_screen.dart';
import '../tu/tu_dashboard_screen.dart';
import 'home_screen.dart';

/// /menu-utama: pilih tampilan sesuai peran.
class RoleGate extends ConsumerWidget {
  const RoleGate({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(profileP);
    return p.when(
      skipLoadingOnReload: true,
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: ErrorBox(e, onRetry: () => ref.invalidate(profileP)))),
      data: (profile) {
        if (profile == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        switch (profile.peran) {
          case 'tu':
            return const TuDashboardScreen();
          case 'sarpras':
            return const SarprasDashboardScreen();
          default:
            return const HomeScreen();
        }
      },
    );
  }
}
