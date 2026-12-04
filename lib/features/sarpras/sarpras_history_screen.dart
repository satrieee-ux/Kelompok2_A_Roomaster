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
import '../../data/report_providers.dart';
import '../home/common.dart';
import 'sarpras_widgets.dart';

// ---------------------------------------------------------------------
// History
// ---------------------------------------------------------------------
class SarprasHistoryScreen extends ConsumerStatefulWidget {
  const SarprasHistoryScreen({super.key});
  @override
  ConsumerState<SarprasHistoryScreen> createState() => _HistState();
}

class _HistState extends ConsumerState<SarprasHistoryScreen> {
  final _q = TextEditingController();
  int _tab = 0;

  bool _match(Report r) {
    final q = _q.text.trim().toLowerCase();
    if (q.isNotEmpty && !('${r.namaRuangan} ${r.kodeRuangan} ${r.nomor} ${r.deskripsi} ${r.namaPelapor}').toLowerCase().contains(q)) return false;
    switch (_tab) {
      case 1:
        return r.status == 'pending' || r.status == 'ditinjau';
      case 2:
        return r.status == 'diproses' || r.status == 'menunggu_suku_cadang';
      case 3:
        return r.status == 'selesai';
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(sarprasReportsP);
    const tabs = ['All', 'Pending', 'In Progress', 'Resolved'];
    return PageShell(
      header: Column(mainAxisSize: MainAxisSize.min, children: [
        RoleHomeHeader(heading: 'Reports History', chat: false, controller: _q, onChanged: (_) => setState(() {})),
        Container(
          color: C.grey100,
          padding: const EdgeInsets.only(top: 20, bottom: 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(children: [
              for (var i = 0; i < tabs.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: GestureDetector(
                    onTap: () => setState(() => _tab = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(color: _tab == i ? C.primary900 : C.grey200, borderRadius: BorderRadius.circular(999), boxShadow: _tab == i ? [BoxShadow(color: C.primary500.withOpacity(.35), blurRadius: 8)] : null),
                      child: Text(tabs[i], style: T.b4(_tab == i ? Colors.white : C.primary500)),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ]),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      onRefresh: () async => ref.invalidate(sarprasReportsP),
      bottom: StaffNavBar(items: StaffNavBar.sarpras, active: 'history', onSelect: (k) => goSarprasNav(context, k)),
      child: async.when(
        skipLoadingOnReload: true,
        loading: () => const LoadingBox(),
        error: (e, _) => ErrorBox(e, onRetry: () => ref.invalidate(sarprasReportsP)),
        data: (all) {
          final list = all.where(_match).toList();
          if (list.isEmpty) return const EmptyText('No reports found.');
          return Column(children: [
            for (final r in list) Padding(padding: const EdgeInsets.only(bottom: 16), child: SarprasReportCard(r: r, showPill: true, onDetails: () => context.push('/sarpras/report/${r.id}'))),
          ]);
        },
      ),
    );
  }
}
