// ignore_for_file: unused_import
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/nav.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/bars.dart';
import '../../core/widgets/forms.dart';
import '../../core/widgets/headers.dart';
import '../../core/widgets/misc.dart';
import '../../core/widgets/page.dart';
import '../../core/widgets/status.dart';
import '../../data/models.dart';
import '../../data/auth_providers.dart';
import '../../data/report_providers.dart';
import '../home/common.dart';
import 'sarpras_widgets.dart';

// ---------------------------------------------------------------------
// Dashboard
// ---------------------------------------------------------------------
class SarprasDashboardScreen extends ConsumerWidget {
  const SarprasDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(profileP).valueOrNull;
    final async = ref.watch(sarprasReportsP);
    final resolved = ref.watch(resolvedWeekP).valueOrNull ?? 0;
    Widget stat(String label, int v, {Color? color}) => Expanded(
          child: Container(
            height: 112,
            decoration: sarprasCard(),
            alignment: Alignment.center,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(label, style: T.b4(color ?? C.grey800), textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text('$v', style: T.x(32, 40, FontWeight.w800, color ?? C.grey800)),
            ]),
          ),
        );
    return PageShell(
      header: RoleHomeHeader(heading: '${greeting()}, ${me?.firstName ?? ''}!', search: false, chat: false, notifRoute: '/notifikasi'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      onRefresh: () async {
        ref.invalidate(sarprasReportsP);
        ref.invalidate(resolvedWeekP);
      },
      bottom: StaffNavBar(items: StaffNavBar.sarpras, active: 'dashboard', onSelect: (k) => goSarprasNav(context, k)),
      child: async.when(
        skipLoadingOnReload: true,
        loading: () => const LoadingBox(),
        error: (e, _) => ErrorBox(e, onRetry: () => ref.invalidate(sarprasReportsP)),
        data: (all) {
          final active = all.where((r) => !r.isFinal).toList();
          final inProgress = all.where((r) => r.status == 'diproses' || r.status == 'menunggu_suku_cadang').length;
          final alerts = active.where((r) => r.tingkat == 'berat').length;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Status Summary', style: T.s1(C.primary800)),
            const SizedBox(height: 12),
            Row(children: [stat('Active Issues', active.length), const SizedBox(width: 16), stat('In Progress', inProgress)]),
            const SizedBox(height: 16),
            Row(children: [stat('Resolved this Week', resolved), const SizedBox(width: 16), stat('Priority Alerts', alerts, color: C.secondary500)]),
            const SizedBox(height: 24),
            Text('Active Reports', style: T.s1(C.primary800)),
            const SizedBox(height: 12),
            if (active.isEmpty) const EmptyText('No active reports. Great job!'),
            for (final r in (active..sort((a, b) => (b.tingkat == 'berat' ? 1 : 0).compareTo(a.tingkat == 'berat' ? 1 : 0))).take(3))
              Padding(padding: const EdgeInsets.only(bottom: 16), child: SarprasReportCard(r: r, showPill: true, showPriority: true, onDetails: () => context.push('/sarpras/report/${r.id}'))),
            Center(child: AppButton('See All Reports', onPressed: () => context.go('/sarpras/history'), variant: BtnVariant.soft, size: BtnSize.tiny, iconRight: 'chevron-down')),
          ]);
        },
      ),
    );
  }
}
