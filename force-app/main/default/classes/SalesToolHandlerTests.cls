/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class SalesToolHandlerTests {
    static testMethod void testReparentSalesTool() {
        User TM = [ select id from user where firstname='Mario' and lastname='Stoilovich' limit 1];
        Map<Id,RecordType> acctRecTypeMap = new Map<Id,RecordType>([select id,SobjectType,DeveloperName from RecordType where SobjectType='Account']);
        Id custAcctRecTypeId, dealerAcctRecTypeId;
        for(Id recTypeId: acctRecTypeMap.keySet()){
            if((acctRecTypeMap.get(recTypeId)).DeveloperName.equals('Dealer_Account_Type')){
                dealerAcctRecTypeId=recTypeId;  
            }else if((acctRecTypeMap.get(recTypeId)).DeveloperName.equals('Customer_Account_Type')){
                custAcctRecTypeId=recTypeId;
            }
        }
        
        //Create an old account and a new account 
        List<Account> testAccounts = new List<Account>();
        testAccounts.add(new Account(name='Old Dealer Account',ACCOUNT_EXT_ID__c='Old Dealer Account',RecordTypeId=dealerAcctRecTypeId));
        testAccounts.add(new Account(name='New Dealer Account',ACCOUNT_EXT_ID__c='New Dealer Account',RecordTypeId=dealerAcctRecTypeId));
        testAccounts.add(new Account(name='Old Customer Account',ACCOUNT_EXT_ID__c='Old Customer Account',RecordTypeId=custAcctRecTypeId));
        testAccounts.add(new Account(name='New Customer Account',ACCOUNT_EXT_ID__c='New Customer Account',RecordTypeId=custAcctRecTypeId));
        
        List<SObject> tempListToInsert = new List<SObject>();
        for(Account a: testAccounts){
            tempListToInsert.add(a);
        }
        
        List<Contact> contactList = new List<Contact>();
        for(integer i=1;i<6;i++){
            contactList.add(new Contact(LastName='Contact'+i,FirstName='Test',Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' ,Account = new Account(ACCOUNT_EXT_ID__c='Old Dealer Account')));
        }
        for(Contact c:contactList){
            tempListToInsert.add(c);    
        }
        
        insert tempListToInsert;
        //system.debug('the id of the first account id is:'+testAccounts[0].id);
        //system.debug('the id of the second account id is:'+testAccounts[1].id);
         
        // Get the record types of the Sales Tool object, so that we can assign the id to the Sales Tool test record.
        Map<Id,RecordType> recTypeMap = new Map<Id,RecordType>([select id,SobjectType,DeveloperName from RecordType where SobjectType='Account_Mgmt__c']);
        Id custPlanRecTypeId, dealerPlanRecTypeId, tappDocRecTypeId;
        for(Id recTypeId: recTypeMap.keySet()){
            if((recTypeMap.get(recTypeId)).DeveloperName.equals('CFIS_Dealer_Account_Plan')){
                dealerPlanRecTypeId=recTypeId;  
            }else if((recTypeMap.get(recTypeId)).DeveloperName.equals('CFSC_Customer_Account_Plan')){
                custPlanRecTypeId=recTypeId;
            }else if((recTypeMap.get(recTypeId)).DeveloperName.equals('Dealer_TAPP_Document')){
                tappDocRecTypeId=recTypeId;
            }
        }
        
    
        // Create a TAPP Document Record
        Account_Mgmt__c tappRec = new Account_Mgmt__c();
        tappRec.name='Test TAPP Document';
        tappRec.recordTypeId=tappDocRecTypeId;
        tappRec.Account__c= testAccounts[0].id;
        tappRec.Territory_Manager__c= TM.id;
        tappRec.TP_OwnerShip_History__c='History';
        tappRec.TP_Year_of_Establishment__c='12';
        tappRec.Branches__c=12;
        tappRec.TP_New_Branches_Openings_this_Year__c=12;
        tappRec.TP_Ind_1__c='Agriculture';
        tappRec.TP_Sales_Percent_1__c=12;
        tappRec.TP_Ind_1_Comp_1__c='comp 11';
        tappRec.TP_Ind_1_Comp_2__c='comp 12';
        tappRec.TP_Ind_1_Comp_3__c='comp 13';
        tappRec.TP_Ind_2__c='Electric Power';
        tappRec.TP_Sales_Percent_2__c=12;
        tappRec.TP_Ind_2_Comp_1__c='comp 21';
        tappRec.TP_Ind_2_Comp_2__c='comp 22';
        tappRec.TP_Ind_2_Comp_3__c='comp 23';
        tappRec.TP_Ind_3__c='Rail';
        tappRec.TP_Sales_Percent_3__c=12;
        tappRec.TP_Ind_3_Comp_1__c='comp 31';
        tappRec.TP_Ind_3_Comp_2__c='comp 32';
        tappRec.TP_Ind_3_Comp_3__c='comp 33';
        tappRec.TP_Ind_4__c='Governmental';
        tappRec.TP_Sales_Percent_4__c=12;
        tappRec.TP_Ind_4_Comp_1__c='comp 41';
        tappRec.TP_Ind_4_Comp_2__c='comp 42';
        tappRec.TP_Ind_4_Comp_3__c='comp 43';
        tappRec.TP_Ind_5__c='Forestry';
        tappRec.TP_Sales_Percent_5__c=12;
        tappRec.TP_Ind_5_Comp_1__c='comp 51';
        tappRec.TP_Ind_5_Comp_2__c='comp 52';
        tappRec.TP_Ind_5_Comp_3__c='comp 53';
        tappRec.TP_Division_1__c='Construction Equipment';
        tappRec.TP_Division_2__c='Energy & Transportation';
        tappRec.TP_Division_3__c='Mining';
        tappRec.TP_Division_4__c='OEM';
        tappRec.TP_Division_5__c='Rental & Used';
        tappRec.TP_Num_Sales_Reps_1__c=12;
        tappRec.TP_Num_Sales_Reps_2__c=12;
        tappRec.TP_Num_Sales_Reps_3__c=12;
        tappRec.TP_Num_Sales_Reps_4__c=12;
        tappRec.TP_Num_Sales_Reps_5__c=12;
        tappRec.TP_Top_Customer_1__c='VALE';
        tappRec.TP_Top_Customer_2__c='ARG';
        tappRec.TP_Top_Customer_3__c='Queiroz Galvao';
        tappRec.TP_Top_Customer_4__c='Camargo Correa';
        tappRec.TP_Top_Customer_5__c='U&M';
        tappRec.TP_Conquest_Prospect_Account_1__c='Test Acct A';
        tappRec.TP_Conquest_Prospect_Account_2__c='Test Acct B';
        tappRec.TP_Conquest_Prospect_Account_3__c='Test Acct C';
        tappRec.TP_Conquest_Prospect_Account_4__c='Test Acct D';
        tappRec.TP_Conquest_Prospect_Account_5__c='Test Acct F';
        tappRec.TP_Contact_1__c=contactList[0].id;
        tappRec.TP_Contact_2__c=contactList[1].id;
        tappRec.TP_Contact_3__c=contactList[2].id;
        tappRec.TP_Contact_4__c=contactList[3].id;
        tappRec.TP_Contact_5__c=contactList[4].id;
        tappRec.TP_Who_To_Contact_Them_1__c='TM';
        tappRec.TP_Who_To_Contact_Them_2__c='tm2';
        tappRec.TP_Who_To_Contact_Them_3__c='tm3';
        tappRec.TP_Who_To_Contact_Them_4__c='tm4';
        tappRec.TP_Who_To_Contact_Them_5__c='tm5';
        tappRec.TP_Prev_Year_PINS__c=12;
        tappRec.TP_Prev_Year_POPS__c=12;
        tappRec.TP_Prev_Year_PODD__c=12;
        tappRec.TP_Prev_Year_Ins_PODD__c=12;
        tappRec.TP_Prev_Year_Mining_NBV__c=12;
        tappRec.TP_Prev_Year_Power_NBV__c=12;
        tappRec.TP_BP_PINS__c=12;
        tappRec.TP_BP_POPS__c=12;
        tappRec.TP_BP_PODD__c=12;
        tappRec.TP_BP_Ins_PODD__c=12;
        tappRec.TP_BP_Mining_NBV__c=12;
        tappRec.TP_BP_Power_NBV__c=12;
        tappRec.TP_YTD_PINS__c=12;
        tappRec.TP_YTD_POPS__c=12;
        tappRec.TP_YTD_PODD__c=12;
        tappRec.TP_YTD_Ins_PODD__c=12;
        tappRec.TP_YTD_Mining_NBV__c=12;
        tappRec.TP_YTD_Power_NBV__c=12;
        tappRec.TP_Year_1_PINS__c=12;
        tappRec.TP_Year_1_POPS__c=12;
        tappRec.TP_Year_1_PODD__c=12;
        tappRec.TP_Year_1_Ins_PODD__c=12;
        tappRec.TP_Year_1_Mining_NBV__c=12;
        tappRec.TP_Year_1_Power_NBV__c=12;
        tappRec.TP_Year_2_PINS__c=12;
        tappRec.TP_Year_2_POPS__c=12;
        tappRec.TP_Year_2_PODD__c=12;
        tappRec.TP_Year_2_Ins_PODD__c=12;
        tappRec.TP_Year_2_Mining_NBV__c=12;
        tappRec.TP_Year_2_Power_NBV__c=12;
        tappRec.TP_Year_3_PINS__c=12;
        tappRec.TP_Year_3_POPS__c=12;
        tappRec.TP_Year_3_PODD__c=12;
        tappRec.TP_Year_3_Ins_PODD__c=12;
        tappRec.TP_Year_3_Mining_NBV__c=12;
        tappRec.TP_Year_3_Power_NBV__c=12;
        tappRec.TP_Review_Quarter__c='Q4';
        tappRec.TP_Review_Year__c='2015';
        tappRec.TP_Attendees__c='Test1, Test2';
        tappRec.Next_Update__c=Datetime.now().addDays(7);
        //tappRec.TP_Check_Mining__c=TRUE;
        //tappRec.TP_Check_Power__c=TRUE;
        //tappRec.TP_Check_Insurance__c=TRUE;

        // Create a Customer Account Plan Record
        Account_Mgmt__c custAcctPlanRec = new Account_Mgmt__c();
        custAcctPlanRec.recordTypeId = custPlanRecTypeId;
        custAcctPlanRec.Territory_Manager__c= TM.id;
        custAcctPlanRec.name='Test Cust Acct Plan';
        custAcctPlanRec.Account__c = testAccounts[2].id;
        
        // Create a Dealer Account Plan Record
        Account_Mgmt__c dealerAcctPlanRec = new Account_Mgmt__c();
        dealerAcctPlanRec.recordTypeId = dealerPlanRecTypeId;
        dealerAcctPlanRec.Territory_Manager__c= TM.id;
        dealerAcctPlanRec.name='Test Dealer Acct Plan';
        dealerAcctPlanRec.Account__c = testAccounts[0].id;
        
        //Now insert the record
        Test.startTest();
        insert tappRec;
        insert dealerAcctPlanRec;
        insert custAcctPlanRec;     
        //insert new List<SObject> {tappRec,custAcctPlanRec,dealerAcctPlanRec};
        
        List<Dealer_Strategy__c> dsList = new List<Dealer_Strategy__c>();
        dsList.add(new Dealer_Strategy__c(Account_Management_Tool__c=tappRec.id,TP_Industry__c='Power'));
        dsList.add(new Dealer_Strategy__c(Account_Management_Tool__c=tappRec.id,TP_Industry__c='Insurance'));      
        dsList.add(new Dealer_Strategy__c(Account_Management_Tool__c=tappRec.id,TP_Industry__c='Mining'));
        dsList.add(new Dealer_Strategy__c(Account_Management_Tool__c=tappRec.id,TP_Industry__c='Marine'));
        dsList.add(new Dealer_Strategy__c(Account_Management_Tool__c=tappRec.id,TP_Industry__c='Paving'));
        dsList.add(new Dealer_Strategy__c(Account_Management_Tool__c=tappRec.id,TP_Industry__c='Forestry'));
        dsList.add(new Dealer_Strategy__c(Account_Management_Tool__c=tappRec.id,TP_Industry__c='BCP'));
        dsList.add(new Dealer_Strategy__c(Account_Management_Tool__c=tappRec.id,TP_Industry__c='All'));
                
        insert dsList;
        
        // Check if the Account to which this TAPP Doc record is attached has been populated with the TAPP Progress and TAPP Status
        Account oldDealerAcct = [select id,Dealer_Plan_Progress__c,
                            TAPP_Progress__c from Account where id=:testAccounts[0].id limit 1];
        Account oldCustomerAcct = [select id,Account_Plan_Progress__c
                                    from Account where id=:testAccounts[2].id limit 1];
                            
        Account_Mgmt__c tempTappRec = [select id,Progress__c,Status_new__c,Account__c from Account_Mgmt__c where id=:tappRec.id limit 1];
        Account_Mgmt__c tempCustAcctPlanRec = [select id,Progress__c,Status_new__c,Account__c from Account_Mgmt__c where id=:custAcctPlanRec.id limit 1];
        Account_Mgmt__c tempDealerAcctPlanRec = [select id,Progress__c,Status_new__c,Account__c from Account_Mgmt__c where id=:dealerAcctPlanRec.id limit 1];
        //system.debug('KP: the value of Account in the sales tool record is:'+ tempTappRec.Account__c);
        //system.debug('KP: the value of the second test account id is:'+testAccounts[1].id);
        
        system.assertEquals('Current',tempTappRec.Status_new__c);
        system.assertEquals('Current',tempCustAcctPlanRec.Status_new__c);
        system.assertEquals('Current',tempDealerAcctPlanRec.Status_new__c);


        
        // Now change the Account to the new Account on the Sales Tool Record.
        tempTappRec.Account__c =  testAccounts[1].id;
        tempCustAcctPlanRec.Account__c = testAccounts[3].id;
        tempDealerAcctPlanRec.Account__c = testAccounts[1].id;
        update tempTappRec;
        update tempCustAcctPlanRec;
        update tempDealerAcctPlanRec;
        //update new List<SObject> {tempTappRec,tempCustAcctPlanRec,tempDealerAcctPlanRec};
        Account newDealerAcct = [select id,Dealer_Plan_Progress__c,
                                TAPP_Progress__c from Account where id=:testAccounts[1].id limit 1];
        Account newCustomerAcct = [select id,Account_Plan_Progress__c
                                    from Account where id=:testAccounts[3].id limit 1];     
        tempTappRec = [select id,Progress__c,Status_new__c from Account_Mgmt__c where id=:tappRec.id limit 1];
        tempCustAcctPlanRec = [select id,Progress__c,Status_new__c,Account__c from Account_Mgmt__c where id=:custAcctPlanRec.id limit 1];
        tempDealerAcctPlanRec = [select id,Progress__c,Status_new__c,Account__c from Account_Mgmt__c where id=:dealerAcctPlanRec.id limit 1];
        oldDealerAcct = [select id,Dealer_Plan_Progress__c,Account_Plan_Progress__c,
                    TAPP_Progress__c from Account where id=:testAccounts[0].id limit 1];
        oldCustomerAcct = [select id,Dealer_Plan_Progress__c,Account_Plan_Progress__c,
                    TAPP_Progress__c from Account where id=:testAccounts[2].id limit 1];

        Test.stopTest();
        system.assertEquals('Current',tempTappRec.Status_new__c);
        system.assertEquals('Current',tempCustAcctPlanRec.Status_new__c);
        system.assertEquals('Current',tempDealerAcctPlanRec.Status_new__c);
        
     }
}