@isTest

public class VL_BulkDisableControllerTests {
    
    static void generateTestData(){
        //Account
        Account acct = new Account();
        acct.name = 'Acct Test';
        insert acct;
        
        list<Contract_c__c> conts = new list<Contract_c__c>();
        list<Asset__c> assets = new list<Asset__c>();
        
        //Contracts with test branch code/dealer values
        Contract_c__c cont = new  Contract_c__c();
        cont.Account__c = acct.id;
        cont.Source__c = 'CN_CCFL_OU';
        cont.Name = 'Cont1';
        cont.Branch_Code__c = 'branch1';
        cont.Unison_Dealer__c = 'deal1';
        conts.add(cont);        
        
        //Contracts with test branch code/dealer values
        Contract_c__c cont2 = new  Contract_c__c();
        cont2.Account__c = acct.id;
        cont2.Source__c = 'CN_CCFL_OU';
        cont2.Name = 'Cont2';
        cont2.Branch_Code__c = 'branch2';
        cont2.Unison_Dealer__c = 'deal2';
        conts.add(cont2);
        
        insert conts;
        
        Asset__c asst = new Asset__c();
        asst.Account__c = acct.id;
        asst.RecordTypeId = VL_Utility.getVisionLinkRecordTypeId();
        asst.Contract_Number__c = cont.id;
        assets.add(asst);
        
        Asset__c asst2 = new Asset__c();
        asst2.Account__c = acct.id;
        asst2.RecordTypeId = VL_Utility.getVisionLinkRecordTypeId();
        asst2.Contract_Number__c = cont2.id;
        assets.add(asst2);
        
        
        insert assets;
    }

    static testMethod void testSetBulkSchedule(){
        
        //**IMPORTANT: If this test is failing, check to be sure at least one China user is in the group below and that NO ADMINS are listed!
        // Admin users are exempt from the validation rules and will break the test assertions
        //Run this as a random China SU user to make sure the date validation rules fire
        User user = new User();
        List<String> userList = new List<String>();    
        List<String> UserEmail = new List<String>();    
        Group g = [SELECT (select userOrGroupId from groupMembers) FROM group WHERE developername = 'CCFL_VisionLink_SU_Alerts']; 
        for (GroupMember gm : g.groupMembers) {        
            user = [SELECT id, department FROM user WHERE id = :gm.userOrGroupId];
        }
        
      
        Test.startTest();

        System.runAs(user) {
            
            //For some reason, the record created in the sharedTestData function is not seen by this user, even though
            // sharing rules are good. As a workaround, have the user create one manually
            VisionLink_Shutdown__c vlShutdown2 = new VisionLink_Shutdown__c();
            vlShutdown2.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Master_Schedule');
            vlShutdown2.CountryId__c = 'China';
            insert vlShutdown2;     
            
            //Initiate page
            PageReference pageRef = Page.VL_BulkDisable;
            Test.setCurrentPage(pageRef);
            VL_BulkDisableController bulkController = new VL_BulkDisableController();
    
            //Test with invalid dates
            bulkController.vlShutdown.Shutdown_Time__c = Datetime.now()-1;
            bulkController.vlShutdown.Email_Warning_Time__c = Datetime.now()-1;
            bulkController.setDisableSchedule();
            
            
            //Populate necessary fields
            bulkController.vlShutdown.Shutdown_Options__c = 'Disabled';
            bulkController.vlShutdown.Shutdown_Time__c = Datetime.now()+2;        
            bulkController.vlShutdown.Email_Warning_Time__c = Datetime.now()+1;
            bulkController.vlShutdown.Email_Body__c = 'Test email';
            bulkController.setDisableSchedule();
            
            //Grab valid dates into vars
            dateTime shutdownTime = bulkController.vlShutdown.Shutdown_Time__c;
            dateTime emailTime = bulkController.vlShutdown.Email_Warning_Time__c;
            
            //Execute without proper access level
            string userId = userinfo.getUserId();
            User usr = [Select id from user where id = :userId];
            usr.VisionLink_Access__c = '3';
            update usr;
            bulkController.setDisableSchedule();
            
            Test.stopTest();
            
            //Verify Shutdown record
            VisionLink_Shutdown__c vlShutdown = VL_Utility.getMasterShutdownRecord();
            System.assertEquals(shutdownTime, vlShutdown.Shutdown_Time__c);
            System.assertEquals('Disabled', vlShutdown.Shutdown_Options__c);
            System.assertEquals(emailTime, vlShutdown.Email_Warning_Time__c);
            System.assertEquals('Test email', vlShutdown.Email_Body__c);
            
            // the following test method needs fixing
            //Verify pending record
            //VisionLink_Shutdown__c vlShutdownPending = VL_Utility.getPendingShutdownRecord();
            //System.assertEquals(shutdownTime, vlShutdownPending.Shutdown_Time__c);
            
            //Expected page messages: 1.) Invalid shutdown time 2.) Invalid email time 3.) Success 4.) VL Access level
            //list<ApexPages.Message> errMessages = ApexPages.getMessages();
            //system.assertEquals(4, errMessages.size());
        }

    }
    
    static testMethod void testCancelBulkSchedule(){
        
        //Generate existing master record
        VL_RegBatchTests.generateSharedTestData();
        
        VisionLink_Shutdown__c vlShutdown = VL_Utility.getMasterShutdownRecord();
        vlShutdown.Shutdown_Time__c = datetime.now()+5;
        vlShutdown.Email_Warning_Time__c = datetime.now()+4;
        vlShutdown.Shutdown_Options__c = 'Derated';
        update vlShutdown;
        
        VisionLink_Shutdown__c vlShutdownPending = vlShutdown.clone(false, false);
        vlShutdownPending.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Pending Schedule');
        insert vlShutdownPending;
        
        Test.startTest();
        PageReference pageRef = Page.VL_BulkDisable;
        Test.setCurrentPage(pageRef);
        VL_BulkDisableController bulkController = new VL_BulkDisableController();
        
        //Cancel schedule
        bulkController.cancelSchedule();
        Test.stopTest();
        
        //Verify Cleared Shutdown record
        vlShutdown = VL_Utility.getMasterShutdownRecord();
        
        System.assertEquals(null, vlShutdown.Shutdown_Time__c);
        System.assertEquals(null, vlShutdown.Shutdown_Options__c);
        System.assertEquals(null, vlShutdown.Email_Warning_Time__c);
        
        //Verify pending record was canceled
        vlShutdownPending = [select id, recordtypeid from VisionLink_Shutdown__c where id = :vlShutdownPending.id];
        System.assertNotEquals(VL_Utility.getShutdownRecordTypeId('Cancelation'), vlShutdownPending.RecordTypeId);
        
        //Verify no page errors
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(0, errMessages.size());
    }

    static testmethod void testBulkFilters(){
        VL_RegBatchTests.generateSharedTestData();
        generateTestData();
        
        Test.startTest();
        //Initiate page
        PageReference pageRef = Page.VL_BulkDisable;
        Test.setCurrentPage(pageRef);
        VL_BulkDisableController bulkController = new VL_BulkDisableController();
        
        //Start the scheduler to cover the getHourlyScheduler check
        HourlyMonitorController.start();
        
        //Test Scheduler Start
        Data_Refresh__c chinaRefresh = new Data_Refresh__c();
        chinaRefresh.Unison_China_Load_Date__c = datetime.now().addDays(-2);
        insert chinaRefresh;
        bulkController.startHourlyScheduler();
        
        //Populate necessary fields
        bulkController.vlShutdown.Shutdown_Options__c = 'Disabled';
        bulkController.vlShutdown.Shutdown_Time__c = Datetime.now()+2;        
        bulkController.vlShutdown.Email_Warning_Time__c = Datetime.now()+1;
        bulkController.vlShutdown.Email_Body__c = 'Test email';
        
        //Test "Equal to" filter
        bulkController.vlShutdown.Dealer_Filter_Options__c = VL_Utility.EQUALS;
        bulkController.vlShutdown.Dealer_Filter__c = 'deal1';
        bulkController.vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        bulkController.vlShutdown.Branch_Code_Filter__c = 'branch1';
        bulkController.setDisableSchedule();
            //Verify 1 success message
            list<ApexPages.Message> errMessages = ApexPages.getMessages();
            system.assertEquals(1, errMessages.size(), 'Valid equal to');
            
        //Test "Contains" filter
        bulkController.vlShutdown.Dealer_Filter_Options__c = VL_Utility.CONTAINS;
        bulkController.vlShutdown.Dealer_Filter__c = 'deal';
        bulkController.vlShutdown.Branch_Code_Options__c = VL_Utility.CONTAINS;
        bulkController.vlShutdown.Branch_Code_Filter__c = 'branch';
        bulkController.setDisableSchedule();
            //Verify 1 success message
            errMessages = ApexPages.getMessages();
            system.assertEquals(1, errMessages.size(), 'Valid contains');
    }

    static testmethod void testInvalidBulkFilters(){
        VL_RegBatchTests.generateSharedTestData();
        generateTestData();
        
        Test.startTest();
        //Initiate page
        PageReference pageRef = Page.VL_BulkDisable;
        Test.setCurrentPage(pageRef);
        VL_BulkDisableController bulkController = new VL_BulkDisableController();
        
        //Populate necessary fields
        bulkController.vlShutdown.Shutdown_Options__c = 'Disabled';
        bulkController.vlShutdown.Shutdown_Time__c = Datetime.now()+2;        
        bulkController.vlShutdown.Email_Warning_Time__c = Datetime.now()+1;
        bulkController.vlShutdown.Email_Body__c = 'Test email';         
        
    
        //Test Invalid "Equal to" filter
        bulkController.vlShutdown.Dealer_Filter_Options__c = VL_Utility.EQUALS;
        bulkController.vlShutdown.Dealer_Filter__c = 'dealEqualWrong';
        bulkController.vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        bulkController.vlShutdown.Branch_Code_Filter__c = 'branchEqualWrong';
        bulkController.setDisableSchedule();
            //Verify 1 generic error message
            list<ApexPages.Message> errMessages = ApexPages.getMessages();
            system.assertEquals(1, errMessages.size(), 'Invalid equal to');
 
        //Test Invalid "Contains" filter
        bulkController.vlShutdown.Dealer_Filter_Options__c = VL_Utility.CONTAINS;
        bulkController.vlShutdown.Dealer_Filter__c = 'dealContainWrong';
        bulkController.vlShutdown.Branch_Code_Options__c = VL_Utility.CONTAINS;
        bulkController.vlShutdown.Branch_Code_Filter__c = 'dealContainWrong';
        bulkController.setDisableSchedule();
            //Verify 1 error message
            errMessages = ApexPages.getMessages();
            system.assertEquals(1, errMessages.size(), 'Invalid contains');
    }
    
    static testMethod void testRoundSchedule(){
                
        //Time: 1:00 //Schedule: 1:00 Expected result: 2:00 (Don't Round)
        dateTime currTime = datetime.newInstance(2012, 01, 01, 01, 00, 00);
        dateTime schedTime = datetime.newInstance(2012, 01, 01, 01, 00, 00);
        dateTime resultTime = datetime.newInstance(2012, 01, 01, 02, 00, 00);
        system.assertEquals(resultTime, VL_Utility.roundScheduleTimes(currTime, schedTime), 'Sched Test 1');
        
        //Time: 1:00 Schedule: 1:30:01 Expected result: 2:00 (Round Up)
        schedTime = datetime.newInstance(2012, 01, 01, 01, 30, 01);
        system.assertEquals(resultTime, VL_Utility.roundScheduleTimes(currTime, schedTime), 'Sched Test 2');
        
        //Time: 1:00 //Schedule: 2:01 //Expected result: 2:00 (Round Down)
        schedTime = datetime.newInstance(2012, 01, 01, 02, 01, 00);
        system.assertEquals(resultTime, VL_Utility.roundScheduleTimes(currTime, schedTime), 'Sched Test 3');
        
        //Time: 1:30 //Schedule: 1:45 //Expected result: 2:00 (Round Up)
        currTime = datetime.newInstance(2012, 01, 01, 01, 30, 00);
        schedTime = datetime.newInstance(2012, 01, 01, 01, 45, 00);
        system.assertEquals(resultTime, VL_Utility.roundScheduleTimes(currTime, schedTime), 'Sched Test 4');
        
        //Time: 1:59 //Schedule: 2:00 //Expected result: 2:00 (Don't Round)
        currTime = datetime.newInstance(2012, 01, 01, 01, 59, 00);
        schedTime = datetime.newInstance(2012, 01, 01, 02, 00, 00);
        system.assertEquals(resultTime, VL_Utility.roundScheduleTimes(currTime, schedTime), 'Sched Test 5');
        
        //Time: 1:58 //Schedule: 1:59 //Expected result: 2:00 (Round Up)
        currTime = datetime.newInstance(2012, 01, 01, 01, 58, 00);
        schedTime = datetime.newInstance(2012, 01, 01, 01, 59, 00);
        system.assertEquals(resultTime, VL_Utility.roundScheduleTimes(currTime, schedTime), 'Sched Test 6');
    }
}