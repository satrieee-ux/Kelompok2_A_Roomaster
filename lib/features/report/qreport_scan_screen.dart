// ignore_for_file: unused_import
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../app/nav.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text.dart';
import '../../core/utils/format.dart';
import '../../core/utils/pick.dart';
import '../../core/utils/qr_image.dart';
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
import '../../data/room_providers.dart';
import 'room_picker_sheet.dart';

// ---------------------------------------------------------------------
// Scan QR
// ---------------------------------------------------------------------
class QReportScanScreen extends ConsumerStatefulWidget {
  const QReportScanScreen({super.key});
  @override
  ConsumerState<QReportScanScreen> createState() => _ScanState();
}

class _ScanState extends ConsumerState<QReportScanScreen> {
  final _ctrl = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _handling = false;

  Future<void> _resolve(String? code) async {
    if (_handling || code == null || code.trim().isEmpty) return;
    _handling = true;
    try {
      // QR berisi kode_ruangan (boleh berupa URL yang berakhir dengan kode)
      final kode = code.trim().split('/').last;
      final room = await ref.read(roomRepoP).byKode(kode);
      if (!mounted) return;
      if (room == null) {
        showSnack(context, 'QR code not recognized: $kode');
      } else {
        await context.push('/qreporting/report?room=${room.id}');
      }
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      await Future.delayed(const Duration(seconds: 1));
      _handling = false;
    }
  }

  Future<void> _fromImage() async {
    try {
      final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600);
      if (x == null) return;
      final v = await readQrFromImage(await x.readAsBytes());
      if (!mounted) return;
      if (v == null) {
        showSnack(context, 'No QR code found in the image.');
      } else {
        await _resolve(v);
      }
    } catch (_) {
      if (mounted) showSnack(context, 'Unable to read the image. Please try another one.');
    }
  }

  Future<void> _chooseRoom() async {
    final room = await showRoomPicker(context);
    if (room != null && mounted) context.push('/qreporting/report?room=${room.id}');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget corner(Alignment a) => Align(
          alignment: a,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              border: Border(
                top: a.y < 0 ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
                bottom: a.y > 0 ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
                left: a.x < 0 ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
                right: a.x > 0 ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(a.x < 0 && a.y < 0 ? 16 : 0),
                topRight: Radius.circular(a.x > 0 && a.y < 0 ? 16 : 0),
                bottomLeft: Radius.circular(a.x < 0 && a.y > 0 ? 16 : 0),
                bottomRight: Radius.circular(a.x > 0 && a.y > 0 ? 16 : 0),
              ),
            ),
          ),
        );
    return PageShell(
      header: TopAppBar(title: 'QReporting', plain: true, onBack: () => goBack(context)),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      bottom: RoomasterNavBar(active: 'qreport', onSelect: (k) => goStudentNav(context, k)),
      child: Column(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            height: 595,
            child: Stack(children: [
              Positioned.fill(
                child: Container(
                  color: C.grey800,
                  child: MobileScanner(controller: _ctrl, onDetect: (c) => _resolve(c.barcodes.firstOrNull?.rawValue), errorBuilder: (_, e, __) => Center(child: Text('Camera is not available', style: T.b3(Colors.white)))),
                ),
              ),
              Align(alignment: const Alignment(0, -.35), child: SizedBox(width: 230, height: 230, child: Stack(children: [corner(Alignment.topLeft), corner(Alignment.topRight), corner(Alignment.bottomLeft), corner(Alignment.bottomRight)]))),
              Positioned(left: 20, bottom: 36, child: _circle('image', _fromImage)),
              Positioned(right: 20, bottom: 36, child: _circle('history', () => context.push('/qreporting/history'))),
            ]),
          ),
        ),
        const SizedBox(height: 24),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text('Scan or Upload Designated QR from rooms to make a report.', textAlign: TextAlign.center, style: T.b3(C.grey600))),
        const SizedBox(height: 12),
        AppButton('Choose Room Manually', onPressed: _chooseRoom, variant: BtnVariant.soft, size: BtnSize.medium),
      ]),
    );
  }

  Widget _circle(String icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(width: 72, height: 72, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Center(child: AppIcon(icon, size: 28, color: C.primary500))),
      );
}
