@isTest
private class GC_OCA_DeleteLetterBatchTest {
    
    @isTest static void test_delete_log_messages() {
      
        /*ContentVersion cv = new ContentVersion();
		cv.Title = 'Test Document';
		cv.PathOnClient = 'TestDocument.pdf';
		cv.VersionData = Blob.valueOf('Test Content');
		cv.PathOnClient = 'CAT Internal OCA';
        Date expected = Date.newInstance(2022, 3, 17);
        cv.ContentModifiedDate =  expected;
		Insert cv;*/
		
        RecordType prospectRecordType = [select Id from RecordType where Name = 'Prospect Account Type'];
	
        Account acct = new account(Name = 'test account', Account_country__c = 'US', BillingStreet = 'test', BillingCity = 'test', 
								BillingState = 'test', BillingPostalCode = 'test', BillingCountry = 'US', recordtypeId = prospectRecordType.Id,
								Source__c = 'test', Industry = 'test', Customer_Contact_Name__c = 'test', Customer_Classification__c = 'test',
								CurrencyIsoCode = 'USD', business_type__c = 'Sole Proprietor', ShippingStreet = 'test', ShippingCity = 'test',
								ShippingState = 'test', ShippingPostalCode = 'test', ShippingCountry = 'test');
		 
		insert acct;
        
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
		oca.Account__c = acct.Id;
		oca.ACN__c = '1234';
		oca.Bankruptcy_Description__c  = '1234';
		oca.Credit_Amount__c  = 1234;
		oca.Federal_Tax_ID_Number__c = '1234';
		//oca.Business_Contact__c =userinfo.getuserid();
		oca.Prior_Bankruptcy__c = '1234';
		oca.Sales_Tax_Exempt__c = false;
		oca.Status__c = 'Approved';
		oca.Type_of_Equipment__c = '1234';
        oca.Primary_Applicant_Email__c = 'test@cat.com';
		insert oca;
		
        
        Test.startTest();
        GC_OCA_DeleteLetterBatch batchDelete = new GC_OCA_DeleteLetterBatch();
        Id batchId =Database.executeBatch(batchDelete);
        SchedulableContext SC;
        batchDelete.execute(SC);
        
        GC_OCA_DeleteLetterBatch batchDelete1 = new GC_OCA_DeleteLetterBatch(oca.id);
        Id batchId1 =Database.executeBatch(batchDelete1);
        
        Test.stopTest();
        AsyncApexJob a = [Select Id, Status,ExtendedStatus,NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email from AsyncApexJob where Id =:batchid];
        System.assertEquals(1, a.TotalJobItems);

       
    }
 
    
}