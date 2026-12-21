function fn() {
    var env = karate.properties['env']; // get system property 'karate.env'
    karate.log('karate.env system property was:', env);

    if (env === 'dev' || env == null) {
        var config = {
            apiURL: 'https://api.predic8.de/shop/v2'
        }
        /*
        * use below config if you want to run a test globally like tokenGenerator
         */
        //config.authToken = karate.callSingle('classpath:helperFeatures/tokenGenerator.feature', config).authToken
    } else if (env === 'qa') {
        var config = {
            apiURL: 'https://api.predic8.de/shop/v2'
        }
        //config.authToken = karate.callSingle('classpath:helperFeatures/tokenGenerator.feature', config).authToken
    }
    if (karate.properties['apiURL']) {
        config.apiURL = karate.properties['apiURL'];
    }
    return config;
}