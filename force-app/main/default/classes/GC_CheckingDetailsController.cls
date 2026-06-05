public with sharing class GC_CheckingDetailsController {

    public class EncryptedAccountResponse {
        @AuraEnabled
        public string encryptedAccountNumber {get;set;}
        @AuraEnabled
        public string maskedAccountNumber {get;set;}
    }

    /**
    *
    * @description encrypts an account number
    *
    * @param payorAccountNumber the account number to be encrypted
    *
    * @return a EncryptedAccountResponse object that contains the encrpted version of the account
    *         number and the masked version of it
    *
    */
    @AuraEnabled
    public static EncryptedAccountResponse  encrypt(string payorAccountNumber)
    {
        EncryptedAccountResponse response = new EncryptedAccountResponse();
        response.encryptedAccountNumber = GC_Utility.encryptParameters(payorAccountNumber);
        response.maskedAccountNumber = GC_Utility.mask(payorAccountNumber);
        return response;

    }
}