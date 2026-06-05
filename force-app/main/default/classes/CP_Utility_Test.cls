@isTest
    public with sharing class CP_Utility_Test {
        
        static testMethod void testCP_Utility() {     
             CP_testData.addPortalManagerOverageIDForTests();
            VisionLink_Properties__c vp =new VisionLink_Properties__c();
            vp.name ='Environment';
            vp.Checkbox_Value__c = true;
            vp.text_value__c ='PROD';
            insert vp;
            Admin_Setting__c admin =new Admin_Setting__c();
            admin.name = 'Admin Profile ID';
            admin.text_value__c = 'test';
            insert admin;
            
            Account acct = CP_TestData.createTestAccount('Customer_Account_Type');      
            
            
            CP_Utility.addPortalSuffix('test@test');
            CP_Utility.removePortalSuffix('test@test.com');
            CP_Utility.isInternalPortalUser();
            
            CP_Utility.isCustomerPortalUser();
            user u = CP_TestData.createTestLLUser();
            System.runAs(new User(Id = UserInfo.getUserId())){
                PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'CE_Direct'];
                insert new PermissionSetAssignment(AssigneeId = u.Id, PermissionSetId = ps.Id);
            }
            CP_Properties__c cp1= new CP_Properties__c();
	    	//kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner ID' to 'Dealer Logged-In Profile ID'
            cp1.name = 'Dealer Logged-In Profile ID';
            cp1.value__c = 'test';
            insert cp1;
            CP_Utility.isDealerPortalUser();
            CP_Utility.getLongDealercode('CARRRRR');
            CP_Utility.getShortDealerCode('0000000000');
            System.runAs(u) {
                CP_Utility.getRelatedDealers();
                CP_Utility.getUserDefaultCurrency();
            }
            //rmeda
            CP_Utility.getInternalUsrLang();
            
            CP_Utility.addPortalSuffix('test@test.com');
            VisionLink_Properties__c vp1 =new VisionLink_Properties__c();
            vp1.name ='Environment';
            vp1.Checkbox_Value__c = true;
            vp1.text_value__c ='test';
            insert vp1;
            CP_Utility.addPortalSuffix('test@test.com');
            CP_Utility.addPortalSuffix('test@test');
            Test.startTest();
            Boolean isContract = CP_Utility.isContract('123456789-123-4');
            System.assert(isContract);
            Boolean isNotContract = CP_Utility.isContract('123456789_123');
            System.assert(!isNotContract);
            Test.stopTest();
        }
        
        @isTest
        static void testDealerCodeCAUser() {
            CP_testData.addPortalManagerOverageIDForTests();
            user caUser = CP_TestData.createTestCAUser();
            caUser.FirstName = 'Duff';
            System.runAs(new User(Id = UserInfo.getUserId())){
                update caUser;
            }
            String result, result2, result3, longResult, longResult2, longResult3, countryTest, countryTest2;
            PageReference pageRef = Page.GC_OCA_Dealer_Model_Append;
            Test.setCurrentPage(pageRef);
            Test.startTest();
            System.runAs(caUser) {
                result = CP_Utility.getShortDealerCode('0000000000');
                result2 = CP_Utility.getShortDealerCode('0RRRRRRRRR');
                result3 = CP_Utility.getShortDealerCode('00CARRRRR');
                longResult = CP_Utility.getLongDealercode('CARRRRR');
                longResult2 = CP_Utility.getLongDealercode('CARRR');
                longResult3 = CP_Utility.getLongDealercode('CARR.RRR');
                CP_Utility.getUserDefaultCurrency();
                countryTest = CP_Utility.getPortalCountry('CN_CCFL_OU', 'BC');
                countryTest2 = CP_Utility.getPortalCountry('US_CFAS_OU', null);
            }
            Test.stopTest();
            System.assertNotEquals(null, result, 'Dealer code should not be null for CA user');
            System.assertNotEquals(null, result2, 'Dealer code should not be null for CA user');
            System.assertNotEquals(null, result3, 'Dealer code should not be null for CA user');
            System.assertNotEquals(null, longResult, 'Dealer code should not be null for CA user');
            System.assertNotEquals(null, longResult2, 'Dealer code should not be null for CA user');
            System.assertNotEquals(null, longResult3, 'Dealer code should not be null for CA user');
            System.assertEquals('CN', countryTest);
            System.assertEquals('US_CFAS_OU', countryTest2);
        }
        
        static testMethod void removePortalSuffixIfExists_Test() {  //kjhb 8/2016 - code coverage 
            
            String username;
            username=CP_Utility.removePortalSuffixIfExists('test@portal.catfinancial.com');
            
            system.assertNotEquals('test@portal.catfinancial.com', username);        
        }
        
        
 		static testMethod void getCountrySettings_Test_NotFound() {  //kjhb 8/2016 - code coverage 
            
           	CP_TestData.addPortalManagerOverageIDForTests();
            CP_TestData.addAllowedBranchCodesForTests();
			Contract_c__c TestContract=CP_TestData.createTestPortalContract();
            
           	CP_CountrySettings__c CountrySetting=CP_Utility.getCountrySettings(TestContract);
            system.assertEquals(null, CountrySetting);        
        }
        
        static testMethod void getCountrySettings_Test_NotFoundOverloaded() {  //kjhb 8/2016 - code coverage 
            
           	CP_TestData.addPortalManagerOverageIDForTests();
            CP_TestData.addAllowedBranchCodesForTests();
			Contract_c__c TestContract=CP_TestData.createTestPortalContract();
            
           CP_CountrySettings__c CountrySetting=CP_Utility.getCountrySettings();
            system.assertEquals(null, CountrySetting);        
    	}
        
        static testMethod void getAllowedBranchCodes_Test() {  //kjhb 8/2016 - code coverage 
            
           	CP_TestData.addPortalManagerOverageIDForTests();
            CP_TestData.addAllowedBranchCodesForTests();

			list<string> allowedBranched=CP_Utility.getAllowedBranchCodes();
            system.assertNotEquals(null, allowedBranched);        
    	}
        
        static testMethod void getAllowedLegalStatus_Test() {  //kjhb 8/2016 - code coverage 
            
           	CP_TestData.addPortalManagerOverageIDForTests();
            CP_TestData.addAllowedBranchCodesForTests();

			list<string> allowedStatus=CP_Utility.getAllowedLegalStatus();
            system.assertNotEquals(null, allowedStatus);        
    	}

        static testMethod void returnLocaleDate_fr_ca_Test() {  //kjhb 8/2016 - code coverage 
            
			string sDate = 'December';
            string user_locale = 'fr_ca';
            string localDate;
            string controlDate = 'décembre' + sDate.substring(8, sDate.length()); 
            
			localDate=CP_Utility.returnLocaleDate(sDate, user_locale);
            system.assertEquals(controlDate, localDate); 
            localDate=null;
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('January', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('February', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
           	//Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('March', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('April', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('May', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('June', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('July', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('August', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
             //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('September', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
             //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('October', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('November', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
    	}
        
        static testMethod void returnLocaleDate_es_mx_Test() {  //kjhb 8/2016 - code coverage 
            
			string sDate = 'December';
            string user_locale = 'es_mx';
            string localDate;
            string controlDate = 'diciembre' + sDate.substring(8, sDate.length());
            
			localDate=CP_Utility.returnLocaleDate(sDate, user_locale);
            system.assertEquals(controlDate, localDate); 
            localDate=null;
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('January', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('February', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
           	//Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('March', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('April', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('May', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('June', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('July', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('August', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
             //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('September', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
             //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('October', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
            //Iterating to 'if' statments. verify date is not null.
			localDate=CP_Utility.returnLocaleDate('November', user_locale);
            system.assertNotEquals(null, localDate); 
			localDate=null; 
            
    	}

        static testMethod void getTSYSEnvironment_Test() {  //kjhb 8/2016 - code coverage 
            CP_TestData.addWPSUrlForTests();
            string env;
            
            env=CP_Utility.getTSYSEnvironment();
            system.assertNotEquals(null, env); 
      
        }

        static testMethod void getLanguage_Test() {  //kjhb 8/2016 - code coverage 
            
            string lang;
            
            lang = CP_Utility.getLanguage();
            system.assertNotEquals(null, lang); 
      
        }
        
         static testMethod void getDateFormat_es_mx_Test() {  //kjhb 8/2016 - code coverage 
             string formatedDate;
             string sDate='08/15/2015';
             string user_locale='es_mx';
             
            formatedDate=CP_Utility.getDateFormat(sDate, user_locale);
            system.assertNotEquals(null, formatedDate); 
      
        }
        
        static testMethod void getDateFormat_fr_ca_Test() {  //kjhb 8/2016 - code coverage 
             string formatedDate;
             string sDate='08/15/2015';
             string user_locale='fr_ca';
             
            formatedDate=CP_Utility.getDateFormat(sDate, user_locale);
            system.assertNotEquals(null, formatedDate); 
      
        }
        
        static testMethod void getPhoneNumber_Test() {  //kjhb 8/2016 - code coverage 
            string PhoneNumber;

            PhoneNumber=CP_Utility.getPhoneNumber();
            system.assertEquals('sPhoneNumber', PhoneNumber); 
      
        }
        
        static testMethod void checkCommAcctStatusCode_Test() {  //kjhb 8/2016 - code coverage 
            CP_TestData.addPortalManagerOverageIDForTests();
            CP_TestData.addAllowedBranchCodesForTests();
            CP_TestData.addBlockedCommAcctStatuses();
            Account testAccount = CP_TestData.createTestAccount('Commercial_Account_Type');
            testAccount.Status__c='good';
            update testAccount;
            Account testAccount2 = CP_TestData.createTestAccount('Unison_Customer_Account_Type');
            testAccount2.Status__c='good';
            update testAccount2;
            List<Account> acctList = new List<Account>{testAccount, testAccount2};

            Test.startTest();
            boolean result_Status;
            result_Status=CP_Utility.checkCommAcctStatusCode(testAccount);
            system.assertEquals(true, result_Status);
            boolean result_Status2;
            result_Status2 = CP_Utility.checkCommAcctStatusCode(acctList);
            Test.stopTest();
            system.assertEquals(true, result_Status2);
        }

        @isTest
        static void testGetQuickRemitAppName() {
            CP_TestData.addPortalManagerOverageIDForTests();
            CP_TestData.addAllowedBranchCodesForTests();
            CP_TestData.addCountrySettingsForTests();
            Account testAccount = CP_TestData.createTestAccount('Commercial_Account_Type');
			Contract_c__c TestContract = CP_TestData.createTestPortalContract();
            Test.startTest();
            String settings = CP_Utility.getQuickRemitAppName();
            String settingsWithContract = CP_Utility.getQuickRemitAppName(TestContract);
            Test.stopTest();
            System.assertNotEquals(null, settings, 'Quick Remit App Name should not be null');
            System.assertNotEquals(null, settingsWithContract, 'Quick Remit App Name with contract should not be null');
        }

        @isTest
        static void testGetRecordTypes() {
            Test.startTest();
            String caRecord = CP_Utility.getCARecordType();
            String dealerRecord = CP_Utility.getDealerRecordType();
            Test.stopTest();
            System.assertNotEquals(null, caRecord, 'CA Record Type should not be null');
            System.assertNotEquals(null, dealerRecord, 'Dealer Record Type should not be null');
        }

        @isTest
        static void testSendEmail() {
            CP_Properties__c emailProp = new CP_Properties__c();
            emailProp.Name = 'Send Exception Emails';
            emailProp.checkbox_value__c = false;
            insert emailProp;
            insert new VisionLink_Properties__c(name = 'Environment', text_value__c = 'Test');
            PageReference pageRef = Page.GC_OCA_Dealer_Model_Append;
            Test.setCurrentPage(pageRef);
            Test.startTest();
            CP_Utility.sendEmail('error');
            Test.stopTest();
            // we are not actually sending an email in tests, so we just check that no exception is thrown
            System.assert(true, 'Email sending should not throw an exception');
        }

        @isTest
        static void testEncryptDecryptParameters() {
            CP_TestData.addPortalManagerOverageIDForTests();
            CP_TestData.addAllowedBranchCodesForTests();
            CP_TestData.addCountrySettingsForTests();
            String originalString = 'TestString123';
            Test.startTest();
            String encryptedString = CP_Utility.encryptParameters(originalString);
            String decryptedString = CP_Utility.decryptParameters(encryptedString);
            Test.stopTest();
            System.assertEquals(originalString, decryptedString, 'Decrypted string should match the original');
        }

        @isTest
        static void testDateFormaters() {
            String testDate = '10/15/2023';
            Test.startTest();
            String usFormattedFullMonth = CP_Utility.getDateFormatInFullMonth(testDate, 'us-en');
            String frFormattedFullMonth = CP_Utility.getDateFormatInFullMonth(testDate, 'fr_ca');
            String mxFormattedFullMonth = CP_Utility.getDateFormatInFullMonth(testDate, 'es_mx');
            String formattedBuyOut = CP_Utility.getDateFormatBuyOut(testDate, 'fr_ca');
            Test.stopTest();
            System.assertEquals('October 15, 2023', usFormattedFullMonth, 'US formatted date should match');
            System.assertEquals('15  octobre  2023', frFormattedFullMonth);
            System.assertEquals('15 de October del 2023', mxFormattedFullMonth);
            System.assertEquals('15 octobre 2023', formattedBuyOut);
        }
        
        @isTest
        static void testLegalStatus() {
            insert new CP_Properties__c(name = 'Allowed Legal Status', Long_Value__c = 'Test Status');
            Test.startTest();
            Boolean isBad = CP_Utility.isBadLegalStatus('Test Status');
            System.assert(!isBad);
            isBad = CP_Utility.isBadLegalStatus('Bad Status');
            System.assert(isBad);
            Test.stopTest();
        }

        @isTest
        static void testLeasePage() {
            insert new CP_Properties__c(name = 'Contract Pages', Long_Value__c = 'TestPage', value__c = 'testpage');
            PageReference pageRef = Page.GC_OCA_Dealer_Model_Append;
            Test.setCurrentPage(pageRef);
            Test.startTest();
            Boolean isLeasePage = CP_Utility.isLeaseLoanPage();
            System.assert(!isLeasePage);
            Test.stopTest();
        }

        @isTest
        static void testGetFallbackContract() {
            CP_testData.addPortalManagerOverageIDForTests();
            User u = CP_TestData.createTestLLUser();
            Id contractId;
            Test.startTest();
            System.runAs(u) {
                contractId = CP_Utility.getFallbackContract();
            }
            Test.stopTest();
            System.assertNotEquals(null, contractId, 'Fallback contract ID should not be null');
        }

        @isTest
        static void testHeaderBanner() {
            CP_TestData.addPortalManagerOverageIDForTests();
            CP_TestData.createHeaderBanners();
            Document banner = [SELECT id, Name FROM Document WHERE Name LIKE 'Header Banner%' LIMIT 1];
            banner.Name = 'Header Banner 1138 en_us';
            update banner;
            Test.startTest();
            Document marketingImages = CP_Utility.getMarketingImage('1138', 'en', 'US');
            CP_Properties__c bannerLink = CP_Utility.getMarketingBannerLink('1', 'en_US', 'US');
            System.assertEquals('link1', bannerLink.value__c);
            System.assertNotEquals(null, marketingImages, 'Marketing image should not be null');
            Test.stopTest();
        }
    }