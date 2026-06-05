global class TestOneTimeUpdateForCustomerSince implements Database.Batchable<SObject>{
    String query = 'select id from Account where RecordTypeId in (\'012F0000000qEXHIA2\',\'012A0000000TYdpIAG\')'  ;
    global Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<SObject> scope){
        List<Account> accountList = (List<Account>) scope;
        List<Account> accountsWithContractsList = [ select id,Customer_Since__c,(select Commencement_Date__c from Contracts__r order by commencement_date__c nulls last) from Account where id in :accountList];
        List<Cust_Since_Test_Log__c> FailedAccountsList = new List<Cust_Since_Test_Log__c>();
        for(Account a:accountsWithContractsList){
                if(a.Contracts__r.size() > 0){              
                    if(a.Contracts__r[0].commencement_Date__c !=null ){
                        if(a.Customer_Since__c != a.Contracts__r[0].commencement_Date__c){
                            //system.debug('CSD of Account id: '+ a.Id+ ' is: '+a.Customer_Since__c+', <> Min(Commencement Date):'+a.Contracts__r[0].commencement_Date__c);
                            Cust_Since_Test_Log__c newObj = new Cust_Since_Test_Log__c(); 
                            newObj.Account__c = a.Id;
                            newObj.Comments__c = 'Customer Since Date is not equal to minimum contract Commencement Date.';
                            FailedAccountsList.add(newObj);
                        }
                    }else {
                        if(a.Customer_Since__c!=null){
                            //system.debug('CSD of Account id: '+ a.Id+ 'is: '+a.Customer_Since__c+', even if the minimum Commencement Date is NULL');
                            Cust_Since_Test_Log__c newObj = new Cust_Since_Test_Log__c(); 
                            newObj.Account__c = a.Id;
                            newObj.Comments__c = 'Customer Since Date on Account is NOT null even if minimum Commencement Date is NULL.';
                            FailedAccountsList.add(newObj);
                        }
                    }
                }
                else{
                    if(a.Customer_Since__c!= null){
                        //system.debug('*** CHECK THIS: The Account: '+a.id +' has Customer Since Date which is supposed to be NULL since it has no Contracts');
                        Cust_Since_Test_Log__c newObj = new Cust_Since_Test_Log__c(); 
                        newObj.Account__c = a.Id;
                        newObj.Comments__c = 'Customer Since Date on Account is NOT null even if there are no contracts on the Account.';
                        FailedAccountsList.add(newObj);
                    }
                }               
        }
        if (FailedAccountsList.size() > 0){
            insert FailedAccountsList;
        }
    }
    
    global void finish(Database.BatchableContext bc){
           AsyncApexJob a =
           [SELECT Id, Status, NumberOfErrors, JobItemsProcessed,
            TotalJobItems, CreatedBy.Email
            FROM AsyncApexJob WHERE Id =
            :bc.getJobId()];

       // Send an email to the Apex job's submitter
       //   notifying of job completion.
       Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
       String[] toAddresses = new String[] {a.CreatedBy.Email};
       mail.setToAddresses(toAddresses);
       mail.setSubject('TestOneTimeUpdateForCustomerSince Status: ' + a.Status);
       mail.setPlainTextBody
       ('The batch Apex job processed ' + a.TotalJobItems +
       ' batches with '+ a.NumberOfErrors + ' failures.');
       Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}