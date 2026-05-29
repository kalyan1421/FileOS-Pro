import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/env.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/f_badge.dart';
import '../../../../core/widgets/f_button.dart';
import '../../../../core/widgets/f_card.dart';
import '../../../../core/widgets/f_text_field.dart';
import '../../../../core/widgets/filmos_mark.dart';
import '../providers/auth_notifier.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  bool _showPhone = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _onGoogle() async {
    await ref.read(authNotifierProvider.notifier).signInWithGoogle();
  }

  Future<void> _onPhoneSubmit() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty) return;
    final formatted = phone.startsWith('+') ? phone : '+91$phone';
    await ref.read(authNotifierProvider.notifier).signInWithPhone(formatted);
    if (mounted && SupabaseService.isInitialized) {
      context.goNamed(RouteNames.otp, extra: formatted);
    }
  }

  void _onDemoMode() {
    ref.read(authNotifierProvider.notifier).enterDemoMode();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authNotifierProvider);

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: FCard(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Logo(),
                  const SizedBox(height: 24),
                  Text('Welcome back', style: AppTextStyles.h1),
                  const SizedBox(height: 6),
                  Text(
                    'Sign in to manage your production',
                    style: AppTextStyles.body.copyWith(color: AppColors.t3),
                  ),
                  const SizedBox(height: 24),
                  if (!Env.hasSupabaseConfig) ...[
                    _DemoBanner(),
                    const SizedBox(height: 20),
                  ],
                  if (auth.error != null) ...[
                    _ErrorBanner(message: auth.error!),
                    const SizedBox(height: 16),
                  ],
                  FButton(
                    label: 'Continue with Google',
                    icon: Icons.g_mobiledata_rounded,
                    onTap: auth.loading ? null : _onGoogle,
                    loading: auth.loading,
                  ),
                  const SizedBox(height: 12),
                  if (!_showPhone)
                    FButton(
                      label: 'Continue with Phone',
                      icon: Icons.phone_iphone_rounded,
                      variant: FButtonVariant.secondary,
                      onTap: () => setState(() => _showPhone = true),
                    )
                  else ...[
                    FTextField(
                      label: 'Phone number',
                      hint: '98765 43210',
                      prefix: '+91 ',
                      prefixIcon: Icons.phone_iphone_rounded,
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 10),
                    FButton(
                      label: 'Send OTP',
                      icon: AppIcons.send,
                      onTap: auth.loading ? null : _onPhoneSubmit,
                      loading: auth.loading,
                    ),
                  ],
                  if (!Env.hasSupabaseConfig) ...[
                    const SizedBox(height: 16),
                    const _Divider(),
                    const SizedBox(height: 16),
                    FButton(
                      label: 'Skip — Demo Mode',
                      icon: AppIcons.fire,
                      variant: FButtonVariant.ghost,
                      onTap: _onDemoMode,
                    ),
                  ],
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'By signing in you agree to FilmOS Terms',
                      style: AppTextStyles.bodySm.copyWith(color: AppColors.t4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: AppRadius.md_,
            color: AppColors.bg2,
            border: Border.all(color: AppColors.b2),
          ),
          child: const FilmOsMark(size: 28),
        ),
        const SizedBox(width: 12),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FilmOS Pro', style: AppTextStyles.h2),
            Text(
              'PRODUCTION OS',
              style:
                  AppTextStyles.labelSm.copyWith(color: AppColors.accent2),
            ),
          ],
        ),
      ],
    );
  }
}

class _DemoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.amberBg,
        borderRadius: AppRadius.md_,
        border: Border.all(color: AppColors.amber.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(AppIcons.info, color: AppColors.amber, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const FBadge('NO BACKEND', variant: BadgeVariant.warning),
                    const SizedBox(width: 6),
                    Text('Supabase not configured',
                        style: AppTextStyles.label
                            .copyWith(color: AppColors.amber)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Real sign-in is disabled. Use "Skip — Demo Mode" to preview the app.',
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.t2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.redBg,
        borderRadius: AppRadius.md_,
        border: Border.all(color: AppColors.red.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(AppIcons.error, color: AppColors.red, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message,
                style: AppTextStyles.bodySm.copyWith(color: AppColors.red)),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.b1, height: 1)),
        const SizedBox(width: 12),
        Text('OR', style: AppTextStyles.labelSm),
        const SizedBox(width: 12),
        const Expanded(child: Divider(color: AppColors.b1, height: 1)),
      ],
    );
  }
}
