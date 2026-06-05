@isTest
public with sharing class kjhb_comacctsprmry_rmvl_batch_TEST {
    
    
    public static final String SESSION_ID = '12345';
    public static final String INVOICE_DATE = '2012-7-6';
    public static final String STATEMENT_ID = '9999999991';
    public static final String CARD_NUMBER = '123456789';
    
    public static testmethod void testLoadStatements() {
        CP_TestData.addPortalManagerOverageIDForTests();
        CP_TestData.addWPSUrlForTests();
        CP_TestData.addPageGroupsForTests();
        CP_TestData.addWSSecurity_crenditials();//kjhb ALM 653 GIS datapower integration Nov 2015
        User comActUser = CP_TestData.createTestCAUser();

        User UserWithComAcct = [ Select id, contact.accountId, contact.account.SOURCE__c, ContactId 
                                from user 
                                where id = :comActUser.id limit 1
 								];
        
        Account act = new Account();
        act.id = UserWithComAcct.contact.accountId;
        act.SOURCE__c = 'TSYS_US';
        update act;
        //Contact ct = new Contact();
        //ct.Id = UserWithComAcct.ContactId;
        //ct.account.SOURCE__c = 'TSYS_US';
        //update ct;
        
        system.debug('kjhb size of UserWithComAcct: '+ UserWithComAcct);

        Test.startTest();
			kjhb_com_accts_prmry_removal_batch_V2 obj = new kjhb_com_accts_prmry_removal_batch_V2();
			ID batchprocessid = Database.executeBatch(obj);
        Test.stopTest();

    }
    
    
    

}