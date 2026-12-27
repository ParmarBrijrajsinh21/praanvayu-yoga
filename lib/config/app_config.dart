class AppConfig {
  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static const bool isProd = appEnv == 'prod';

  static const String appName = isProd
      ? 'Brij Praanvayu Yoga Studio'
      : '[DEV] Brij Praanvayu Yoga Studio';

  static const String catalogueUrl = isProd
      ? 'https://parmarbrijrajsinh21.github.io/praanvayu-yoga/data/catalogue.json'
      : 'https://parmarbrijrajsinh21.github.io/praanvayu-yoga/data/catalogue_dev.json';
}
