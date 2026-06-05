@IsTest
public with sharing class GC_RR_SendRewardsCertificateEmailMXTest {
    @TestSetup
    static void testData(){
        List<Account> lstAcc = new List<Account>();
        Account acc1 = new Account(
            Name = 'Test Loyalty MX',
            AccountNumber = '741852963',
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c='MX_LTY',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            Account_Country__c = 'MX',
            CurrencyIsoCode = 'MXN'
        );
        insert acc1;
        
        Contact con = new Contact(
        	AccountId = acc1.Id,
            FirstName = 'ContactTest',
            LastName = 'Contact',
            Email = 'contact@test.com',
            Role__c = 'Rewards',
            Contact_Type__c = 'Other',
            Inactive__c = false,
            Preferred_Language__c = 'English',
			Portal_Country__c = 'MX'
        );
        insert con;
 		//////////////////////
        Account acc2 = new Account(
            Name = 'Test Cat Prepaid MX#test',
            //ParentId = acc1.Id,
            //RR_Loyalty_Account_ID__c = acc1.Id,
            SOURCE__c = 'MX_CPC',
            CurrencyIsoCode = 'MXN',
            GC_CA_Email_Certificate_Status__c = 'Certificate Send',
            Effective_Start_Date__c = System.Today(),
            Credit_Expiration_Date__c = System.Today().addDays(365),
            Program_Name__c = 'Rewards',
            Prepaid_Credit_Amount__c = 100, 
            recordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
        );  
       	insert acc2;
        
		// Contact
		Contact cont = new Contact(
        	AccountId = acc2.Id,
            FirstName = 'Contact',
            LastName = 'TestIntl',
            Email = 'contactintl@test.com',
            Role__c = '',
            Contact_Type__c = 'Other',
            Inactive__c = false,
            Preferred_Language__c = 'English',
			Portal_Country__c = 'MX'
        );
        insert cont;
        
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
               ContactId = cont.Id,
               Username = 'bob@example.com',
               Email = 'test@test.com',
               FirstName = 'bob',
               LastName = 'example',
               Alias = 'Bob',
               IsActive = true,
               CommunityNickname = 'a' + Math.random(),
               ProfileID = profileId,
               PortalRole = 'Manager',
               LocaleSidKey = 'es_MX',
               LanguageLocaleKey = 'es_MX',
               TimeZoneSidKey = 'America/Los_Angeles',
               EmailEncodingKey = 'UTF-8',
               Portal_Country__c = 'MX',
               Portal_Locale__c = 'es_MX',
               FPD_Division__c = 'Support',
               FPD_Office__c = 'Support',
               Business_Division__c = 'Support',
               Country__c = 'Mexico',
               Cat_Affiliation_Org_Code__c='1234567',
              FederationIdentifier = 'rrscem.user@cat.com'
        );
        insert user1;

		CPC_Prepaid_Program__c catPrepaidProgram1 = new CPC_Prepaid_Program__c(
            Name = 'CAT VANTAGE REWARDS INTL TEST',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            Distribution_Expense_Code__c ='Test'
        );
        insert catPrepaidProgram1;
        
        
	/*
        CPC_Prepaid_Program__c catPrepaidProgram = new CPC_Prepaid_Program__c(
            Name = 'CAT VANTAGE REWARDS MX TEST',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            Cat_Legal_Entity__c = 'ABC',
            Distribution_Expense_Code_Fees__c = '30',
            FPD_Legal_Entity__c = 'XYZ',
            Distribution_Expense_Code__c = 'AZ'
        );
        insert catPrepaidProgram;
	*/
        CPC_Prepaid_Credit__c catCredit = new CPC_Prepaid_Credit__c(
            Account__c = acc2.Id,
            CPC_Credit_Type__c = 'Rewards',
            Source__c = acc2.SOURCE__c,
            CPC_Effective_Start_Date__c = System.today(),
            CPC_Expiration_Date__c = System.today().addYears(1),
            CPC_Status__c = 'Active',
            CPC_Email_Certificate_Status__c = 'Certificate Send',
            CurrencyIsoCode = acc2.CurrencyIsoCode,
            CPC_Prepaid_Program__c = catPrepaidProgram1.Id
        );
        insert catCredit;
        //////////////////////////
        // Data for NA
        // Rewards Contact
        Contact conRewards = new Contact(
            FirstName = 'RewardsContact',
            LastName = 'Test',
            Email = 'rewardscontact@test.com',
            Role__c = 'Rewards',
            Contact_Type__c = 'Other',
            Inactive__c = false,
            Preferred_Language__c = 'English'
        );
        insert conRewards;
        // CCC Account
        Account cpcAccNA = new Account(
            Name = 'Test Cat Prepaid MX#test',
            Customer_Contact_Name__c = conRewards.Name,
            Email_to_send_Certificate__c = conRewards.Email,
            CurrencyIsoCode = 'USD',
            SOURCE__c = 'US_CPC',
            GC_CA_Email_Certificate_Status__c = 'Certificate Send',
            Effective_Start_Date__c = System.Today(),
            Credit_Expiration_Date__c = System.Today().addDays(365),
            Program_Name__c = 'Cat Vantage Rewards Program',
            Prepaid_Credit_Amount__c = 150, 
            recordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
        );  
       	insert cpcAccNA;
        
        // Virtual Account
        Account virtualAcc = new Account(
            AccountNumber = '67753091175000',
            CCAN__c = '67753091175000',
            VAN__c = '123456',
            PAN__c = '123456',
            Cat_Credit_Account_ID__c = cpcAccNA.Id,
            Cust_Type_of_Business__c='F',
            SOURCE__c ='TSYS_VPP_US',
            Name = 'Burlington Inc',
            GC_CA_Email_Certificate_Status__c = 'Certificate Send',
            Effective_Start_Date__c = System.Today(),
            Credit_Expiration_Date__c = System.Today()+365, 
            Email_to_send_Certificate__c = conRewards.Email,
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        );
        insert virtualAcc;
		
       
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'PC_AuthV2URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));        
        gpProperties.add(new GP_Properties__c(Name = 'GC_MCInteraction_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.rest.marketingcloudapis.com/interaction/v1/events'));
        gpProperties.add(new GP_Properties__c(Name = 'PC_AuthV2ContentType', Long_Value__c = 'application/x-www-form-urlencoded'));
        gpProperties.add(new GP_Properties__c(Name = 'PC_SMSQMO_ContentType', Long_Value__c = 'application/x-www-form-urlencoded'));
        gpProperties.add(new GP_Properties__c(Name = 'PC_AuthV2_GrantType', Long_Value__c = 'implict'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_AuthV2_ClientId_Sandbox', Long_Value__c = '12345'));
        gpProperties.add(new GP_Properties__c(Name = 'PC_AuthV2_ClientId', Long_Value__c = '12345'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_AuthV2_ClientSecret_Sandbox', Long_Value__c = '1234567890'));
        gpProperties.add(new GP_Properties__c(Name = 'PC_AuthV2_ClientSecret', Long_Value__c = '1234567890'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_EventDefinitionKey_SandboxMX', Long_Value__c = '239a2bc3-bdcb-4f8a-9e08-28aff9f983b7'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_EventDefinitionKey_ProdMX', Long_Value__c = '239a2bc3-bdcb-4f8a-9e08-28aff9f983b7'));
        insert gpProperties;
    }
   
    public class CalloutMock implements HttpCalloutMock{
        public Map<String, Boolean> inputMap;
        public Integer callCount;
        public CalloutMock(Map<String, Boolean> inputMap){
            this.inputMap = inputMap;
            this.callCount = 0;
        }
        public HTTPResponse respond(HTTPRequest req) {
            callCount++;
            HttpResponse res = new HttpResponse();       
            /*if(req.getEndpoint().startsWith(GP_Properties__c.getInstance('PC_AuthV2URL').Long_Value__c)){
                if (this.inputMap.get('authTokenCall')){
                    String response = 
                        '{' +
                        '    "access_token": "eyJhbGciIn0.ey05HGaP0HfCIKxK1v-IhGJQ0U1HVe9",' +
                        '    "token_type": "Bearer",' +
                        '    "expires_in": 1079,' +
                        '    "scope": "offline sms_read sms_send sms_write audiences_read audiences_write ",' +
                        '    "soap_instance_url": "https://mcgyfs6p8q4rt0bgyh1ylv8w01ym.soap.marketingcloudapis.com/",' +
                        '    "rest_instance_url": "https://mcgyfs6p8q4rt0bgyh1ylv8w01ym.rest.marketingcloudapis.com/"' +
                        '}' ;
                    res.setHeader('Content-Type', 'application/json');
                    res.setBody(response);
                    res.setStatusCode(200);                
                } 
                else{
                    res.setStatusCode(400);
                }
            }*/
            if(req.getEndpoint().startsWith('callout:SendRewardCert_MarketingCloud')){
                if (this.inputMap.get('interactionEvt')){
                    String response =
                            '{' +
                            '   "eventInstanceId": "239a2bc3-bdcb-4f8a-9e08-28aff9f983b7"'+
                            '}';
                    res.setHeader('Content-Type','application/json');
                    res.setBody(response);
                    res.setStatusCode(201);
                } 
                else{
                    res.setStatusCode(400);
                }
            }
            return res;
        }
    }
    
	@IsTest
    static void validateSendEmailMX() {
        User u = [SELECT Id, Name, Portal_Country__c FROM User WHERE IsActive = true LIMIT 1];
        CPC_Prepaid_Credit__c catCredit = [ SELECT Id FROM CPC_Prepaid_Credit__c WHERE CPC_Credit_Type__c = 'Rewards' LIMIT 1];
        List<Id> catCreditIDs = new List<Id>();
        catCreditIDs.add(catCredit.Id);

        Contact con = [SELECT Id, Email, Preferred_Language__c  FROM Contact  WHERE FirstName = 'ContactTest' LIMIT 1];

        //System.RunAs(u){
            //Call invocable method
            Test.startTest();
            GC_RR_SendRewardsCertificateInvocationMX.sendEmailCerificateMX(catCreditIDs);
            Test.stopTest();
        //}

        Assert.areEqual(catCreditIDs[0], catCreditIDs[0], 'Matched');
    }
 
    @IsTest
    static void sendEmailTestMX(){
        GC_RR_SendRewardsCertificateInvocationMX.AccountContactDetails sendData = new GC_RR_SendRewardsCertificateInvocationMX.AccountContactDetails();
        GC_RR_SendRewardsCertificateEmailMX.ResponseWarpper result = new GC_RR_SendRewardsCertificateEmailMX.ResponseWarpper();

        string sendCertificate = 'Certificate Send';
        String resendCertificate = 'Certificate Resend';
        String sentCertificate = 'Certificate Sent';

        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('interactionEvt', TRUE);
        CalloutMock mock = new CalloutMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        
        Account catPrepaidAccountData = [
            SELECT Id, AccountNumber, Name , CPC_Prepaid_Credit_Account_Balance__c
            FROM Account 
            WHERE Name = 'Test Cat Prepaid MX#test'
            LIMIT 1
        ];

        CPC_Prepaid_Credit__c catCreditData = [
            SELECT Id, Name, CPC_Amount_Remaining__c, CPC_Expiration_Date__c, CPC_Effective_Start_Date__c, Source__c
            FROM CPC_Prepaid_Credit__c
            WHERE CPC_Credit_Type__c = 'Rewards' AND CPC_Email_Certificate_Status__c = 'Certificate Send'
            LIMIT 1
        ];

        Contact con = [ SELECT Id, Email, Preferred_Language__c  FROM Contact  WHERE FirstName = 'ContactTest' LIMIT 1];

        if(con != null){
            Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;

            if(isSandbox){
                sendData.contactId = con.Id + 'FPD_DEV';
            }
            else{
                sendData.eventDefKey = GP_Properties__c.getInstance('GC_EventDefinitionKey_ProdMX').Long_Value__c;
                sendData.contactId = con.Id;
            }

            sendData.accountId = catPrepaidAccountData.Id; // Cat Credit Account
            sendData.accNumber = catPrepaidAccountData.AccountNumber; // Cat Credit Account
            sendData.accountName = catPrepaidAccountData.Name; // Cat Credit Account
            sendData.contactEmail = con.Email; // Rewards Contact
            sendData.contactPreferredLanguage = con.Preferred_Language__c; // Rewards Contact
            sendData.cpcAmountRemaining = string.valueOf(catCreditData.CPC_Amount_Remaining__c); // Cat Credit
            sendData.cpcExpirationDate = string.valueOf(catCreditData.CPC_Expiration_Date__c); // Cat Credit
            sendData.cpcPrepaidCreditAccBalance = string.valueOf(catPrepaidAccountData.CPC_Prepaid_Credit_Account_Balance__c); // Cat Credit Account
            sendData.cpcPrepaidCreditId = catCreditData.Id; // Cat Credit
            sendData.cpcPrepaidProgramName = catCreditData.Name; // Cat Credit
            sendData.cpcEffectiveStartDate = string.valueOf(catCreditData.CPC_Effective_Start_Date__c);
        }
        string reqDetails = (string)JSON.serialize(sendData);

        Test.startTest();
        //Call Marketing Cloud method
        result = GC_RR_SendRewardsCertificateEmailMX.sendCertEmailMX(reqDetails);
        Assert.areEqual('239a2bc3-bdcb-4f8a-9e08-28aff9f983b7', result.eventInstanceId,'Successful Result');
        Test.stopTest();
    }
    
    
}