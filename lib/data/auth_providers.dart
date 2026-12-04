// ignore_for_file: unused_import
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models.dart';
import 'auth_repo.dart';

final authRepoP = Provider((_) => AuthRepo());

final authStateP = StreamProvider<AuthState>((_) => Supabase.instance.client.auth.onAuthStateChange);

/// ID pengguna saat ini. Provider hanya memberi tahu pendengar bila nilainya berubah,
/// jadi event auth lain (token refresh, dsb.) tidak memicu pengambilan ulang data.
final userIdP = Provider<String?>((ref) {
  ref.watch(authStateP);
  return Supabase.instance.client.auth.currentUser?.id;
});

/// Profil pengguna login; null bila belum login.
final profileP = FutureProvider<Profile?>((ref) async {
  ref.watch(userIdP);
  return ref.read(authRepoP).profile();
});

final profileStatsP = FutureProvider<Map<String, int>>((ref) async {
  final p = await ref.watch(profileP.future);
  if (p == null) return {};
  return ref.read(authRepoP).stats(p.peran);
});
