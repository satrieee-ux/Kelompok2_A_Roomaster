// ignore_for_file: unused_import
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/forms.dart';
import '../../core/widgets/misc.dart';
import '../../core/utils/format.dart';

class _MyItsCard extends StatelessWidget {
  const _MyItsCard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B3A6B),
      body: Container(
        decoration: const BoxDecoration(image: DecorationImage(image: AssetImage('assets/images/bg/myits.jpg'), fit: BoxFit.cover)),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text('myITS', style: T.x(18, 24, FontWeight.w800, const Color(0xFF1E4E9B))),
                    const SizedBox(width: 8),
                    Text('Single Sign-On', style: T.x(16, 24, FontWeight.w500, C.grey800)),
                  ]),
                  child,
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ItsAccount {
  const _ItsAccount(this.email, this.label, this.student);
  final String email, label;
  final bool student;
}

class ItsAccountsScreen extends StatelessWidget {
  const ItsAccountsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    // Akun contoh hanya tampil di mode debug (sesuai Supabase Authentication).
    final accounts = kDebugMode
        ? const [
            _ItsAccount('5026241065@student.its.ac.id', 'Student Account', true),
            _ItsAccount('nanang@sarpras.its.ac.id', 'Education Personnel Account', false),
            _ItsAccount('irvian@tu.its.ac.id', 'Education Personnel Account', false),
            _ItsAccount('vindy@tu.its.ac.id', 'Education Personnel Account', false),
          ]
        : const [
            _ItsAccount('', 'Student Account (@student.its.ac.id)', true),
            _ItsAccount('', 'Education Personnel Account (TU / Sarpras)', false),
          ];
    return _MyItsCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 16),
        Text('Sign In Options', style: T.x(18, 28, FontWeight.w600, C.grey800)),
        const SizedBox(height: 12),
        for (final a in accounts)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () => context.push('/login-its/email', extra: a.email),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(color: a.student ? Colors.white : C.grey50, borderRadius: BorderRadius.circular(12), border: a.student ? Border.all(color: C.grey100) : null),
                child: Row(children: [
                  AppIcon(a.student ? 'user' : 'user-round-check', size: 20, color: C.grey500),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (a.email.isNotEmpty) Text(a.email, style: T.b4(C.grey800).copyWith(fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
                      Text(a.label, style: a.email.isEmpty ? T.b4(C.grey800).copyWith(fontWeight: FontWeight.w500) : T.c2(C.grey500)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        const Divider(color: C.grey100),
        const SizedBox(height: 8),
        AppButton('Back', onPressed: () => context.pop(), variant: BtnVariant.soft, size: BtnSize.medium, expand: true),
      ]),
    );
  }
}