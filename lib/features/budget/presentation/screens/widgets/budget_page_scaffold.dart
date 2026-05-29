import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/utils/responsive.dart';
import 'budget_tab_bar.dart';

/// Common layout for every screen in the budget module — fills the viewport,
/// pads, hosts the sub-nav tab bar, then the page's own scrollable content.
class BudgetPageScaffold extends StatelessWidget {
  final Widget child;
  final Widget? trailing;
  const BudgetPageScaffold({super.key, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = isMobile ? AppSpacing.lg : AppSpacing.xxl;
    return ColoredBox(
      color: AppColors.bg0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, isMobile ? 14 : 18, hPad, 12),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: BudgetTabBar(),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: trailing!,
                        ),
                      ],
                    ],
                  )
                : Row(
                    children: [
                      const BudgetTabBar(),
                      const Spacer(),
                      if (trailing != null) trailing!,
                    ],
                  ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(hPad, 0, hPad, AppSpacing.xxl),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
