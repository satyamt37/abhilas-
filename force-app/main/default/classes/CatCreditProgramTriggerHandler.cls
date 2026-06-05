public with sharing class CatCreditProgramTriggerHandler {
    
    public static void beforeInsertHandler(List<CPC_Prepaid_Program__c> newTriggerList){
        Map<String, CatCreditProgramUpdate__mdt> countriesMap = CatCreditProgramUpdate__mdt.getAll();
        for(CPC_Prepaid_Program__c CPP: newTriggerList){
            if(countriesMap.containsKey(CPP.Country__c)){
               updateCatCreditProgram(CPP,countriesMap.get(CPP.Country__c));
            }
        }
    }
    public static void beforeUpdateHandler(List<CPC_Prepaid_Program__c> newTriggerList,Map<Id,CPC_Prepaid_Program__c> TriggerOldMap){
        
        Map<String, CatCreditProgramUpdate__mdt> countriesMap = CatCreditProgramUpdate__mdt.getAll();
        for(CPC_Prepaid_Program__c CPP: newTriggerList){
            if(CPP.Country__c != TriggerOldMap.get(CPP.Id).Country__c){
               updateCatCreditProgram(CPP,countriesMap.get(CPP.Country__c));
            }
        }
    }
    
    public static void updateCatCreditProgram(CPC_Prepaid_Program__c CPP,CatCreditProgramUpdate__mdt catCreditCMT){
         		CPP.Source__c = catCreditCMT.Source_Database__c;
                CPP.Accounting_Contact__c = catCreditCMT.Cat_Accounting_Contact__c; 
                CPP.Funding_Invoicing_Contact__c = catCreditCMT.ITP_Mailbox__c;
                CPP.FPD_Legal_Entity__c = catCreditCMT.FPD_Legal_Entity__c;
                CPP.Distribution_Expense_Code__c = catCreditCMT.Fee_Account__c;
                CPP.Supplier_Code__c = catCreditCMT.Cat_Supplier_Code__c;
                CPP.CurrencyIsoCode = catCreditCMT.Currency__c;
        		CPP.Cat_Legal_Entity__c = catCreditCMT.Cat_Legal_Entity__c;
    }
}