public with sharing class GC_CPC_OrderHistoryTableController {
    @AuraEnabled
    public static List<cpc_Order_Temp__c> getHistoryOrdersInfo() {
        /**US - 24927 - CPC record sharing for order history - code starts */
        List<CPC_Program_Access__c> programAccessLists = New  List<CPC_Program_Access__c>();
        List<CPC_Prepaid_Program__c> availablePrograms = new List<CPC_Prepaid_Program__c>(); 
        List<Id> programIds = new List<Id>();
        List<cpc_Order_Temp__c> lstOrders = new List<cpc_Order_Temp__c>();
        Date tempDate;

        Id currentUserId= UserInfo.getUserId();
        User userCountry = [SELECT Id, Portal_Country__c, Country__c FROM User WHERE Id =: currentUserId WITH USER_MODE LIMIT 1];
        Boolean isInternational = isInternationalCountry(userCountry.Portal_Country__c);
        String masterRecordTypeName = [SELECT MasterLabel, DeveloperName FROM gc_CPC_OrderRecordType__mdt WHERE MasterLabel = 'Master Order' LIMIT 1][0].DeveloperName;
        Id masterRecordTypeId = Schema.SObjectType.cpc_Order_Temp__c.getRecordTypeInfosByName().get(masterRecordTypeName).getRecordTypeId();
            
        if(!isInternational){
            programAccessLists=[Select Id,Program__c,User__c from CPC_Program_Access__c where User__c=:currentUserId WITH USER_MODE];
            for(CPC_Program_Access__c PA: programAccessLists){
                programIds.add(PA.Program__c);
            }
            /**US - 24927 - CPC record sharing for order history - code ends */
           lstOrders = [SELECT SubmittedDate__c, Id,Program__c, Program__r.Name, Program__r.CurrencyIsoCode, Total_Amount_Issued__c, 
                        Owner_FullName__c, Order_Status__c, Dealer_Sales_Rep__c,Dealer_Code__c,  Order_Number__c,CreatedById 
                        FROM cpc_Order_Temp__c 
                        WHERE RecordTypeId =: masterRecordTypeId AND Program__c IN :programIds AND CreatedById =:currentUserId 
                        WITH USER_MODE ORDER BY SubmittedDate__c DESC];
            for (cpc_Order_Temp__c o : lstOrders) {
                //tempDate = o.SubmittedDate__c.date().format('dd-MM-yyyy');
                tempDate = (o.SubmittedDate__c != null) ? Date.newInstance(o.SubmittedDate__c.year(), o.SubmittedDate__c.month(), o.SubmittedDate__c.day()) : null;
                o.Dealer_Sales_Rep__c = String.valueOf(tempDate);
                o.Dealer_Code__c = o.Program__r.Name;
            }
        }
        else{
            availablePrograms = [SELECT Id, Name, Country__c, Source__c, CurrencyIsoCode from CPC_Prepaid_Program__c WHERE Allow_Cat_Credits_Upload__c = true WITH USER_MODE];
            for(CPC_Prepaid_Program__c program : availablePrograms){
                programIds.add(program.Id);
            }
            lstOrders = [SELECT SubmittedDate__c, Id,Cat_Credit_Program_ID__c,Cat_Credit_Program_ID__r.Name, Cat_Credit_Program_ID__r.CurrencyIsoCode, 
                         Total_Amount_Issued__c, Owner_FullName__c, Order_Status__c, Dealer_Sales_Rep__c, Dealer_Code__c, Order_Number__c, CreatedById 
                         FROM cpc_Order_Temp__c 
                         WHERE 
                         RecordTypeId =: masterRecordTypeId AND 
                         Cat_Credit_Program_ID__c IN :programIds AND CreatedById =:currentUserId 
                         WITH USER_MODE ORDER BY SubmittedDate__c DESC];
            for (cpc_Order_Temp__c o : lstOrders) {
                //tempDate = o.SubmittedDate__c.date().format('dd-MM-yyyy');
                tempDate = (o.SubmittedDate__c != null) ? Date.newInstance(o.SubmittedDate__c.year(), o.SubmittedDate__c.month(), o.SubmittedDate__c.day()) : null;
                o.Dealer_Sales_Rep__c = String.valueOf(tempDate);
                o.Dealer_Code__c = o.Cat_Credit_Program_ID__r.Name;
            }
        }
        
        return lstOrders;
    }

    // Method to get Custom Metadata for internation Check
    private static Boolean isInternationalCountry(String country){
        if(String.isBlank(country)){
            return false;
        }
        GC_CPC_Countries_Config__mdt userCountryRecord = [SELECT Id, DeveloperName, Source__c, Is_International__c 
                                                                FROM GC_CPC_Countries_Config__mdt 
                                                                    WHERE DeveloperName =: country 
                                                                        WITH USER_MODE LIMIT 1];
        return userCountryRecord.Is_International__c;
    }

    @AuraEnabled(cacheable=true)
    public static Boolean isUserFromIntCountry(){
        User userDetails = [SELECT Portal_Country__c from User Where Id =: UserInfo.getUserId() WITH USER_MODE LIMIT 1];
        return isInternationalCountry(userDetails.Portal_Country__c);
    }
}