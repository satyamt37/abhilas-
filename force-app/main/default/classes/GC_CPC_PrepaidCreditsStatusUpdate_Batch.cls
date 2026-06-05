/*
 * Author: Niraj Baghele (Perficient)
 * 08/19/2022
 * Description : Batch Class to Update Prepaid Credits Status
 * 
 * 04/23/2025 [GB] Update class removing time filter and adding new start Parameters
 */

 public class GC_CPC_PrepaidCreditsStatusUpdate_Batch implements Database.Batchable<sObject>, Schedulable
{
    Integer batchSize = 200;
    String cycleBatch;

    // Schedulable interface implementation to schedule the batch with dynamic params
    public void execute(SchedulableContext sc)
    {
        GC_CPC_PrepaidCreditsStatusUpdate_Batch batch = new GC_CPC_PrepaidCreditsStatusUpdate_Batch(this.cycleBatch, this.batchSize);
        Database.executeBatch(batch, this.batchSize);
    }
    // Constructor to accept cycle and batch size parameters
    public GC_CPC_PrepaidCreditsStatusUpdate_Batch(String cycleBatch, Integer batchSize){
        this.batchSize = batchSize;
        this.cycleBatch = cycleBatch;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc)
    {
        // Fields required in the query
        List<String> fieldsToQuery = new List<String>{
			'Id',
			'Name',
            'Source__c',
            'Account__c',
            'CPC_Status__c',
            'CPC_Effective_Start_Date__c',
            'CPC_Expiration_Date__c'
		};
        
        // Get current CST datetime    
        Timezone tz = Timezone.getTimeZone('America/Chicago');
        integer offset = tz.getOffset(System.now());
        Datetime cstDatetime = System.now().addSeconds(offset/1000);
        
        DateTime todaysDate = cstDatetime;
        DateTime todaysDateAddedOne = cstDatetime + 1;
        String checkIsToday = todaysDateAddedOne.format('yyyy-MM-dd');

        
        List<String> getCountry = new List<String>{};
        // Retrieve countries from metadata for filtering
        List<GC_CPC_Country_ISO_Numeric__mdt> getCountryISO = [SELECT Two_Char_ISO_Code__c FROM GC_CPC_Country_ISO_Numeric__mdt WHERE Batch_Run_Cycle__c = :cycleBatch WITH USER_MODE];
        // Build dynamic country filter based on metadata
        for(GC_CPC_Country_ISO_Numeric__mdt countryCode : getCountryISO) {
            String countryISO = countryCode.Two_Char_ISO_Code__c;
            getCountry.add('SOURCE__c LIKE \''+countryISO+'%\' ');
            
        }
        // Final SOQL query with conditionally active or expirable prepaid credits
		String pcData = 'SELECT ' + String.join(fieldsToQuery, ', ') + ' FROM CPC_Prepaid_Credit__c WHERE ((CPC_Status__c = \'New\' AND CPC_Effective_Start_Date__c <='+checkIsToday+')OR (CPC_Status__c = \'Active\' AND CPC_Expiration_Date__c < '+checkIsToday+')) AND ('+String.join(getCountry, ' OR ')+') WITH USER_MODE';
        return Database.getQueryLocator(pcData);
        
    }
    
    
    public void execute(Database.BatchableContext bc, List<CPC_Prepaid_Credit__c> pcList)
    {
        List<CPC_Prepaid_Credit__c> cpcpc = new List<CPC_Prepaid_Credit__c>();
        for(CPC_Prepaid_Credit__c pc:pcList)
        {
            // Extract key values from CPC_Prepaid_Credit__c record 
            String pcId = pc.Id;
            String pcName = pc.Name;
            String pcStatus = pc.CPC_Status__c;
            Date pcEffectiveStartDate = pc.CPC_Effective_Start_Date__c;
            Date pcExpirationDate = pc.CPC_Expiration_Date__c;
            String pcSource = pc.Source__c;
            String pcCountry = pcSource.left(2);
            String pcAccount = pc.Account__c;
            
            // Lookup metadata info for this country
            String countryCode = pcCountry;
            GC_CPC_Country_ISO_Numeric__mdt getCountryISO = GC_CPC_Country_ISO_Numeric__mdt.getInstance(countryCode);
            String batchRunCycle = getCountryISO.Batch_Run_Cycle__c;
            String twoCharCountryCode = getCountryISO.Two_Char_ISO_Code__c;
            String dayDifferenceBy = getCountryISO.Day_Difference_By__c;
            
            Timezone tz = Timezone.getTimeZone('America/Chicago');
            integer offset = tz.getOffset(System.now());
            Datetime cstDatetime = System.now().addSeconds(offset/1000);
            // Get adjusted "today" date based on dayDifferenceBy from metadata
            Date checkIsToday = Date.today()+Integer.valueof(dayDifferenceBy.trim());
            
            // Transition "New" credits to "Active" if effective date has started
            if(pcStatus == 'New' && pcEffectiveStartDate <= checkIsToday && pcAccount != null && batchRunCycle == this.cycleBatch){
                String updatedStatusValue = 'Active';
                pc.CPC_Status__c = updatedStatusValue;
            }
            // Transition "Active" credits to "Expired" if expiration date has passed
            if(pcStatus == 'Active' && pcExpirationDate < checkIsToday && pcAccount != null && batchRunCycle == this.cycleBatch){
                String updatedStatusValue = 'Expired';
                pc.CPC_Status__c = updatedStatusValue;
            }

            cpcpc.add(pc);
        }
                try {
                    update cpcpc;
                } catch (Exception e) {
                    System.debug(e);
                }
        
    }
    
    public void finish(Database.BatchableContext bc)
    {
        /*
        //To send an email
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddress = new String[]{'niraj.baghele@cat.com'};
            //String[] toAddress = new String[]{''};
            
        mail.setToAddresses(toAddress);
        mail.setSubject('Batch Job Completed');
        mail.setPlainTextBody('Hey, The batch job that you started is sucussesfully completed.');
        
        //Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
        */
    }
}