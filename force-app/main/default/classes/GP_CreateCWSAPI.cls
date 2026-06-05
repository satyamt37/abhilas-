/*Author: Santhosh Saravanan
Extension controller for Register Create CWS Account
*/

public class GP_CreateCWSAPI {

	public class Response {
		@AuraEnabled public Boolean success;
		@AuraEnabled public String message;
		@AuraEnabled public string federationId;
        @AuraEnabled public string SSOCookie;
		@AuraEnabled public string salesforceUserId;
		@AuraEnabled public string CatAffiliatedOrganizationalCode;
		@AuraEnabled public string CatAffiliation;
	}

	public String catRecId {
		get;
		set;
	}
    
    public String SSOCookie {
		get;
		set;
	}
	public static String getUserId {
		get;
		set;
	}

	public String catRecId1 {
		get;
		set;
	}
	public String CatAffiliation1 {
		get;
		set;
	}
	public String Country {
		get;
		set;
	}
	public String CatAffiliatedOrganizationalCode {
		get;
		set;
	}
	public String CatAffiliation {
		get;
		set;
	}
	public String FirstName {
		get;
		set;
	}
	public String LastName {
		get;
		set;
	}

	public String Email {
		get;
		set;
	}
	public String isSuccess {
		get;
		set;
	}

	public static String getCWSId {
		get;
		set;
	}

	public static String getFirstName {
		get;
		set;
	}

	public static String getLastName {
		get;
		set;
	}

	public static String getPassword {
		get;
		set;
	}

	public static String getEmail {
		get;
		set;
	}
	public String RESPONSE_MESSAGE {
		get;
		set;
	}
	public class jsonWrapper {
		public String CWSId {
			get;
			set;
		}

		public String FirstName {
			get;
			set;
		}

		public String LastName {
			get;
			set;
		}

		public String Password {
			get;
			set;
		}

		public String Email {
			get;
			set;
		}
	}

	public String emailAddress {
		get;
		set;
	}

	public String emailAddressVerification {
		get;
		set {
			emailAddressVerification = value == null ? value : value.trim();
		}
	}

	public boolean isValidEmail() {
		return emailAddress == emailAddressVerification && GP_Utility.isValidEmail(emailAddress);
	}

	@AuraEnabled
	public static Response getCWSCreate(String cwsID, String firstName, String lastName, String password, String email) {
		Response resp = new Response();

		HttpRequest req = new HttpRequest();
		String CreateCWSeapi = 'callout:GISDataPower_FPDMiddleware_OEBS' + GP_Properties__c.getInstance('GP_CreateCWSAPI').long_value__c;
		system.debug('URL End=' + CreateCWSeapi);
		String ContentType = PL_Properties__c.getInstance('PL_ContentType').longvalue__c;
		req.setHeader('Content-Type', ContentType);
        req.setTimeout(120000); // timeout in milliseconds

		req.setMethod('POST');
		req.setEndpoint(CreateCWSeapi);

		jsonWrapper wrap = new jsonWrapper();

		wrap.CWSId = cwsID;
		wrap.LastName = lastName;
		wrap.FirstName = firstName;
		wrap.Password = password;
		wrap.Email = email;

		String jsonBody = json.serialize(wrap);
		System.debug('jsonBody : ' + jsonBody);

		req.setBody(jsonBody);

		Http http = new Http();
		HTTPResponse res;
		String jsonStr;

		res = http.send(req);

		system.debug('res =' + res);
		system.debug('res1.getBody()=' + res.getBody());

		if (res != null) {

			system.debug('******res.getBody()=' + res.getBody());
			jsonStr = res.getBody();
			system.debug('******jsonStr =' + jsonStr);

			JSONParser parser = JSON.createParser(jsonStr);
			String catRecId;
            String SSOCookie;
			String isSuccess;
			String RESPONSE_MESSAGE;

			while (parser.nextToken() != null) {
				if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) &&
						(parser.getText() == 'RESPONSE_MESSAGE')) {
					// Get the value.
					parser.nextToken();
					RESPONSE_MESSAGE = parser.getText();
				}

				if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) &&
						(parser.getText() == 'catRecId')) {
					// Get the value.
					parser.nextToken();
					catRecId = parser.getText();
				}
                
                if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) &&
						(parser.getText() == 'ssoCookie')) {
					// Get the value.
					parser.nextToken();
					SSOCookie = parser.getText();
				}
			}

            system.debug('SSOCookie=' + SSOCookie);//Capture this CatRecID and pass the infor along with user data to create a user in salesforce
			system.debug('catRecId=' + catRecId); //Capture this CatRecID and pass the infor along with user data to create a user in salesforce
			system.debug('RESPONSE_MESSAGE=' + RESPONSE_MESSAGE);
			resp.message = RESPONSE_MESSAGE;
			if (RESPONSE_MESSAGE == 'SUCCESS') {
				resp.success = true;
				resp.federationId = catRecId;
                resp.SSOCookie = SSOCookie;
				resp.salesforceUserId = cwsID;
			}
			else {
				resp.success = false;
			}

		}
		return resp;
	}

	public class jsonWrapper1 {
		public String CWSId {
			get;
			set;
		}
	}
	@auraenabled
	public static Response getCWSUserData(String cwsID) {
		Response resp = new Response();
		system.debug('CWS ID from page=' + cwsID);

		HttpRequest req1 = new HttpRequest();
		String GetCWSDataapi = 'callout:GISDataPower_FPDMiddleware_OEBS' + GP_Properties__c.getInstance('GP_GetCWSUserDataAPI').long_value__c;
		system.debug('URL End=' + GetCWSDataapi);
		String ContentType = PL_Properties__c.getInstance('PL_ContentType').longvalue__c;
		req1.setHeader('Content-Type', ContentType);

		req1.setMethod('POST');
		req1.setEndpoint(GetCWSDataapi);

		jsonWrapper1 wrap1 = new jsonWrapper1();
		wrap1.CWSId = cwsID; //Pass the value dynamic from Page when user enters
		String jsonBody1 = json.serialize(wrap1);
		System.debug('jsonBody1 : ' + jsonBody1);

		req1.setBody(jsonBody1);
        req1.setTimeout(120000); // timeout in milliseconds

		Http http1 = new Http();
		HTTPResponse res1;
		String jsonStr1;

		res1 = http1.send(req1);

		system.debug('res1 =' + res1);
		system.debug('res1.getBody()=' + res1.getBody());

		if (res1 != null) {

			system.debug('******res1.getBody()=' + res1.getBody());
			jsonStr1 = res1.getBody();
			system.debug('******jsonStr1 =' + jsonStr1);

			JSONParser parser1 = JSON.createParser(jsonStr1);
			String catRecId1;
			String CatAffiliation1;
			String Country;
			String CatAffiliatedOrganizationalCode;
			String FirstName;
			String LastName;
			String Email;
			String RESPONSE_MESSAGE;

			while (parser1.nextToken() != null) {
				if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) &&
						(parser1.getText() == 'catRecId')) {
					parser1.nextToken();
					catRecId1 = parser1.getText();
					system.debug('catRecId1=' + catRecId1); //Capture this CatRecID and pass the information along with user data to create a user in salesforce
				}

				if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) &&
						(parser1.getText() == 'CatAffiliation')) {
					parser1.nextToken();
					CatAffiliation1 = parser1.getText();
					system.debug('CatAffiliation1=' + CatAffiliation1); //Capture this CatRecID and pass the information along with user data to create a user in salesforce
				}

				if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) &&
						(parser1.getText() == 'Country')) {
					parser1.nextToken();
					Country = parser1.getText();
					system.debug('Country=' + Country); //Capture this CatRecID and pass the information along with user data to create a user in salesforce
				}

				if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) &&
						(parser1.getText() == 'CatAffiliatedOrganizationalCode')) {
					parser1.nextToken();
					CatAffiliatedOrganizationalCode = parser1.getText();
					system.debug('CatAffiliatedOrganizationalCode=' + CatAffiliatedOrganizationalCode); //Capture this CatRecID and pass the information along with user data to create a user in salesforce
				}

				if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) &&
						(parser1.getText() == 'FirstName')) {
					parser1.nextToken();
					FirstName = parser1.getText();
					system.debug('FirstName=' + FirstName); //Capture this CatRecID and pass the information along with user data to create a user in salesforce
				}

				if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) &&
						(parser1.getText() == 'LastName')) {
					parser1.nextToken();
					LastName = parser1.getText();
					system.debug('LastName=' + LastName); //Capture this CatRecID and pass the information along with user data to create a user in salesforce
				}

				if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) &&
						(parser1.getText() == 'Email')) {
					parser1.nextToken();
					Email = parser1.getText();
					system.debug('Email=' + Email); //Capture this CatRecID and pass the information along with user data to create a user in salesforce
				}

				if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) &&
						(parser1.getText() == 'RESPONSE_MESSAGE')) {
					// Get the value.
					parser1.nextToken();
					RESPONSE_MESSAGE = parser1.getText();
					system.debug('RESPONSE_MESSAGE=' + RESPONSE_MESSAGE); //Capture this CatRecID and pass the information along with user data to create a user in salesforce
				}

			}

			resp.message = RESPONSE_MESSAGE;
			if (RESPONSE_MESSAGE == 'SUCCESS') {
				resp.success = true;
				resp.federationId = catRecId1;
				resp.salesforceUserId = cwsID;
				resp.CatAffiliatedOrganizationalCode = CatAffiliatedOrganizationalCode;
				resp.CatAffiliation = CatAffiliation1;
			}
			else {
				resp.success = false;
			}
		}
		return resp;
	}

}