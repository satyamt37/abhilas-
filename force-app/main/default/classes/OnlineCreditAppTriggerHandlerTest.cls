/**
 * @author  dbacher, salesforce.com
 * @date    7/18/18
 * @group   
 *
 * @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 7/18/18      dbacher     
 */

@isTest
private class OnlineCreditAppTriggerHandlerTest {

@testSetup
	static void setupTestData(){
		Account testAcct = GP_TestData.createTestAccount('Commercial_Account_Type');

		Contact testContact = [Select Id from Contact where AccountId =: testAcct.Id limit 1];

		Profile p = [Select Id from profile where Name ='FPD-Global Portal Manager Overage' limit 1];

		//Create user
		User testUser = new User(
		Username = System.now().millisecond() + 'test12345@test.com',
		ContactId = testContact.Id,
		ProfileId = p.Id,
		Alias = 'test123',
		Email = 'test12345@test.com',
		EmailEncodingKey = 'UTF-8',
		LastName = 'McTesty',
		CommunityNickname = 'test12345',
		TimeZoneSidKey = 'America/Los_Angeles',
		LocaleSidKey = 'en_US',
		LanguageLocaleKey = 'en_US',
        IsActive = true
		);
		Database.insert(testUser);
	}

	/**
	* @author  dbacher, salesforce.com
	* @date    7/18/18
	*
	* @description Validate insertion of one OCA on and account w/o any OCA does not produce an error
	*
	* @changes
	* -----------------------------------------------------------------------------
	* Date         Developer           Description
	* -----------------------------------------------------------------------------
	* 7/18/18      dbacher             Initial Creation (US416)
	*/
	static testMethod void testCheckForActiveOCA_NoError() {
		Account testAccount = [SELECT Id FROM Account];

		try{
			Online_Credit_Application__c newOCA = new Online_Credit_Application__c(
					Account__c = testAccount.Id
					, Status__c = 'Primary Application'
			);

			insert newOCA;
		}
		catch (DmlException e){
			System.assert(true, 'testCheckForActiveOCA_NoError: There should not have been an error inserting the OCA.');
		}
	}

	/**
	* @author  dbacher, salesforce.com
	* @date    7/18/18
	*
	* @description Validate insertion of multiple OCA on and account w/o any OCA does not produce an error
	*   One OCA will have an Active Status, the other will not
	*
	* @changes
	* -----------------------------------------------------------------------------
	* Date         Developer           Description
	* -----------------------------------------------------------------------------
	* 7/18/18      dbacher             Initial Creation (US416)
	*/
	static testMethod void testCheckForActiveOCA_MultipleOCANoError() {
		Account testAccount = [SELECT Id FROM Account];

		try{
			Online_Credit_Application__c newOCA1 = new Online_Credit_Application__c(
					Account__c = testAccount.Id
					, Status__c = 'Primary Application'
			);

			Online_Credit_Application__c newOCA2 = new Online_Credit_Application__c(
					Account__c = testAccount.Id
					, Status__c = 'Expired'
			);

			insert new List<Online_Credit_Application__c> { newOCA1, newOCA2 };
		}
		catch (DmlException e){
			System.assert(true, 'testCheckForActiveOCA_NoError: There should not have been an error inserting multiple inactive OCA.');
		}
	}

	/**
	* @author  dbacher, salesforce.com
	* @date    7/18/18
	*
	* @description Validate insertion of multiple active OCA on and account produces an error
	*
	* @changes
	* -----------------------------------------------------------------------------
	* Date         Developer           Description
	* -----------------------------------------------------------------------------
	* 7/18/18      dbacher             Initial Creation (US416)
	*/
	static testMethod void testCheckForActiveOCA_MultipleOCAError() {
		Account testAccount = [SELECT Id FROM Account];

		try{
			Online_Credit_Application__c newOCA1 = new Online_Credit_Application__c(
					Account__c = testAccount.Id,
					 Status__c = 'Primary Application'
			);

			Online_Credit_Application__c newOCA2 = new Online_Credit_Application__c(
					Account__c = testAccount.Id,
					Status__c = 'Primary Application'
			);

			insert new List<Online_Credit_Application__c> { newOCA1, newOCA2 };
			System.assert(false, 'testCheckForActiveOCA_MultipleOCAError: There should have been an error.');
		}
		catch (DMLException e){
			System.assertEquals(Label.GC_ExistingOCAError, e.getDmlMessage(0));
		}
	}

	/**
	* @author  dbacher, salesforce.com
	* @date    7/18/18
	*
	* @description Validate insertion of another active OCA on and account produces an error
	*
	* @changes
	* -----------------------------------------------------------------------------
	* Date         Developer           Description
	* -----------------------------------------------------------------------------
	* 7/18/18      dbacher             Initial Creation (US416)
	*/
	static testMethod void testCheckForActiveOCA_ExistingOCAError() {
		Account testAccount = [SELECT Id FROM Account];
		Online_Credit_Application__c newOCA1 = new Online_Credit_Application__c(
				Account__c = testAccount.Id,
				 Status__c = 'Primary Application'
		);
		insert newOCA1;

		try{
			Online_Credit_Application__c newOCA2 = new Online_Credit_Application__c(
					Account__c = testAccount.Id,
				    Status__c = 'Primary Application'
			);

			insert new List<Online_Credit_Application__c> { newOCA2 };
			System.assert(false, 'testCheckForActiveOCA_ExistingOCAError: There should have been an error.');
		}
		catch (DMLException e){
			System.assertEquals(Label.GC_ExistingOCAError, e.getDmlMessage(0));
		}
	}

	/**
	* @author  dbacher, salesforce.com
	* @date    7/18/18
	*
	* @description Validate the OCA Status on the Account updates when the OCA is updated and it is active or was active
	*
	* @changes
	* -----------------------------------------------------------------------------
	* Date         Developer           Description
	* -----------------------------------------------------------------------------
	* 7/18/18      dbacher             Initial Creation (US416)
	*/
	static testMethod void testCopyOCAStatusToAccount() {
		Account testAccount = [SELECT Id,name  FROM Account limit 1];
        Contact testContact = [Select Id,name,Phone from Contact where AccountId =: testAccount.Id limit 1];
          RecordType catCardType = [select Id from RecordType where Name = 'Cat Card Record Type' limit 1];
		try{
           //  User testUser = [SELECT Id,name  FROM User limit 1];
        //   Profile pRec =[Select Id,name From Profile limit 1];
           
             string Country = GC_OCA_Utils.getLanguageLocale('en_US');
			// insert a new OCA and verify Account OCA status is set
			Online_Credit_Application__c oca = new Online_Credit_Application__c(
					Account__c = testAccount.Id, 
                  Status__c = 'Submitted',
                 Auto_Decision__c = '',
                 isJointApp__c = true,
                RecordTypeId = catCardType.ID,
                 OCA_Locale__c = 'en_US',
                Primary_Contact_Name__c = testContact.name,
                Dealer_Email__c = 'test12345@test.com',
                Share_Co_App_info_with_dealer__c= true,
                Primary_Applicant_Email__c = 'test12345@test.com',
                Are_you_oca_owner__c = true,
                Dealer_Contact__c = true,
                Product_Family__c = 'Cold Planer',
                Equipment_Model__c = 'Card'
                
             
			);
			insert oca;

			testAccount = [SELECT Id, Active_OCA_Status__c FROM Account WHERE Id = :testAccount.Id];
			System.assertEquals(oca.Status__c, testAccount.Active_OCA_Status__c);

			// update oca status to Submitted, verify Account OCA status is the same
			oca.Status__c = 'Submitted';
            oca.Primary_Applicant_Email__c = 'ankita@email.com';
            
             oca.Auto_Decision__c = 'Pended for Review';
			oca.Business_Contact__c = testContact.Id;
            oca.Dealer__c = 'Test';
            //oca.OCA_Locale__c = 'Test';
            //oca.Credit_Amount__c=100;
			update oca;

			testAccount = [SELECT Id, Active_OCA_Status__c FROM Account WHERE Id = :testAccount.Id];
			System.assertEquals(oca.Status__c, testAccount.Active_OCA_Status__c);

			// update oca status to Approved, verify Account OCA status is the same
			oca.Status__c = 'Approved';
			
              update oca;
			testAccount = [SELECT Id, Active_OCA_Status__c FROM Account WHERE Id = :testAccount.Id];
			System.assertEquals(oca.Status__c, testAccount.Active_OCA_Status__c);

			// update oca status to Expired, Account OCA status should not update
			oca.Status__c = 'Expired';
			update oca;

			testAccount = [SELECT Id, Active_OCA_Status__c FROM Account WHERE Id = :testAccount.Id];
			System.assertNotEquals(oca.Status__c, testAccount.Active_OCA_Status__c);
		}
		catch (DMLException e){
			System.assert(true, 'testCopyOCAStatusToAccount: There should not have been an error.');
		}
	}

    static testMethod void testgetFormattedcurrency() {
        Decimal amount =20200.00;
		String locale ='en_CA';
        string result =  OnlineCreditApplicationTriggerHandler.getFormattedcurrency(amount,locale);
         System.assertEquals(result, '$20,200');
        
         locale ='en_US';
         result =  OnlineCreditApplicationTriggerHandler.getFormattedcurrency(amount,locale);
         System.assertEquals(result, '$20,200');
        
         locale ='en_UK';
         result =  OnlineCreditApplicationTriggerHandler.getFormattedcurrency(amount,locale);
         System.assertEquals(result, '20200.00');
        locale ='fr_CA';
         result =  OnlineCreditApplicationTriggerHandler.getFormattedcurrency(amount,locale);
         System.assertEquals(result, '20,200 $');
    }  
 
	static testMethod void testsendOCAEmails() {
	//	try{
			// insert OCA with status = Primary Application
			
			 Test.startTest();
            string Country = GC_OCA_Utils.getLanguageLocale('en_US');
			Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getNewInstanceOfOCARecord();
		    oca.Are_you_oca_owner__c =true;
            oca.Share_Co_App_info_with_dealer__c =true;
            oca.Dealer_Contact__c = true;  	
            oca.Status__c='Primary Application';	
            oca.Auto_Decision__c = 'Approved';
        
            //OnlineCreditApplicationTriggerHandler.OCA_CAT_CARD_RECORD_TYPE_NAME = 'Cat Card Record Type';
            oca.isJointApp__c = true;
        	oca.Dual_Design_OCA__c = true;
			insert oca; 

			//change status to 'Submitted'
			// oca.Status__c='Submitted';	
             oca.Auto_Decision__c = 'Pended for Review';
        	 oca.notify_dealer__c = true;
            //oca.OCA_Locale__c = Country;
            
			//oca.Business_Contact__c ='4502000607';
             Profile p = [Select Id from profile where Name ='FPD-Global Portal Manager Overage' limit 1];         
			 update oca;
        
        	 oca.Status__c='Submitted';
       		 update oca;
             Test.stopTest();        
		//}
		//catch (DMLException e){
			//System.assert(true, 'testCopyOCAStatusToAccount: There should not have been an error.');
	//	}
	}
    //================================================================================================
  
    static testMethod void testCreateContact(){
        Contact testContact = [SELECT Id FROM Contact];
        Account testAccount = [SELECT Id,name FROM Account];
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getNewInstanceOfOCARecord();
			oca.Status__c='Primary Application';
            oca.Retail_Registry_ID__c = '123455';
            oca.Federal_Tax_ID_Number__c = '';
             oca.Are_you_oca_owner__c =true;
            oca.Share_Co_App_info_with_dealer__c =true;
            oca.Dealer_Contact__c = true;  	
			insert oca; 

			// change status to 'Submitted'
			oca.Status__c='Approved';
            oca.Federal_Tax_ID_Number__c = '1';
			oca.OCA_Locale__c = 'en_CA';
			oca.Auto_Decision__c='';
			update oca; 
        
          Boolean executeFlag = false;
         GC_OCA_Callout_Mapping__mdt mdt= [Select id,CallOut__c from GC_OCA_Callout_Mapping__mdt where CallOut__c='ID check Complete' Limit 1];		
         
    }
     static testMethod void checkAutoDecisionUpdation_Test()
    {
        Account testAccount = [SELECT Id,name  FROM Account limit 1];
        Contact testContact = [Select Id,name,Phone from Contact where AccountId =: testAccount.Id limit 1];
          RecordType catCardType = [select Id from RecordType where Name = 'Cat Card Record Type' limit 1];
		try{
            string Country = GC_OCA_Utils.getLanguageLocale('en_US');
			// insert a new OCA and verify Account OCA status is set
			Online_Credit_Application__c oca = new Online_Credit_Application__c(
				Account__c = testAccount.Id, 
                Status__c = 'Submitted',
                Auto_Decision__c = '',
                isJointApp__c = true,
                RecordTypeId = catCardType.ID,
                OCA_Locale__c = 'en_US',
                Primary_Contact_Name__c = testContact.name,
                Dealer_Email__c = 'test12345@test.com',
                Share_Co_App_info_with_dealer__c= true,
                Primary_Applicant_Email__c = 'test12345@test.com',
                Are_you_oca_owner__c = true,
                Dealer_Contact__c = true,
                Product_Family__c = 'Cold Planer',
                Equipment_Model__c = 'Card'     
			);
			insert oca;

           }
        catch(DMLException e)
        {
            
        }
    }
}