/*<!--
- @author  Clay Phillips
- @date    11 DEC 2024
- @group
-
- @description
- This batch updates POS Transactions and Transaction Details with missing Account information
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 11 DEC 2024     Clay Phillips                          Initial Creation
-->*/

public with sharing class GC_POS_TransactionAccountBatch implements Database.Batchable<sObject>{
    public Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'SELECT Id, POS_Transaction_Number__c, POS_Transaction_Number__r.Account__c, Account__c, Company_Account_Name__c, Company_Account_Number__c, Sub_Account_Name__c, Sub_Account_Number__c, ';
        query += 'Transacting_Account_Name__c, Transacting_Account_Number__c FROM POS_Transaction_Details__c WHERE Account__c = null AND Transacting_Account_Number__c != null WITH USER_MODE';
       
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<POS_Transaction_Details__c> scope){
        Set<String> accountNumbers = new Set<String>();

        for(POS_Transaction_Details__c posTransactionDetail : scope){
            accountNumbers.add(posTransactionDetail.Transacting_Account_Number__c);
        }

        try{
            Map<String, Account> accountMap = new Map<String, Account>();
            for(Account account : [SELECT Id,
                                        Name,
                                        AccountNumber,
                                        Account_Classification_TSYS__c,
                                        Parent.Id,
                                        Parent.Name,
                                        Parent.AccountNumber,
                                        Parent.Account_Classification_TSYS__c,
                                        Parent.Parent.Id,
                                        Parent.Parent.Name,
                                        Parent.Parent.AccountNumber,
                                        Parent.Parent.Account_Classification_TSYS__c
                                        FROM Account
                                        WHERE AccountNumber IN :accountNumbers
                                        AND Account_Classification_TSYS__c = 'Individual'
                                        WITH USER_MODE]){
                accountMap.put(account.AccountNumber, account);
            }

            if(!accountMap.isEmpty()){
                List<POS_Transactions__c> posTransactionsToUpdate = new List<POS_Transactions__c>();   
                List<Id> posTransactionIds = new List<Id>();
                List<POS_Transaction_Details__c> posTransactionDetailsToUpdate = new List<POS_Transaction_Details__c>(); 

                //Loop through POS_Transaction_Details__c to set the Account and Sub Account (if applicable) values
                for(POS_Transaction_Details__c posTransactionDetailOriginal : scope){
                    //A new variable has to be created for POS Transaction Detail because detail records can't contain the header Id when being updated
                    POS_Transaction_Details__c transactionDetailToUpdate = new POS_Transaction_Details__c();
                    transactionDetailToUpdate.Id = posTransactionDetailOriginal.Id;

                    Account account = accountMap.get(posTransactionDetailOriginal.Transacting_Account_Number__c);
                    transactionDetailToUpdate.Transacting_Account_Name__c = account.Name;

                    //If the parent account is a sub account or FO, we know the corporate account is 2 levels up from the individual account
                    if(account.Parent.Account_Classification_TSYS__c == 'Sub Account' || account.Parent.Account_Classification_TSYS__c == 'FO'){
                        transactionDetailToUpdate.Sub_Account_Name__c = account.Parent.Name;
                        transactionDetailToUpdate.Sub_Account_Number__c = account.Parent.AccountNumber;
                        if(account.Parent.Parent.Account_Classification_TSYS__c == 'Corporate'){
                            transactionDetailToUpdate.Account__c = account.Parent.Parent.Id;
                            transactionDetailToUpdate.Company_Account_Name__c = account.Parent.Parent.Name;
                            transactionDetailToUpdate.Company_Account_Number__c = account.Parent.Parent.AccountNumber;
                        }
                    }

                    //If the parent account is a corporate account, then just use that one and don't populate the sub account details because there isn't one
                    else if(account.Parent.Account_Classification_TSYS__c == 'Corporate'){
                        transactionDetailToUpdate.Account__c = account.Parent.Id;
                        transactionDetailToUpdate.Company_Account_Name__c = account.Parent.Name;
                        transactionDetailToUpdate.Company_Account_Number__c = account.Parent.AccountNumber;
                    } 
                    
                    //Needed to make sure the Account data on POS Transaction Detail is populated before adding it to the list to update
                    if(transactionDetailToUpdate.Account__c != null){
                        posTransactionDetailsToUpdate.add(transactionDetailToUpdate);

                        // Needed to ensure that if there are multiple POS Transaction Details for a parent POS Transaction, the parent is only updated once
                        if(!posTransactionIds.contains(posTransactionDetailOriginal.POS_Transaction_Number__c) && posTransactionDetailOriginal.POS_Transaction_Number__r.Account__c == null){ 
                            POS_Transactions__c posTransaction = new POS_Transactions__c(); 
                            posTransaction.Id = posTransactionDetailOriginal.POS_Transaction_Number__c;
                            posTransaction.Account__c = transactionDetailToUpdate.Account__c;
                            posTransaction.Transacting_Account_Name__c = transactionDetailToUpdate.Transacting_Account_Name__c;
                            if(String.isNotBlank(transactionDetailToUpdate.Sub_Account_Name__c)){
                                posTransaction.Sub_Account_Name__c = transactionDetailToUpdate.Sub_Account_Name__c;
                                posTransaction.Sub_Account_Number__c = transactionDetailToUpdate.Sub_Account_Number__c;
                            }
                            posTransactionIds.add(posTransaction.Id);
                            posTransactionsToUpdate.add(posTransaction);
                        }
                    }
                }
                
                if(!posTransactionsToUpdate.isEmpty()){
                    update AS USER posTransactionsToUpdate;
                }

                if(!posTransactionDetailsToUpdate.isEmpty()){
                    update AS USER posTransactionDetailsToUpdate;
                }
            }
        } catch(Exception ex ) {
            System.debug('exception --> '  + ex.getMessage() + ex.getStackTraceString());
        }
    }
    
    public void finish(Database.BatchableContext BC) {

    }
}