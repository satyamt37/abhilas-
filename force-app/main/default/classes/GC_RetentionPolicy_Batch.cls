/*<!--
- @author  CAT FI Perficient
- @date    21 MAR 2023
- @group 
-
- @description
- This class is used to delete MCF_Secure_Message_Center__c records 
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 21 MAR 2023     CAT FI Perficient     				  Initial Creation 
-->*/

public class GC_RetentionPolicy_Batch implements Database.Batchable<sObject> {
    String query = 'SELECT Id, Date_and_Time_Sent_to_Inbox__c, Contact__c FROM MCF_Secure_Message_Center__c';

    public GC_RetentionPolicy_Batch(String recId){
        query = query +'where id = \''+recId +'\'';
        
    }
    public GC_RetentionPolicy_Batch(){
        
    }
   
    public Database.QueryLocator start(Database.BatchableContext bc)
    {
        System.debug('Instart');
        return Database.getQueryLocator(query);         
    }
    
    public void execute(Database.BatchableContext bc, List<MCF_Secure_Message_Center__c> smcList)
    {
        System.debug('Inexecute');
        //get country name and GC_Internal_User_Message_Retention_Years__c
        Map<String,Integer> countryMap = new Map<String,Integer>();
        List<TA_Country__c> countrySettingList = [select Name, Country_Code__c, GC_Internal_User_Message_Retention_Years__c from TA_Country__c];
        System.debug('countrySettingList: '+countrySettingList);
        for(TA_Country__c country : countrySettingList) {
            countryMap.put(country.Name, integer.valueof(country.GC_Internal_User_Message_Retention_Years__c));
        }
        System.debug('countryMapList: '+countryMap);
        
        //get country for respective contacts
        List<Id> contactIdList = new List<Id>();
        for(MCF_Secure_Message_Center__c smc : smcList) {
            if(String.isNotBlank(smc.contact__c)){
            	contactIdList.add(smc.contact__c);
            }
        }
        
        List<User> userList = new List<User>();
        userList = [Select Name, Country__c, ContactId From User where ContactId in :contactIdList];
        Map<Id,String> userMap = new Map<Id,String>();
        for(User user : userList) {
            userMap.put(user.ContactId, user.Country__c);
        }
            
        Integer retentionYears = 2;
        List<MCF_Secure_Message_Center__c> recordsToBeDeleted = new List<MCF_Secure_Message_Center__c>();
        List<Id> smcIds = new List<Id>();
        
        for(MCF_Secure_Message_Center__c smc : smcList) {
            if(smc.Date_and_Time_Sent_to_Inbox__c !=null){
               	Date dtToday = Date.today();
               	DateTime dT = smc.Date_and_Time_Sent_to_Inbox__c;
				Date dtOther = date.newinstance(dT.year(), dT.month(), dT.day());
               	Integer noOfYears = dtOther.monthsBetween(dtToday) / 12;
               	System.debug('noOfYears: '+noOfYears);
                
                String countryName = userMap.get(smc.Contact__c);
                System.debug('countryName: '+ countryName);
                retentionYears = countryMap.get(countryName); 
                System.debug('retentionYears: '+ retentionYears);
                
               	if(noOfYears >= retentionYears){
                    smcIds.add(smc.Id);
                   	recordsToBeDeleted.add(smc);
               	}
        	} 
        }
        
        try {
            List<ContentDocumentLink> contentDocLinkList = new List<ContentDocumentLink>();
            if(!smcIds.isEmpty() && !recordsToBeDeleted.isEmpty()){
                contentDocLinkList = [SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN :smcIds];
                List<Id> contentDocIds = new List<Id>();
                for(ContentDocumentLink contentDoc : contentDocLinkList){
                    contentDocIds.add(contentDoc.ContentDocumentId);
                }
                
                List<ContentDocument> contentDocList = new List<ContentDocument>();
                contentDocList = [SELECT Id FROM ContentDocument WHERE Id IN :contentDocIds];
                System.debug('contentDocLinkList: '+ contentDocLinkList);
                System.debug('contentDocList: '+ contentDocList);
                System.debug('recordsToBeDeleted: '+ recordsToBeDeleted);
                
                delete contentDocLinkList;
                delete contentDocList;
                delete recordsToBeDeleted;
            }
            
        } catch (Exception e) {
            System.debug(e);
        }
    }    
    public void finish(Database.BatchableContext bc){
        // execute any post-processing operations
    }  
 
}