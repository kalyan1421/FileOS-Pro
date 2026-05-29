import 'package:flutter/material.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/f_phase_placeholder.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FPhasePlaceholder(
      title: 'Documents',
      subtitle: 'Contracts, permits, scripts, receipts, DPRs',
      phase: 'PHASE 6',
      icon: AppIcons.documents,
      upcomingFeatures: [
        'Folder browser: contracts / permits / scripts / receipts / DPRs',
        'Every doc linked to an entity (talent, location, vendor)',
        'Script version history (v1_draft → v2_revision → v3_locked)',
        'Role-based access: salary docs visible only to accountant + producer',
      ],
    );
  }
}
