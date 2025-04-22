package javaFiles;

import org.apache.commons.codec.binary.Base64;

public class DecodeJWT {
    /**
     * Decode any jwt token using this class
     * <p>
     * Use below code in feature file to execute this class
     * <p>
     * * def decodeJWT = 'javaFiles.DecodeJWT'
     * * def Decoder = Java.type(decodeJWT)
     * * def decoder = new Decoder()
     */

    public String decodeJWT(String jwtToken, int index) {
        // index 0 to get jwt header, 1 to get jwt body, 2 to get jwt signature
        String[] split_string = jwtToken.split("\\.");
        String base64EncodedHeader = split_string[index];
        Base64 base64Url = new Base64(true);
        return new String(base64Url.decode(base64EncodedHeader));
    }
}
