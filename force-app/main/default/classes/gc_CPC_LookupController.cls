public with sharing class gc_CPC_LookupController {
            //Update CPC
        @AuraEnabled(cacheable=true)
        public static List<Account> search(String searchTerm,  String country) {
            String myQuery = null;
            
            try{
                searchTerm = String.escapeSingleQuotes(searchTerm);
                country = String.escapeSingleQuotes(country); 
            }catch (Exception e) {
                System.debug('Exception has occured during search()');
                throw e;
            }

            List<GC_Lookup_Filter__mdt> filters = [Select Country__c, Source_Value__c, RecordType__c from GC_Lookup_Filter__mdt where Country__c=:country  WITH USER_MODE LIMIT 1];
            try{
                String queryFilter = '';
                if(filters[0] != null){
                    queryFilter = 'recordtype.developername IN  ('+filters[0].RecordType__c+') AND Source__c IN (' + filters[0].Source_Value__c + ')';
                }
                System.debug(queryFilter);
                if(queryFilter != null && queryFilter != ''){
                    myQuery = 'Select Id, Name from Account Where Name Like  \'%' + searchTerm + '%\' AND '+queryFilter+' WITH USER_MODE LIMIT  5';
                }
                List<Account> lookUpList = database.query(myQuery);
                return lookUpList;
            } catch (Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                throw e;
            }
    }
}