import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app.dart';
import 'core/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Use clean / paths on web instead of #/ hash strategy. Cleaner URLs and
  // sidesteps the CanvasKit canvas-stale quirk when GoRouter swaps children
  // via hash change. No-op on non-web platforms.
  usePathUrlStrategy();
  await SupabaseService.init();
  runApp(const ProviderScope(child: FilmOsApp()));
}
