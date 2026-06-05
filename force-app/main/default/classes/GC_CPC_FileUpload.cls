public with sharing class GC_CPC_FileUpload {
    //Update
    @AuraEnabled
    public static List<cpc_Order_Temp_c__mdt> getColumns(String token){
         //start-security vulnerabilities
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        String splitBillingType = String.valueOf(paramMap.get('splitBillingType'));
        //start-security vulnerabilities
        Id currentUserId = UserInfo.getUserId();
        User userDetails = [SELECT Portal_Country__c from User Where Id =: currentUserId WITH USER_MODE LIMIT 1];
        Boolean isInternational = isInternationalCountry(userDetails.Portal_Country__c);

        splitBillingType = String.escapeSingleQuotes(splitBillingType);
        List<String> associatedProgTypes = splitBillingType.split(',');
        List<cpc_Order_Temp_c__mdt> columnValid = new List<cpc_Order_Temp_c__mdt>();
        columnValid = [Select Sort__c, Id, Label, Maximum__c, Minimum__c, Pattern__c, Required__c, Field_Type__c, Billing_Type__c from cpc_Order_Temp_c__mdt WHERE Billing_Type__c IN : associatedProgTypes WITH USER_MODE ORDER BY Sort__c Asc];
        List<cpc_Order_Temp_c__mdt> columnsToKeep = new List<cpc_Order_Temp_c__mdt>();
        if(!columnValid.isEmpty()){
            if(associatedProgTypes.contains(System.Label.gc_CPC_CatDealerSplit)){
                for(cpc_Order_Temp_c__mdt a : columnValid){//For Each Column Metadata, loop through
                    if (a.Label != '*Amount Issued' && a.Label != 'Dealer Salesforce ID') {
                        columnsToKeep.add(a);
                    }
                }
            } else {
                //If not creating new metadata then add Business Entity and State/Province in and skip them for NA
                for(cpc_Order_Temp_c__mdt a : columnValid){//For Each Column Metadata, loop through
                    if(!isInternational){
                        if (a.Label != 'Dealer Salesforce ID'&& a.Label != 'Business Entity' && a.Label != 'State/Province') {
                            columnsToKeep.add(a);
                        }
                    }
                    else{
                        if (a.Label != 'Dealer Salesforce ID' && a.Label != '*State/Province') {
                            columnsToKeep.add(a);
                        }
                    }
                }
            }
        }
        return columnsToKeep;
    }

    @AuraEnabled(cacheable=true)
    public static List<sObject> getProgramInfo(String token) {
        //start-security vulnerabilities
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        String recordID = String.valueOf(paramMap.get('recordID'));
        String tempSource = '';

        //start-security vulnerabilities
        Id currentUserId = UserInfo.getUserId();
        User userDetails = [SELECT Portal_Country__c from User Where Id =: currentUserId WITH USER_MODE LIMIT 1];
        Boolean isInternational = isInternationalCountry(userDetails.Portal_Country__c);

        if(!isInternational){
            List<Account> availablePrograms = new List<Account>();
            List<CPC_Program_Access__c> programAccessRecords = new List<CPC_Program_Access__c>([Select Id, Program__c from CPC_Program_Access__c Where User__c = :currentUserId AND Program__c = :recordID WITH USER_MODE LIMIT 1]);
            if(!programAccessRecords.isEmpty()){
                String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt WITH USER_MODE LIMIT 1][0].Record_Name__c;
                //check programType is not blank
                if(!String.isBlank(programType)){
                    availablePrograms = [Select ID, Name, SOURCE__c, CurrencyIsoCode, CPC_Split_Billing_Type__c from Account where recordtype.developername=:programType AND id=:recordID WITH USER_MODE LIMIT 1];
                    if (!availablePrograms.isEmpty()) {
                        for (Account a : availablePrograms) {
                            tempSource = a.SOURCE__c;
                            if (!String.isBlank(tempSource) && tempSource.startsWith('TSYS') ) {
                                List<String> parts = tempSource.split('_');
                                a.SOURCE__c = parts[parts.size()-1];
                            }
                        }
                        return availablePrograms;
                    }
                }    
            }   
        }
        else{
            List<CPC_Prepaid_Program__c> availablePrograms = [select Id,Name ,Source__c, CurrencyIsoCode from CPC_Prepaid_Program__c WHERE Id=:recordID AND Allow_Cat_Credits_Upload__c = true WITH USER_MODE];
            if (!availablePrograms.isEmpty()) {
                for (CPC_Prepaid_Program__c program : availablePrograms) {
                    tempSource = program.Source__c;
                    if (!String.isBlank(tempSource) && tempSource.endsWith('_CPC') ) {
                        List<String> parts = tempSource.split('_');
                        program.Source__c = parts[0]; // Use first part
                    }
                }
                return  availablePrograms;
            }
        } 
        // return availablePrograms;
        return new List<sObject>();
    }

    @AuraEnabled
    public static String uploadData(String token){

        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(token);
       // String lwcData = String.valueOf(paramMap.get('lwcData'));
        List<cpc_Order_Temp__c> lwcDataList = (List<cpc_Order_Temp__c>)JSON.deserialize(JSON.serialize(paramMap.get('lwcData')),List<cpc_Order_Temp__c>.Class);
		String lwcData = JSON.serialize(lwcDataList);
        String action = String.valueOf(paramMap.get('action'));
        
        String progId = lwcDataList[0].Cat_Credit_Program_ID__c!=null ? lwcDataList[0].Cat_Credit_Program_ID__c: lwcDataList[0].Program__c;

        if(String.isNotblank(progId)){
            list<sObject> accCheck = AccessControllUtil.AccessCheck(progId);
            if(accCheck.size() == 0){
                throw new AuraHandledException('Insufficient Permission.');
            }
            else{
                if(!String.isBlank(lwcData)) {
                    String resultsString = gc_CPC_GetDealers.fileUploadHelper(lwcData, action);
                    return  resultsString;
                }
            }
        }
        return 'Empty Data Set';  // Handle the case where progId is blank
    }
    
    @AuraEnabled(cacheable=true)
    public static Boolean isUserFromIntCountry(){
        User userDetails = [SELECT Portal_Country__c from User Where Id =: UserInfo.getUserId() WITH USER_MODE LIMIT 1];
        return isInternationalCountry(userDetails.Portal_Country__c);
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
}