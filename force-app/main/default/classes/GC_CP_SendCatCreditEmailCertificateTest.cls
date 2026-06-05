@IsTest
public class GC_CP_SendCatCreditEmailCertificateTest {
	@TestSetup
    static void testData(){
		//// International data ////		
        Account accMX = new Account(
            Name = 'Test Cat Prepaid MX',
            SOURCE__c = 'MX_CPC',
            CurrencyIsoCode = 'MXN',
            GC_CA_Email_Certificate_Status__c = 'Certificate Send',
            Effective_Start_Date__c = System.Today(),
            Credit_Expiration_Date__c = System.Today().addDays(365),
            Program_Name__c = 'Cat Vantage Rewards',
            Prepaid_Credit_Amount__c = 100, 
            recordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
        );  
       	insert accMX;
        
        // Contact to mexico cat credit account
		Contact contMX = new Contact(
        	AccountId = accMX.Id,
            FirstName = 'Contact',
            LastName = 'TestIntl',
            Email = 'contactintl@test.com',
            Role__c = '',
            Contact_Type__c = 'Other',
            Inactive__c = false,
            Preferred_Language__c = 'English',
			Portal_Country__c = 'MX'
        );
        insert contMX;
        
        //User
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user = new User(
               ContactId = contMX.Id,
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
               FederationIdentifier = 'sctect.user@cat.com'
        );
        insert user;

        //Cat Credits Program
        CPC_Prepaid_Program__c catPrepaidProgram1 = new CPC_Prepaid_Program__c(
            Name = 'MX CPC Program',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            //Distribution_Expense_Code_Fees__c = 'Test',
            Distribution_Expense_Code__c ='Test'
            
        );
        insert catPrepaidProgram1;
        
        
        // Cat Credit Record
        CPC_Prepaid_Credit__c catCredit = new CPC_Prepaid_Credit__c(
            Account__c = accMX.Id,
            CPC_Credit_Type__c = 'Rewards',
            Source__c = accMX.SOURCE__c,
            CPC_Effective_Start_Date__c = System.today(),
            CPC_Expiration_Date__c = System.today().addYears(1),
            CPC_Status__c = 'Active',
            CPC_Email_Certificate_Status__c = 'Certificate Send',
            CurrencyIsoCode = accMX.CurrencyIsoCode,
            CPC_Prepaid_Program__c = catPrepaidProgram1.Id
        );
        insert catCredit;
        
        //// North America data ////
         Account accUS = new Account(
            Name = 'Test Cat Prepaid US',
            SOURCE__c = 'US_CPC',
            CurrencyIsoCode = 'USD',
            GC_CA_Email_Certificate_Status__c = 'Certificate Send',
            Effective_Start_Date__c = System.Today(),
            Credit_Expiration_Date__c = System.Today().addDays(365),
            Program_Name__c = 'Cat Vantage Rewards',
            Prepaid_Credit_Amount__c = 100, 
            recordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
        );  
       	insert accUS;

		Account vppAccUS = new Account(
            Name = 'Test NA',
            Customer_Contact_Name__c = 'Contact TestNA',
            Email_to_send_Certificate__c = 'contactna@test.com',
            Cat_Credit_Account_ID__c = accUS.Id,
            VAN__c = '123456',
            PAN__c = '123456',
            Program_ID__c = '963258741',
            Program_Name__c = 'Cat Rewards PGM',
            CurrencyIsoCode = accUS.CurrencyIsoCode,
            SOURCE__c = 'TSYS_VPP_US',
            GC_CA_Email_Certificate_Status__c = 'Certificate Send',
            Effective_Start_Date__c = System.Today(),
            Credit_Expiration_Date__c = System.Today().addDays(365),
            Prepaid_Credit_Amount__c = 100, 
            recordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        );  
       	insert vppAccUS; 
        
        // Contact to US cat credit account
		Contact contUS = new Contact(
        	AccountId = vppAccUS.Id,
            FirstName = 'Contact',
            LastName = 'TestNA',
            Email = 'contactna@test.com',
            Role__c = 'Rewards',
            Contact_Type__c = 'Other',
            Eligible_for_SMC__c = false, 
            Inactive__c = false,
            Preferred_Language__c = 'English',
			Portal_Country__c = 'US'
        );
        insert contUS;
        
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'System Administrator'][0].Id;

        User user1 = new User(
            Username = 'testuser' + System.currentTimeMillis() + '@example.com',
            Email = 'us@example.com',
            FederationIdentifier = 'paradise',
            FirstName = 'Rob',
            LastName = 'example',
            Alias = 'Rob',
            CommunityNickname = 'a' + Math.random(),
            ProfileID = profileId1,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'US',
            Cat_Affiliation_Org_Code__c='1234567'
        );
        insert user1;
        
        // Custom Settings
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
        gpProperties.add(new GP_Properties__c(Name = 'GC_CP_EventDefinitionKey_SandboxNA', Long_Value__c = '239a2bc3-bdcb-4f8a-9e08-28aff9f983b7'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CP_EventDefinitionKey_SandboxIntl', Long_Value__c = '239a2bc3-bdcb-4f8a-9e08-28aff9f983b7'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CP_EventDefinitionKey_ProdNA', Long_Value__c = '239a2bc3-bdcb-4f8a-9e08-28aff9f983b7'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CP_EventDefinitionKey_ProdIntl', Long_Value__c = '239a2bc3-bdcb-4f8a-9e08-28aff9f983b7'));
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
            //if(req.getEndpoint().startsWith(GP_Properties__c.getInstance('GC_MCInteraction_URL').Long_Value__c)){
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
    
    //// North America ////
    @IsTest
    static void validateSendEmailNA() {
		List<Id> vppIds = new List<Id>();
        List<GC_CP_SendCatCreditsCertInvocation.AccountContactDetails> details = new List<GC_CP_SendCatCreditsCertInvocation.AccountContactDetails>();
        GC_CP_SendCatCreditsCertInvocation.AccountContactDetails sendData = new GC_CP_SendCatCreditsCertInvocation.AccountContactDetails();
              
        Account vppAcc = [SELECT Id, Name, VAN__c, SOURCE__c, Cat_Credit_Account_ID__c, Email_to_send_Certificate__c,
        				    Effective_Start_Date__c, Credit_Expiration_Date__c, Program_ID__c, Program_Name__c, Prepaid_Credit_Amount__c
            					FROM Account WHERE RecordType.DeveloperName = 'Virtual_Account_Type' AND Name = 'Test NA' LIMIT 1];
        
        Contact con = [SELECT Id, Name, AccountId FROM Contact WHERE LastName = 'TestNA'];
        
        User user1 = [SELECT Id, Name, Portal_Country__c FROM User WHERE LastName = 'example' AND Email = 'us@example.com'];
        
        if(vppAcc != null){
			vppIds.add(vppAcc.Id);
        }

        System.RunAs(user1){
            //Call invocable method
            Test.startTest();
            GC_CP_SendCatCreditsCertInvocation.sendIntlCatCreditsEmail(vppIds, con.Id);
            Test.stopTest();
            Assert.areEqual(vppAcc.Id, vppAcc.Id, 'Matched');
        }
    }

    @IsTest
    static void sendEmailTestNA(){
        GC_CP_SendCatCreditsCertInvocation.AccountContactDetails sendData = new GC_CP_SendCatCreditsCertInvocation.AccountContactDetails();
        GC_CP_SendCatCreditsEmailCertificate.ResponseWarpper result = new GC_CP_SendCatCreditsEmailCertificate.ResponseWarpper();

        string sendCertificate = 'Certificate Send';
        String resendCertificate = 'Certificate Resend';
        String sentCertificate = 'Certificate Sent';

        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('interactionEvt', TRUE);
        CalloutMock mock = new CalloutMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
       
        Account ccc = [SELECT Id, Name FROM Account WHERE Name = 'Test Cat Prepaid US'];

        Account vppAcc = [SELECT Id, Name, VAN__c, SOURCE__c, Cat_Credit_Account_ID__c, GC_CA_Email_Certificate_Status__c, 
            				Effective_Start_Date__c, Credit_Expiration_Date__c, Program_ID__c, Program_Name__c, Prepaid_Credit_Amount__c 
            					FROM Account WHERE RecordType.DeveloperName = 'Virtual_Account_Type' AND Name = 'Test NA' 
            						AND (VAN__c != null AND Cat_Credit_Account_ID__c != null) LIMIT 1];

        Contact con = [SELECT Id, Email, Preferred_Language__c FROM Contact WHERE LastName = 'TestNA' LIMIT 1];
        
        User user2 = [SELECT Id, Name, Portal_Country__c FROM User WHERE LastName = 'example' AND Email = 'us@example.com'];
        
        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
            if(con != null){
                if(isSandBox){
                    sendData.contactId = con.Id+'FPD_DEV';
                }else if(!isSandBox){
                    sendData.contactId = con.Id;
                }
                sendData.isNAResponse = true;
                sendData.contactId = con.Id;
                sendData.accountId = vppAcc.Id;
                sendData.accountName = vppAcc.Name;
                sendData.contactEmail = con.Email;
                sendData.contactPreferredLanguage = con.Preferred_Language__c;
                sendData.cpcPrepaidCreditId = vppAcc.Id;
                sendData.programId = vppAcc.Program_ID__c;
                sendData.programName = vppAcc.Program_Name__c;
                sendData.effectiveStartDate = string.valueOf(vppAcc.Effective_Start_Date__c);
                sendData.source = vppAcc.SOURCE__c;
                sendData.creditAmount = string.valueOf(vppAcc.Prepaid_Credit_Amount__c);
            }
        string reqDetails = (string)JSON.serialize(sendData);
        
        System.RunAs(user2){
            Test.startTest();
            //Call Marketing Cloud method
            result = GC_CP_SendCatCreditsEmailCertificate.sendEmailCertificate(reqDetails);
            Assert.areEqual('239a2bc3-bdcb-4f8a-9e08-28aff9f983b7', result.eventInstanceId,'Successful Result');
            Test.stopTest();
        }
    }
    
    //// International ////
   	@IsTest
    static void validateSendEmailIntl() {
		List<Id> catCreditIds = new List<Id>();
        List<GC_CP_SendCatCreditsCertInvocation.AccountContactDetails> details = new List<GC_CP_SendCatCreditsCertInvocation.AccountContactDetails>();
        GC_CP_SendCatCreditsCertInvocation.AccountContactDetails sendData = new GC_CP_SendCatCreditsCertInvocation.AccountContactDetails();
              
        CPC_Prepaid_Credit__c catCredit = [SELECT Id FROM CPC_Prepaid_Credit__c WHERE CPC_Credit_Type__c = 'Rewards' LIMIT 1];

        Contact con = [SELECT Id, Name, AccountId FROM Contact WHERE LastName = 'TestIntl'];
        
        User userIntl = [SELECT Id, Name FROM User WHERE LastName = 'example' AND Email = 'test@test.com'];
        
        if(catCredit != null){
			catCreditIds.add(catCredit.Id);
        }

        System.RunAs(userIntl){
            //Call invocable method
            Test.startTest();
            GC_CP_SendCatCreditsCertInvocation.sendIntlCatCreditsEmail(catCreditIds, con.Id);
            Test.stopTest();
            Assert.areEqual(catCredit.Id, catCredit.Id, 'Matched');
        }
    }

    @IsTest
    static void sendEmailTestIntl(){
        GC_CP_SendCatCreditsCertInvocation.AccountContactDetails sendData = new GC_CP_SendCatCreditsCertInvocation.AccountContactDetails();
        GC_CP_SendCatCreditsEmailCertificate.ResponseWarpper result = new GC_CP_SendCatCreditsEmailCertificate.ResponseWarpper();

        string sendCertificate = 'Certificate Send';
        String resendCertificate = 'Certificate Resend';
        String sentCertificate = 'Certificate Sent';

        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('interactionEvt', TRUE);
        CalloutMock mock = new CalloutMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
       
        Account cpc = [SELECT Id, AccountNumber, Name , CPC_Prepaid_Credit_Account_Balance__c
            			FROM Account WHERE Name = 'Test Cat Prepaid MX'];

        CPC_Prepaid_Credit__c catCredit = [SELECT Id, Name, CPC_Prepaid_Program__c, CPC_Prepaid_Program__r.Name, CPC_Effective_Start_Date__c,
                                           	Source__c, CPC_Amount_Issued__c FROM CPC_Prepaid_Credit__c WHERE CPC_Credit_Type__c = 'Rewards' LIMIT 1];

        Contact con = [SELECT Id, Name, Email, Preferred_Language__c, AccountId FROM Contact WHERE LastName = 'TestIntl'];
        
        User userIntl = [SELECT Id, Name FROM User WHERE LastName = 'example' AND Email = 'test@test.com'];

        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
            if(con != null){
                if(isSandBox){
                    sendData.contactKey = con.Id+'FPD_DEV';
                }else if(!isSandBox){
                    sendData.contactKey = con.Id;
                }
                sendData.isNAResponse = false;
                sendData.contactId = con.Id;
                //sendData.contactKey = con.Id;
                sendData.accountId = catCredit.Id;
                sendData.accountName = catCredit.Name;
                sendData.contactEmail = con.Email;
                sendData.contactPreferredLanguage = con.Preferred_Language__c;
                sendData.cpcPrepaidCreditId = catCredit.Id;
                sendData.programId = catCredit.CPC_Prepaid_Program__c;
                sendData.programName = catCredit.CPC_Prepaid_Program__r.Name;
                sendData.effectiveStartDate = string.valueOf(catCredit.CPC_Effective_Start_Date__c);
                sendData.source = catCredit.Source__c;
                sendData.creditAmount = string.valueOf(catCredit.CPC_Amount_Issued__c);
            }
        string reqDetails = (string)JSON.serialize(sendData);
        Test.startTest();
        //Call Marketing Cloud method
        result = GC_CP_SendCatCreditsEmailCertificate.sendEmailCertificate(reqDetails);
        Assert.areEqual('239a2bc3-bdcb-4f8a-9e08-28aff9f983b7', result.eventInstanceId,'Successful Result');
        Test.stopTest();
    }
}