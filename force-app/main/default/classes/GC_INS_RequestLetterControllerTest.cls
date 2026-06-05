@isTest(seeAllData=false)
public class GC_INS_RequestLetterControllerTest {
    @testSetup 
    static void datasetup() {
        Account acc = new Account(
            Name = 'Test INS Account',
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
        
        system.debug('acc created');
        
        Contact contact = new Contact(
            AccountId = acc.id,
            LastName = acc.name,
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Phone='121 212121212',
            MobilePhone='12112 121212',
            MailingStreet='Test',
            MailingCity='Test',
            MailingState='Test',
            MailingPostalCode='3435465',
            MailingCountry='test',
            firstName='Test'
            
        );
        insert contact; 
        system.debug('contact created');
        
        system.debug('user created');
        
        system.debug('permissions created');
        
        system.debug('req created');
        
        system.debug('ref letter created');
        GC_INS_Setting__mdt cm = [SELECT MasterLabel, value__c FROM GC_INS_Setting__mdt LIMIT 1] ;
        system.debug('custom setting created');
        
        
    }
    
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
    
    
    @isTest
    static void testLetter() {
        system.debug('testLetter');
        
        // Request__c request = [select id from  Request__c limit 1];
        Account acc = [select id  from Account where name ='Test INS Account' ];
        Contact  contact = [select id from Contact where accountid  =: acc.Id ];
        Id ProfileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'].Id;
        User user = new User(
            ContactId = contact.Id,
            Username = 'newins@portal.catfinancial.com',
            Email = 'a' + Math.random() + '@ins.com',
            FederationIdentifier = 'insfed',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttesti',
            ProfileID = ProfileId,            
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'US', 
            Country__c = 'US',
            Portal_Country__c ='US',
            Portal_Locale__c ='en_US'
        );
        insert user;
        assignCeDirectPermissionSet(user.Id);
        
        system.RunAs(user){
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
                Business_Start_Year__c = '2020',
                Contact_Name__c= contact.Id,
                Requested_Term_Effective_Date__c= Date.today()
                 
                
            );
            insert request;
            Asset__c equipment = new Asset__c(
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
                Amount_of_Loss__c= 1000.0,
                GC_INS_Information_on_losses__c = 'Test Loss',
                Information_on_losses__c = 'Test Loss',
                GC_INS_Future_Loss_Prevention__c = 'Loss Pre',
                Future_Loss_Prevention__c= 'Loss Pre',
                GC_INS_Equipment_Involved__c = 'Test Description',
                GC_INS_Cause_of_Loss__c = 'Fire',
                Cause_of_Loss__c = 'Fire',
                GC_INS_Date_of_Loss__c = Date.today(),
                Equipment_Involved__c= 'Test Description',
                Date_of_Loss__c = Date.today(),
                GC_INS_Sustained_Damage__c = 'Yes',
                Sustained_Damage__c='Yes',
                Account__c = acc.Id);
            insert loss;
            
            system.debug('user here');
            Test.startTest();
            
            try {
                system.debug('start here');
                Boolean isFromButton;
                 String fileName = isFromButton ? 'PDQuotePackage' : 'InsuranceRequest';
                Letter_Reference_Table__mdt ref1 =[
                    SELECT Id, MasterLabel, DeveloperName, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c,
                    Letter_Description__c, Manual_Fields__c
                    FROM Letter_Reference_Table__mdt WHERE MasterLabel ='fileName'
                ];
                Id  response = GC_INS_RequestLetterController.getRequestPDFGenerateId(request.Id+'');
            } catch (Exception e1) {
                system.debug('#############'+e1);
            }          
            try {
                GC_INS_RequestLetterController.parseResponse('response');
            }
            catch (Exception e) {
                system.debug('#############'+e);
            }
            try {
                 GC_INS_RequestLetterController.getRequestPDFGenerateIdinFuture(request.Id+'');
            }
            catch (Exception e) {
                system.debug('#############'+e);
            }
            Test.stopTest();
        }
    }
}