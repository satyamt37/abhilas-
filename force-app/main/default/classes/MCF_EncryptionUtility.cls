public  with sharing class MCF_EncryptionUtility {
    

    private static String getAuthorizedUserSecretKey() {
        MCF_Secret_Key__mdt	 settings = MCF_Secret_Key__mdt.getInstance('SK');
        return settings.SecretKey_Authorized__c;
    }



    private static String getGuestSecretKey() {
        MCF_Secret_Key__mdt	 settings = MCF_Secret_Key__mdt.getInstance('SK');
        return settings.SecretKey__c;
    }



    private static String getProspectSecretKey() {
        MCF_Secret_Key__mdt	 settings = MCF_Secret_Key__mdt.getInstance('SK');
        return settings.PII_Secret_Key__c;
    }
    


    
    @AuraEnabled


    public static String getsignedEncryption(string token) {
        
       // String secretKey;
		

        // Need to analys eteh slowness

     /*   if(GC_Utility.isGuestUser()){
            secretKey = getGuestSecretKey();
        }
        else if(GC_Utility.isProspectivePortalUser()){
            secretKey = getProspectSecretKey();
        }
        else if(GC_Utility.isCustomerPortalUser() || GC_Utility.isDealerPortalUser() || GC_Utility.isInternalPortalUser()){
            secretKey = getAuthorizedUserSecretKey();
        }
        
        Blob key = Blob.valueOf(secretKey.substring(0, 32));  */


        String secretKey = getAuthorizedUserSecretKey();

        Blob key = Blob.valueOf(secretKey.substring(0, 32));



        // Generate a random 16-byte initialization vector (IV)
        Blob iv = Crypto.generateAesKey(128); // 128 bits = 16 bytes
 
        // Decode the token from Base64
        Blob decodedBlob = EncodingUtil.base64Decode(token);
        String decodedToken = decodedBlob.toString();



       // Add timestamp to the decoded token
        Long currentTime = DateTime.now().getTime();
        String tokenWithTimestamp = decodedToken + '::' + currentTime;
        Blob data = Blob.valueOf(tokenWithTimestamp);

        // Encrypt the data using AES256, CBC mode, and PKCS7 padding
        Blob encryptedBlob = Crypto.encrypt('AES256', key, iv, data);

    


        // Encode the encrypted Blob to Base64
        String encryptedData = EncodingUtil.base64Encode(encryptedBlob);

        //hacker shoudlnt able to tamper this token since its securely signed with out secret key

        return EncodingUtil.base64Encode(iv) + '::' + encryptedData;

    }

   
    
    public static String decryptAndValidateToken(String token) {


        //String secretKey;

        //Need to analys eteh slowness

      /*  if(GC_Utility.isGuestUser()){
            secretKey = getGuestSecretKey();
        }
        else if(GC_Utility.isProspectivePortalUser()){
            secretKey = getProspectSecretKey();
        }
        else if(GC_Utility.isCustomerPortalUser() || GC_Utility.isDealerPortalUser() || GC_Utility.isInternalPortalUser()){
            secretKey = getAuthorizedUserSecretKey();
        }
    
        Blob key = Blob.valueOf(secretKey.substring(0, 32));  */

        String secretKey = getAuthorizedUserSecretKey();

        Blob key = Blob.valueOf(secretKey.substring(0, 32));


        
        //if hacker tampered the token from previous method our decryption logic will fail
       // Split the IV and encrypted data
        String[] parts = token.split('::');
        if (parts.size() != 2) {
            throw new AuraHandledException('Invalid token format');
        }

        Blob iv = EncodingUtil.base64Decode(parts[0]);
        Blob encryptedBlob = EncodingUtil.base64Decode(parts[1]);
        

        


       /* String securityKey = getSecretKey(); //createKey key ='';
        
        Blob key = Blob.valueOf(securityKey.substring(0, 32)); */ // Must match the key used in LWC
        
        //Decrypt the data using the same AES settings
        //Blob decryptedBlob = Crypto.decrypt('AES256', key, iv, encryptedBlob);

        Blob decryptedBlob;
        try {
            decryptedBlob = Crypto.decrypt('AES256', key, iv, encryptedBlob);
        } catch (StringException e) {
            throw new AuraHandledException('failed');
        }
        


        // Convert the decrypted Blob to a string
        String decryptedString;
        try {
            decryptedString = decryptedBlob.toString();
        } catch (StringException e) {
            throw new AuraHandledException('failed');
        }



        // Extract the token and timestamp
        String[] tokenParts = decryptedString.split('::');
        if (tokenParts.size() != 2) {
            throw new AuraHandledException('Invalid token');
        }



        String Decyptedtoken;
        Long timestamp = Long.valueOf(tokenParts[1]);



        // Check if the token has expired (1 seconds)
        Long currentTime = DateTime.now().getTime();

        system.debug('Time difference: ' + (currentTime - timestamp));

        if (currentTime - timestamp > 6000) {
            Decyptedtoken = 'failure';
        } else {
            Decyptedtoken = tokenParts[0];
        }

        return Decyptedtoken;
        
    }

}