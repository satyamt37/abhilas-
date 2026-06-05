@isTest
public class ADMIN_TOOLS_Release_Controller_UT {

    public static Id createTestUser(){
        User tuser = GP_TestData.createTestAdminUser('testuser@test.com');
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
    
    public static Id createTestRelease(Integer days){
        Date dToday=date.today().addDays(days);
         Release__c tRel = new Release__c(
            Name = 'TestRelTest',
            Release_Date__c = dToday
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
        Id testRel = createTestRelease(0);
        Id testRel2 = createTestRelease(30);
        Id testOwn = createTestUser();
        Id testRelItem = createTestReleaseItem(testRel,testOwn);
        
        
        String csvCreate = ADMIN_TOOLS_Release_Controller.createCSV(testRelItem, testBlob('Full'),'TEST');
        //system.debug( 'Rel Item CSV Create: ' + testRelItem);
        System.assert(csvCreate != NULL);
        
        List<Map<String, String>> docTest = ADMIN_TOOLS_Release_Controller.getAttachments(testRelItem);
        //system.debug( 'Rel Item Doc Find: ' + testRelItem);
		system.debug( 'doc list: ' + docTest);        
        Id docTestId = Id.valueOf(docTest.get(0).get('value'));
        System.assert(docTestId != NULL);
        
        String csvImport = ADMIN_TOOLS_Release_Controller.importCSV(testRelItem, docTestId,'CSV',null);
        System.assert(csvImport != NULL);
        
        String admCompCreate = ADMIN_TOOLS_Adm_Act_Controller.importCSV(createTestAdmAct(testOwn),null,'list',testBlob('List'));
        
        String compCreate = ADMIN_TOOLS_Release_Controller.importCSV(createTestReleaseItem(testRel,testOwn),null,'list',testBlob('List'));
        System.assert(compCreate != NULL);
        
        String compCreate2 = ADMIN_TOOLS_Release_Controller.importCSV(createTestReleaseItem(testRel2,testOwn),null,'list',testBlob('List'));
        System.assert(compCreate2 != NULL);
        
        String compDelete = ADMIN_TOOLS_Release_Controller.compDelete(NULL, testRelItem, 'All');
        System.assert(compDelete != NULL);
        
        String relCompGen = ADMIN_TOOLS_Release_Controller.genComps(testRel);
        System.assert(relCompGen != NULL);
        
        String relClose = ADMIN_TOOLS_Release_Controller.relClose(testRel);
        System.assert(relClose != NULL);
        
        String relTransfer = ADMIN_TOOLS_Release_Controller.relItemTransfer(createTestReleaseItem(testRel2,testOwn),testRel2,'Test Reason');
        System.assert(relTransfer != NULL);
        
        String getUser = ADMIN_TOOLS_Release_Controller.getUserInfo();
        System.assert(getUser != NULL);
        
        List<Map<String, String>> getRel = ADMIN_TOOLS_Release_Controller.getReleases(createTestReleaseItem(testRel,testOwn));
        System.assert(getRel.size() > 0);
        
        //String compCreate3 = ADMIN_TOOLS_Release_Controller.importCSV(null, createTestReleaseItem(testRel2,testOwn));
        //System.assert(compCreate3 != NULL);
        
    }
    
    
}