@isTest
    public with sharing class GP_Utility_UT {
        static testMethod void testGP_Utility() {              
            VisionLink_Properties__c vp =new VisionLink_Properties__c();
            vp.name ='Environment';
            vp.Checkbox_Value__c = true;
            vp.text_value__c ='PROD';
            insert vp;
            Admin_Setting__c admin =new Admin_Setting__c();
            admin.name = 'Admin Profile ID';
            admin.text_value__c = 'test';
            insert admin;
            
            Account acct = GP_TestData.createTestAccount('Customer_Account_Type');      
            
            
            GP_Utility.addPortalSuffix('test@test');
            GP_Utility.removePortalSuffix('test@test.com');
            
            
            GP_Properties__c cp= new GP_Properties__c();
            cp.name = 'Portal Manager Overage ID';
            cp.value__c = 'test';
            insert cp;
            GP_Utility.isCustomerPortalUser();

            //user u = GP_TestData.createTestPortalUser();
            //List<GP_Properties__c> cplist = new List<GP_Properties__c>();
            GP_Properties__c gp1= new GP_Properties__c();
            gp1.name = 'Portal Partner ID';
            gp1.value__c = 'test';
            insert gp1;            
            //cplist.add(cp1); 
            //Added 'Dealer Logged-In Profile ID' - Suprotim. 
            GP_Properties__c gp2 = new GP_Properties__c();   
            gp2.name = 'Dealer Logged-In Profile ID';
            gp2.value__c = 'test';
            insert gp2;
            GP_Utility.isDealerPortalUser();
            //cplist.add(cp2);
            //insert cplist;
            //GP_Utility.isDealerPortalUser();
            
            GP_Utility.getLongDealercode('CARRRRR');
            //GP_Utility.getRelatedDealers();
            
            GP_Utility.addPortalSuffix('test@test.com');
            VisionLink_Properties__c vp1 =new VisionLink_Properties__c();
            vp1.name ='Environment';
            vp1.Checkbox_Value__c = true;
            vp1.text_value__c ='test';
            insert vp1;
            
            System.assertNotequals(null,GP_Utility.addPortalSuffix('test'));
            System.assertNotequals(null,GP_Utility.addPortalSuffix('test@cat.com'));
            
            User u1 = GP_Testdata.createTestPortalUser();
            System.runas(u1){
                GP_Utility.isInternalPortalUser();
                System.assertNotequals(null,GP_Utility.getUsersPortalLocale());
            }
            PageReference pageRef = Page.GP_Exception;
            Cookie localeCookie = new Cookie('localeCookie', 'zh_CN', null, 1999990000, false);
            pageRef.setCookies(new Cookie[]{localeCookie});
            Test.setCurrentPage(pageRef);
            System.assertnotequals(null,GP_Utility.getLocale());
            GP_Utility.getCountryFromCookie();
            Ta_Country__c settings = GP_Utility_UT.createCountrySettingsForChina();
            System.assertequals(false,GP_Utility.isBadLegalStatus('tset',settings));
            System.assertequals(true,GP_Utility.isBadLegalStatus('31 - Tax and Legal Issues',settings));
            System.assertNotequals(null,GP_Utility.getCountry());
            System.assertNotequals(null,GP_Utility.getInternalUsrLang());

        }   
        static testMethod void testmethod1() {
            PageReference pageRef = Page.GP_Exception;
            Cookie localeCookie = new Cookie('localeCookie', 'zh_CN', null, 1999990000, false);
            pageRef.setCookies(new Cookie[]{localeCookie});
            Test.setCurrentPage(pageRef);
            
            User u1 = GP_Testdata.createTestPortalUser('ja_JP');
            System.runas(u1){
                GP_Utility.isInternalPortalUser();
                System.assertNotequals(null,GP_Utility.getUsersPortalLocale());
            }
            System.assertnotequals(true,GP_Utility.isContractAdded('001-0000-000'));
            System.assertNotequals(null,GP_Utility.getCountry());
            System.assertNotequals(null,GP_Utility.getInternalUsrLang());


        } 
        
        static testMethod void testmethod2() {
            GP_TestData.addLVLSettingsForTests();
            GP_TestData.addPageGroupsForTests();
            GP_TestData.addPortalManagerOverageIDForTests();
            GP_TestData.addAllowedBranchCodesForTests();
            PageReference pageRef = Page.GP_Exception;
            Cookie localeCookie = new Cookie('localeCookie', 'zh_CN', null, 1999990000, false);
            pageRef.setCookies(new Cookie[]{localeCookie});
            pageRef.getHeaders().put('Accept-Language','en-US');
            pageRef.getHeaders().put('USER-AGENT','en-US');
            Test.setCurrentPage(pageRef);
            Ta_Country__c settings = GP_Utility_UT.createCountrySettingsForChina();
            User u1 = GP_Utility_UT.createTestPortalUser();
            Contract_c__c cont = GP_TestData.createTestPortalContract();//
            cont.Name = '001-005-0999';
            update cont; //updating contract to matching the name
            insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = u1.Id, AccessLevel = 'Read');
            System.runas(u1){
                GP_Utility.isInternalPortalUser();
                System.assertNotequals(null,GP_Utility.getUsersPortalLocale());
                                

                System.assertNotequals(null,GP_Utility.getDualDateFormat());
                System.assertNotequals(null,GP_Utility.getInternalUsrLang());
                
                System.assertEquals('1.36',GP_Utility.formatCurrency(new List<String>(), '1.36'));

                System.assertNotequals(null,GP_Utility.getCountry());
                System.assertNotequals(null,GP_Utility.getUserDefaultCurrency());
                System.assertNotequals(null,GP_Utility.getPortalCountry('CN_CCFL_OU'));
                System.assertNotequals(null,GP_Utility.getPortalCountry1('CN_CCFL_OU','5 6'));
                System.assertNotequals(null,GP_Utility.getDateFormat('12-12-2017','mm-dd-yyyy'));
				System.assertNotEquals(null,GP_Utility.getDateFormat('2017-12-12', 'mm-dd-yyyy'));
                System.assertNotequals(null,GP_Utility.getDateFormat_HOV('12/12/2017','mm/dd/yyyy'));
                System.assertNotequals(null,GP_Utility.getDateFormat_HOV('2017/12/12','mm/dd/yyyy'));


                GP_Utility.sendEmail('test error');
                System.assertNotequals(null,GP_Utility.getAllowedLegalStatus());
                System.assertNotequals(null,GP_Utility.getAllowedBranchCodes());
                System.assertNotequals(null,GP_Utility.getCARecordType());
                System.assertNotequals(null,GP_Utility.getFallbackContract());
                System.assertNotequals(null,GP_Utility.getDealerRecordType());
                GP_Utility.updateCAUserSharing();
                //GP_Utility.updateLLUserSharing();
                System.assertnotequals(null,GP_Utility.getLanguage());
                System.assertnotequals(true,GP_Utility.isLeaseLoanPage());
                
                System.assertnotequals(null,GP_Utility.getBrowserLanguageCountry());
                System.assertnotequals(null,GP_Utility.getLocatorLink());
               
                System.assertnotequals(null,GP_Utility.getprivacyLink());

                System.assertnotequals(null,GP_Utility.getOpenItemsVerbage());
                System.assertnotequals(null,GP_Utility.getInvoiceFormLink());
                
                System.assertnotequals(null,GP_Utility.getChangeAddressLink());
                System.assertnotequals(null,GP_Utility.getInvoiceFormLink());

                System.assertnotequals(null,GP_Utility.getUserCountry());
                System.assertnotequals(null,GP_Utility.getSupportPhone());
                System.assertnotequals(null,GP_Utility.getCountrySupportPhone('CN'));
                System.assertnotequals(null,GP_Utility.getCountrySettings('CN'));
                System.assertnotequals(null,GP_Utility.getCountrySettings());
                System.assertnotequals(null,GP_Utility.getOpenItemsVerbiage('CN'));
                System.assertnotequals(null,GP_Utility.getprivacyPolicyLink('CN'));
                System.assertnotequals(null,GP_Utility.getInvoiceDeliveryFormLink('CN'));
                System.assertnotequals(null,GP_Utility.getChangeAddressFormLink('CN'));


                System.assertnotequals(null,GP_Utility.getDealerLocatorLink('CN'));
                System.assertnotequals(null,GP_Utility.getCountryBySource('CN'));

                
                System.assertNotequals(null,GP_Utility.getOUSettings('CN_CCFL_OU' , 'CN'));
               


                
               

                
                

                
                System.assertnotequals(null,GP_Utility.getCustomerRelationsQueue('CN'));
                System.assertnotequals(null,GP_Utility.getBrowserLanguageLocale());
                
                System.assertnotequals(null,GP_Utility.getLanguage('en_US'));                
                System.assertnotequals(null,GP_Utility.getLanguage('zh_SG'));
                System.assertnotequals(null,GP_Utility.getLanguage('th'));
                System.assertnotequals(null,GP_Utility.getLanguage('th_TH'));
                System.assertnotequals(null,GP_Utility.getLanguage('fr'));
                System.assertnotequals(null,GP_Utility.getLanguage('fr_FR'));
                System.assertnotequals(null,GP_Utility.getLanguage('en_GB'));
                System.assertnotequals(null,GP_Utility.getLanguage('en_AU'));
                System.assertnotequals(null,GP_Utility.getLanguage('es_MX'));
                System.assertnotequals(null,GP_Utility.getLanguage('es'));
                System.assertnotequals(null,GP_Utility.getLanguage('ja'));
                System.assertnotequals(null,GP_Utility.getLanguage('zh_SG'));
                System.assertnotequals(null,GP_Utility.getLanguage('zh_CN'));
                System.assertnotequals(null,GP_Utility.getLanguage('fr'));
                System.assertnotequals(null,GP_Utility.getLanguage('th'));
                System.assertnotequals(null,GP_Utility.getLanguage('ja_JP'));
                System.assertnotequals(null,GP_Utility.getLanguage('ja'));
                System.assertnotequals(null,GP_Utility.getLanguage('nl_NL'));
                System.assertnotequals(null,GP_Utility.getLanguage('test'));   
                System.assertnotequals(null,GP_Utility.getLanguage('fr_CA'));                
                System.assertnotequals(null,GP_Utility.getLanguage('en_CA'));    
                
                        
                System.assertnotequals(null,GP_Utility.getLanguageStr('en_US'));                
                System.assertnotequals(null,GP_Utility.getLanguageStr('zh_SG'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('th'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('th_TH'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('fr'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('fr_FR'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('en_GB'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('en_AU'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('es_MX'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('es'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('ja'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('zh_SG'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('zh_CN'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('fr'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('th'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('ja_JP'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('ja'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('nl_NL'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('test'));                                  
                System.assertnotequals(null,GP_Utility.getLanguageStr('pt_BR'));
                System.assertnotequals(null,GP_Utility.getLanguageStr('fr_CA'));                
                System.assertnotequals(null,GP_Utility.getLanguageStr('en_CA'));

                
                System.assertnotequals(null,GP_Utility.getEndonym('en_US'));
                System.assertnotequals(null,GP_Utility.getEndonym('en_AU'));
                System.assertnotequals(null,GP_Utility.getEndonym('th'));
                System.assertnotequals(null,GP_Utility.getEndonym('th_TH'));
                System.assertnotequals(null,GP_Utility.getEndonym('fr'));
                System.assertnotequals(null,GP_Utility.getEndonym('fr_FR'));
                System.assertnotequals(null,GP_Utility.getEndonym('zh_SG'));
                System.assertnotequals(null,GP_Utility.getEndonym('en_GB'));
                System.assertnotequals(null,GP_Utility.getEndonym('es_MX'));
                System.assertnotequals(null,GP_Utility.getEndonym('es'));
                System.assertnotequals(null,GP_Utility.getEndonym('zh_CN'));
                System.assertnotequals(null,GP_Utility.getEndonym('fr'));
                System.assertnotequals(null,GP_Utility.getEndonym('th'));
                System.assertnotequals(null,GP_Utility.getEndonym('ja_JP'));
                System.assertnotequals(null,GP_Utility.getEndonym('ja'));
                System.assertnotequals(null,GP_Utility.getEndonym('nl_NL'));
                System.assertnotequals(null,GP_Utility.getEndonym('pt_BR'));
                System.assertnotequals(null,GP_Utility.getEndonym('fr_CA'));                
                System.assertnotequals(null,GP_Utility.getEndonym('en_CA'));
                                System.assertnotequals(null,GP_Utility.getEndonym('English'));


                System.assertnotequals(null,GP_Utility.getEndonym('test'));
                
                System.assertnotequals(false,GP_Utility.isCustomerPortalAllowed());
                System.assertnotequals(null,GP_Utility.getCurrencyFormat('CNY',settings.GP_Currency_Format__c));
                
                System.assertnotequals(null,GP_Utility.getCaseType('Account Information'));
                System.assertnotequals(null,GP_Utility.getCaseType('Buyout or Disposed Contract'));
                System.assertnotequals(null,GP_Utility.getCaseType('Early Termination'));
                System.assertnotequals(null,GP_Utility.getCaseType('Charges, Penalties or Fees'));
                System.assertnotequals(null,GP_Utility.getCaseType('Interest Letter'));
                System.assertnotequals(null,GP_Utility.getCaseType('Forms or Documents'));
                System.assertnotequals(null,GP_Utility.getCaseType('Insurance'));
                System.assertnotequals(null,GP_Utility.getCaseType('Tax Information'));
                System.assertnotequals(null,GP_Utility.getCaseType(system.Label.GP_Alerts));
                System.assertnotequals(null,GP_Utility.getCaseType(system.Label.GC_CA_ChargePenaltyFee));
                System.assertnotequals(null,GP_Utility.getCaseType(system.Label.GC_CA_IntrLetterFormOrDoc));
                System.assertnotequals(null,GP_Utility.getCaseType(system.Label.GC_CA_DisputeCharge));
                System.assertnotequals(null,GP_Utility.getCaseType(system.Label.GC_CA_ReqCreditIncrease));
                System.assertnotequals(null,GP_Utility.getCaseType(system.Label.GC_CA_Rewards));
                System.assertnotequals(null,GP_Utility.getCaseType(System.Label.GC_CVA_Quotes_Inquiry_Subject));
                System.assertnotequals(null,GP_Utility.getCaseType(System.Label.GC_CVA_Fulfillment_Inquiry_Subject));

                System.assertnotequals(null,GP_Utility.getCaseType('test'));
                
                System.assertequals('CN',GP_Utility.getCountryBySource('CN_CCFL_OU', null));
                System.assertequals('CN',GP_Utility.getCountryBySource('CN_CCFL_OU', 'CN'));
                System.assertnotequals(null,GP_Utility.getCountryName('CN'));
                System.assertnotequals(true,GP_Utility.validateEmail('test'));
                System.assertnotequals(false,GP_Utility.validateEmail('test@cat.com'));
                
                System.assertnotequals(null,GP_Utility.getChatButtonID(settings.GP_Chat_Button_ID__c,'zh_CN',';'));
                System.assertnotequals(null,GP_Utility.isListContains('test1;tset2;tset3','test2',';'));
                System.assertnotequals(true,GP_Utility.isContractAdded(cont.id));
                System.assertequals(false,GP_Utility.detectDevice());
                
                System.assertnotequals(null,GP_Utility.getLangCode('en_US'));
                System.assertnotequals(null,GP_Utility.getLangCode('en_GB'));
                System.assertnotequals(null,GP_Utility.getLangCode('ja_JP'));
                System.assertnotequals(null,GP_Utility.getLangCode('zh_CN'));                
                System.assertnotequals(null,GP_Utility.getLangCode('zh_SG'));
                System.assertnotequals(null,GP_Utility.getLangCode('en_AU'));
                System.assertnotequals(null,GP_Utility.getLangCode('th'));
                System.assertnotequals(null,GP_Utility.getLangCode('th_TH'));
                System.assertnotequals(null,GP_Utility.getLangCode('fr'));
                System.assertnotequals(null,GP_Utility.getLangCode('fr_FR'));
                System.assertnotequals(null,GP_Utility.getLangCode('es_MX'));
                System.assertnotequals(null,GP_Utility.getLangCode('ja'));
                System.assertnotequals(null,GP_Utility.getLangCode('nl_NL'));
                System.assertnotequals(null,GP_Utility.getLangCode('en_IE'));
                System.assertnotequals(null,GP_Utility.getLangCode('en_SG'));
                System.assertnotequals(null,GP_Utility.getLangCode('en_HT'));
                System.assertnotequals(null,GP_Utility.getLangCode('en_OM'));
                System.assertnotequals(null,GP_Utility.getLangCode('en_AE'));
                System.assertnotequals(null,GP_Utility.getLangCode('en_PH'));
                System.assertnotequals(null,GP_Utility.getLangCode('en_TH'));
                System.assertnotequals(null,GP_Utility.getLangCode('fr_CA'));
                System.assertnotequals(null,GP_Utility.getLangCode('en_CA'));

                System.assertnotequals(null,GP_Utility.getLangCode('pt_BR'));

                
                System.assertnotequals(false,GP_Utility.isElgibleToAddAccounts());
                                System.assertnotequals(false,GP_Utility.isContract('001-005-0999'));

                                System.assertnotequals(false,GP_Utility.isBadLegalStatus('Booked'));

                System.assertnotequals(null,GP_Utility.getCountryCode('zh_CN'));
                
                
                
                
            }
        } 
        
             
        public static User createTestPortalUser(){  
        
        GP_TestData.addPortalManagerOverageIDForTests();    
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com'
        );
        insert contact;
        
        User user = new User(
            ContactId = contact.Id,
            Username = 'fpdportaltest1112@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest1',
            FirstName = 'CustomerPortal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest1',
            ProfileID = GP_Properties__c.getInstance('Portal Manager Overage ID').value__c,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'China', 
            Country__c = 'CHINA',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert user;
        return user;
    }
        
        public static Ta_Country__c createCountrySettingsForChina(){
        Ta_Country__c countrysettings = new TA_Country__c();
        countrysettings.Country_Code__c ='CN';
        countrysettings.GP_Available_Language_Codes__c  ='en_US;zh_CN';
        countrysettings.GP_Case_List__c  = true;
        countrysettings.GP_Chat_Button_ID__c    ='573290000000043.zh_CN';
        countrysettings.GP_Chat_Buttons__c ='573290000000043.zh_CN';
        countrysettings.GP_Contact_US_Purpose__c     = 'Account Information;Early Termination;Charges, Penalties or Fees;Interest Letter;Forms or Documents;Other';
        countrysettings.GP_CorpAddress1__c = '北京市朝阳区望京街8号 卡特彼勒大厦1701室 100102';
        countrysettings.GP_Currency_Code__c ='CNY';
        countrysettings.GP_Currency_Format__c    = 'CNY : ###,##0.00';
        countrysettings.GP_Customer_Relations_Queue__c   = 'China_Customer_Inquires';
        countrysettings.GP_Date_Format__c   = 'yyyy/MM/dd';
                countrysettings.GP_Date_Format_2__c = 'yyyy/MM/dd';
                
                
                countrysettings.Off_Systems_Next_Invoice_Date__c = false;
                countrysettings.Off_Systems_Invoice_Page__c = false;
                countrysettings.GP_TaxInformation__c= false;


        countrysettings.GP_Exclude_Terminated_Assets__c = true;
        countrysettings.GP_financialCorporationName__c  ='卡特彼勒（中国）融资租赁有限公司';
        countrysettings.GP_HOVReportID__c   = 'CAT3';
        countrysettings.GP_InterestLetter__c    = false;
        countrysettings.GP_InvoiceDelivery__c   = true;        
        countrysettings.GP_DisableAddressChangeSelectContarct__c = false;        
        countrysettings.TA_Locale__c = 'zh_CN';        
        countrysettings.GP_isAddress_Change_Physical_Form_Req__c    = true;
        countrysettings.GP_is_late_change_group_required__c = false;
        countrysettings.GP_is_Portal_Allowed_to_View__c  = true;
        countrysettings.GP_Is_Receipt_date_required__c  = false;
        countrysettings.GP_Legal_Case_Enabled__c    =false;
        countrysettings.GP_OpenItemDetails__c = true;
        countrysettings.GP_Operating_Unit__c    = 'CN_CCFL_OU';
        countrysettings.GP_Primary_OU_Code__c   = 'CN';
        countrysettings.GP_Related_Receipts__c  = true;
        countrysettings.GP_Restricted_Branch_Code__c    = 'SEM-000;SEM-CONV';
        countrysettings.GP_Restricted_Legal_Status_Codes__c = '31 - Tax and Legal Issues';
        countrysettings.GP_SupportPhone__c  ='400-810-3322';
        countrysettings.GP_WU_Payment__c    = false;
        countrysettings.Source_DB__c = 'CN_CCFL_OU';
        countrysettings.Add_Accounts__c = true;
        countrysettings.GP_ContractView1__c= true;
        countrysettings.GP_ContractView2__c= false;
        countrysettings.GP_ContractView3__c= false;
        countrysettings.GP_ContractView4__c= false;
        countrysettings.GP_ContractView5__c= false;



            
        insert  countrysettings;
        
        Attachment a1 = new Attachment();
        a1.name='test-zh_CN';
        a1.Description = 'test';
        Blob b = Blob.valueOf('test');
        a1.body =  b;
        a1.parentId = countrysettings.id;
        insert a1;
        return   countrysettings;
    }
     
    }