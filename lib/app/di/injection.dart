import 'package:blood_donor_finder/app/di/injection.config.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

/// Global service locator instance.
final GetIt getIt = GetIt.instance;

/// Initializes dependency injection for the given [env] (`dev` or `prod`).
@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: false,
  asExtension: true,
)
Future<void> configureDependencies(String env) async {
  await getIt.init(environment: env);
}
