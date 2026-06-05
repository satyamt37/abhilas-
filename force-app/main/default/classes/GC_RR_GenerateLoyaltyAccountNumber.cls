/*
 * Author: Niraj Baghele (Perficient)
 * 08/03/2023
 * Description : This Class in Used to Generate Loyalaty Account Number
 * 
 */
public with sharing class GC_RR_GenerateLoyaltyAccountNumber {
    public static string getNewLoyaltyAccountNumber(List<String> accLAT){
        // List<Account> accL = [SELECT Id, Name, AccountNumber FROM Account WHERE RecordType.DeveloperName = 'Loyalty_Account_Type' LIMIT 10];

        /* Initialize values */
        List<String> checkDuplicate = accLAT;
        Integer newNumber = 0;
        Integer count = 0 ;

        /* Covert Integer to String */
        String newGeneratedNumber = String.valueOf(newNumber);

        /* Checking, if number already exists */
        Boolean isContains = checkDuplicate.contains(newGeneratedNumber);
        try{
            /* Default Checking, Generated number should be under given criteria */
            while(newNumber < 100000001 || newNumber >= 999999999){
                    newNumber = Math.abs(Crypto.getRandomInteger());
                	newGeneratedNumber = String.valueOf(newNumber);
                    continue;
                }
            //for(Integer i = 0; i < 1; i++){
                count++;
                
                isContains = checkDuplicate.contains(newGeneratedNumber);
                while (isContains == true) {
                    if (isContains == false) {
                        continue;
                    }
                    /* Checking again, Generated number should be under given criteria */
                    while(newNumber < 100000001 || newNumber >= 999999999){
                        newNumber = Math.abs(Crypto.getRandomInteger());
                        newGeneratedNumber = String.valueOf(newNumber);
                        continue;
                    }
                    newGeneratedNumber = String.valueOf(newNumber);
                    isContains = checkDuplicate.contains(newGeneratedNumber);
                }
                        
            //}
            // System.debug('[#] newGeneratedNumber: ' + newGeneratedNumber + '\n');
        }catch (Exception e) {
            System.debug('Catch Exception');
            /*System.debug('caught exception \n'
                         + 'Exception Message: ' + e.getMessage() + '\n'
                         + 'Exception Cause: ' + e.getCause() + '\n'
                         + 'Exception LineNumber: ' + e.getLineNumber() + '\n'
                         + 'Exception TypeName: ' + e.getTypeName() + '\n'
                        );*/
        }
        return newGeneratedNumber;
    }

    public static List<String> getBatchNewLoyaltyAccountNumber(Integer origNumOfRecords, Integer currentIterationRecs, List<String> existingNumbers){
        //100, 100, <>
        System.debug('[DM] Count of Numbers to be generated: ' + origNumOfRecords);
        System.debug('[DM] Current Iteration of Numbers to be generated: ' + currentIterationRecs);
        System.debug('[DM] Existing numbers generated: ' + existingNumbers.size());

        List<String> generatedNumbers = new List<String>();
        Integer newNumber = 0;
        String newGeneratedNumber = String.valueOf(newNumber);

        for(Integer i = 0; i < currentIterationRecs; i++ ){
            newNumber = 0;
            while(newNumber < 100000001 || newNumber >= 999999999){
                newNumber = Math.abs(Crypto.getRandomInteger());
                newGeneratedNumber = String.valueOf(newNumber);
            }
            //System.debug('[DM] Loop = ' + i + ' || Number = ' + newGeneratedNumber);
            //generated numbers should be a list of randomly generated numbers matching the size of currentIterationRecs
            generatedNumbers.add(newGeneratedNumber);
        }

        //Find Accounts which already have the account number matching something from our list
        List<Account> matchedAccounts = [Select Id, AccountNumber from Account where AccountNumber IN : generatedNumbers and recordtype.developername = 'Loyalty_Account_Type' WITH SECURITY_ENFORCED];
        //System.debug('[DM] Matched Accounts = ' + matchedAccounts);
        //Remove the generated number from our list which matches one of the accounts
        for(Account acc : matchedAccounts){
            Integer indexInList = generatedNumbers.indexOf(acc.AccountNumber);
            generatedNumbers.remove(indexInList);
        }
        //Assuming, at least 1 generated number remains, add it to our master list
        System.debug('[DM] Generated Numbers = ' + generatedNumbers);
        if(generatedNumbers.size() != 0){
            for(String num : generatedNumbers){
                existingNumbers.add(num);
            }
            System.debug('[DM] Existing Numbers = ' + existingNumbers);
        }

        //Remove non-unique values from our recursive list
        Set<String> uniqueSetExistingNumbers = new Set<String>(existingNumbers);
        System.debug('[DM] Unique Existing Numbers = ' + uniqueSetExistingNumbers);
        //Move set back to string
        List<String> uniqueListExistingNumbers = new List<String>(uniqueSetExistingNumbers);
        System.debug('[DM] Unique Existing Numbers List= ' + uniqueListExistingNumbers);
        if(uniqueListExistingNumbers.size() != uniqueSetExistingNumbers.size()){
            System.debug('[DM] Duplicate found');
        }
        //Check how many records are remaining against the originaly amount sent in parameters
        Integer remainingNumbers = origNumOfRecords - uniqueListExistingNumbers.size();
        System.debug('[DM] Number remaining = ' + remainingNumbers);
        System.debug('[DM] Number Original = ' + origNumOfRecords);

        //If the current list size, which has been updated recursively, matches the original number, return our full list
        if(remainingNumbers == 0){
            return generatedNumbers;
        } else{ //If our current list size, which has been updated recursively, does not match the original number, call the function again and specify how many are remaining to be generated
            return getBatchNewLoyaltyAccountNumber(origNumOfRecords, remainingNumbers, uniqueListExistingNumbers);
        }
    }
}