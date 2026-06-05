/****************************************************************************************************
*   Title: utilTestCRMService
*   Description: Utility class to create test data.
*   Created By: 
*   Created Date: 02/17/2013 
*   Revision History:
*   Date        Modified by     Modification Details
*   02/17/2013  Rajendiran K    Created utility class to create test data.
****************************************************************************************************/
@isTest
public class utilTestCRMService {
    
    //  User Role creation
    public static UserRole createRole(String role, Id parentRoleId) {
        UserRole userRole = new UserRole(Name = role, ParentRoleId = parentRoleId);
        insert userRole;
        return userRole;
    }
    
    //  User creation
    public static User CreateUser(String alias, String firstName, String lastName, String emailId, String userName, String companyName, UserRole userRole, String profileName){
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));
        String uniqueName = orgId + dateString + randomInt;
        Profile profile = [Select Id, Name From Profile where Name =:profileName];
        
        User user = new User(alias = alias, firstName = firstName, lastname= lastName,  email = uniqueName + '@test' + orgId + '.org',
                            Username = uniqueName + '@test' + orgId + '.org',  emailencodingkey='UTF-8', languagelocalekey='en_US', 
                             localesidkey='en_US', profileid = profile.Id,  timezonesidkey='America/Los_Angeles', companyName = companyName, ManagerId = Userinfo.getUserId(), UserRoleId = userRole.Id, Business_Division__c = 'Test DV', FPD_Office__c = 'China', Country__c = 'CHINA');
        insert user;
        return user;       
    }
    
    //  Account creation
    public static Account createAccount(String accName, String currCode){
        Account newAccount = new Account(Name = accName, CurrencyIsoCode = currCode) ;
        insert newAccount ;
        return newAccount ;
    }
    
    //  Account creation
    public static Account createDealer(){       
        Recordtype rt = [Select id From RecordType Where sobjecttype = 'Account' AND developername = 'Dealer_Account_Type'];
        Account newAccount = new Account(Name = 'Test Dealer', CurrencyIsoCode = 'USD', RecordTypeId = rt.Id);
        insert newAccount ;
        return newAccount ;
    }    
    
    //  Credit App creation
    public static Credit_App__c createCreditApp(String caName, id dealerName, String caCurrency, id customerName){
        Credit_App__c newCreditApp = new Credit_App__c(Dealer_Name__c = dealerName, CurrencyIsoCode = caCurrency, Credit_App_Request_Received__c = date.today(), Customer_Name__c = customerName, FE_Credit_App_Created_Date__c = date.today(), Credit_App_Number__c = '1234') ;
        insert newCreditApp ;
        return newCreditApp ;
    }
    
    //  Credit Asset creation 
    public static Credit_Asset__c createCreditAsset(String caName, String caVIN, String caManufacturer, decimal caGST, decimal caHST, decimal caPST, String caModel, String caDescription,  id creditApp) {
        Credit_Asset__c newCreditAsset = new Credit_Asset__c(VIN__c = caVIN, Manufacturer__c = caManufacturer, GST__c = caGST, HST__c = caHST, 
                                                             PST__c = caPST, Model__c = caModel, Description__c = caDescription, Credit_App__c = creditApp) ;
        insert newCreditAsset ;
        return newCreditAsset ;
    }  
    
    //  Contract object
    public static Contract_c__c createContract(string conName, string cCurrency){
        Contract_c__c newConstract = new Contract_c__c(Name = conName, CurrencyIsoCode = cCurrency);
        insert newConstract;
        return newConstract;
    }
    
    //  Asset creation
    public static Asset__c createFPDAsset(String aName, Id aAccount, String cManufacturer, String aYear, String aModel) {
        Asset__c newFPDAsset = new Asset__c(Name = aName, Account__c = aAccount, Manufacturer__c = cManufacturer, Year__c = aYear, Model__c = aModel) ;
        insert newFPDAsset ;
        return newFPDAsset ;
    }
    
    //  Asset creation
    public static Asset__c createFPDAsset(String aName, Id aAccount, String cManufacturer, String aYear, String aModel, Id aContract) {
        Asset__c newFPDAsset = new Asset__c(Name = aName, Account__c = aAccount, Contract_Number__c = aContract, Manufacturer__c = cManufacturer, Year__c = aYear, Model__c = aModel) ;
        insert newFPDAsset ;
        return newFPDAsset ;
    }   
    
   
    
    public static Buyout__c createBuyout(string boName, decimal boManualNetPresent, decimal boManualInterest, decimal boManAddInterest, decimal boCurrPastDue, decimal boPayAmount, id recTypeId, id conId){
        Buyout__c newBuyout = new Buyout__c(BO_Man_Interest_Rate__c = boManualInterest, BO_Man_Additional_Days_Interest__c = boManAddInterest, BO_Man_Net_Present__c = boManualNetPresent, Number_of_Current_Past_Due_Payments__c = boCurrPastDue, Payment_Amount__c = boPayAmount, RecordTypeId = recTypeId, Contract__c = conId);
        insert newBuyout;
        return newBuyout;
    }
    
    public static Case createCase(Id accId){
        Case newCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = accId);
        insert newCase;
        return newCase;
    }
    
    //Create Credit App case.
    public static Case createCACase(Id accId, Id CreditApp){
        Case newCase = new Case(status = 'New', Type = 'Credit Application', AccountId = accId, Credit_App__c = CreditApp);
        insert newCase;
        return newCase;
    }
    
    public static Case createCollectionCase(Id accId){
    	Recordtype rt = [Select id From RecordType Where sobjecttype = 'Case' AND developername = 'Collections'];
        Case newCase = new Case(status = 'New', Type = 'Collections', AccountId = accId, RecordTypeId = rt.Id);
        insert newCase;
        return newCase;
    }
    
    public static contact createContact(Id aId){
        contact c = new contact(firstName = 'CAT 1', lastName = 'CAT 2', email = 'CAT@cat.com', AccountId = aId, Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
        insert c;
        return c;
    }   
    
    public static Lien_Search__c createLienSearch(Id CreditApp, String Status){
        Lien_Search__c ls = new Lien_Search__c(Credit_App__c = CreditApp, Lien_Search_Status__c = Status);
        insert ls;
        return ls;
    }
    
    public static Subordination__c createSubordination(Id CreditApp){
        Subordination__c sub = new Subordination__c(Credit_App__c = CreditApp);
        insert sub;
        return sub;
    }
    
    public static Deal__c createDeal(Id CreditApp){
        Deal__c d = new Deal__c(App__c = CreditApp, Deal_Status__c = 'Pending');
        insert d;
        return d;
    }
    
    public static Credit_Decision__c createCreditDecision(Id CreditApp){
        Credit_Decision__c cd = new Credit_Decision__c(Credit_App__c = CreditApp, CurrencyIsoCode = 'USD');
        insert cd;
        return cd;
    }
    
    public static void createKCPActivitiesPlan(String Type){
        KCP_Activity_Plan__c KCPActPlan=new  KCP_Activity_Plan__c(Name='Plan1',Case_Type__c=Type);
        insert KCPActPlan;
        Plan_Activities__c planActvty1=new Plan_Activities__c(Name='Activity1',Activity_Name__c = 'Activity1', Activity_Sequence__c=1,Activity_Type__c=Type,KCP_Activity_Plan__c=KCPActPlan.Id,Activity_Description__c='NA');    
        insert planActvty1;
        Plan_Activities__c planActvty2=new Plan_Activities__c(Name='Activity2',Activity_Name__c = 'Activity2',Activity_Sequence__c=2,Activity_Type__c=Type,KCP_Activity_Plan__c=KCPActPlan.Id,Activity_Description__c='NA');    
        insert planActvty2;  
        
    }
    
    public static KCP_Activity_Plan__c createUpdateKCPActivitiesPlan(String Type){
        KCP_Activity_Plan__c KCPActPlan=new  KCP_Activity_Plan__c(Name='Plan1',Case_Type__c=Type);
        insert KCPActPlan;
        Plan_Activities__c planActvty1=new Plan_Activities__c(Name='Activity1',Activity_Name__c = 'Activity1', Activity_Sequence__c=1,Activity_Type__c=Type,KCP_Activity_Plan__c=KCPActPlan.Id,Activity_Description__c='NA');    
        insert planActvty1;
        Plan_Activities__c planActvty2=new Plan_Activities__c(Name='Activity2',Activity_Name__c = 'Activity2',Activity_Sequence__c=2,Activity_Type__c=Type,KCP_Activity_Plan__c=KCPActPlan.Id,Activity_Description__c='NA');    
        insert planActvty2;  
        return KCPActPlan;
    }
    
    public static CRM_Endpoints__c createCRMEndPoint(){
        CRM_Endpoints__c ep= new CRM_Endpoints__c(Name = 'EIS', EndPoint_URL__c = 'https://fpdwsdev.cat.com/');
        insert ep;
        return ep;
    }
    
    //  Contract - VMT Webservice call.
    public static VMT_Webservices_WSDL.RemarketingResponse createVMTResponse(){
        
        contractserviceRequestcontractinformati.ContractDataResponse contILRes = new contractserviceRequestcontractinformati.ContractDataResponse();
        contractserviceRequestcontractinformati.OrderEntry_Orders ordEntryOrds = new contractserviceRequestcontractinformati.OrderEntry_Orders();
        contractserviceRequestcontractinformati.Contract conRet = new contractserviceRequestcontractinformati.Contract();
        contractserviceRequestcontractinformati.Asset assetRet = new contractserviceRequestcontractinformati.Asset();
        contractserviceRequestcontractinformati.ErrorReturn errorRet = new contractserviceRequestcontractinformati.ErrorReturn();
        
        VMT_Webservices_WSDL.RemarketingResponse vmtResponse = new VMT_Webservices_WSDL.RemarketingResponse();
        
        return vmtResponse;
    }
    
    public static VMTWebService.ResponseResults createResults(boolean vmtError, List<Asset__c> vmtAutoResponse, List<Asset__c> vmtManualResponse){
        VMTWebService.ResponseResults testResults = new VMTWebService.ResponseResults();
        testResults.error = vmtError;
        testResults.lstAutoResponse = vmtAutoResponse;
        testResults.lstManualResponse = vmtManualResponse;
        return testResults;
        
    }
    
    public static PCLPopupController.assetwrapper createAssetWrapper(Asset__c varAsset){
        PCLPopupController.assetwrapper testWrapper = new PCLPopupController.assetwrapper(varAsset);
        return testWrapper;
    }
    
    public static Equipment_Attachments__c creatrAttachments(string AttachName, Id aAsset) {
        
        Equipment_Attachments__c newAttachment = new Equipment_Attachments__c(Configuration_Attachment_Name__c = AttachName, Asset__c = aAsset) ;
        insert newAttachment ;
        return newAttachment ;
    }
    
    public static User createPortalUser(string profileName){
        Account newAccount = createAccount('Test Account', 'USD');
        Contact newContact = createContact(newAccount.Id);
        Profile profile = [Select Id, Name From Profile where Name =:profileName];
        String username = 'a'+Math.random() + '@example.com';
        
        User user = new User( 
            ContactId = newContact.Id,
            Username = username,
            Email = 'bob@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profile.Id,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8'
        );
        insert user;
        return user;
    }
}