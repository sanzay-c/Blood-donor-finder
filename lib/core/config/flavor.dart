/// Supported build and runtime flavors for Blood Donor Finder.
enum Flavor {
  dev,
  prod;

  /// Environment asset filename loaded by [AppEnv].
  String get envFileName => switch (this) {
        Flavor.dev => '.env.dev',
        Flavor.prod => '.env.prod',
      };

  /// Environment name passed to injectable dependency registration.
  String get injectableEnv => name;

  /// Human-readable display label for the flavor.
  String get displayLabel => switch (this) {
        Flavor.dev => 'dev',
        Flavor.prod => 'prod',
      };
}
