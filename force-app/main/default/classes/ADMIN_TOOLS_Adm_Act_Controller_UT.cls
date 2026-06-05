@isTest
public class ADMIN_TOOLS_Adm_Act_Controller_UT {
    
    public static Id createTestUser(){
        User tuser = GP_TestData.createTestAdminUser('testuser@test.com');
        tuser.Previous_Access_Profile_ID__c = tuser.ProfileId;
        update tuser;
        return tuser.Id;        
    }    
    
    public static Id createTestAdmAct(Id OwnID){
        Admin_Activity__c tAdmAct = new Admin_Activity__c(
            Ticket_Number__c = 'TestAdmActTest',
            OwnerId = OwnID 
        );
        insert tAdmAct;
        return tAdmAct.Id;
    }
    
    public static Id createTestRelease(){
        Release__c tRel = new Release__c(
            Name = 'TestRelTest'
        );
        insert tRel;
        return tRel.Id;
    }
    
    public static Id createTestReleaseItem(Id RelID, Id OwnID){
        Release_Item__c tRelItem = new Release_Item__c(
            Name = 'TestRelItemTest',
            Release__c = RelID,
            Owner__c = OwnID 
        );
        insert tRelItem;
        return tRelItem.Id;
    }
    
    public static Id createTestPAR(Id ReqID){
        Id recTypeId = [Select Id From RecordType Where DeveloperName = 'GIS_Break_Glass_PAR'].Id;
        Profile_Access_Request__c tPAR = new Profile_Access_Request__c(
            Requested_By__c = ReqID,
            RecordTypeId = recTypeId
        );
        insert tPAR;
        return tPAR.Id;
    }
    
    public static Id createTestSME(Id ReqID){        
        Subject_Matter_Expert__c tSME = new Subject_Matter_Expert__c();
        insert tSME;
        return tSME.Id;
    }
    
    public static String testBlob(String TypeTest){
        String blobTest;
        String blobTestFull = 'ID,TYPE__C,NAME,FILE_PATH__C,OBJECT__C,RECORDTYPEID,RELEASE_ITEM__C'+'\n'+'ApexClass,CS_CS2SF_Create,unpackaged/classes/CS_CS2SF_Create.cls,Modified'+'\n'+'CustomField,SB_Ref_Table__c.Class__c,unpackaged/objects/SB_Ref_Table__c.object,Modified'+'\n' +'Layout,Account-OEBS Customer Account Layout,unpackaged/layouts/Account-OEBS Customer Account Layout.layout,Created'+ '\n' + 'CustomLabel,GC_OCA_Phone_HelpText,unpackaged/labels/CustomLabels.labels,Created'+'\n'+'CustomMetadata,Credit_App_Co_Applicant_Setting.Canada_Partnership,unpackaged/customMetadata/Credit_App_Co_Applicant_Setting.Canada_Partnership.md,Modified';
        
        String blobTestList = 'ApexClass,CS_CS2SF_Create,unpackaged/classes/CS_CS2SF_Create.cls,Modified'+'\n'+'CustomField,SB_Ref_Table__c.Class__c,unpackaged/objects/SB_Ref_Table__c.object,Modified'+'\n' +'Layout,Account-OEBS Customer Account Layout,unpackaged/layouts/Account-OEBS Customer Account Layout.layout,Created'+ '\n' + 'CustomLabel,GC_OCA_Phone_HelpText,unpackaged/labels/CustomLabels.labels,Created'+'\n'+'CustomMetadata,Credit_App_Co_Applicant_Setting.Canada_Partnership,unpackaged/customMetadata/Credit_App_Co_Applicant_Setting.Canada_Partnership.md,Modified';
        If(TypeTest == 'Full'){
            blobTest = blobTestFull;
        }else{
            blobTest = blobTestList;
        }
        return blobTest;
        
    }
    
    @isTest
    public static void testScenario(){
        Id testOwn = createTestUser();
        Id testAdmAct = createTestAdmAct(testOwn);
        Id testPAR = createTestPAR(testOwn);
        Id testSME = createTestSME(testOwn);
        Id testRelItem =createTestReleaseItem(createTestRelease(),testOwn);
        List<Id> tUserList = new List<Id>();
        
        
        String csvCreate = ADMIN_TOOLS_Adm_Act_Controller.createCSV(testAdmAct, testBlob('Full'),'TEST');
        //system.debug( 'Rel Item CSV Create: ' + testRelItem);
        System.assert(csvCreate != NULL);
        
        List<Map<String, String>> docTest = ADMIN_TOOLS_Adm_Act_Controller.getAttachments(testAdmAct);
        //system.debug( 'Rel Item Doc Find: ' + testRelItem);
        system.debug( 'doc list: ' + docTest);        
        Id docTestId = Id.valueOf(docTest.get(0).get('value'));
        System.assert(docTestId != NULL);
        
        String csvImport = ADMIN_TOOLS_Adm_Act_Controller.importCSV(testAdmAct, docTestId,'CSV',null);
        System.assert(csvImport != NULL);
        
        String relCompCreate = ADMIN_TOOLS_Release_Controller.importCSV(createTestReleaseItem(createTestRelease(),testOwn),null,'list',testBlob('List'));
        
        String compCreate = ADMIN_TOOLS_Adm_Act_Controller.importCSV(testAdmAct,null,'list',testBlob('List'));
        System.assert(compCreate != NULL);
        
        String compDelete = ADMIN_TOOLS_Adm_Act_Controller.compDelete(NULL, testAdmAct, 'All');
        System.assert(compDelete != NULL);
        
        ADMIN_TOOLS_Adm_Act_Controller.RecInfoWrapper parInfo = ADMIN_TOOLS_Adm_Act_Controller.getRecordInfo(testAdmAct,'PAR',null);
        System.assert(parInfo!= NULL);
        
        ADMIN_TOOLS_Adm_Act_Controller.RecInfoWrapper smeInfo = ADMIN_TOOLS_Adm_Act_Controller.getRecordInfo(testRelItem,'SME','Mobile');
        System.assert(smeInfo!= NULL);
        
        ADMIN_TOOLS_Adm_Act_Controller.RecInfoWrapper mergeInfo = ADMIN_TOOLS_Adm_Act_Controller.getRecordInfo(testRelItem,'Request','AutoRabit');
        System.assert(mergeInfo!= NULL);
        
        String smePerm = ADMIN_TOOLS_Adm_Act_Controller.getUserPerm('SME',TRUE);
        System.assert(smePerm!= NULL);
        
        ADMIN_TOOLS_Adm_Act_Controller.RecInfoWrapper admActInfo = ADMIN_TOOLS_Adm_Act_Controller.getAdmActRecordInfo(testAdmAct);
        System.assert(admActInfo!= NULL);
        
        Id testUserProfile = [SELECT ProfileId FROM User WHERE Id=:testOwn].ProfileId;
        
        String parApprove = ADMIN_TOOLS_Adm_Act_Controller.parAction(testPAR, 'Approve',true);
        System.assert(parApprove != NULL);
        
        String parComplete = ADMIN_TOOLS_Adm_Act_Controller.parAction(testPAR,'Complete',true);
        System.assert(parComplete != NULL);
        
        String parDeny = ADMIN_TOOLS_Adm_Act_Controller.parAction(testPAR,'Deny',true);
        System.assert(parDeny != NULL);
        
        String parCancel = ADMIN_TOOLS_Adm_Act_Controller.parAction(testPAR, 'Cancel',true);
        System.assert(parCancel != NULL);
        
        String smeResolve = ADMIN_TOOLS_Adm_Act_Controller.smeAction(testSME,'Resolve');
        System.assert(smeResolve != NULL);
        
        String smeCancel = ADMIN_TOOLS_Adm_Act_Controller.smeAction(testSME,'Cancel');
        System.assert(smeCancel != NULL);
        
        //ADMIN_TOOLS_Adm_Act_Controller.updateParUser('Cancel',testOwn,null,null,null,String.valueOf(testUserProfile),null,false);
        
        tUserList.add(testPAR);
        ADMIN_TOOLS_Adm_Act_Controller.InvokedActions(tUserList);
        
    }
    
    public static testmethod void first1(){
        Test.startTest();
        Id testOwn = createTestUser();
        Id recTypeId = [Select Id From RecordType Where DeveloperName = 'GIS_Break_Glass_PAR'].Id;
        Profile_Access_Request__c tPAR = new Profile_Access_Request__c(
            Requested_By__c = testOwn,
            RecordTypeId = recTypeId
        );
        insert tPAR;
        
        Datetime dt = Datetime.now().addMinutes(1);
        String CRON_EXP = '0 '+ dt.minute() + ' * ' + dt.day() + ' ' + dt.month() + ' ? ' + dt.year();
        System.schedule('ADMIN_TOOLS_GIS_Break_Glass Test', CRON_EXP, new ADMIN_TOOLS_GIS_Break_Glass());   
        Test.stopTest();
    }
    
}