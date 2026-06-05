global with sharing class GC_Disable_Sharing_Batch implements Database.Batchable<SObject>, Database.Stateful, Schedulable, Database.AllowsCallouts{
    global void execute(SchedulableContext ctx){
        Decimal batchsize = [select batch_size__c from Batch_Jobs_Metadata__mdt where DeveloperName = 'GC_Disable_Sharing_Batch'].batch_size__c;
        GC_Disable_Sharing_Batch btch = new GC_Disable_Sharing_Batch();
        database.executeBatch(btch,Integer.valueOf(batchsize)); 
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc){
        String Query  = 'select Name, id, account__c, is_account_changed__c, old_account_Id__c, SOURCE__c, Branch__c, Transfer_Error_Log__c from contract_c__c where is_account_changed__c = true WITH USER_MODE';
        system.debug('**Query**'+Query);
        return Database.getQueryLocator(Query);
    }
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        list<contract_c__c> contractList = new list<contract_c__c>();
        list<Id> accountIdList = new list<Id>();
        contractList = (List<contract_c__c>)scope;
        /*for (contract_c__c c: contractList){
            accountIdList.add(c.old_account_Id__c);
            c.old_account_Id__c = '';
            c.is_account_changed__c = false;
        }
        list<account> accountList = [SELECT Id, (SELECT Id FROM Contacts) from Account where Id IN: accountIdList WITH USER_MODE];
        list<Contact> ContactList = new list<Contact>();
        for (Account a: accountList)
        {
            ContactList.addAll(a.Contacts);
        }
        list<user> userList = [SELECT Id FROM User WHERE ContactId IN: ContactList WITH USER_MODE];
        list<Contract_c__Share> contractShareList = [SELECT id FROM Contract_c__Share WHERE ParentId IN: contractList AND UserOrGroupId IN: userList WITH USER_MODE];*/
        try{
            for (contract_c__c c: contractList){
                String wuSpeedpayURL = GC_WesternUnion.getSpeedpayURLForWesternUnion(c.SOURCE__c, c.Branch__c);
                String contractNumber = c.Name.replaceAll('-', '');
                List<CP_WU_Speedpay.WalletRecord> walletRecords = GC_WesternUnion.getWalletInfo(contractNumber, null, wuSpeedpayURL);
                if (walletRecords != null) {
                    for (CP_WU_Speedpay.WalletRecord w : walletRecords) {
                        String country = c.SOURCE__c.substring(0, 2);
                        String URL = CP_CountrySettings__c.getInstance(country).WU_Speedpay_URL__c;
                        long walletId = long.valueOf(w.walletId);
                        
                        CP_WU_Speedpay.SpeedpayWalletPostResult spresult = new CP_WU_Speedpay.SpeedpayWalletPostResult();
                        spresult.accountType = 'CHECKING';
                        spresult.paymentType = 'ACH';
                        spresult.responseCode = 0;
                        
                        CP_WU_Speedpay.DeleteWallet_element request = new CP_WU_Speedpay.DeleteWallet_element();
                        request.walletID = walletId;
                        request.spresult = spresult;
                        request.URL = URL;
                        CP_WU_Speedpay.DeleteWalletResponse_element response = new CP_WU_Speedpay.DeleteWalletResponse_element ();
                        
                        CP_WU_Speedpay.SpeedpayExtendedServiceSoap service = new CP_WU_Speedpay.SpeedpayExtendedServiceSoap();
                        service.timeout_x = 120000;
                        service.endpoint_x = 'callout:GISDataPower_FPDMiddleware_WU_deletewallet';
                        response = service.DeleteWallet(walletId, spresult, URL); 
                        if(response.spresult.responseCode == 0 && response.spresult.errorText == null && response.spresult.walletid !=  null || response.spresult.walletid != ''){
                            c.Transfer_Error_Log__c = System.label.CP_WU_Bank_Acc_Deleted + ' \r\n ';                
                            
                        }else if(response.spresult.errorText != null && response.spresult.errorText != '') {
                            c.Transfer_Error_Log__c = 'Error on delete wallet: ' + response.spresult.errorText + ' \r\n ';
                        }
                    }
            
                }
            }
        }catch(exception e){
            system.debug('error on wallet call: ' + e);
        }
        for (contract_c__c c: contractList){
            c.old_account_Id__c = '';
            c.is_account_changed__c = false;
        }
        list<Contract_c__Share> contractShareList = [SELECT id FROM Contract_c__Share WHERE RowCause = 'Manual' and ParentId IN: contractList WITH USER_MODE];
        Database.DeleteResult[] drList = new list<Database.DeleteResult>();
        Database.SaveResult[] srList = new list<Database.SaveResult>();
        list<contract_c__c> contractResult = new list<contract_c__c>();
        try{
            drList = Database.delete(contractShareList, true);            
            try{
                srList = Database.update(contractList, true);
            }catch (exception e){
                for (Database.SaveResult s:srList){
                    if (s.isSuccess() == false){
                        /*contract_c__c c = new contract_c__c();
                        c.Id = s.getId();
                        c.Transfer_Error_Log__c = 'Error on update contract: ' + s.getErrors() + ' \r\n ';
                        contractResult.add(c);*/
                        system.debug('error on update: ' + s.getErrors());
                    }
                }
                //update contractResult;
            }
        }catch(exception e){
            for (Database.DeleteResult d:drList){
                if (d.isSuccess() == false){
                    /*contract_c__c c = new contract_c__c();
                    c.Id = d.getId();
                    c.Transfer_Error_Log__c = 'Error on delete contract: ' + d.getErrors() + ' \r\n ';
                    contractResult.add(c);*/
                    system.debug('error on delete: ' + d.getErrors());
                }
            }
            //update contractResult;
        }
        
    }
    global void finish(Database.BatchableContext bc){
        
    }

}