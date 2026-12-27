class AppConfig {
  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'Brij',
  );

  static const bool isProd = appEnv == 'prod';

  static const String appName = isProd
      ? 'Brij Praanvayu Yoga Studio'
      : 'Brij Praanvayu Yoga Studio';

  static const String catalogueUrl =
      'https://parmarbrijrajsinh21.github.io/praanvayu-yoga/data/catalogue.json';
}
