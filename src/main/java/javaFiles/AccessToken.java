package javaFiles;

import org.jboss.aerogear.security.otp.Totp;

public class AccessToken {

    /**
     * Get otp.
     *
     * @return new otp every 30 second
     * TOTP_SECRET - get value from maven property
     * <p>
     * Use below code in feature file to execute this class
     * <p>
     * * def accessTokenType = 'javaFiles.AccessToken'
     * * def AccessToken = Java.type(accessTokenType)
     * * def accessToken = new AccessToken()
     * * def otp = accessToken.otp()
     */

    public String otp() {
        final String secret = System.getProperty("TOTP_SECRET");
        final Totp totp = new Totp(secret);
        return totp.now();
    }
}