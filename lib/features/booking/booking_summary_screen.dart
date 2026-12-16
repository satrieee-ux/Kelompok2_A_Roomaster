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
import '../../data/refresh_all.dart';
import '../../data/room_providers.dart';

const _termsNote = 'All Bookings are managed according to the facility usage terms and conditions.';

// ---------------------------------------------------------------------
// Booking summary (detail) + aksi sesuai status
// ---------------------------------------------------------------------
List<TimelineItem> bookingTimeline(Booking b) {
  const r = 'Awaiting TU Admin approval.';
  switch (b.status) {
    case 'draft':
      return const [TimelineItem('pencil', StepMode.current, 'Draft Saved', 'Finish and submit your booking.'), TimelineItem('hourglass', StepMode.todo, 'Review', r), TimelineItem('calendar-check', StepMode.todo, 'Confirmed', 'Final schedule locked.')];
    case 'pending':
      return const [TimelineItem('check', StepMode.done, 'Application Received', 'System verified submission.'), TimelineItem('hourglass', StepMode.current, 'Pending Review', r), TimelineItem('calendar-check', StepMode.todo, 'Confirmed', 'Final schedule locked.')];
    case 'revisi':
      return [const TimelineItem('check', StepMode.done, 'Application Received', 'System verified submission.'), TimelineItem('alert-circle', StepMode.current, 'Revision Requested', b.catatanTu ?? 'Please update your documents.'), const TimelineItem('calendar-check', StepMode.todo, 'Confirmed', 'Final schedule locked.')];
    case 'disetujui':
      return const [TimelineItem('check', StepMode.done, 'Application Received', 'System verified submission.'), TimelineItem('hourglass', StepMode.done, 'Review Done', 'Approved by TU Admin.'), TimelineItem('calendar-check', StepMode.current, 'Confirmed', 'Check-in to your room 30 Minute before the booking time.')];
    case 'berlangsung':
      return const [TimelineItem('check', StepMode.done, 'Review Done', 'Approved by TU Admin.'), TimelineItem('door-open', StepMode.current, 'In Use', 'Remember to check-out before your time ends.'), TimelineItem('calendar-check', StepMode.todo, 'Completed', 'Room returned.')];
    case 'selesai':
      return const [TimelineItem('check', StepMode.done, 'Review Done', 'Approved by TU Admin.'), TimelineItem('door-open', StepMode.done, 'Room Used', 'Checked in and out.'), TimelineItem('calendar-check', StepMode.done, 'Completed', 'Thank you for using Roomaster.')];
    case 'ditolak':
      return [const TimelineItem('check', StepMode.done, 'Application Received', 'System verified submission.'), TimelineItem('x', StepMode.current, 'Rejected', b.catatanTu ?? 'Rejected by TU Admin.'), const TimelineItem('calendar-check', StepMode.todo, 'Confirmed', 'Not applicable.')];
    default:
      return const [TimelineItem('x', StepMode.current, 'Cancelled', 'This booking was cancelled.')];
  }
}

class BookingSummaryScreen extends ConsumerWidget {
  const BookingSummaryScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(bookingP(id));
    return async.when(
      skipLoadingOnReload: true,
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(appBar: AppBar(), body: Center(child: ErrorBox(e, onRetry: () => ref.invalidate(bookingP(id))))),
      data: (b) {
        // Peminjaman yang dibatalkan tidak boleh dilihat pengguna.
        if (b.status == 'dibatalkan') {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('Booking not found.', style: T.s1(C.grey700), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text('This booking is no longer available.', style: T.b3(C.grey500), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  AppButton('Back to Bookings', onPressed: () => goBack(context, '/bookings')),
                ]),
              ),
            ),
          );
        }
        final room = ref.watch(roomP(b.idRuangan)).valueOrNull;
        final docs = ref.watch(bookingDocsP(id)).valueOrNull ?? const <BookingDoc>[];
        final today = DateTime.now();
        final isToday = b.tanggal.year == today.year && b.tanggal.month == today.month && b.tanggal.day == today.day;
        final canCancel = const {'draft', 'pending', 'revisi', 'disetujui'}.contains(b.status);
        final actions = <Widget>[
          if (b.status == 'revisi') AppButton('Update Documents', onPressed: () => context.push('/booking/${b.id}/dokumen'), expand: true),
          if (b.status == 'disetujui' && isToday) AppButton('Check-In', onPressed: () => context.push('/checkin/${b.id}'), expand: true),
          if (b.status == 'berlangsung') AppButton('Check-Out', onPressed: () => context.push('/checkout/${b.id}'), expand: true),
          AppButton('Done', onPressed: () => goBack(context, '/bookings'), variant: (b.status == 'revisi') ? BtnVariant.secondary : BtnVariant.primary, expand: true),
          if (b.status == 'selesai' && !b.sudahDiulas)
            AppButton('Review Room', onPressed: () async {
              final r = await showReviewSheet(context);
              if (r == null) return;
              try {
                await ref.read(bookingRepoP).review(b.id, r.rating, r.comment);
                ref.invalidate(bookingP(id));
                ref.invalidate(roomReviewsP(b.idRuangan));
                if (context.mounted) showSnack(context, 'Thanks for your review!');
              } catch (e) {
                if (context.mounted) showSnack(context, friendlyError(e));
              }
            }, variant: BtnVariant.secondary, expand: true),
          if (canCancel)
            AppButton('Cancel Booking', onPressed: () async {
              final ok = await showConfirmDialog(context, title: 'Cancel Booking?', message: 'This booking will be cancelled.', confirmLabel: 'Yes', cancelLabel: 'No');
              if (!ok) return;
              try {
                await ref.read(bookingRepoP).cancel(b.id);
                refreshBookings(ref, rooms: true);
                ref.invalidate(bookingP(id));
              } catch (e) {
                if (context.mounted) showSnack(context, friendlyError(e));
              }
            }, variant: BtnVariant.outline, expand: true),
        ];
        return PageShell(
          header: TopAppBar(title: 'Booking Summary', onBack: () => goBack(context, '/bookings'), onEnd: () => context.go('/menu-utama')),
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          onRefresh: () async {
            ref.invalidate(bookingP(id));
            ref.invalidate(bookingDocsP(id));
          },
          bottom: ActionBar(note: _termsNote, children: actions),
          child: Column(children: [
            StatusBanner(b.uiStatus, label: b.uiLabel, updated: Fmt.ago(b.tanggalPengajuan ?? b.tanggal)),
            const SizedBox(height: 16),
            InfoCard(
              title: 'Facility Information',
              trailing: Text('Booking #${b.kode}', style: T.c3(C.grey500)),
              titleStyle: T.s2(),
              children: [
                KeyValue('Room Name', b.namaRuangan, valueStyle: T.s1()),
                KeyValue('Location', b.lokasi ?? b.departemenRuangan ?? '-', valueStyle: T.b3()),
                KeyValue('Capacity', Fmt.capacityLong(b.kapasitas), icon: 'users'),
                if (room != null && room.fasilitas.isNotEmpty)
                  KeyValue('Facilities Included', null, child: Wrap(runSpacing: 8, children: [
                    for (final f in room.fasilitas)
                      SizedBox(width: (MediaQuery.sizeOf(context).width - 48 - 40 - 16) / 2, child: Row(children: [AppIcon(f.ikon, size: 20), const SizedBox(width: 8), Flexible(child: Text(f.nama, style: T.b3()))])),
                  ])),
              ],
            ),
            const SizedBox(height: 16),
            InfoCard(title: 'Schedule', children: [
              KeyValue('Date', Fmt.dateLong(b.tanggal), valueStyle: T.b1()),
              KeyValue('Time', Fmt.rangeHours(b.mulai, b.selesai), valueStyle: T.b1()),
            ]),
            const SizedBox(height: 16),
            InfoCard(title: 'Recent Activity', titleStyle: T.s1(), children: [ActivityTimeline(items: bookingTimeline(b))]),
            const SizedBox(height: 16),
            InfoCard(title: 'Activity Details', children: [
              KeyValue('Activity Name', b.namaKegiatan, valueStyle: T.b2().copyWith(fontWeight: FontWeight.w600)),
              KeyValue('Description', b.tujuan, valueStyle: T.b3()),
            ]),
            const SizedBox(height: 16),
            InfoCard(title: 'Supporting Documents', gap: 16, children: [
              if (docs.isEmpty) Text('No documents attached.', style: T.b3(C.grey500)),
              for (final d in docs)
                GestureDetector(
                  onTap: () async {
                    final url = await StorageUrls.signedUrl('dokumen', d.path);
                    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                  },
                  child: FileCard(name: d.nama, size: Fmt.fileSize(d.ukuran)),
                ),
            ]),
          ]),
        );
      },
    );
  }
}
