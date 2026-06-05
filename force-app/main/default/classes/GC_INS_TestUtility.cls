@IsTest 
public with sharing class GC_INS_TestUtility {
	static public String testSource = 'US_CFSC_OU';
	static public String testCountry = 'US';
	static public String customDealerCode;

    @TestVisible
    private static User generateTestDealer(){
		List<Account> accounts = new List<Account>();
		List<Contact> contacts = new List<Contact>();
		List<User> users = new List<User>();
		Id FPDDealerPartnerProfileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'].Id;
		Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        String dealerCode = (String.isNotBlank(customDealerCode)) ? customDealerCode : 'TD00';
        accounts.add(new Account(
            Name='Test Dealer0',
            CurrencyIsoCode = 'USD', 
            RecordTypeId = unisonDealerAccountTypeId,
            Dealer_Code_del__c = dealerCode,
            Account_Country__c = testCountry,
            SOURCE__c = testSource,
            GC_Record_Type__c = FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE
        ));
		insert accounts;
		
		List<Dealer_Location__c> locations = new List<Dealer_Location__c>();
		Integer dNo = 0;
		for(Account acc : accounts){
			locations.add(new Dealer_Location__c(
				Name = acc.Dealer_Code_del__c,
				Dealer_Location_Name__c = acc.Name,
				Dealer_Name__c = acc.Name,
				Dealer_Code__c = acc.Dealer_Code_del__c
			));
		}
		insert locations;

		Map<Id, Id> accToLocationMap = new Map<Id,Id>();
		for(Account acc : accounts){
			for(Dealer_Location__c loc : locations){
				if(loc.Dealer_Code__c==acc.Dealer_Code_del__c){
					accToLocationMap.put(acc.Id, loc.Id);
					break;
				}
			}
		}

		dNo = 0;
		for(Account acc : accounts){
			contacts.add(new Contact(
				AccountId = acc.Id,
				FirstName = 'Test',
				LastName = 'Dealer' + dNo,
				Email = 'test.dealer' + dNo + '@test.com',
				Contact_Type__c = 'Dealer',
				Role__c = 'Other',
				Dealer_Location__c = accToLocationMap.get(acc.Id)
			));
			dNo+=1;
		}
		insert contacts;
		dNo = 0;
		for(Contact cont : contacts){
			String randomString = generateRandomString(32);
			String username = 'insurance.testDealer' + randomString + '@fpd.cat.com';
			users.add(new User(
				ContactId = cont.Id,
				Username = username,
				Email = username,
				FederationIdentifier = randomString,
				FirstName = 'Test',
				LastName = 'Dealer' + dNo,
				Alias = 'testd' + dNo,
				CommunityNickname = randomString,
				ProfileId = FPDDealerPartnerProfileId,
				Portal_Country__c = testCountry,
				PortalRole = 'Manager',
				LocaleSidKey = 'en_US',
				LanguageLocaleKey = 'en_US',
				TimeZoneSidKey = 'America/Los_Angeles',
				EmailEncodingKey='UTF-8'
			));
			dNo+=1;
		}
		insert users;
        assignCeDirectPermissionSet(users[0].Id);
		return [
            SELECT Id, AccountId, ContactId FROM User WHERE Id = :users[0].Id
        ];
	}

    @TestVisible
    private static TestRequestWrapper buildTestRequest(){
        TestRequestWrapper result = new TestRequestWrapper();
        User testDealer = generateTestDealer();
        Account dealacc = new Account(
            Id = testDealer.AccountId,
            Billingstreet = 'Street',
            Billingcity = 'city',
            Billingstate = 'Alabama',
            Billingpostalcode = '66666',
            Billingcountry = 'US'
        );
        update dealacc;
        Account acc;
        Contact cont;
        Request__c request;
        Asset__c equipment;
        Loss__c loss;
        System.runAs(testDealer){
            acc = new Account(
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
                Account_AR_Country__c = 'US',
                RecordTypeId = GC_INS_Utility.insProspectRecTypeId
            );
            insert acc;
            cont = new Contact(
                FirstName = 'Test', 
                LastName = 'Insurance', 
                Email = 'catinsurancetest@example.com', 
                Phone = '701-555-5555', 
                MobilePhone = '218-555-5555',
                AccountId = acc.Id
            );
            insert cont;
            Terms_and_Agreement__c ta =new  Terms_and_Agreement__c(
                Account__c = dealacc.id,
                Agreement_Body__c ='test text',
                is_active__c =true,
                recordTypeId = GC_INS_Utility.custAgreementRT
            );
            insert ta;  
            Terms_and_Agreement__c ta1 =new  Terms_and_Agreement__c(
                Account__c = dealacc.id,
                Agreement_Body__c ='test text',
                is_active__c = false,
                recordTypeId = GC_INS_Utility.custAgreementRT
            );
            insert ta1;  
            
            request = new Request__c(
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
                Dealer_Name__c = dealacc.Id,
                Business_Start_Year__c = '2020',
                RecordTypeId = GC_INS_Utility.insReqRecTypeId
            );
            insert request;
            
            equipment = new Asset__c(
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
                Automatic_Fire_Suppression_Devices__c = true,
                Extinguishers__c = true,
                gc_INS_Outstanding_Loan__c = 'Yes',
                RecordTypeId = GC_INS_Utility.insuranceEquipRTId
            );
            insert equipment;
            
            loss = new Loss__c(
                Request_Number__c = request.Id,
                GC_INS_Amount_of_Loss__c = 1000.0,
                GC_INS_Information_on_losses__c = 'Test Loss',
                GC_INS_Future_Loss_Prevention__c = 'Loss Pre',
                GC_INS_Equipment_Involved__c = 'Test Description',
                GC_INS_Cause_of_Loss__c = 'Fire',
                GC_INS_Date_of_Loss__c = Date.today(),
                GC_INS_Sustained_Damage__c = 'Yes',
                Account__c = acc.Id
            );
            insert loss;
        }
        result.testDealer = testDealer;
        result.acc = acc;
        result.cont = cont;
        result.dealacc = dealacc;
        result.request = request;
        result.equipment = equipment;
        result.loss = loss;
        return result;
    }

    @TestVisible
    private static void assignCeDirectPermissionSet(Id userId){
        System.runAs(new User(Id=UserInfo.getUserId())){
            try{
                PermissionSet ps = [
                    SELECT Id FROM PermissionSet
                    WHERE Name = 'CE_Direct' LIMIT 1
                ];
                Database.insert(new PermissionSetAssignment(PermissionSetId=ps.Id, AssigneeId = userId));
            } catch(Exception e){
                // no permission set to assign
            }
        }
    }

    @TestVisible
    private static User getTestDealer(){
        User testDealer;
        Id FPDDealerPartnerProfileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'].Id;
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        try{
            testDealer = [
                SELECT Id, ContactId, AccountId
                FROM User
                WHERE Profile.Id = :FPDDealerPartnerProfileId
                AND Account.RecordTypeId = :unisonDealerAccountTypeId
                AND Account.GC_Record_Type__c = :FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE
                AND Username LIKE 'insurance.testDealer%@fpd.cat.com'
                LIMIT 1
            ];
        } catch(Exception e){
            System.debug(e.getLineNumber());
            System.debug(e.getMessage());
        }
        return testDealer;
    }
    
    @TestVisible
    private static GC_INS_TestUtility.TestRequestWrapper getTestRequest(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = new GC_INS_TestUtility.TestRequestWrapper();
        try{
            
            wrapper.request = [
                SELECT Id, Account__c, gc_INS_AntiTheft_Devices__c, Theft_Prevention_Description__c, Suppression_Device_Type__c,
                Fire_Loss_Prevention__c, gc_INS_Dealer_Maintenance_CSAs__c, Maintained_By__c, Other_Maintained_By__c,
                gc_INS_Operator_Training__c, Nonconstruction_Operations__c, gc_INS_Borrowed_Equipment_Coverage__c,
                Machines_Rented_Annually__c, Small_toolsgenerators__c, Compact_Construction__c, Backhoes__c, RecordTypeId, 
                Excavators__c, TrackType_Tractors__c, OffRoad_Truck__c, Paving_Equipment__c, Other__c, Other_Rented_Equipment__c,
                Rented_Average_Value__c, Rented_Highest_Value__c, Annual_Rental_Cost__c, gc_INS_Miscellaneous_Tools_Coverage__c,
                Tools_LimitDeductible__c, Tools_Deductible_Requested__c, Equipment_Experience_Years__c, Signature__c,
                Signed_Date__c, Acknowledgement__c, Partial_Data_Saved__c, Dealer_Name__c, Business_Start_Year__c
                FROM Request__c
                WHERE RecordTypeId = :GC_INS_Utility.insReqRecTypeId
                LIMIT 1
            ];
            wrapper.acc = [
                SELECT Id, Name
                FROM Account
                WHERE Id = :wrapper.request.Account__c
            ];
            wrapper.cont = [
                SELECT Id, AccountId, FirstName, LastName, Email, Phone, MobilePhone
                FROM Contact
                WHERE AccountId = :wrapper.request.Account__c LIMIT 1
            ];
            wrapper.testDealer = getTestDealer();
            wrapper.dealacc = [
                SELECT Id, Name, Dealer_Code_del__c
                FROM Account
                WHERE Id = :wrapper.testDealer.AccountId
            ];
            wrapper.equipment = [
                SELECT Id, Request_Name__c, Make__c, Model__c, Year__c, Description__c, SerialNumber__c, Insured_Value__c, RecordTypeId, 
                Insurance_Deductible__c, Loss_Payee_Name__c, Loss_Payee_City__c, Loss_Payee_State__c, Loss_Payee_Street_Address__c,
                Loss_Payee_Zip__c, gc_INS_Logging__c, Automatic_Fire_Suppression_Devices__c, Extinguishers__c, gc_INS_Outstanding_Loan__c 
                FROM Asset__c
                WHERE RecordTypeId = :GC_INS_Utility.insuranceEquipRTId
                AND Request_Name__c = :wrapper.request.Id
                LIMIT 1
            ];
            wrapper.loss = [
                SELECT Id, Request_Number__c, GC_INS_Amount_of_Loss__c, GC_INS_Information_on_losses__c, GC_INS_Future_Loss_Prevention__c,
                GC_INS_Equipment_Involved__c, GC_INS_Cause_of_Loss__c, GC_INS_Date_of_Loss__c, GC_INS_Sustained_Damage__c, Account__c 
                FROM Loss__c
                WHERE Request_Number__c = :wrapper.request.Id
                AND RecordTypeId = :GC_INS_Utility.insEquipLossRTId
                LIMIT 1
            ];
            return wrapper;
        } catch(Exception e){
            System.debug(e.getLineNumber());
            System.debug(e.getMessage());
            return wrapper;
        }
    }

    @TestVisible
	private static String generateRandomString(Integer len) {
		final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
		String randStr = '';
		while (randStr.length() < len) {
		   Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
		   randStr += chars.substring(idx, idx+1);
		}
		return randStr; 
	}

    @TestVisible
	private static User generateTestUserForCountry(String countryCode){
		User curUser = new User(Id=UserInfo.getUserId());
		Id systemAdminProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
		String randomString = generateRandomString(32);
		String username = 'testUser' + countryCode + '.' + randomString + '@fpd.cat.com';
		User testUser = new User(
			Username = username,
			Email = username,
			FirstName = countryCode,
			LastName = 'testUser',
			FederationIdentifier = randomString,
			Alias = 'testu' + countryCode,
			ProfileId = systemAdminProfileId,
			Country__c = countryCode,
			UserRoleId = [SELECT Id FROM UserRole WHERE Name = 'Caterpillar Financial'].Id,
			Elevated_Access_Reason__c = 'Deployment',
			LocaleSidKey = 'en_US',
			LanguageLocaleKey = 'en_US',
			TimeZoneSidKey = 'America/Los_Angeles',
			EmailEncodingKey='UTF-8'
		);
		System.runAs(curUser){
			insert testUser;
		}
        assignCeDirectPermissionSet(testUser.Id);
		return testUser;
	}
    
	@TestVisible 
	private class TestRequestWrapper{
        public User testDealer{get;set;}
        public Account acc{get;set;}
        public Contact cont{get;set;}
        public Account dealacc{get;set;}
        public Request__c request{get;set;}
        public Asset__c equipment{get;set;}
        public Loss__c loss{get;set;}
	}
    
}