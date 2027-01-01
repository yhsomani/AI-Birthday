import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ai_birthday/core/core_providers.dart' as core;
import 'data_export_page.dart';

/// Route adapter that supplies the app-owned database and logger to the
/// existing export workflow. Export remains a presentation concern of Settings.
class DataExportScreen extends ConsumerWidget {
  const DataExportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DataExportPage(
      database: ref.watch(core.databaseProvider),
      logger: ref.watch(core.loggerProvider),
    );
  }
}
