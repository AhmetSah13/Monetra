import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di.dart';
import 'features/security/data/app_lock_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  final locked = await getIt<AppLockService>().isEnabled();
  runApp(MonetraApp(lockEnabled: locked));
}
