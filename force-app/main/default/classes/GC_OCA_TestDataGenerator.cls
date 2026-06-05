@isTest
public class GC_OCA_TestDataGenerator {

    private static Online_Credit_Application__c ocaRecord;
        // Added by Santoshi to fetch record type id on October 8 2021
    public static final string OCA_OBJECT_RECORDTYPE_CATCARD = GC_OCA_Utils.OCA_OBJECT_RECORDTYPE_CATCARD;
    public static final string OCA_OBJECT_NAME = 'Online_Credit_Application__c';
    public static final string OCA_OBJECT_RECORDTYPE_PaperApp = GC_OCA_Utils.OCA_OBJECT_RECORDTYPE_PaperAppCATCARD;
    public static Account createAccount(String name, String recordTypeName){
		Account acc = GC_TestUtil.createAccount(name,recordTypeName);               
        insert acc;
        System.debug('--> Inside GC_OCA_TestDataGenerator >>> theAccount=' + acc);
        return acc;
    }
    
 	public static Contact createContact(Account theAccount) {
        Contact theContact =  GC_TestUtil.createContact(theAccount);
        System.debug('--> Inside GC_OCA_TestDataGenerator >>> theContact=' + theContact);
        return theContact;
    }
        
    public static Opportunity createOpportunity(String name, Id accountId){
        Opportunity opp = new Opportunity();
        opp.Name = name;
        opp.CurrencyIsoCode = 'USD';
        opp.AccountId = accountId;
        opp.CloseDate = System.today().addDays(90);
        opp.Expiration_Date__c = System.today().addDays(90);
        opp.Amount = 600.00;
        opp.NextStep = 'Next';
        opp.StageName = 'Online Credit Application';
        opp.Description = 'test description';
        opp.is_Competitive_Data_Available__c ='No';
        
        insert opp;
        
        System.debug('--> Inside GC_OCA_TestDataGenerator >>> opp=' + opp);
        return opp;
    }    
    
    public static Online_Credit_Application__c getOCARecord(){
        if(ocaRecord!=null) return ocaRecord;
        
        ocaRecord = createOCARecord();
        return ocaRecord;
    }
    
    public static Online_Credit_Application__c createOCARecord(){

        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        
        //OwnerId = GetCurrentUserId(); 
       // oca.Name='OCA-9999' +  string.valueof(Integer.valueof((Math.random() * 10000)));
        Account theAccount = GC_OCA_TestDataGenerator.createAccount('Test Account', 'Customer_Account_Type');       
        System.debug('>>> theAccount' + theAccount);
        oca.Account__c = theAccount.Id ; 
        oca.CurrencyIsoCode='USD';
        oca.Are_you_oca_owner__c=true;
        oca.Owner_Type__c='Owner';
        oca.Credit_Amount__c=10000;
        oca.Invoice_Requested__c=false;
        oca.Prior_Bankruptcy__c='';
        oca.Status__c='Submitted';
        oca.Sales_Tax_Exempt__c=false;
        oca.Submitter_is_Owner__c=false;
        oca.PO_Required__c=false;
        oca.Business_Type__c='Sole Proprietor';
        oca.Dealer_Name__c=GC_OCA_TestDataGenerator.createAccount('Dealer test Santoshi', 'Dealer_Account_Type').Id;
        oca.IsReviewed__c=true;
        oca.Last_Saved_Step__c='Review';
        oca.Dealer__c='Dealer test Santoshi';
        oca.Primary_Contact_Name__c='US PDF Test User';
        oca.OCA_Locale__c='en_US';
        oca.Primary_Applicant_Email__c='tonype.us@cat.com.fake';
        Contact theContact =  GC_OCA_TestDataGenerator.createContact(theAccount);
        oca.Business_Contact__c = theContact.Id;
        oca.Dealer_Contact__c=true;
        Opportunity opp = GC_OCA_TestDataGenerator.createOpportunity('the Opportunity',theAccount.Id);
        oca.Opportunity__c=opp.Id;
        oca.OCA_Saved_State_Index_Number__c=6;
        oca.Product_Price__c=0.00;
        oca.isJointApp__c=false;
        oca.PayNet_Time_on_File__c = '445';
          // Added by Santoshi to fetch record type id on October 8 2021
        oca.RecordTypeId=getCatRecordTypeId();
        oca.Billing_Preference__c='Statement Billing';
        oca.Business_Phone__c='(233) 455-6775';
        oca.Business_Phone_Country_Code__c='US (+1)';
        oca.OCA_Submitted_Date__c = Date.today();
        oca.Application_ID__c = '';
       // oca.businessTypeLabel='Sole Proprietor';

        insert oca;

        oca = GC_OnlineCreditAppController.getOCAById(oca.Id);

        System.debug('--> Inside GC_OCA_TestDataGenerator >>> oca=' + oca);
        return oca;
    }
    
    public static Online_Credit_Application__c getNewInstanceOfOCARecord(){

        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        
        //OwnerId = GetCurrentUserId(); 
       // oca.Name='OCA-9999' +  string.valueof(Integer.valueof((Math.random() * 10000)));
        Account theAccount = GC_OCA_TestDataGenerator.createAccount('Test Account', 'Customer_Account_Type');       
        System.debug('>>> theAccount' + theAccount);
        oca.Account__c = theAccount.Id ; 
        oca.CurrencyIsoCode='USD';
        oca.Are_you_oca_owner__c=true;
        oca.Owner_Type__c='Owner';
        oca.Credit_Amount__c=10000;
        oca.Invoice_Requested__c=false;
        oca.Prior_Bankruptcy__c='';
        oca.Status__c='Submitted';
        oca.Sales_Tax_Exempt__c=false;
        oca.Submitter_is_Owner__c=false;
        oca.PO_Required__c=false;
        oca.Business_Type__c='Sole Proprietor';
        oca.Dealer_Name__c=GC_OCA_TestDataGenerator.createAccount('Dealer test Santoshi', 'Dealer_Account_Type').Id;
        oca.IsReviewed__c=true;
        oca.Last_Saved_Step__c='Review';
        oca.Dealer_Email__c='dealer@testmail.com';
        oca.Dealer__c='Dealer test Santoshi';
        oca.Primary_Contact_Name__c='US PDF Test User';
        oca.OCA_Locale__c='en_US';
        oca.Primary_Applicant_Email__c='tonype.us@cat.com.fake';
        Contact theContact =  GC_OCA_TestDataGenerator.createContact(theAccount);
        oca.Business_Contact__c = theContact.Id;
        oca.Dealer_Contact__c=true;
        oca.PayNet_Time_on_File__c = '445';
        Opportunity opp = GC_OCA_TestDataGenerator.createOpportunity('the Opportunity',theAccount.Id);
        oca.Opportunity__c=opp.Id;
        oca.OCA_Saved_State_Index_Number__c=6;
        oca.Product_Price__c=0.00;
        oca.isJointApp__c=false;
        // Added by Santoshi to fetch record type id on October 8 2021
        oca.RecordTypeId=  getCatRecordTypeId();
        oca.Billing_Preference__c='Statement Billing';
        oca.Business_Phone__c='(233) 455-6775';
        oca.Business_Phone_Country_Code__c='US (+1)';
        oca.OCA_Submitted_Date__c = Date.today();
       // oca.businessTypeLabel='Sole Proprietor';

        return oca;
    }

    public static Online_Credit_Application_Owner__c createOwner(ID ocaID, Id contactID){
        return createOwner(ocaID,contactID,false);
    }

    public static Online_Credit_Application_Owner__c createOwner(ID ocaID, Id contactID, Boolean IsPrimary){
        Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c();
        owner.Online_Credit_Application__c=ocaID ;
        owner.Submitter_has_Owner_Information__c=false;
        owner.of_Ownership__c = '60';
            owner.Date_of_Birth__c='1980/1/1';
            owner.Social_Security_Number__c='1234567890'; 
            owner.Previous_Home_Country__c='US';
            owner.Signed__c=true;
            owner.Contact__c=contactID;
            owner.Is_Primary__c=false;
            owner.Is_this_a_mobile_phone__c='Yes';
            owner.Have_you_resided_at_this_address_for_3__c='Yes'; 
            owner.User_Locale__c='en_US'; 
            owner.Business_Email__c='dinesh.khamele@cat.com';
            owner.Co_Applicant_Type__c='Individual';
            owner.CurrencyIsoCode='USD';
            owner.Is_Primary__c = IsPrimary;
       insert owner;         
       return owner;       
    }
    
    public static User createUser(String roleId, String profId, String firstName, String lastName){
        User tempUser = prepareUser(roleId, profId, firstName, lastName);
        return tempUser;
    }

    private static User prepareUser(String roleId, String profId, String firstName, String lastName) {  

        String orgId = UserInfo.getOrganizationId();  
        String dateString =   
        String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');  
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));  
        String uniqueName = orgId + dateString + randomInt;  
        User tempUser = new User(  
            FirstName = firstName,  
            LastName = lastName,  
            email = uniqueName + '@sfdc' + orgId + '.org',  
            Username = uniqueName + '@sfdc' + orgId + '.org',  
            EmailEncodingKey = 'ISO-8859-1',  
            Alias = uniqueName.substring(18, 23),  
            TimeZoneSidKey = 'America/Los_Angeles',  
            LocaleSidKey = 'en_US',  
            LanguageLocaleKey = 'en_US',  
            ProfileId = profId
        );    
        if( String.isBlank(roleId) == false ){
            tempUser.UserRoleId = roleId;
        }
        return tempUser;  
    }

    public static User createCommunityUser(String contactId, String profId, String firstName, String lastName) {
        User tempUser = prepareUser('', profId, firstName, lastName);
        tempUser.ContactId = contactId;
        return tempUser;
    }

    public static Account createAccount(String Name){
        Account portalAccount = new Account(name = Name );
        return portalAccount;
    }
    public static Contact createContact(String firstName, String lastName, String email, String accountId){
        Contact portalContact = new contact(
            FirstName = firstName, 
            LastName = lastName, 
            Email = email, 
            AccountId = accountId
        );
        return portalContact;
    }

    public static user createCommunityUser(){
        /* Query Community User Profile */
        Id profileId = [Select Id From Profile Where Name ='FPD-Global Portal Manager Overage'].Id;
        Account acc = createAccount('Test Account');
        insert acc;
        Contact con = createContact('test','Contact','test1234567@gmail.com',acc.Id);
        insert con;
        User u = createCommunityUser(con.Id,profileId,'test','user');
        return u;
    }

    // Added by Santoshi to fetch record type id on October 8 2021
    public static String getCatRecordTypeId(){
        String catRecordTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME,OCA_OBJECT_RECORDTYPE_CATCARD);        
        return catRecordTypeId;
    }
    public static String getPaperAppRecordTypeId(){
        String PaperAppTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME,OCA_OBJECT_RECORDTYPE_PaperApp);        
        return PaperAppTypeId;
    }
}