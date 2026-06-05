/*****************************************************************************************************
 *  Description: Test code coverage for CaseFromPortal
 *  Created By: Infosys Ltd  
 *  Revision Log:
 *  Date            Modified by     Modification Details
 *  03/11/2014      Infosys Ltd     Test class created
 *******************************************************************************************************/
@isTest
private class CaseFromPortal_UT {
    //  Variables declaration.
    static User user1 ;

    /*  
     *  Main Test method.
     *  This method makes call to test data creation method to create/update test data.
     *  Execute APEX testing.
     */
    static testMethod void CaseFromPortal_UT() {
        //  Call method to insert test data.     
        //ss 11/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        user1 = utilTestCRMService.createPortalUser('FPD-Dealer Partner');

        //  Execute test as Admin user.  
        System.runAs(user1){
            Test.startTest();
            CaseFromPortal cp = new CaseFromPortal();   //  Create Customer Portal user.
            CaseFromPortal.createNewCase('Subject', 'Buyout', null, null, 'Description Test', 'CBC-CUSTREL', null, null, 'Cont-0001', '1234 34', null);
            CaseFromPortal.createNewCase('Subject', 'Buyout', null, null, 'Description Test', null, null, null, 'Cont-0001', null, null);        
            CaseFromPortal.createNewCase('Subject', 'Insurance', null, null, 'Description Test', 'CBC-CUSTREL', null, null, 'Cont-0001', null, null);  //rmeda ALM 1583 01/13/2017 added to cover insurance case type added newly to class.
            Test.stopTest();    
        }
    }
}