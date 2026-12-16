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
import 'check_widgets.dart';

const _checklist = ['Trash bins emptied', 'All surfaces wiped down', 'Floors swept and vacuumed', 'Personal belongings removed', 'Lights and electronics turned off'];

class CheckOutScreen extends ConsumerStatefulWidget {
  const CheckOutScreen({super.key, required this.id});
  final int id;
  @override
  ConsumerState<CheckOutScreen> createState() => _CheckOutState();
}

class _CheckOutState extends ConsumerState<CheckOutScreen> with MediaPicking {
  final _notes = TextEditingController();
  final _checked = <String>{};
  bool _busy = false;

  Future<void> _go() async {
    if (_checked.length < _checklist.length) {
      showSnack(context, 'Please complete the cleanliness checklist.');
      return;
    }
    final ok = await showConfirmDialog(context, title: 'Are you sure?', message: 'Before proceeding, make sure that your check-out is aligned with Roomasters’ Terms and Conditions.', confirmLabel: 'Proceed');
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(bookingRepoP).checkOut(widget.id, _notes.text.trim(), _checked.toList(), files);
      refreshBookings(ref, rooms: true);
      ref.invalidate(bookingP(widget.id));
      if (mounted) context.go('/checkout/${widget.id}/success');
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      header: TopAppBar(title: 'Check-Out', onBack: () => goBack(context), onEnd: null),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      bottom: ActionBar(color: C.grey100, bordered: false, note: 'By checking out, you agree to the facility usage terms and conditions.', children: [AppButton('Check Out', onPressed: _busy ? null : _go, expand: true, loading: _busy)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Check-Out Process', style: T.h5()),
        const SizedBox(height: 4),
        Text('Please complete the final cleanliness verification and submit a photo of the room condition before concluding your session.', style: T.b3(C.grey600)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          decoration: BoxDecoration(color: C.grey50, borderRadius: BorderRadius.circular(12), border: Border.all(color: C.grey300), boxShadow: C.shadowCard),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Cleanliness Checklist', style: T.b4()),
            const SizedBox(height: 4),
            for (var i = 0; i < _checklist.length; i++)
              Container(
                height: 56,
                decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: C.grey200))),
                child: AppCheckbox(checked: _checked.contains(_checklist[i]), label: _checklist[i], rightSide: true, muted: true, onChanged: (v) => setState(() => v ? _checked.add(_checklist[i]) : _checked.remove(_checklist[i]))),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        const Divider(color: C.grey300),
        const SizedBox(height: 16),
        Text('Final Condition Documentation', style: T.s1()),
        const SizedBox(height: 4),
        Text('Capture the state of the room to ensure compliance with facility standards.', style: T.b3(C.grey600)),
        const SizedBox(height: 16),
        ConditionForm(files: files, onCamera: camera, onGallery: gallery, onRemove: (i) => setState(() => files.removeAt(i)), notes: _notes),
      ]),
    );
  }
}
