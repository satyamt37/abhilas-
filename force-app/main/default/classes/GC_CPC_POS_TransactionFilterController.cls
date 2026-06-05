/**
 * @author Niraj Baghele (Perficient)
 * @date 12/12/2023
 * @description This is in use for 'Gc_CPC_POS_TransactionFilter' component
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * 12-DEC-2023      CAT FI Perficient (Niraj Baghele)       Initial Creation
 * 01-JUL-2024      CAT FI Perficient (Niraj Baghele)       Under 41574, Worked on Existing Transaction Data Table mapping - Sharing Rules
 * 03-OCT-2024      CAT FI Perficient (Dimpy Rangari)       Under US 50716, Added toLabel() to few fields in Query
 * 21-24-OCT-2024   CAT FI Perficient (Clay Phillips)       US 52646
*/

 public with sharing class GC_CPC_POS_TransactionFilterController {
    
    /* In use for 'Gc_CPC_POS_TransactionFilter' component to get 'Transaction Type' picklist values */
    // Added try catch block to method since it's AuraEnabled for US 52646 Clay Phillips 10/24/24
    @AuraEnabled
    public static List<Map<String, String>> getTransactionType() {
        try {
            // String all = System.Label.CPC_POS_All;
            //List<Schema.PicklistEntry> entries = POS_Transaction__c.Transaction_Type__c.getDescribe().getPicklistValues();
            List<Schema.PicklistEntry> entries = POS_Transaction_Details__c.Transaction_Type__c.getDescribe().getPicklistValues();
            List<Map<String, String>> values = new List<Map<String, String>>();
            // Map<String, String> valueMapAll = new Map<String, String>();
            // valueMapAll.put('label', 'All');
            // valueMapAll.put('value', 'All');
            // values.add(valueMapAll);

            for (Schema.PicklistEntry entry : entries) {
                Map<String, String> valueMap = new Map<String, String>();
                valueMap.put('label', entry.getLabel());
                valueMap.put('value', entry.getValue());
                values.add(valueMap);
            }

            return values;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    /* In use for 'Gc_CPC_POS_TransactionFilter' component to get 'Transaction Status' picklist values */
    // Added try catch block to method since it's AuraEnabled for US 52646 Clay Phillips 10/24/24
    @AuraEnabled
    public static List<Map<String, String>> getTransactionStatus() {
        try{
            // String all = System.Label.CPC_POS_All;
            //List<Schema.PicklistEntry> entries = POS_Transaction__c.Transaction_Status__c.getDescribe().getPicklistValues();
            List<Schema.PicklistEntry> entries = POS_Transaction_Details__c.Transaction_Status__c.getDescribe().getPicklistValues();
            List<Map<String, String>> values = new List<Map<String, String>>();
            // Map<String, String> valueMapAll = new Map<String, String>();
            // valueMapAll.put('label', all);
            // valueMapAll.put('value', all);
            // values.add(valueMapAll);
            
            for (Schema.PicklistEntry entry : entries) {
                if (entry.getValue() == 'SystemError') { //US 84371: Eliminate 'SystemError' picklist value
                    continue;
                }
                Map<String, String> valueMap = new Map<String, String>();
                valueMap.put('label', entry.getLabel());
                valueMap.put('value', entry.getValue());
                values.add(valueMap);
            }
            
            return values;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
     
    /* In use for 'Gc_CPC_POS_TransactionFilter' component to get Values for 'Dealer Name' and 'Dealer Location */
    /* Removed contactId parameter and grabbing it via SOQL using the Id from UserInfo.getUserId() for US 52646-Clay Phillips 10/24/2024 */
    // Added try catch block to method since it's AuraEnabled for US 52646 Clay Phillips 10/24/24
    @AuraEnabled
    public static List<POS_Dealer_Locations__c> getValuesForPicklist() {
        try{
            Id userId = UserInfo.getUserId();
            Id contactId = [Select Id, ContactId from user where Id =: userId WITH USER_MODE][0].ContactId;
            //Replaced SECURITY_ENFORCE with USER_MODE for US 52646-Clay Phillips 10/21/2024
            List<POS_Dealer_Locations__c> values = [SELECT Id,
                                                        Dealer_Name__c,
                                                        Dealer_Location_Name__c,
                                                        Dealer_Code__c,
                                                        Dealer_Location_Code__c
                                                        FROM POS_Dealer_Locations__c
                                                        WHERE Contact__c = :contactId
                                                        WITH USER_MODE];
            return values;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    /**
     * @description: In this method, we calling without sharing class to get record data from POS_Transaction_Details__c.
     * @param: type, status, delerNames, dealerLocations, startDate, endDate
     * @return: Record data from POS_Transaction_Details__c.
     **/
    @AuraEnabled
    public static List<POS_Transaction_Details__c> getTransactionDetails(List<String> type, List<String> status, List<String> dealerNames, List<String> dealerLocations, Date startDate, Date endDate){
        try {
            /* START: Sharing Rules for 41574 */
            Set<String> dealerLocationSet = new Set<String>();
            Set<String> dealerNamesSet = new Set<String>();
            Set<String> dealerLocationUnionSet = new Set<String>();
            Set<String> dealerNameUnionSet = new Set<String>();
			dealerLocationSet.addAll(dealerLocations);
            dealerNamesSet.addAll(dealerNames);
            
            // Using the Contact Id from GC_Utility instead of doing a separate query for US 52646-Clay Phillips 10/22/2024 
            // Adding filters on Dealer_Name__c and Dealer_Location_Code__c to improve performance-US 52646, Clay Phillips 10/23/2024 
            List<POS_Dealer_Locations__c> posAccessList = [SELECT Id,
                                                                  Contact__c,
                                                                  Dealer_Location_Name__c,
                                                                  Dealer_Location__c,
                                                                  Dealer_Name__c,
                                                                  Dealer_Location_Code__c
                                                                  FROM POS_Dealer_Locations__c
                                                                  WHERE Contact__c = :GC_Utility.currentUser.ContactId
                                                                  AND (Dealer_Name__c IN :dealerNamesSet 
                                                                        OR Dealer_Location_Code__c IN :dealerLocationSet)
                                                                  WITH USER_MODE];
            

            // Adding if conditional so for loop and getTrxDetails() isn't called if posAccessList is empty-US 52646, Clay Phillips 10/23/2024
            if(posAccessList != null && !posAccessList.isEmpty()){
                for(POS_Dealer_Locations__c loc : posAccessList){
                    String dls = ''; //loc.Dealer_Location_Name__c + ' - ' + loc.Dealer_Location_Code__c;
                    if(dealerLocationSet.contains(loc.Id)){
                        dls = ' - ' + loc.Dealer_Location_Code__c;
                        dealerLocationUnionSet.add(dls);
                    }
                    
                    if(dealerNamesSet.contains(loc.Dealer_Name__c)){
                        dealerNameUnionSet.add(loc.Dealer_Name__c);
                    }                
                }

                List<POS_Transaction_Details__c> dataTransactionDetails = new TrxDetails().getTrxDetails(type, status, dealerNameUnionSet, dealerLocationUnionSet, startDate, endDate);
                return dataTransactionDetails;
            } else{
                return null;
            }
            /* END: Sharing Rules under 41574 */
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    /**
     * @description: Trampoline to "bounce" up into "with sharing" context.
     * @param: type, status, delerNames, dealerLocations, startDate, endDate
     * @return: Record data from POS_Transaction_Details__c.
     **/
    // Made inner class private for US 52646 Clay Phillips 10/24/24
    private without sharing class TrxDetails{
        private List<POS_Transaction_Details__c> getTrxDetails(List<String> type, List<String> status, Set<String> dealerNames, Set<String> dealerLocations, Date startDate, Date endDate){
            
			List<String> filteredStatus = new List<String>(); 
				for (String s : status) {
    				if (s != 'SystemError') { //Eliminating trxDetails with status = 'SystemError'
        				filteredStatus.add(s);
    				}
				}
            
            try {
                String selectQuery = 'select id,Name, Account__r.AccountNumber,Transaction_Date__c,Dealer_Name__c,toLabel(Dealer_Invoice_Type__c),Company_Account_Name__c,Dealer_Location_Name__c,toLabel(Transaction_Status__c) trxStatusValue, Transaction_Status__c, Tender_Amount__c,Dealer_Invoice_Number__c,Credit_Invoice_Number__c,Dealer_Customer_Number__c,Purchase_Order_Number__c,';
                selectQuery += 'Auth_Expiration__c,toLabel(Transaction_Type__c),CreatedBy.Name,CreatedDate,Tender_Amount_Converted__c,Dealer_Invoice_Total_Converted__c,Financing_Offer__c,Financing_Offer__r.Name, Batch_status__c, ';
                selectQuery += 'Transaction_Amount_Formula__c,Approval_Code__c,Online_Order_ID__c,POS_Transaction_Number__r.Invoice_Type__c,POS_Transaction_Number__r.Name,Account__r.Name, Account__r.Corp_Account_Number__c,Transacting_Account_Name__c,Transacting_Account_Number__c,Dealer_Invoice_Total__c,CurrencyIsoCode,Origination_System__c';
                selectQuery += ' FROM ';
                
                String whereQuery = '';
                List<String> locationcode = new List<String>();
                List<String> namedealer = new List<String>();
                      
                if(!type.isEmpty() || !status.isEmpty() || !dealerNames.isEmpty() || !dealerLocations.isEMpty() || startDate != null || endDate != null){
                    whereQuery += ' where ';
                    List<String> filterParameters = new List<String>();
                    if(!type.isEmpty()){
                        filterParameters.add(' Transaction_Type__c IN (\'' + String.join(type, '\', \'') + '\')');
                    }
                    if(!status.isEmpty()){
                        filterParameters.add(' Transaction_Status__c IN (\'' + String.join(filteredStatus, '\', \'') + '\')');
                    }
                    if(!dealerNames.isEmpty()){
                        for(String dealerNameVal : dealerNames){
                            namedealer.add(dealerNameVal.substringBeforeLast('-')?.trim());
                        }
                        filterParameters.add(' Dealer_Name__c IN (\'' + String.join(namedealer, '\', \'') + '\')');
                    }
                    if(!dealerLocations.isEmpty()){
                        for(String dealerLocation : dealerLocations){
                            locationcode.add(dealerLocation.substringAfterLast('-')?.trim());
                        }
                        filterParameters.add(' Dealer_Location_Code__c IN (\'' + String.join(locationcode, '\', \'') + '\')');
                    }
                    if(startDate != null){
                        filterParameters.add(' DAY_ONLY(Transaction_Date__c) >= ' + String.valueOf(startDate));
                    }
                    if(endDate != null){
                        filterParameters.add(' DAY_ONLY(Transaction_Date__c) <= ' + String.valueOf(endDate));
                    }
                    whereQuery += String.join(filterParameters, ' and ');
                }
                
                String query = selectQuery + String.escapeSingleQuotes('POS_Transaction_Details__c') + whereQuery + ' ORDER BY CreatedDate DESC';
                
				System.debug('Transaction_Date__c query >>' + query);  
                
                return Database.query(query);
            } catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }
    }
}