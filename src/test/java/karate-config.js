function fn() {
  var env = karate.env;
  var baseUrl = '';

  if (!env) {
    env = 'dev';
  }

  karate.log('karate.env system property was:', env);

  if (env == 'dev') {
    baseUrl = 'https://serverest.dev';
  } else if (env == 'cert') {
    baseUrl = 'https://serverest.qa';
  }

  var config = {
    env: env,
    baseUrl: baseUrl,
  };

  // Configuraciones globales de Karate
  karate.configure('logPrettyRequest', true);
  karate.configure('logPrettyResponse', true);

  return config;
}
