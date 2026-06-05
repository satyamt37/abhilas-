@isTest
private class GC_CA_OCA_TYSERequestConstructorTest {

	private static Account testAccount;
    private static User testUser;
    
    static testMethod void Test_updateApplicationIdinOCARecord_UpdatingApplicatinIDInOCARecord() {

        Test.startTest();

        // Arrange
		Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
         Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
             acc.Cust_Business_Start_Date__c = '2018-02-14';
        update acc;          
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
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
        Contact theContact =  GC_OCA_TestDataGenerator.createContact(acc);
        oca.Business_Contact__c = theContact.Id;
        oca.Dealer_Contact__c=true;
        Opportunity opp = GC_OCA_TestDataGenerator.createOpportunity('the Opportunity',acc.Id);
      //  oca.Opportunity__c=opp.Id;
        oca.OCA_Saved_State_Index_Number__c=6;
        oca.Product_Price__c=0.00;
        oca.isJointApp__c=false;
        oca.PayNet_Time_on_File__c = '445';
          // Added by Santoshi to fetch record type id on October 8 2021
        oca.RecordTypeId=GC_OCA_TestDataGenerator.getPaperAppRecordTypeId();
        oca.Billing_Preference__c='Statement Billing';
        oca.Business_Phone__c='(233) 455-6775';
        oca.Business_Phone_Country_Code__c='US (+1)';
        oca.OCA_Submitted_Date__c = Date.today();
        oca.Application_ID__c = '';
        oca.Auto_Decision__c = 'APPROVED_WITH_CONDITIONS';
        oca.Conditional_Approval_accepted__c ='true';
        
       // oca.businessTypeLabel='Sole Proprietor';
        update oca;
       
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        oca = GC_OnlineCreditAppController.getOCAById(oca.Id);  
        
        String relationshipFields = 'Select Online_Credit_Application__r.Business_Type__c,Online_Credit_Application__r.PayNet_Time_on_File__c,Online_Credit_Application__r.Account__r.Billing_Country_OCA__c,'+//Online_Credit_Application__r.Account__r.Contact_Phone_3__c,'+
                                    ' Contact__r.FirstName, Contact__r.LastName, Contact__r.Name, contact__r.Second_Last_Name__c, contact__r.Middle_Name__c, Contact__r.MailingStreet,'+
                                    ' Contact__r.MailingCity, Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.MailingCountry, Contact__r.email, Contact__r.Phone, Contact__r.MobilePhone, '+
                                    ' Contact__r.Years_As_Owner__c, Contact__r.fax,(select id, createddate from signed_agreements__r),';    
        GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \''+oca.Id+'\' order by Is_Primary__c DESC',relationshipFields,true);
        owners = (List <Online_Credit_Application_Owner__c> ) ownerQueryResult.ResultSet;
        // Act
        // Scenario 1 - BILLING_PREFERENCE_INVOICE_BILLING
        oca.Billing_Preference__c = GC_CA_OCA_TYSERequestConstructor.BILLING_PREFERENCE_INVOICE_BILLING;
    	//TestScenario_Billing_Country (oca,owners);

        // Scenario 2 - BILLING_PREFERENCE_STATEMENT_BILING
        oca.Billing_Preference__c = GC_CA_OCA_TYSERequestConstructor.BILLING_PREFERENCE_STATEMENT_BILING;
         oca.OCA_Locale__c = 'fr_CA';
        oca.Are_you_oca_owner__c = false;
        oca.Account__r.Cust_Business_Start_Date__c = '2018-02-14';
        oca.recordtypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OnlineCreditAppController.OCA_OBJECT_NAME,GC_OnlineCreditAppController.OCA_OBJECT_RECORDTYPE_CATCARD);
        update oca;
        update oca.Account__r;
    	TestScenario_Billing_Country (oca,owners);
        
        // Scenario 3 - BILLING_PREFERENCE_STATEMENT_BILLING WITH LOCALE FRENCH CA
        oca.Billing_Preference__c = GC_CA_OCA_TYSERequestConstructor.BILLING_PREFERENCE_STATEMENT_BILING;
        oca.OCA_Locale__c = 'fr_CA';
            update oca;
        
        // Scenario 4 - BILLING_PREFERENCE_INVOICE_BILLING WITH LOCALE ENGLISH CA 
        oca.Billing_Preference__c = GC_CA_OCA_TYSERequestConstructor.BILLING_PREFERENCE_INVOICE_BILLING;
        oca.OCA_Locale__c = 'en_CA';
        update oca;
        
        oca.Billing_Preference__c = GC_CA_OCA_TYSERequestConstructor.BILLING_PREFERENCE_STATEMENT_BILING;
        oca.OCA_Locale__c = 'es_MX';
        oca.Are_you_oca_owner__c = false;
        oca.Account__r.Cust_Business_Start_Date__c = '2018-02-14';
        oca.recordtypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OnlineCreditAppController.OCA_OBJECT_NAME,GC_OnlineCreditAppController.OCA_OBJECT_RECORDTYPE_CATCARD);
        update oca;
        update oca.Account__r;
        TestScenario_Billing_Country (oca,owners);
        

        // Scenario 5 - Is_this_a_mobile_phone__c='No'
    	owners[0].Is_this_a_mobile_phone__c='No';
    	owners[1].Is_this_a_mobile_phone__c='No';
        TestScenario_Billing_Country (oca,owners);

        oca.Business_Type__c = 'Corporation';
    	TestScenario_Billing_Country (oca,owners);

        Test.stopTest();     
    }    
    
    public static void TestScenario_Billing_Country (Online_Credit_Application__c oca,List<Online_Credit_Application_Owner__c> owners){
    
        // Act
        GC_CA_OCA_TYSERequestConstructor theGC_CA_OCA_TYSERequestConstructor = new GC_CA_OCA_TYSERequestConstructor(oca,owners);
        GC_CA_Web_SC_OCA_ReqWrapper req = theGC_CA_OCA_TYSERequestConstructor.constructRequestForCatCardOCASubmission();      
        // Assert
        System.assertNotEquals(req, null);
        	Online_Credit_Application__c oca1 = GC_OCA_TestDataGenerator.getOCARecord();
            oca1.OCA_Locale__c = 'es_MX';
              Online_Credit_Application__c ocaRec = [ Select Id, OwnerId, Name, Account__c, ACN__c,Current_Work_on_Hand__c,Work_on_Hand_Amount__c,Work_On_Hand_Information__c, CurrencyIsoCode,Are_you_the_rewards_contact__c,
            FIEL_Serial_Number__c,Number_of_Employees__c,Total_Revenues_Turnover__c,Website__c, Are_you_oca_owner__c, Owner_type__c,Years_as_owner_of_the_business__c,Sent_to_eDocs_for_eSignature__c,
            Bankruptcy_Description__c,Ca_Id_Initiated__c, Credit_Amount__c,Auto_Decision_Approval_Amount__c, Federal_Tax_ID_Number__c,Total_Net_Asset_Position__c,Invoice_Requested__c,
            Prior_Bankruptcy__c,Rental_Rebuild_Repair_Price__c,Need_more_Authorized_Users__c, Status__c, Type_of_Equipment__c, Sales_Tax_Exempt__c, Submitter_is_Owner__c, PO_Required__c, Business_Type__c, toLabel(Business_Type__c) businessTypeLabel,Fiscal_Code__c,Years_of_Experience__c,
            Dealer_Name__r.Name, Dealer_Name__r.BillingStreet, Dealer_Name__r.BillingCity, Dealer_Name__r.BillingState, What_is_the_machine_to_be_used_for__c,Screening_Primary_Contact__c,APR_responseTag__c,EstFinCharge_responseTag__c,EstTotalPay_ResponseTag__c,Term_ResponseTag__c, 
            Dealer_Name__r.BillingCountry, Dealer_Name__r.BillingPostalCode,Dealer_Name__r.Dealer_Main_Phone__c, Dealer_Name__r.Dealer_Email__c, Dealer_Name__r.Secondary_Dealer_Email__c, Dealer_Name__r.TM_Email__c, Dealer_Email__c, IsReviewed__c, last_saved_step__c, Used_or_New__c, toLabel(Used_or_New__c) usedNewLabel,
            Dealer__c,Primary_Contact_Name__c, OCA_Submitted_Date__c, OCA_Locale__c,Primary_Applicant_Email__c,Application_ID__c,Clear_ID_eID_Number__c,ID_Check_Complete__c,Mexico_Business_type__c,Account_Name__c,
            Screening__c,Auto_Decision__c,Retail_Registry_ID__c,Account__r.Registry_ID__c,SoS_Status__c, Conditional_Approval_accepted__c,Original_Requested_Credit_Amount__c,Callouts_Completed__c,Auto_loan_in_the_last_two_years__c,Have_one_or_more_credit_cards__c,Politically_Exposed__c,Last_Four_Digits__c,
            Pend_Reason_2__c,Pend_Reason_3__c,Commercial_Evidence_of_Bankruptcy__c,Commercial_Evidence_of_Collection__c,Pend_Reason_1__c,PayNet_High_Credit_on_File__c,Financial_Disclosure__c,Cat_Card_Promo_Code__c,
            PayNet_Number_of_Contracts_on_File__c,PayNet_MasterScore__c,Pay_History_Passed_Due__c,Retail_Pay_History__c,Commercial_Years_on_File_in_Bureau__c,Pend_Reason_4__c,Pend_Reason_5__c,Commercial_Evidence__c,Reason_for_Cat_Card__c,toLabel(Reason_for_Cat_Card__c) reasonforcatcardLabel,State_Incorporated__c,Business_Fax_Number_PaperApp__c,PayNet_Time_on_File__c,Additional_Authorized_User_Name_2__c , Additional_Authorized_User_Name_3__c ,
            Rewards_Contact_First_Name__c,Rewards_Contact_Last_Name__c,Rewards_Contact_Phone_Number__c,Rewards_Contact_Email_Address__c,Reward_Contact_Phone_Country_Code__c,Gross_Annual_Revenue__c,Dual_Number_of_Employees__c,Billing_Address_same_as_Physical_Address__c,Agree_to_terms__c,Retail_Account__c,LastModifiedById,
            CodigoRazon__c,CodigoRazon2__c,CodigoRazon3__c,CodigoRazon4__c,PD__c,Blaze_Classification__c,CRR__c,
            //Additional_Authorized_User_Name_2__c,Additional_Authorized_User_Name_3__c,
            Business_Contact__r.Birthdate, Business_Contact__c, Business_Contact__r.Name, Business_Contact__r.FirstName, Business_Contact__r.LastName,Business_Contact__r.Second_Last_Name__c,
            Business_Contact__r.Title, Business_Contact__r.Email, Business_Contact__r.Phone, Business_Contact__r.MobilePhone, Business_Contact__r.Fax,
            Business_Contact__r.MailingCountry, Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingStreet,Third_Party_Name__c,Mortgage_Loan__c,
            Business_Contact__r.MailingPostalCode, Dealer_Contact__c, Business_Contact__r.Middle_Name__c, Business_Contact__r.Portal_locale__c,CA_BillingState__c,
            Business_Contact__r.Mobile_Country_Code__c,Financial_Disclosure_label__c,User_acting_in_own_name__c,Callouts_Incomplete__c,Business_Contact__r.AccountId,MX_Economic_Activity_Code__c,
           
            Account__r.Industry, Account__r.Cust_Business_Start_Date__c, Account__r.Customer_Contact_Name__c,
            Account__r.State_Incorporated__c,Account__r.Country_of_incorporation__c, Account__r.ShippingCountry, Account__r.ShippingStreet,
            Account__r.ShippingCity, Account__r.ShippingState, Account__r.ShippingPostalCode, Account__r.Provider_ID__c,
            Account__r.Shipping_County__c, Account__r.BillingCountry, Account__r.BillingStreet, Account__r.DCN__c,
            Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Billing_Country_OCA__c,
            Account__r.Billing_County__c, Account__r.Name, Account__r.Doing_Business_As_if_any__c,Account__r.Contact_Phone_3__c,
            Account__r.Description, Account__r.Business_Type__c, Account__r.RecordType.Name,Owner_1_Signed__c,
            Account__r.Customer_Classification__c, Account__r.Cust_DBA__c, Account__r.CIC_Code__c,Account__r.OCA_Industry__c,Account__r.Phone_Number__c,
             /*** Date June 5, 2024, Commented by Anup for Security fix   **/
           /* Opportunity__r.Dealer__r.Name, Opportunity__r.Dealer__r.Website__c, Opportunity__r.Dealer__r.Phone, Opportunity__r.Dealer__r.Contact_Email__c, 
            Opportunity__r.Dealer__r.BillingStreet, Opportunity__r.Dealer__r.BillingCity, Opportunity__r.Dealer__r.BillingState,
            Opportunity__r.Dealer__r.BillingPostalCode, Opportunity__r.Dealer__r.BillingCountry, Opportunity__r.Dealer__r.Billing_Country_OCA__c,*/
            OCA_Saved_State_Index_Number__c,
            
            product_family__c, toLabel(product_family__c) familyLabel, Product_Price__c, dealer_name__c, isJointApp__c, Dealer_Salesperson__c, Equipment_Model__c, Machine_Operator__c,
            product__r.Name, product__r.family, Recordtype.name, toLabel(Billing_Preference__c) billingPrefLabel , Billing_Preference__c, Additional_Authorized_User_Name__c,
            Business_Phone__c, Business_Phone_Country_Code__c,Retail_Account_Number__c,Active_Retail_Contract_Status__c,PastDueInvcP31Past24Months__c,PastDueInvcP61Past24Months__c,PastDueInvcP91Past24Months__c,TotalCtrctInvcPast36Months__c,PastDueRatePast36Months__c, PastDueRatePast12Months__c,
            TotalCtrctInvcPast24Months__c,LastPastDueDate30__c,LastPastDueDate60__c,LastPastDueDate90__c,PastDueInvcP31Past12Months__c,PastDueInvcP61Past12Months__c,PastDueInvcP91Past12Months__c,PastDueInvcP91Past36Months__c,PastDueInvcP31Past36Months__c,PastDueInvcP61Past36Months__c,TotalCtrctInvcPast12Months__c
                // WHERE (Account__c = :currentUser.Contact.AccountId OR Account__c IN :accIdset)
            from Online_Credit_Application__c WHERE Id =: oca1.Id ];
         GC_CA_OCA_TYSERequestConstructor theGC_CA_OCA_TYSERequestConstructor1 = new GC_CA_OCA_TYSERequestConstructor(ocaRec,owners);
        GC_CA_Web_SC_OCA_ReqWrapper req1 = theGC_CA_OCA_TYSERequestConstructor1.constructRequestForCatCardOCASubmission();      

    }
    // Test Method for convertIntToNumber()
     static testMethod void TestScenario_convertIntToNumber(){
         Test.startTest();
         GC_CA_OCA_TYSERequestConstructor.convertIntToNumber('1000');
         Test.stopTest();   
     }   
     // Test Method for convertCurrencyToNumber()
     static testMethod void TestScenario_convertCurrencyToNumber(){
        Test.startTest();
        GC_CA_OCA_TYSERequestConstructor.convertCurrencyToNumber('2000$');
        Test.stopTest();   
    } 

 
    static testMethod void testFormatDate() {
        String inputDate = '2023-07-08';      
        String expectedFormattedDate = '20230708';
        Test.startTest();
        String actualFormattedDate = GC_CA_OCA_TYSERequestConstructor.formatDate(inputDate);
        Test.stopTest();  
        System.assertEquals(expectedFormattedDate, actualFormattedDate);
    }

  static testMethod void testgetStreetAddress() {
        List<String> splitValues = new List<String>{'123', 'Main', 'Street', 'Apt', '5'};
        Test.startTest();
        String actualFormattedDate = GC_CA_OCA_TYSERequestConstructor.getStreetAddress(splitValues);
        Test.stopTest();  
    }

 static testMethod void testgetInitial() {
        String value = 'test';  
        Test.startTest();
        String actualFormattedDate = GC_CA_OCA_TYSERequestConstructor.getInitial(value);
        Test.stopTest();  
    }
   static testmethod void  testconstructOwner(){
      Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
     Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
     List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        Test.startTest();
       GC_CA_OCA_TYSERequestConstructor.stripStringStateForMX('abcd',2);
     Test.stopTest();  
    }

 static testmethod void  testgetNeighbourhood(){
      Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
     Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
     List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        String input1 = '123 Main St; Apt 4B; Brooklyn';
      Test.startTest();
         GC_CA_OCA_TYSERequestConstructor.getNeighbourhood(input1);
      Test.stopTest();  
    }
}