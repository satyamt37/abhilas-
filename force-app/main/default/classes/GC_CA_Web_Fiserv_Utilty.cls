/**
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2025-06-05
 *  @description    :   This is the utility class for Fiserv APIs
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * May 08 2025      Rajesh Meda                             Initial Creation
 * May 10 2025      Rajesh Meda                             Added hasFiservResponseError method
**/
public with sharing class GC_CA_Web_Fiserv_Utilty {
    // Custom exception class for Fiserv conversion errors
    public class FiservConversionException extends Exception {}
    public static string getFiservAccountNumberPrefix(Account acct) {
        return (acct.Account_Classification_TSYS__c == 'Individual') ? '000' : '999';
    }
    
    public static string convertSFAmountInDollarsToFiservAmountInCents(String sfAmountVal) {
        //As Per Fiserv API Docs - https://developer.fiserv.com/product/FirstVisionEMEA/docs/?path=docs/get-started.md&branch=main&gettingStarted=true
        //Amount Fields: Unless otherwise specified all amount fields are returned in cents or pence or equivalent.
        if(String.isBlank(sfAmountVal)) {
            throw new FiservConversionException('Amount value cannot be blank');
        }
        
        try {
            Decimal sfAmountDecimalVal = Decimal.ValueOf(sfAmountVal.trim());
            Long amountInCents = (sfAmountDecimalVal * 100).longValue();
            return String.valueOf(amountInCents);
        } catch(Exception e) {
            System.debug('Error converting SF amount to Fiserv: ' + e.getMessage());
            throw new FiservConversionException('Failed to convert Salesforce dollar amount to Fiserv cents: ' + e.getMessage());
        }
    }
    
    public static string convertFiservAmountInCentsToAmountInDollars(String fiservAmountInCentsStrVal) {
        //As Per Fiserv API Docs - https://developer.fiserv.com/product/FirstVisionEMEA/docs/?path=docs/get-started.md&branch=main&gettingStarted=true
        //Amount Fields: Unless otherwise specified all amount fields are returned in cents or pence or equivalent.
        if(String.isBlank(fiservAmountInCentsStrVal)) {
            throw new FiservConversionException('Fiserv amount value cannot be blank');
        }
        
        try {
            Decimal amountInCents = Decimal.ValueOf(fiservAmountInCentsStrVal.trim());
            Decimal amountInDollars = amountInCents.divide(100, 2);
            return String.valueOf(amountInDollars);
        } catch(Exception e) {
            System.debug('Error converting Fiserv amount to SF: ' + e.getMessage());
            throw new FiservConversionException('Failed to convert Fiserv cents to dollars: ' + e.getMessage());
        }
    }
    public static string convertFiservDateToSFDate(String fiservDateVal) {
        //As Per Fiserv API Docs - https://developer.fiserv.com/product/FirstVisionEMEA/docs/?path=docs/get-started.md&branch=main&gettingStarted=true
        //All date fields (Request and Response) will be Gregorian - BasicISO (YYYYMMDD) unless mentioned otherwise.
        if(String.isBlank(fiservDateVal) || fiservDateVal.length() != 8) {
            throw new FiservConversionException('Fiserv date value must be in YYYYMMDD format');
        }
        
        try {
            String year = fiservDateVal.substring(0, 4);
            String month = fiservDateVal.substring(4, 6);
            String day = fiservDateVal.substring(6, 8);
            
            return year + '-' + month + '-' + day; // ISO format: YYYY-MM-DD
        } catch(Exception e) {
            System.debug('Error converting date: ' + e.getMessage());
            throw new FiservConversionException('Failed to convert Fiserv date: ' + e.getMessage());
        }
    }
    
    /**
     * @description Checks if a Fiserv API response contains error indicators
     * @param statusCode The HTTP status code from the response
     * @param responseMap The deserialized response body as a Map
     * @return Boolean True if the response contains errors, false otherwise
     */
    //74148
    public static Boolean hasErrorInFiservResponse(Integer statusCode, Map<String, Object> responseMap) {
        return statusCode != 200 
            || responseMap.containsKey('errorCode') 
            || responseMap.containsKey('message');
    }
}