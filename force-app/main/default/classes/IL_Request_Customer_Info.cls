/****************************************************************************************************
 *	Title: IL_Request_Customer_Info
 *	Description: Call Infolease to get Account information and update in Salesforce.com.
 *	Created By: 
 *	Created Date: 02/17/2013 
 *	Revision History:
 *	Date        Modified by     Modification Details
 *	02/17/2013  Bala Krishna    Created.
 ****************************************************************************************************/
global class IL_Request_Customer_Info{
	static customerservicelibCustomerservice.CustomerServiceExport1_CustomerServiceHttpPort callService = new customerservicelibCustomerservice.CustomerServiceExport1_CustomerServiceHttpPort();
	static customerserviceCustomerinformationCire.CustomerInformationResponse customerResponse = new customerserviceCustomerinformationCire.CustomerInformationResponse();
	static customerserviceCustomerinformationCire.CustomerInformationRequest customerInfo = new customerserviceCustomerinformationCire.CustomerInformationRequest();
	static string customerNum;
	static String reqCountry;
	static String reqCurrency;
	static String reqSource;
	static String reqid;

	//	Constructor declaration.
	public IL_Request_Customer_Info(){}

	/* 
	 *	Custom exception class declaration.
	 *	This custom exception is used to throw exceptions when there is any problem with Infolease callout, 
	 *	or processing Infolease response
	 */
	global class customException extends Exception{}

	/* 
	 *	Webservice method which is being called from Update Customer Button Javascript on Account object.
	 *	This method takes Salesforce's Customer values as input, makes call out to Infolease.
	 *	Response from Infolease is received as object of type customerservicelibCustomerservice.CustomerInformationResponse.
	 *	Process the response received from Infolease, update Salesforce's Customer record with Customer response from Infolease. 
	 */
	webservice static string fetchCustomerInfo(string inCustomerNum, string inCurrency, string inSource, string inCountry, id inReqId){
		try{
			customerNum = inCustomerNum ;
			reqSource = inSource ;
			reqCountry = inCountry ;
			reqCurrency = inCurrency ;
			reqId = inReqId ;

			//	Populate request data.
			customerReqData(customerNum);

			//	Call method to Make callout to Infolease.
			calloutInfolease();

			//	Call method to Process Infolease response.
			updateAccount(customerResponse, reqId);

			// Return message to display information on the UI.
			return system.label.IL_Customer_Update_Success;

		}catch(Exception e){
			return e.getMessage();
		}
	}

	//	Method to populate Infolease request data information.
	public static void customerReqData(string cNum){
		customerInfo.CSN = customerNum;
		customerInfo.Misc1 = '';
		customerInfo.Misc2 = '';	
	}

	//	Makes callout to Infolease.
	public static void calloutInfolease(){
		try{
			customerResponse = callService.getCustomerDataObject(customerInfo, reqSource, reqCountry, reqCurrency);
		}catch(Exception e){
			throw new customException(system.label.IL_Customer_Update_ErrCallout);
		}	
	}

	/*
	 *	Supporting method to process Infolease response.
	 *	If there are any error messages received from Infolease, those will be processed and thrown Exception on application UI.
	 */	
	public static void updateAccount(customerserviceCustomerinformationCire.CustomerInformationResponse objResponse, id cId) {
		customerserviceCustomerinformationCire.Account Account = new customerserviceCustomerinformationCire.Account();
		customerserviceCustomerinformationCire.PrimaryAccountAddress PrimaryAccountAddress = new customerserviceCustomerinformationCire.PrimaryAccountAddress();
		list<customerserviceCustomerinformationCire.ErrorReturn> errorsRet = objResponse.ErrorReturn;

		//	Check for erorr message from Infolease and throw exception.
		if(errorsRet != null && !errorsRet.isEmpty()){
			customerserviceCustomerinformationCire.ErrorReturn firstError = errorsRet.get(0);
			throw new customException(firstError.ErrorMessage);
		}

		Account = objResponse.Account;
		PrimaryAccountAddress = Account.PrimaryAccountAddress;

		//	Fetch Customer record from Salesforce. Update field values with data received from Infolease.
		try{
			Account objAccount = [Select CCAN__C,phone,Name,Fax,Customer_Contact_Name__c,Customer_Contact_Phone__c,Customer_Contact_Fax__c,
			                      BillingStreet,BillingCity,BillingState,BillingCountry,BillingPostalCode  from Account where Id=: cId limit 1]; 

			//if(string.isNotEmpty(Account.VATRegistrationNumber) && string.isNotBlank(Account.VATRegistrationNumber))
			//objAccount.Cust_Tax_ID__c=Account.VATRegistrationNumber;
			
			if(string.isNotEmpty(Account.MainPhoneNumber) && string.isNotBlank(Account.MainPhoneNumber))
			objAccount.phone=Account.MainPhoneNumber;
			
			if(string.isNotEmpty(Account.MainFaxNumber) && string.isNotBlank(Account.MainFaxNumber))
			objAccount.Fax=Account.MainFaxNumber;
			
			if(string.isNotEmpty(Account.ContactName) && string.isNotBlank(Account.ContactName))
			objAccount.Customer_Contact_Name__c=Account.ContactName;
			
			if(string.isNotEmpty(Account.ContactPhone) && string.isNotBlank(Account.ContactPhone))
			objAccount.Customer_Contact_Phone__c=Account.ContactPhone;
			
			if(string.isNotEmpty(Account.ContactFax) && string.isNotBlank(Account.ContactFax))
			objAccount.Customer_Contact_Fax__c=Account.ContactFax;
			
			//objAccount.Name=Account.Name;
			
			if(string.isNotEmpty(PrimaryAccountAddress.PrimaryAccountStreetAddress) && string.isNotBlank(PrimaryAccountAddress.PrimaryAccountStreetAddress))
			objAccount.BillingStreet=PrimaryAccountAddress.PrimaryAccountStreetAddress;
			
			if(string.isNotEmpty(PrimaryAccountAddress.PrimaryAccountCity) && string.isNotBlank(PrimaryAccountAddress.PrimaryAccountCity))
			objAccount.BillingCity=PrimaryAccountAddress.PrimaryAccountCity;
			
			if(string.isNotEmpty(PrimaryAccountAddress.PrimaryAccountState) && string.isNotBlank(PrimaryAccountAddress.PrimaryAccountState))
			objAccount.BillingState=PrimaryAccountAddress.PrimaryAccountState;
			
			if(string.isNotEmpty(PrimaryAccountAddress.PrimaryAccountCountry) && string.isNotBlank(PrimaryAccountAddress.PrimaryAccountCountry))
			objAccount.BillingCountry=PrimaryAccountAddress.PrimaryAccountCountry;
			
			if(string.isNotEmpty(PrimaryAccountAddress.PrimaryAccountPostalCode) && string.isNotBlank(PrimaryAccountAddress.PrimaryAccountPostalCode))
			objAccount.BillingPostalCode=PrimaryAccountAddress.PrimaryAccountPostalCode;
			
			update objAccount;
		}catch(Exception e){
			throw new customException(system.label.IL_Customer_Update_ErrProcess);
		}
	} 
}