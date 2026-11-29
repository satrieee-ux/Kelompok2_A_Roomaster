// ignore_for_file: unused_import
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/nav.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text.dart';
import '../../core/utils/format.dart';
import '../../core/utils/pick.dart';
import '../../core/utils/storage_url.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/bars.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/forms.dart';
import '../../core/widgets/headers.dart';
import '../../core/widgets/misc.dart';
import '../../core/widgets/page.dart';
import '../../core/widgets/popups.dart';
import '../../core/widgets/status.dart';
import '../../core/widgets/tabs.dart';
import '../../data/models.dart';
import '../../data/booking_providers.dart';

// ---------------------------------------------------------------------
// Langkah 2: Dokumen pendukung
// ---------------------------------------------------------------------
class BookingDocsScreen extends ConsumerStatefulWidget {
  const BookingDocsScreen({super.key, required this.id});
  final int id;
  @override
  ConsumerState<BookingDocsScreen> createState() => _DocsState();
}

class _DocsState extends ConsumerState<BookingDocsScreen> {
  String? _busy;

  Future<void> _upload(String jenis) async {
    try {
      final f = await pickDocument();
      if (f == null) return;
      setState(() => _busy = jenis);
      await ref.read(bookingRepoP).uploadDoc(widget.id, jenis, f);
      ref.invalidate(bookingDocsP(widget.id));
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(bookingDocsP(widget.id));
    final b = ref.watch(bookingP(widget.id)).valueOrNull;
    final docs = async.valueOrNull ?? const <BookingDoc>[];
    BookingDoc? of(String j) => docs.where((d) => d.jenis == j).firstOrNull;
    final ktm = of('ktm_ktp'), surat = of('surat_kegiatan');
    final all = ktm != null && surat != null;
    return PageShell(
      header: TopAppBar(title: 'Booking', onBack: () => goBack(context), endIcon: 'x', onEnd: () => b == null ? context.go('/menu-utama') : openRoom(context, b.idRuangan)),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      bottom: DocBar(onContinue: all ? () => context.push('/booking/${widget.id}/ringkasan') : null),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const BookingStepper(step: 2),
        const SizedBox(height: 32),
        Text('Supporting Documents', style: T.h5()),
        const SizedBox(height: 2),
        Text('Please upload any required identification, permits, or supporting letters for your reservation.', style: T.b1(C.grey500)),
        const SizedBox(height: 28),
                Text('Please upload any required identification, permits, or supporting letters for your reservation.', style: T.b1(C.grey500)),
        if (b != null && b.status == 'draft') ...[
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => context.push('/rooms/${b.idRuangan}/book?draft=${b.id}'),
            child: Text('Edit booking details', style: T.b4(C.primary500).copyWith(decoration: TextDecoration.underline)),
          ),
        ],
        const SizedBox(height: 28),
        Text('Uploaded Files', style: T.s1().copyWith(fontWeight: FontWeight.w500)),
        const SizedBox(height: 16),
        if (async.isLoading && docs.isEmpty) const LoadingBox(height: 120),
        DocSlot(label: 'KTM/KTP', fileName: ktm?.nama, fileSize: ktm?.ukuran, busy: _busy == 'ktm_ktp', onUpload: () => _upload('ktm_ktp'), onRemove: ktm == null ? null : () async {
          await ref.read(bookingRepoP).removeDoc(ktm);
          ref.invalidate(bookingDocsP(widget.id));
        }),
        const SizedBox(height: 18),
        DocSlot(label: 'Surat Peminjaman', fileName: surat?.nama, fileSize: surat?.ukuran, busy: _busy == 'surat_kegiatan', onUpload: () => _upload('surat_kegiatan'), onRemove: surat == null ? null : () async {
          await ref.read(bookingRepoP).removeDoc(surat);
          ref.invalidate(bookingDocsP(widget.id));
        }),
      ]),
    );
  }
}
