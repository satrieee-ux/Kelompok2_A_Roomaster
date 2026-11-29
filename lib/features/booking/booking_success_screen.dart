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
import '../../core/widgets/success_page.dart';
import '../../data/booking_providers.dart';

class BookingSuccessScreen extends ConsumerWidget {
  const BookingSuccessScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = ref.watch(bookingP(id)).valueOrNull;
    return SuccessPage(
      title: 'Request Submitted',
      top: 95,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text.rich(
          TextSpan(style: T.b1(C.grey600), children: [
            const TextSpan(text: 'Your room booking is currently '),
            TextSpan(text: 'Pending', style: T.b2(C.grey800)),
            const TextSpan(text: ' Review. You will be notified once the administrator approves your request.'),
          ]),
          textAlign: TextAlign.center,
        ),
      ),
      timeline: const [
        TimelineItem('check', StepMode.done, 'Application Received', 'System verified submission.'),
        TimelineItem('hourglass', StepMode.current, 'Pending Review', 'Awaiting TU Admin approval.'),
        TimelineItem('calendar-check', StepMode.todo, 'Confirmation', 'Final schedule locked.'),
      ],
      actions: [
        AppButton('View Booking Details', onPressed: () => context.go('/bookings/$id'), variant: BtnVariant.secondary, iconRight: 'arrow-right', expand: true),
        AppButton('Back to Home', onPressed: () => context.go('/menu-utama'), iconLeft: 'home', expand: true),
      ],
    );
  }
}
