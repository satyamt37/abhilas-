public with sharing class GC_CPC_ProgramTableController extends GC_CA_DomainLayer{
    @AuraEnabled(cacheable=true)
    public static Boolean isSandbox(){
        try {
            Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
            return isSandbox;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
       //Update
    @AuraEnabled
    public static ProgramsWrapper getProgramInfo(String userPortalCountry) {
        
            Boolean isInternational;
            //collect a metadata record with matching source with userportalcountry received from LWC
            GC_CPC_Countries_Config__mdt userCountryRecord = [SELECT Id, DeveloperName, Source__c, Is_International__c FROM GC_CPC_Countries_Config__mdt WHERE DeveloperName =: userPortalCountry WITH USER_MODE LIMIT 1];
            isInternational = userCountryRecord.Is_International__c;
             
            //Getting account details
            List<Account> lstAccount = new List<Account>();
            // Collect Cat Credit Program
            List<CPC_Prepaid_Program__c> lstIntPrograms = new List<CPC_Prepaid_Program__c>();

            
            String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
            String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
            String acctNumberLast4 = '';
            String tempTransformAmount = '';
            String transformAmount = '';
            String resultTransformAmount = '';
            String tempTransformCreditLimit = '';
            String transformLimit = '';
            String resultTransformLimit = '';
            String tempSource = '';
            String nonAvailableLabel = System.Label.GP_N_A;
            Id userId = UserInfo.getUserId();   
            List<CPC_Program_Access__c> programAccessList = [SELECT Id, Name, CurrencyIsoCode, Program__c, User__c FROM CPC_Program_Access__c WHERE User__c =: userId WITH USER_MODE];
            Id ProgramId;
            String ProgramIdString;
            String listProgramIds ='';

            try {
            if(!isInternational){
                for(CPC_Program_Access__c programRecord : programAccessList){
                    ProgramId = programRecord.Program__c;
                    ProgramIdString = String.valueOf(ProgramId);
                    listProgramIds = listProgramIds + '\'' + ProgramIdString + '\''  +  ',';
                   }

                String queryProgramList = '(' + listProgramIds.removeEnd(',') + ')';

                if(!programAccessList.isEmpty()){

                /*
                String stringProgramListIds = '';
                Integer programAccessListSize = programAccessList.size();
                Integer iterationCounter = 0;
                System.debug('Program Access Records: ' + programAccessList);
                if(!programAccessList.isEmpty()){
                    for(CPC_Program_Access__c programAccessRecord : programAccessList) {
                        stringProgramListIds += programAccessRecord.Program__c;
                        if(iterationCounter < programAccessListSize) {
                            stringProgramListIds += ',';
                            iterationCounter += 1;
                        }
                    }
                    stringProgramListIds = stringProgramListIds;
                    System.debug('stringProgramListIds: ' + stringProgramListIds);
                    */
                    try{
                        String queryFields = 'Id, AccountNumber, Name, Lifetime_Rewards_Earned__c, Lifetime_Rewards_Spent__c, Credit_Limit__c, CurrencyIsoCode, Additional_Services__c, Technology__c, SOURCE__c, Product_Type_TSYS__c   ';
                        //52347
                        QueryEditor queryPrgmResult = new QueryEditor('Account', 'WHERE (RecordType.DeveloperName =\'' + programType + '\' AND Product_Type_TSYS__c =\'' + prodType + '\' AND Id IN ' + queryProgramList + ') WITH USER_MODE ORDER BY Name ASC, CreatedDate', 'SELECT ', queryFields);
                        //System.debug('queryPrgmResult = ' + String.valueOf(queryPrgmResult));
                        try{
                            lstAccount = (List<Account>) queryPrgmResult.ResultSet;
                        } Catch(Exception e){
                            System.debug('Exception on query attempt');
                        }
                    } Catch(Exception e){
                        System.debug('Exception on query attempt');
                    }
                    if (lstAccount.isEmpty()) {
                    } else {
                        //Trimming the account numbers to only show the last 4 digits and getting the right currency values
                        for (Account a : lstAccount) {
                            acctNumberLast4 = a.AccountNumber != null ? a.AccountNumber.right(4) : nonAvailableLabel;
                            a.AccountNumber = acctNumberLast4;
                            tempSource = a.SOURCE__c;
                            //a.SOURCE__c = tempSource != null && tempSource.startsWith('TSYS') ? tempSource.split('_')[1] : nonAvailableLabel;
                            if ( tempSource != null && tempSource.startsWith('TSYS') ) {
                                List<String> parts = tempSource.split('_');
                                a.SOURCE__c = parts[parts.size()-1];
                            } else {
                                a.SOURCE__c = nonAvailableLabel;
                            }
                            tempTransformAmount = String.valueOf(a.Lifetime_Rewards_Earned__c);
                            transformAmount = ( Decimal.valueOf(tempTransformAmount==null||tempTransformAmount.trim()==''?'0':tempTransformAmount).setScale(2) + 0.001 ).format();
                            resultTransformAmount = transformAmount.substring(0,transformAmount.length()-1);
                            a.Additional_Services__c = String.valueOf(a.CurrencyIsoCode) + ' ' + resultTransformAmount;
        
                            if (a.Lifetime_Rewards_Earned__c == null) {
                                tempTransformCreditLimit = String.valueOf(a.Lifetime_Rewards_Spent__c);
                                transformLimit = ( Decimal.valueOf(tempTransformCreditLimit==null||tempTransformCreditLimit.trim()==''?'0':tempTransformCreditLimit).setScale(2) + 0.001 ).format();
                                resultTransformLimit = transformLimit.substring(0,transformLimit.length()-1);
                                a.Technology__c = String.valueOf(a.CurrencyIsoCode) + ' ' + resultTransformLimit;
                            } 
        
                            if (a.Lifetime_Rewards_Spent__c == null) {
                                tempTransformCreditLimit = String.valueOf(a.Lifetime_Rewards_Earned__c);
                                transformLimit = ( Decimal.valueOf(tempTransformCreditLimit==null||tempTransformCreditLimit.trim()==''?'0':tempTransformCreditLimit).setScale(2) + 0.001 ).format();
                                resultTransformLimit = transformLimit.substring(0,transformLimit.length()-1);
                                a.Technology__c = String.valueOf(a.CurrencyIsoCode) + ' ' + resultTransformLimit;
                            }
        
                            if(a.Lifetime_Rewards_Earned__c != null && a.Lifetime_Rewards_Spent__c != null) {
                                tempTransformCreditLimit = String.valueOf(a.Lifetime_Rewards_Earned__c - a.Lifetime_Rewards_Spent__c);
                                transformLimit = ( Decimal.valueOf(tempTransformCreditLimit==null||tempTransformCreditLimit.trim()==''?'0':tempTransformCreditLimit).setScale(2) + 0.001 ).format();
                                resultTransformLimit = transformLimit.substring(0,transformLimit.length()-1);
                                a.Technology__c = String.valueOf(a.CurrencyIsoCode) + ' ' + resultTransformLimit;
                            }
                            
                            if(a.Lifetime_Rewards_Earned__c == null && a.Lifetime_Rewards_Spent__c == null) {
                                a.Technology__c = String.valueOf(a.CurrencyIsoCode) + ' ' + '0.00';
                            }           
                        }
                    }
                }
            }
            else{
                try{
                    lstIntPrograms = [SELECT Id, Name, CurrencyIsoCode, Country__c, Program_ID__c, Source__c, CPC_Total_Remaining_Program_Amount__c, CPC_Total_Issued_Program_Amount__c FROM CPC_Prepaid_Program__c WHERE Source__c =: userCountryRecord.Source__c WITH USER_MODE];
                    if(lstIntPrograms.isEmpty()){
                    }
                    else{
                        for(CPC_Prepaid_Program__c intPrgm : lstIntPrograms){
                            acctNumberLast4 = intPrgm.Program_ID__c != null ? intPrgm.Program_ID__c.right(4) : nonAvailableLabel;
                            intPrgm.Program_ID__c = acctNumberLast4;
                            tempSource = intPrgm.Source__c;
                            if (tempSource != null){
                                intPrgm.Source__c = tempSource.substring(0, 2);
                            } else {
                                intPrgm.Source__c = nonAvailableLabel;
                            }
                        }
                    }
                }
                catch(Exception e){
                    throw new AuraHandledException(e.getMessage());
                }
            }           
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return new ProgramsWrapper(lstAccount,lstIntPrograms,isInternational);
    }

    //Programs Wrapper
    public class ProgramsWrapper{
        @AuraEnabled public List<Account> naPrograms;
        @AuraEnabled public List<CPC_Prepaid_Program__c> intPrograms;
        @AuraEnabled public Boolean isInternational;
        public ProgramsWrapper(List<Account> naPrograms,List<CPC_Prepaid_Program__c> intPrograms,Boolean isInternational){
            this.naPrograms = naPrograms;
            this.intPrograms = intPrograms;
            this.isInternational = isInternational;
        }
    }
}