/* Author: Niraj Baghele (Perficient)
 * 08/03/2022
 * Description : Batch Class to Generate Account Number
 * 
 * 04/23/2025 [GB] Update class removing time filter and adding new start Parameters
 */

public class GC_CPC_AccountNumberUpdate_Batch implements Database.Batchable<sObject>, Schedulable
{
    Integer batchSize = 200;
    String cycleBatch;
    
    
    public void execute(SchedulableContext sc)
    {
         //Schedule the batch execution with the specified cycle and batch size
        GC_CPC_AccountNumberUpdate_Batch batch = new GC_CPC_AccountNumberUpdate_Batch(this.cycleBatch, this.batchSize);
        Database.executeBatch(batch, this.batchSize);
        
    }
    // Constructor to initialize batch with specific cycle and batch size
    public GC_CPC_AccountNumberUpdate_Batch(String cycleBatch, Integer batchSize){
        this.batchSize = batchSize;
        this.cycleBatch = cycleBatch;
    }
    
    
    public Database.QueryLocator start(Database.BatchableContext bc)
    {
        // Define fields to be queried
        List<String> fieldsToQuery = new List<String>{
			'Id',
			'Name',
            'AccountNumber',
            'ACCOUNT_EXT_ID__c',
            'GC_Record_Type__c',
            'SOURCE__c'
		};
        List<String> getCountry = new List<String>{};
        // Retrieve country ISO codes from metadata matching the provided batch cycle    
        List<GC_CPC_Country_ISO_Numeric__mdt> getCountryISO = [SELECT Two_Char_ISO_Code__c FROM GC_CPC_Country_ISO_Numeric__mdt WHERE Batch_Run_Cycle__c = :this.cycleBatch WITH USER_MODE];// [GB] 64802 WITH USER_MODE addition

        for(GC_CPC_Country_ISO_Numeric__mdt countryCode : getCountryISO) {
            String countryISO = countryCode.Two_Char_ISO_Code__c;
            getCountry.add('SOURCE__c LIKE \''+countryISO+'%\' ');
            
        }
        // Build the dynamic SOQL query to select accounts based on record type and country source
        String accData = 'SELECT '+ String.join(fieldsToQuery, ', ') +' FROM Account WHERE GC_Record_Type__c = \'Prepaid_Credit_Account_Type\' AND AccountNumber = \'\' AND ('+String.join(getCountry, ' OR ')+')  WITH USER_MODE';// [GB] 64802 WITH USER_MODE addition
        return Database.getQueryLocator(accData);
    }
    
    
    public void execute(Database.BatchableContext bc, List<Account> accList)
    {
        List<Account> accL = new List<Account>();
        List<String> checkDuplicate = new List<String>();
        for(Account acc:accList)
        {
             // Extract relevant fields from the account and Metadata and determine the country code and current epoch-based number
            String accRecordType = acc.GC_Record_Type__c;
            String accSource = acc.SOURCE__c;
            String accCountry = accSource.left(2);
            String accNumber = acc.AccountNumber;
            String accExtId = acc.ACCOUNT_EXT_ID__c;
            
            String countryCode = accCountry;
            GC_CPC_Country_ISO_Numeric__mdt getCountryISO = GC_CPC_Country_ISO_Numeric__mdt.getInstance(countryCode);
            String batchRunCycle = getCountryISO.Batch_Run_Cycle__c;
            String twoCharCountryCode = getCountryISO.Two_Char_ISO_Code__c;
            String threeDigitCountryCode = getCountryISO.Three_Digit_ISO_Code__c;
            
            // Get the current timestamp in CST
            Timezone tz = Timezone.getTimeZone('America/Chicago');
            integer offset = tz.getOffset(System.now());
            Datetime cstDatetime = System.now().addSeconds(offset/1000);
            
            Long epochTime = cstDatetime.getTime();
            String finalNum =threeDigitCountryCode+String.valueOf(epochTime).right(12);
            
            // Only process accounts without an AccountNumber and matching the current cycle
            if(accNumber == null && accSource != null && batchRunCycle == this.cycleBatch){    
                String accNumberNew = finalNum; //prefix+threeDigitCountryCode+epochTime;
                Boolean isContains = checkDuplicate.contains(accNumberNew);

                if(isContains == False){
                    // Assign new account number and external ID
                    checkDuplicate.add(accNumberNew);
                    acc.AccountNumber = accNumberNew;
                    acc.ACCOUNT_EXT_ID__c = 'CPC_'+accNumberNew;
                    accL.add(acc);
                }else{
                    // Handle potential duplicates by regenerating a new unique number based on updated timestamp
                    while (isContains == True) {
                        if (isContains == False) {
                            continue;
                        }
                        cstDatetime = System.now().addSeconds(offset/1000);
                        epochTime = cstDatetime.getTime();
                        finalNum = threeDigitCountryCode+String.valueOf(epochTime).right(12);
                        accNumberNew = finalNum;
                        isContains = checkDuplicate.contains(accNumberNew);
                        if(isContains == False){
                            checkDuplicate.add(accNumberNew);
                            acc.AccountNumber = accNumberNew;
                            acc.ACCOUNT_EXT_ID__c = 'CPC_'+accNumberNew;
                            accL.add(acc);
                        }
                    }
                }
            }
        }
        try {
            // Attempt to update the list of modified accounts and log any exceptions
            update accL;
        } catch (Exception e) {
            System.debug('caught exception');
            System.debug(e);
        }
        
    }
    
    public void finish(Database.BatchableContext bc)
    {
        //To send an email
        // Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        // String[] toAddress = new String[]{'Email ID will be here!'};
        //     //String[] toAddress = new String[]{''};
            
        // mail.setToAddresses(toAddress);
        // mail.setSubject('Batch Job Completed');
        // mail.setPlainTextBody('Hey, The batch job that you started is sucussesfully completed.');
        
        //Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
    }
}