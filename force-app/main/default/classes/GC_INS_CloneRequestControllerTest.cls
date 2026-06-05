@isTest
public with sharing class GC_INS_CloneRequestControllerTest {
   public Request__c request;
     @testSetup 
    static void datasetup() {
        TA_Country__c us = new TA_Country__c();
        us.name = 'US';
        us.country_code__c = 'US';
        insert us;
        State_or_Territory__c pa = new State_or_Territory__c();
        pa.name = 'Pennsylvania';
        pa.Abbreviation__c = 'PA';
        pa.country__c = us.id;
        State_or_Territory__c nsw = new State_or_Territory__c();
        nsw.name = 'Arizona';
        nsw.Abbreviation__c = 'AZ';
        nsw.country__c = us.id;
        list<State_or_Territory__c> stateList = new list<State_or_Territory__c>();
        stateList.add(nsw);
        stateList.add(pa);
        insert stateList;
        GC_TestUtil.createGPProperties();
        
        
          Account acc = new Account(
            Name = 'Test Account',
            Cust_DBA__c = 'Test DBA',
            Account_Ship_To_Address1__c = '123 Main St',
            Account_Ship_To_City__c = 'Anytown',
            Account_Ship_To_State_Province__c = 'CA',
            Account_Ship_To_Zip_Postal_Code__c = '12345',
            Account_Ship_To_Country__c = 'US',
            Account_AR_Address__c = '456 Elm St',
            Account_AR_City__c = 'Anytown',
            Account_AR_State__c = 'CA',
            Account_AR_Zip__c = '54321',
            Account_AR_Country__c = 'US'
        );
        insert acc;
         Id custAgreementRT = Schema.SObjectType.Terms_And_Agreement__c.getRecordTypeInfosByName()
        .get('Insurance Customer Agreement')
        .getRecordTypeId();
        
       
        //create test account 
        Account dealacc = GC_TestUtil.createTestAccount('Special_Dealer_Account_Type');

        dealacc.Billingstreet = 'Street';
        dealacc.Billingcity = 'city';
        dealacc.Billingstate = 'Alabama';
        dealacc.Billingpostalcode = '666666';
        dealacc.Billingcountry = 'US';
        update dealacc;
    
        Terms_and_Agreement__c ta =new  Terms_and_Agreement__c();
        ta.Account__c =dealacc.id;
        ta.Agreement_Body__c ='test text';
        ta.is_active__c =true;
         ta.recordTypeId = custAgreementRT;
        insert ta;  
         Terms_and_Agreement__c ta1 =new  Terms_and_Agreement__c();
        ta1.Account__c =dealacc.id;
        ta1.Agreement_Body__c ='test text';
        ta1.is_active__c =false;
         ta1.recordTypeId = custAgreementRT;
        insert ta1;  
        
     
        
        Request__c request = new Request__c(
            gc_INS_AntiTheft_Devices__c = 'Yes',
            Theft_Prevention_Description__c = 'Test Description',
            Suppression_Device_Type__c = 'Yes - Automatic Fire Suppression Devices',
            Fire_Loss_Prevention__c = 'Test Fire Loss',
            gc_INS_Dealer_Maintenance_CSAs__c = 'Yes',
            Maintained_By__c = 'Employees',
            Other_Maintained_By__c = 'Test Other Maintenance',
            gc_INS_Operator_Training__c = 'Yes',
            Nonconstruction_Operations__c = 'test',
            gc_INS_Borrowed_Equipment_Coverage__c = 'Yes',
            Machines_Rented_Annually__c = 'Less than 5',
            Small_toolsgenerators__c = true,
            Compact_Construction__c = true,
            Backhoes__c = true,
            Excavators__c = true,
            TrackType_Tractors__c = true,
            OffRoad_Truck__c = true,
            Paving_Equipment__c = true,
            Other__c = true,
            Other_Rented_Equipment__c = 'Test Other Equipment',
            Rented_Average_Value__c = 1000,
            Rented_Highest_Value__c = 2000,
            Annual_Rental_Cost__c = 3000,
            gc_INS_Miscellaneous_Tools_Coverage__c = 'Yes',
            Tools_LimitDeductible__c = '$10,000 Maximum',
            Tools_Deductible_Requested__c = 'Test Deductible',
            Equipment_Experience_Years__c = 'Less than 1',
            Signature__c = 'Test Signature',
            Signed_Date__c = Date.today(),
            Acknowledgement__c = true,
            Partial_Data_Saved__c = false,
            Account__c = acc.id,
            Business_Start_Year__c = '2020'
        );
        insert request;
         //Account__c,Dealer_Name__c,RecordTypeId ,Make__c, Insurance_Equip_Description__c ,Year__c , SerialNumber__c , Model__c,State_Location__c ,Insured_Value__c,Insurance_Deductible__c,Request_Name__c ,gc_INS_Logging__c,gc_INS_Outstanding_Loan__c,Loss_Payee_Name__c ,Loss_Payee_City__c,Loss_Payee_State__c,Loss_Payee_Country__c,Loss_Payee_Street_Address__c,Loss_Payee_Zip__c,gc_INS_AntiTheft_Devices__c,Theft_Prevention_Description__c,Extinguishers__c,Automatic_Fire_Suppression_Devices__c   ,No_Fire_Suppression_Devices__c ,Suppression_Device_Type__c ,Fire_Loss_Prevention__c,gc_INS_Dealer_Maintenance_CSAs__c,Maintained_By__c,Other_Maintained_By__c ,gc_INS_Operator_Training__c,Nonconstruction_Operations__c ,Equipment_Experience_Years__c from Asset__c where Request_Name__c = :sanitizedReqId with USER_MODE ] ;
        
        ContentVersion testContent = new ContentVersion(
            Title = 'Test File',
            VersionData = Blob.valueOf('Test file content'),
            PathOnClient = 'test.txt'
        );
        
    insert testContent;
        ContentVersion insertedVersion = [
            SELECT Id, ContentDocumentId 
            FROM ContentVersion 
            WHERE Id = :testContent.Id
            LIMIT 1
        ];

        // Step 4: Link the ContentDocument to the Request__c using ContentDocumentLink
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = insertedVersion.ContentDocumentId,
            LinkedEntityId = request.Id,
            ShareType = 'V' // Viewer access
        );
        insert cdl;
        
        Asset__c equipment = new Asset__c(
            Account__c=acc.id,
            Dealer_Name__c=dealacc.id,
            Request_Name__c = request.Id,
            Make__c = 'Test Make',
            Model__c = 'Test Model',
            Year__c = '2022',
            Description__c = 'Test Description',
            SerialNumber__c = 'Test Serial Number',
            Insured_Value__c = 1000.00,
            Insurance_Deductible__c = '$1,000',
            Loss_Payee_Name__c = 'test',
            Loss_Payee_City__c = 'Chennai',
            Loss_Payee_State__c = 'TN',
            Loss_Payee_Street_Address__c = 'chn',
            Loss_Payee_Zip__c = '54321',
            gc_INS_Logging__c = 'Yes',
            gc_INS_Outstanding_Loan__c = 'Yes');
        insert equipment;
        
        
        Loss__c loss = new Loss__c(
                Request_Number__c = request.Id,
                GC_INS_Amount_of_Loss__c = 1000.0,
                GC_INS_Information_on_losses__c = 'Test Loss',
                GC_INS_Future_Loss_Prevention__c = 'Loss Pre',
                GC_INS_Equipment_Involved__c = 'Test Description',
                GC_INS_Cause_of_Loss__c = 'Fire',
                GC_INS_Date_of_Loss__c = Date.today(),
                GC_INS_Sustained_Damage__c = 'Yes',
                Account__c = acc.Id);
            insert loss;
              
     
            OFAC_Result__c ofc = new OFAC_Result__c(Address__c ='test', Business_Individual__c ='test', 
            Date__c= Date.today(), Date_Resolved__c=Date.today(), Message__c='Test', Name__c='Test', 
           OFAC_Fail__c=false, Request__c = request.Id, Resolution_Comments__c='Yes', Resolved__c=true, 
            Resolved_By__c='Yes', Status__c='esy'); 
                 	 insert ofc;                                   
         
/*
        // Create a ContentVersion record
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test File';
        cv.PathOnClient = 'TestPath';
        cv.VersionData = Blob.valueOf('Test file content'); // Required field
        cv.FirstPublishLocationId = request.Id; // Linking the file to the account
        
        insert cv;

        // Retrieve the ContentDocumentId
        ContentDocument cd = [SELECT Id FROM ContentDocument WHERE Id = :cv.ContentDocumentId LIMIT 1];

        // Create a ContentDocumentLink to associate it with another record
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = cd.Id;
        cdl.LinkedEntityId = request.Id;
        cdl.ShareType = 'V';
        cdl.Visibility = 'AllUsers';
        
        insert cdl;*/
    }
    
@isTest
static void testCloneRequestwithRelatedList() {
    /*// Create and insert a Request__c record   
    Request__c req = new Request__c(Business_Start_Year__c = '2001'); 
    insert req;
    // Create and insert related Asset__c records 
    Asset__c ast1 = new Asset__c(Name = 'Test Asset 1', Request_Name__c = req.Id);
    Asset__c ast2 = new Asset__c(Name = 'Test Asset 2', Request_Name__c = req.Id); 
    insert new List<Asset__c>{ast1, ast2};
    // Create and insert related Loss__c records 
    Loss__c loss1 = new Loss__c( Request_Number__c = req.Id); 
    Loss__c loss2 = new Loss__c( Request_Number__c = req.Id); 
    insert new List<Loss__c>{loss1, loss2};
*/
    Test.startTest(); 
    Request__c req = [select id from  Request__c limit 1];
    Id clonedRequestId = GC_INS_CloneRequestController.cloneRequestwithRelatedList(req.Id); 
    Test.stopTest();

    // Verify cloned Request__c 
    Request__c clonedReq = [SELECT Id, Name FROM Request__c WHERE Id = :clonedRequestId]; 
    System.assertNotEquals(null, clonedReq); 
    System.assertNotEquals(clonedReq.Id, req.Id);
    // Verify cloned Asset__c 
    List<Asset__c> clonedAssets = [SELECT Id, Name, Request_Name__c FROM Asset__c WHERE Request_Name__c = :clonedRequestId]; 
    System.assertEquals(1, clonedAssets.size());
    // Verify cloned Loss__c 
    List<Loss__c> clonedLosses = [SELECT Id, Name, Request_Number__c FROM Loss__c WHERE Request_Number__c = :clonedRequestId]; 
    System.assertEquals(1, clonedLosses.size());
	}
}