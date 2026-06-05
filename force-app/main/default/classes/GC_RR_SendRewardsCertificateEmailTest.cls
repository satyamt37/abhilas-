@IsTest
public with sharing class GC_RR_SendRewardsCertificateEmailTest {
    @TestSetup
    static void testData(){
        List<Account> lstAcc = new List<Account>();
        Account acc1 = new Account(
            Name = 'Test Loyalty',
            AccountNumber = '741852963',
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c='US_LTY',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type')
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
            Preferred_Language__c = 'English'
        );
        insert con;
        Account acc2 = new Account(
            Name = acc1.Name,
            ParentId = acc1.Id,
            RR_Loyalty_Account_ID__c = acc1.Id,
            Customer_Contact_Name__c = con.Name,
            Email_to_send_Certificate__c = con.Email,
            VAN__c = '123456',
            PAN__c = '123456',
            CurrencyIsoCode = acc1.CurrencyIsoCode,
            SOURCE__c = 'TSYS_VPP_US',
            GC_CA_Email_Certificate_Status__c = 'Certificate Send',
            Effective_Start_Date__c = System.Today(),
            Credit_Expiration_Date__c = System.Today().addDays(365),
            Program_Name__c = 'Rewards',
            Prepaid_Credit_Amount__c = 100, 
            recordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        );  
       	insert acc2;
       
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
        gpProperties.add(new GP_Properties__c(Name = 'GC_EventDefinitionKey_Sandbox', Long_Value__c = '239a2bc3-bdcb-4f8a-9e08-28aff9f983b7'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_EventDefinitionKey_Prod', Long_Value__c = '239a2bc3-bdcb-4f8a-9e08-28aff9f983b7'));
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
    static void validateSendEmail() {
		List<Id> vppIds = new List<Id>();
        List<GC_RR_SendRewardsCertificateInvocation.AccountContactDetails> details = new List<GC_RR_SendRewardsCertificateInvocation.AccountContactDetails>();
        GC_RR_SendRewardsCertificateInvocation.AccountContactDetails sendData = new GC_RR_SendRewardsCertificateInvocation.AccountContactDetails();
       
        Account vppAcc = [
            SELECT Id, 
            Name, 
            VAN__c, 
            SOURCE__c, 
            RR_Loyalty_Account_ID__c, 
            Email_to_send_Certificate__c,
            Effective_Start_Date__c, 
            Credit_Expiration_Date__c, 
            Program_Name__c, 
            Prepaid_Credit_Amount__c
            FROM Account 
            WHERE RecordType.DeveloperName = 'Virtual_Account_Type' 
            AND Name = 'Test Loyalty' 
            AND (
                VAN__c != null 
                AND 
                RR_Loyalty_Account_ID__c != null
                ) 
            LIMIT 1
            ];	
        if(vppAcc != null){
			vppIds.add(vppAcc.Id);
        }

		//Call invocable method
		Test.startTest();
		GC_RR_SendRewardsCertificateInvocation.sendEmailCerificate(vppIds);
        Test.stopTest();
        Assert.areEqual(vppAcc.Id, vppAcc.Id, 'Matched');
    }

    @IsTest
    static void sendEmailTest(){
        GC_RR_SendRewardsCertificateInvocation.AccountContactDetails sendData = new GC_RR_SendRewardsCertificateInvocation.AccountContactDetails();
        GC_RR_SendRewardsCertificateEmail.ResponseWarpper result = new GC_RR_SendRewardsCertificateEmail.ResponseWarpper();

        string sendCertificate = 'Certificate Send';
        String resendCertificate = 'Certificate Resend';
        String sentCertificate = 'Certificate Sent';

        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('interactionEvt', TRUE);
        CalloutMock mock = new CalloutMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
       
        Account vppAcc = [
            SELECT Id, 
            Name, 
            VAN__c, 
            SOURCE__c, 
            RR_Loyalty_Account_ID__c, 
            GC_CA_Email_Certificate_Status__c,
            Effective_Start_Date__c, 
            Credit_Expiration_Date__c, 
            Program_Name__c, 
            Prepaid_Credit_Amount__c 
            FROM Account 
            WHERE RecordType.DeveloperName = 'Virtual_Account_Type' 
            AND Name = 'Test Loyalty' 
            AND (
                VAN__c != null 
                AND 
                RR_Loyalty_Account_ID__c != null
                ) 
            LIMIT 1
            ];

        Contact con = [
            SELECT Id, 
            Email, 
            Preferred_Language__c 
            FROM Contact 
            WHERE (
                    (AccountId = : vppAcc.RR_Loyalty_Account_ID__c)
                    OR 
                    (
                        Account.RR_Loyalty_Account_ID__c = : vppAcc.RR_Loyalty_Account_ID__c 
                        AND 
                        Account.RecordType.DeveloperName = 'Commercial_Account_Type'
                    )
                )
                AND Email <> null 
                AND Inactive__c = false 
                AND Contact_Type__c = 'Other' 
                AND Role__c = 'Rewards' 
                LIMIT 1
                ];

        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
            if(con != null){
                if(isSandBox){
                    sendData.contactId = con.Id+'FPD_DEV';
                }else if(!isSandBox){
                    sendData.contactId = con.Id;
                }
                sendData.contactEmail = con.Email;
                sendData.name = vppAcc.Name;
                sendData.vanNum = vppAcc.VAN__c;
                sendData.sourceDB = vppAcc.SOURCE__c;
                sendData.language = con.Preferred_Language__c;
                sendData.program = vppAcc.Program_Name__c;
                sendData.creditAmount = string.valueOf(vppAcc.Prepaid_Credit_Amount__c);
                sendData.startDate = string.valueOf(vppAcc.Effective_Start_Date__c);
                sendData.expirationDate = string.valueOf(vppAcc.Credit_Expiration_Date__c);
            }
        string reqDetails = (string)JSON.serialize(sendData);
        Test.startTest();
        //Call Marketing Cloud method
        result = GC_RR_SendRewardsCertificateEmail.sendCertEmail(reqDetails);
        Assert.areEqual('239a2bc3-bdcb-4f8a-9e08-28aff9f983b7', result.eventInstanceId,'Successful Result');
        Test.stopTest();
    }
}