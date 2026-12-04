// ignore_for_file: unused_import
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models.dart';
import 'auth_providers.dart';
import 'booking_providers.dart';
import 'chat_providers.dart';
import 'notif_providers.dart';
import 'report_providers.dart';
import 'room_providers.dart';

/// Muat ulang semua data yang sering berubah (pull-to-refresh, logout).
void refreshAll(WidgetRef ref) {
  for (final p in [myBookingsP, upcomingP, myReportsP, tuBookingsP, sarprasReportsP, resolvedWeekP, notifsP, conversationsP, unreadNotifP, unreadChatP, roomsP, profileStatsP]) {
    ref.invalidate(p);
  }
}

/// Setelah aksi pada booking (buat, kirim, batal, check-in/out, tinjau TU).
/// [rooms] true bila status ruangan (sedang dipakai / rating) ikut berubah.
void refreshBookings(WidgetRef ref, {bool rooms = false}) {
  for (final p in [myBookingsP, upcomingP, tuBookingsP, profileStatsP, notifsP, unreadNotifP]) {
    ref.invalidate(p);
  }
  if (rooms) ref.invalidate(roomsP);
}

/// Setelah aksi pada laporan kerusakan (kirim laporan, ubah status Sarpras).
void refreshReports(WidgetRef ref) {
  for (final p in [myReportsP, sarprasReportsP, resolvedWeekP, profileStatsP, notifsP, unreadNotifP]) {
    ref.invalidate(p);
  }
}
