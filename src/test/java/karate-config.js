function fn() {

    var env = karate.env || 'dev';

    karate.log('Running tests in environment:', env);

    var config = {};

    if (env == 'dev') {
        config.baseUrl = 'https://jsonplaceholder.typicode.com';
    }

    if (env == 'test') {
        config.baseUrl = 'https://jsonplaceholder.typicode.com';
    }

    if (env == 'staging') {
        config.baseUrl = 'https://jsonplaceholder.typicode.com';
    }

    config.environment = env;

    karate.configure('connectTimeout', 5000);
    karate.configure('readTimeout', 5000);

    return config;
}