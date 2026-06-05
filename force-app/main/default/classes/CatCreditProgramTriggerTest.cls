@isTest
public class CatCreditProgramTriggerTest {
    @Testsetup
    static void testSetup(){
        list<CPC_Prepaid_Program__c> lstCPP = new list<CPC_Prepaid_Program__c>();
        CPC_Prepaid_Program__c CPP = new CPC_Prepaid_Program__c();
        CPP.Name = 'TEST';
        CPP.Country__c = 'Brazil';
        CPP.Source__c = 'BR_CPC';
        lstCPP.add(CPP);
        CPC_Prepaid_Program__c CPP1 = new CPC_Prepaid_Program__c();
        CPP1.Name = 'TEST AUS';
        CPP1.Country__c = 'Australia';
        CPP1.Source__c = 'AU_CPC';
        lstCPP.add(CPP1);
        insert lstCPP;
    }
    static testMethod void test1() {
        for(CPC_Prepaid_Program__c cpp : [select Id,Funding_Invoicing_Contact__c,Source__c,FPD_Legal_Entity__c,Distribution_Expense_Code__c,Supplier_Code__c,Accounting_Contact__c,Country__c from CPC_Prepaid_Program__c]){
            if(cpp.Country__c == 'Brazil'){
                System.assertEquals('D6693N0', cpp.Supplier_Code__c);
                System.assertEquals('Ken Rice', cpp.Accounting_Contact__c);
                System.assertEquals('ZQ S1775-000-00', cpp.Distribution_Expense_Code__c);
                
            } 
            if(cpp.Country__c == 'Australia'){
                System.assertEquals('D5099W0', cpp.Supplier_Code__c);
                System.assertEquals('Shipra Maheshwari', cpp.Accounting_Contact__c);
                System.assertEquals('86 S1775-000-00', cpp.Distribution_Expense_Code__c);
            } 
        }
        
    }
    static testMethod void test2() {
        list<CPC_Prepaid_Program__c> CPP =[select Id,Name from CPC_Prepaid_Program__c where Country__c = 'Brazil'];
        CPC_Prepaid_Program__c CPPUpdate = new CPC_Prepaid_Program__c();
        CPPUpdate.Id = CPP[0].Id;
        CPPUpdate.Country__c = 'Germany	';
        update CPPUpdate;
        CPC_Prepaid_Program__c CPP1 =[select Id,Funding_Invoicing_Contact__c,Source__c,FPD_Legal_Entity__c,Distribution_Expense_Code__c,Supplier_Code__c,Accounting_Contact__c,Country__c from CPC_Prepaid_Program__c where Id =:CPP[0].Id ];
        System.assertEquals('D6623R0', cpp1.Supplier_Code__c);
        System.assertEquals('Jean-Francois Dutriez', cpp1.Accounting_Contact__c);
    }
}