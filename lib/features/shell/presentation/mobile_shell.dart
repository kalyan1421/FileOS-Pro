import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import 'widgets/mobile_header.dart';
import 'widgets/mobile_nav_bar.dart';

/// Mobile shell — editorial cinema aesthetic.
///
/// Replaces the original spartan bottom-nav with:
/// - A project-branded header (AMARA · Day 12/45 + notifications + avatar)
/// - A 5-tab bottom nav (Today / Schedule / Money / DPR / More)
/// - The "More" tab opens a draggable sheet with the other modules
///
/// Routes that aren't part of the bottom-nav set (e.g. `/locations`,
/// `/admin`) still render inside this shell — only the bottom-nav
/// highlighting changes.
class MobileShell extends StatelessWidget {
  final Widget child;
  const MobileShell({super.key, required this.child});

  /// Routes that should hide the editorial header (full-screen modules
  /// like the investor portal already provide their own chrome).
  static const _hideHeaderOn = <String>{
    '/auth/login',
    '/auth/otp',
    '/investor/dashboard',
  };

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;
    final showHeader = !_hideHeaderOn.any(currentPath.startsWith);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      body: Column(
        children: [
          if (showHeader)
            SafeArea(
              bottom: false,
              child: MobileHeader(currentPath: currentPath),
            ),
          Expanded(
            child: ColoredBox(
              color: AppColors.bg0,
              child: SafeArea(
                top: !showHeader,
                bottom: false,
                child: child,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: MobileNavBar(currentPath: currentPath),
    );
  }
}
