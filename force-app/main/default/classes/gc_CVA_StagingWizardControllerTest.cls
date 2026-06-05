@isTest
public with sharing class gc_CVA_StagingWizardControllerTest {
    private static String testAddress1 = '1234 Main Avenue';
    private static String testAddress2 = 'Suite 222';
    private static String testCity = 'Fargo';
    private static String testState = 'ND';
    private static String testCounty = 'Cass';
    private static String testZipPostal = '58103';
    private static String testCountry = 'US';
    private static String testBillToLocationId = '45dfghj';
    private static String testShipToLocationId = '34jrijf';
    private static String testInstallAtLocationId = '56fjifya';
    @testsetup 
    Static void testdata(){
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            PL_MMT_Setting__mdt setting =  PL_MMT_Setting__mdt.getInstance('Default_MMT_Setting'); 
            Account testAccount = new Account( Name = 'TestAccount', SOURCE__c = 'US_CFAS_OU');
            insert testAccount;
            
            Opportunity testOpp = new Opportunity();
            testOpp.Name = 'Test Opp';
            testOpp.StageName = 'New';
            testOpp.CloseDate = Date.valueOf('2024-07-12');
            testOpp.CVA_Bill_To_Address1__c = testAddress1;
            testOpp.CVA_Bill_To_Address2__c = testAddress2;
            testOpp.CVA_Bill_To_City__c = testCity;
            testOpp.CVA_Bill_To_State_Province__c = testState;
            testOpp.CVA_Bill_To_Zip_Postal_Code__c = testZipPostal;
            testOpp.CVA_Bill_to_Country__c = testCountry;
            testOpp.Bill_To_Applied_To_All_Stagings__c =true;
            testOpp.Ship_To_Applied_To_All_Stagings__c =false;
            testOpp.Install_At_Applied_To_All_Stagings__c =false;
            testOpp.CVA_Ship_To_Address_1__c = testAddress1;
            testOpp.CVA_Ship_To_Address_2__c = testAddress2;
            testOpp.CVA_Ship_To_City__c = testCity;
            testOpp.CVA_Ship_To_State_Province__c = testState;
            testOpp.CVA_Ship_To_Postal_Code__c = testZipPostal;
            testOpp.CVA_Ship_To_Country__c = testCountry;
    
            testOpp.CVA_Install_At_To_Address_1__c = testAddress1;
            testOpp.CVA_Install_At_To_Address_2__c = testAddress2;
            testOpp.CVA_Install_At_City__c = testCity;
            testOpp.CVA_Install_At_State_Province__c = testState;
            testOpp.CVA_Install_At_Zip_Postal_Code__c = testZipPostal;
            testOpp.CVA_Install_At_Country__c = testCountry;
            
            insert testOpp;
            List<CVA_EBS_Address__c> testAddresses = new List<CVA_EBS_Address__c>();
            testAddresses.add(
                new CVA_EBS_Address__c(
                    Address_Line_1__c = testAddress1,
                    Address_Line_2__c = testAddress2,
                    City__c = testCity,
                    State__c = testState,
                    Location_ID__c = testShipToLocationId,
                    Source_Database__c = 'US_CFAS_OU',
                    Site_Use__c = gc_CVA_StagingWizardController.SHIP_TO, 
                    Zip_Postal_Code__c  = testZipPostal,
                    Account__c = testAccount.id
                )
            );
            testAddresses.add(
                new CVA_EBS_Address__c(
                    Address_Line_1__c = testAddress1,
                    Address_Line_2__c = testAddress2,
                    City__c = testCity,
                    State__c = testState,
                    Location_ID__c = testBillToLocationId,
                    Source_Database__c = 'US_CFAS_OU',
                    Site_Use__c = gc_CVA_StagingWizardController.BILL_TO, 
                    Zip_Postal_Code__c  = testZipPostal,
                    Account__c = testAccount.id
                )
            );
            testAddresses.add(
                new CVA_EBS_Address__c(
                    Address_Line_1__c = testAddress1,
                    Address_Line_2__c = testAddress2,
                    City__c = testCity,
                    State__c = testState,
                    Location_ID__c = testInstallAtLocationId,
                    Source_Database__c = 'US_CFAS_OU',
                    Site_Use__c = gc_CVA_StagingWizardController.INSTALL_AT, 
                    Zip_Postal_Code__c  = testZipPostal,
                    Account__c = testAccount.id
                )
            );
            insert testAddresses;

         CVA_EBS_Staging__c stagingRecord = new CVA_EBS_Staging__c();
                 //stagingRecord.Name = 'Test Staging Record';
                 stagingRecord.Account_Name__c = testAccount.id;
                 stagingRecord.Opportunity_ID__c = testOpp.id;
                 stagingRecord.Opportunity_Name__c = testOpp.id;
                 for(CVA_EBS_Address__c testAddress : testAddresses){
                     if(testAddress.Site_Use__c == gc_CVA_StagingWizardController.BILL_TO){
                         stagingRecord.Bill_To_Address_Line_1__c = testAddress.Address_Line_1__c;
                         stagingRecord.Bill_To_Address_Line_2__c = testAddress.Address_Line_2__c;
                         stagingRecord.Bill_To_City__c = testAddress.City__c;
                         stagingRecord.Bill_To_State__c = testAddress.State__c;
                         stagingRecord.Bill_To_County__c = testCounty;
                         stagingRecord.Bill_To_Location_ID__c = testAddress.Location_ID__c;
                         stagingRecord.Bill_To_Zip_Postal_Code__c = testAddress.Zip_Postal_Code__c;
                         stagingRecord.CVA_EBS_Bill_To_Address__c = testAddress.Id;
                     } else if(testAddress.Site_Use__c == gc_CVA_StagingWizardController.SHIP_TO){
                         stagingRecord.Ship_To_Address_Line_1__c = testAddress.Address_Line_1__c;
                         stagingRecord.Ship_To_Address_Line_2__c = testAddress.Address_Line_2__c;
                         stagingRecord.Ship_To_City__c = testAddress.City__c;
                         stagingRecord.Ship_To_State__c = testAddress.State__c;
                         stagingRecord.Ship_To_County__c = testCounty;
                         stagingRecord.Ship_To_Location_ID__c = testAddress.Location_ID__c;
                         stagingRecord.Ship_To_Zip_Postal_Code__c = testAddress.Zip_Postal_Code__c;
                         stagingRecord.CVA_EBS_Ship_To_Address__c = testAddress.Id;
                     } else if(testAddress.Site_Use__c == gc_CVA_StagingWizardController.INSTALL_AT){
                         stagingRecord.Install_At_Address_Line_1__c = testAddress.Address_Line_1__c;
                         stagingRecord.Install_At_Address_Line_2__c = testAddress.Address_Line_2__c;
                         stagingRecord.Install_At_City__c = testAddress.City__c;
                         stagingRecord.Install_At_State__c = testAddress.State__c;
                         stagingRecord.Install_At_County__c = testCounty;
                         stagingRecord.Install_At_Location_ID__c = testAddress.Location_ID__c;
                         stagingRecord.Install_At_Zip_Postal_Code__c = testAddress.Zip_Postal_Code__c;
                         stagingRecord.CVA_EBS_Install_At_Address__c = testAddress.Id; 
                     }
                 }
                 stagingRecord.Quote_Source__c = 'MCF';
                 stagingRecord.Serial_Number__c = 'AN312312';
                 stagingRecord.CVA_Price__c = 456;
                 stagingRecord.Generation__c = 'GEN 2';
                 stagingRecord.Revenue_Adjustment__c = 232;
                 stagingRecord.Revenue_Adjustment_Reason__c = 'Misc Revenue';
            
            insert stagingRecord;
        }
    }
    @isTest
    public static void testGetCVAEBSStaging() {
        User testUser = [SELECT Id FROM User WHERE Username LIKE 'testUserUS%@fpd.cat.com' LIMIT 1];
        System.runAs(testUser){
            CVA_EBS_Staging__c stagingRecord = [SELECT Id, Name, Serial_Number__c, Quote_Source__c, Install_At_Zip_Postal_Code__c, Install_At_State__c, 
                                           Install_At_City__c, Install_At_Address_Line_2__c, Install_At_Address_Line_1__c, CVA_Price__c,
                                           Bill_To_Zip_Postal_Code__c, Bill_To_State__c,Bill_To_Location_ID__c, Bill_To_County__c,Bill_To_City__c, 
                                           Bill_To_Address_Line_2__c, Bill_To_Address_Line_1__c, Generation__c FROM  CVA_EBS_Staging__c];
         
            List<CVA_EBS_Staging__c> result = gc_CVA_StagingWizardController.getCVAEBSStaging(stagingRecord.Id);
            Assert.areEqual(1, result.size());
            Assert.areEqual(stagingRecord.Serial_Number__c, result[0].Serial_Number__c);
        }
    }

    @IsTest
    static void getGenerationFieldTest(){
        User testUser = [SELECT Id FROM User WHERE Username LIKE 'testUserUS%@fpd.cat.com' LIMIT 1];
        System.runAs(testUser){
            CVA_EBS_Staging__c stagingRecord = [SELECT Id, Name, Generation__c FROM  CVA_EBS_Staging__c];
            List<CVA_EBS_Staging__c> result = gc_CVA_StagingWizardController.getGenerationField(stagingRecord.Id);
            Assert.areEqual(1, result.size());
            Assert.areEqual(stagingRecord.Generation__c, result[0].Generation__c);
        }
    }
    
    @isTest
    public static void testGetCVAEBSAddress() {
        User testUser = [SELECT Id FROM User WHERE Username LIKE 'testUserUS%@fpd.cat.com' LIMIT 1];
        System.runAs(testUser){
            for(CVA_EBS_Address__c addressRecord : [
                SELECT id, Address_Line_1__c,Address_Line_2__c, City__c, State__c ,Location_ID__c ,
                Source_Database__c , Site_Use__c, Account__c FROM CVA_EBS_Address__c
            ]){
                List<CVA_EBS_Address__c> result = gc_CVA_StagingWizardController.getCVAEBSAddress(addressRecord.Site_Use__c, addressRecord.Account__c);
                Assert.areEqual(1, result.size());
                Assert.areEqual(addressRecord.Address_Line_1__c, result[0].Address_Line_1__c);
            }
        }
    }

    @isTest
    public static void testSaveEBSShipAddress() {
        User testUser = [SELECT Id FROM User WHERE Username LIKE 'testUserUS%@fpd.cat.com' LIMIT 1];
        System.runAs(testUser){
            CVA_EBS_Staging__c stagingRecord = [
                SELECT Id, Name, Serial_Number__c, Quote_Source__c, CVA_Price__c, Generation__c, Account_Name__c , 
                    Opportunity_ID__c, Ship_To_Address_Line_1__c, Ship_To_Address_Line_2__c, Ship_To_City__c, Ship_To_State__c,
                    Ship_To_Zip_Postal_Code__c, CVA_EBS_Ship_To_Address__c, Ship_To_County__c, Ship_To_Location_ID__c  
                FROM  CVA_EBS_Staging__c
            ];
            
            CVA_EBS_Address__c addressRecord = [
                SELECT id, Address_Line_1__c,Address_Line_2__c, City__c, State__c ,Location_ID__c ,
                    Source_Database__c , Site_Use__c, Account__c, Zip_Postal_Code__c 
                FROM CVA_EBS_Address__c WHERE Site_Use__c = :gc_CVA_StagingWizardController.SHIP_TO
            ];
            Boolean result = gc_CVA_StagingWizardController.saveEBSShipAddress(stagingRecord.Id, addressRecord.Id, 'New County', false, stagingRecord.Opportunity_ID__c);
        
            List<CVA_EBS_Staging__c> updatedStagingRecords = [
                SELECT Id, Ship_To_Address_Line_1__c, Ship_To_City__c, Ship_To_State__c, Ship_To_Zip_Postal_Code__c, 
                    Quote_Source__c, CVA_EBS_Ship_To_Address__c, Ship_To_County__c, Ship_To_Location_ID__c 
                FROM CVA_EBS_Staging__c WHERE Id = :stagingRecord.Id
            ];
            Assert.areEqual(1, updatedStagingRecords.size());
            CVA_EBS_Staging__c updatedStaging = updatedStagingRecords[0];

            Assert.areEqual(addressRecord.Address_Line_1__c, updatedStaging.Ship_To_Address_Line_1__c);
            Assert.areEqual(addressRecord.City__c, updatedStaging.Ship_To_City__c);
            Assert.areEqual(addressRecord.State__c, updatedStaging.Ship_To_State__c);
            Assert.areEqual(addressRecord.Zip_Postal_Code__c, updatedStaging.Ship_To_Zip_Postal_Code__c);
            Assert.areEqual(addressRecord.Id, updatedStaging.CVA_EBS_Ship_To_Address__c);
            //Assert.areEqual('New County', updatedStaging.Ship_To_County__c);
            
            Boolean result2 = gc_CVA_StagingWizardController.saveEBSShipAddress(stagingRecord.Id, stagingRecord.Id, 'New County', false, stagingRecord.Opportunity_ID__c);
            List<CVA_EBS_Staging__c> updatedStagingRecords2 = [
                SELECT Id, Ship_To_Address_Line_1__c, Ship_To_City__c, Ship_To_State__c, Ship_To_Zip_Postal_Code__c, 
                    Quote_Source__c, CVA_EBS_Ship_To_Address__c, Ship_To_County__c, Ship_To_Location_ID__c 
                FROM CVA_EBS_Staging__c WHERE Id = :stagingRecord.Id
            ];
            Assert.areEqual(1, updatedStagingRecords2.size());
            CVA_EBS_Staging__c updatedStaging2 = updatedStagingRecords2[0];
            Assert.areEqual('New County', updatedStaging2.Ship_To_County__c);
        
            Boolean result3 = gc_CVA_StagingWizardController.saveEBSShipAddress(stagingRecord.Id, 'a2314421dfff12', 'New County', false,stagingRecord.Opportunity_ID__c);
            List<CVA_EBS_Staging__c> updatedStagingRecords3 = [
                SELECT Id, Ship_To_Address_Line_1__c, Ship_To_City__c, Ship_To_State__c, Ship_To_Zip_Postal_Code__c, 
                    Quote_Source__c, CVA_EBS_Ship_To_Address__c, Ship_To_County__c, Ship_To_Location_ID__c 
                FROM CVA_EBS_Staging__c WHERE Id = :stagingRecord.Id
            ];
            Assert.areEqual(1, updatedStagingRecords3.size());
            CVA_EBS_Staging__c updatedStaging3 = updatedStagingRecords3[0];
            Assert.areEqual('New County', updatedStaging3.Ship_To_County__c);
        }
    }

    @isTest
    public static void testSaveEBSBillAddress() {
        User testUser = [SELECT Id FROM User WHERE Username LIKE 'testUserUS%@fpd.cat.com' LIMIT 1];
        System.runAs(testUser){
            CVA_EBS_Staging__c stagingRecord = [
                SELECT Id, Name, Serial_Number__c, Quote_Source__c, CVA_Price__c,
                    Bill_To_Zip_Postal_Code__c, Bill_To_State__c,Bill_To_Location_ID__c, Bill_To_County__c,Bill_To_City__c, 
                    Bill_To_Address_Line_2__c, Bill_To_Address_Line_1__c, Generation__c, Account_Name__c , Opportunity_ID__c  
                FROM CVA_EBS_Staging__c
            ];
            
            CVA_EBS_Address__c addressRecord = [
                SELECT id, Address_Line_1__c,Address_Line_2__c, City__c, State__c ,Location_ID__c ,
                    Source_Database__c , Site_Use__c, Account__c, Zip_Postal_Code__c 
                FROM CVA_EBS_Address__c WHERE Site_Use__c = :gc_CVA_StagingWizardController.BILL_TO
            ];
            Boolean result = gc_CVA_StagingWizardController.saveEBSBillAddress(stagingRecord.Id, addressRecord.Id, 'New County', false, stagingRecord.Opportunity_ID__c);
        
            List<CVA_EBS_Staging__c> updatedStagingRecords = [
                SELECT Id, Bill_To_Address_Line_1__c, Bill_To_City__c, Bill_To_State__c, Bill_To_Zip_Postal_Code__c, 
                    Quote_Source__c, CVA_EBS_Bill_To_Address__c, Bill_To_County__c, Bill_To_Location_ID__c
                FROM CVA_EBS_Staging__c WHERE Id = :stagingRecord.Id
            ];
            Assert.areEqual(1, updatedStagingRecords.size());
            CVA_EBS_Staging__c updatedStaging = updatedStagingRecords[0];

            Assert.areEqual(addressRecord.Address_Line_1__c, updatedStaging.Bill_To_Address_Line_1__c);
            Assert.areEqual(addressRecord.City__c, updatedStaging.Bill_To_City__c);
            Assert.areEqual(addressRecord.State__c, updatedStaging.Bill_To_State__c);
            Assert.areEqual(addressRecord.Zip_Postal_Code__c, updatedStaging.Bill_To_Zip_Postal_Code__c);
            Assert.areEqual(addressRecord.Id, updatedStaging.CVA_EBS_Bill_To_Address__c);
            //Assert.areEqual('New County', updatedStaging.Bill_To_County__c);
            
            Boolean result2 = gc_CVA_StagingWizardController.saveEBSBillAddress(stagingRecord.Id, stagingRecord.Id, 'New County', false, stagingRecord.Opportunity_ID__c);
            List<CVA_EBS_Staging__c> updatedStagingRecords2 = [
                SELECT Id, Bill_To_Address_Line_1__c, Bill_To_City__c, Bill_To_State__c, Bill_To_Zip_Postal_Code__c, 
                Quote_Source__c, CVA_EBS_Bill_To_Address__c, Bill_To_County__c, Bill_To_Location_ID__c 
                FROM CVA_EBS_Staging__c WHERE Id = :stagingRecord.Id
            ];
            Assert.areEqual(1, updatedStagingRecords2.size());
            CVA_EBS_Staging__c updatedStaging2 = updatedStagingRecords2[0];
            Assert.areEqual('New County', updatedStaging2.Bill_To_County__c);
        
            Boolean result3 = gc_CVA_StagingWizardController.saveEBSBillAddress(stagingRecord.Id, 'a2314421dfff12', 'New County', false,stagingRecord.Opportunity_ID__c);
            List<CVA_EBS_Staging__c> updatedStagingRecords3 = [
                SELECT Id, Bill_To_Address_Line_1__c, Bill_To_City__c, Bill_To_State__c, Bill_To_Zip_Postal_Code__c, 
                Quote_Source__c, CVA_EBS_Bill_To_Address__c, Bill_To_County__c, Bill_To_Location_ID__c 
                FROM CVA_EBS_Staging__c WHERE Id = :stagingRecord.Id
            ];
            Assert.areEqual(1, updatedStagingRecords3.size());
            CVA_EBS_Staging__c updatedStaging3 = updatedStagingRecords3[0];
            Assert.areEqual('New County', updatedStaging3.Bill_To_County__c);
        }
    }

    @isTest
    public static void testSaveEBSInstallAtAddress() {
        User testUser = [SELECT Id FROM User WHERE Username LIKE 'testUserUS%@fpd.cat.com' LIMIT 1];
        System.runAs(testUser){
            CVA_EBS_Staging__c stagingRecord = [
                SELECT Id, Name, Serial_Number__c, Quote_Source__c, Install_At_Zip_Postal_Code__c, Install_At_State__c, 
                    Install_At_City__c, Install_At_Address_Line_2__c, Install_At_Address_Line_1__c, CVA_Price__c,
                    Generation__c, Account_Name__c , Opportunity_ID__c  
                FROM  CVA_EBS_Staging__c
            ];
            
            CVA_EBS_Address__c addressRecord = [
                SELECT id, Address_Line_1__c,Address_Line_2__c, City__c, State__c ,Location_ID__c ,
                    Source_Database__c , Site_Use__c, Account__c, Zip_Postal_Code__c 
                FROM CVA_EBS_Address__c WHERE Site_Use__c = :gc_CVA_StagingWizardController.INSTALL_AT
            ];
            Boolean result = gc_CVA_StagingWizardController.saveEBSInstallAtAddress(stagingRecord.Id, addressRecord.Id, 'New County', false, stagingRecord.Opportunity_ID__c);
        
            List<CVA_EBS_Staging__c> updatedStagingRecords = [
                SELECT Id, Install_At_Address_Line_1__c, Install_At_City__c, Install_At_State__c, Install_At_Zip_Postal_Code__c, 
                    Quote_Source__c, CVA_EBS_Install_At_Address__c, Install_At_County__c, Install_At_Location_ID__c 
                FROM CVA_EBS_Staging__c WHERE Id = :stagingRecord.Id
            ];
            Assert.areEqual(1, updatedStagingRecords.size());
            CVA_EBS_Staging__c updatedStaging = updatedStagingRecords[0];

            Assert.areEqual(addressRecord.Address_Line_1__c, updatedStaging.Install_At_Address_Line_1__c);
            Assert.areEqual(addressRecord.City__c, updatedStaging.Install_At_City__c);
            Assert.areEqual(addressRecord.State__c, updatedStaging.Install_At_State__c);
            Assert.areEqual(addressRecord.Zip_Postal_Code__c, updatedStaging.Install_At_Zip_Postal_Code__c);
            Assert.areEqual(addressRecord.Id, updatedStaging.CVA_EBS_Install_At_Address__c);
            //Assert.areEqual('New County', updatedStaging.Install_At_County__c);
            
            Boolean result2 = gc_CVA_StagingWizardController.saveEBSInstallAtAddress(stagingRecord.Id, stagingRecord.Id, 'New County', false, stagingRecord.Opportunity_ID__c);
            List<CVA_EBS_Staging__c> updatedStagingRecords2 = [
                SELECT Id, Install_At_Address_Line_1__c, Install_At_City__c, Install_At_State__c, Install_At_Zip_Postal_Code__c, 
                    Quote_Source__c, CVA_EBS_Install_At_Address__c, Install_At_County__c, Install_At_Location_ID__c 
                FROM CVA_EBS_Staging__c WHERE Id = :stagingRecord.Id
            ];
            Assert.areEqual(1, updatedStagingRecords2.size());
            CVA_EBS_Staging__c updatedStaging2 = updatedStagingRecords2[0];
            Assert.areEqual('New County', updatedStaging2.Install_At_County__c);
        
            Boolean result3 = gc_CVA_StagingWizardController.saveEBSInstallAtAddress(stagingRecord.Id, 'a2314421dfff12', 'New County', false, stagingRecord.Opportunity_ID__c);
            List<CVA_EBS_Staging__c> updatedStagingRecords3 = [
                SELECT Id, Install_At_Address_Line_1__c, Install_At_City__c, Install_At_State__c, Install_At_Zip_Postal_Code__c, 
                    Quote_Source__c, CVA_EBS_Install_At_Address__c, Install_At_County__c, Install_At_Location_ID__c 
                FROM CVA_EBS_Staging__c WHERE Id = :stagingRecord.Id
            ];
            Assert.areEqual(1, updatedStagingRecords3.size());
            CVA_EBS_Staging__c updatedStaging3 = updatedStagingRecords3[0];
            Assert.areEqual('New County', updatedStaging3.Install_At_County__c);
        }
    }

       
    @isTest
    static void testSavePriceDetails() {
        User testUser = [SELECT Id FROM User WHERE Username LIKE 'testUserUS%@fpd.cat.com' LIMIT 1];
        System.runAs(testUser){
            CVA_EBS_Staging__c stagingRecord = [SELECT Id, Name, Serial_Number__c, Quote_Source__c,Install_At_Address_Line_1__c, Install_At_Address_Line_2__c,Install_At_City__c,Install_At_State__c,Install_At_Zip_Postal_Code__c,
                                                CVA_EBS_Install_At_Address__c,Install_At_County__c, Install_At_Location_ID__c, CVA_Price__c,
                                            Bill_To_Zip_Postal_Code__c, Bill_To_State__c,Bill_To_Location_ID__c, Bill_To_County__c,Bill_To_City__c, 
                                            Bill_To_Address_Line_2__c, Bill_To_Address_Line_1__c, Generation__c, Account_Name__c , Opportunity_ID__c, Ship_To_Address_Line_1__c, Ship_To_Address_Line_2__c,Ship_To_City__c,Ship_To_State__c,Ship_To_Zip_Postal_Code__c, CVA_EBS_Ship_To_Address__c,
                                            Ship_To_County__c, Ship_To_Location_ID__c, Revenue_Adjustment__c, Revenue_Adjustment_Reason__c  FROM  CVA_EBS_Staging__c];

            gc_CVA_StagingWizardController.StagingWrapper wrapper = new gc_CVA_StagingWizardController.StagingWrapper();
            
            String jsonWrapper = JSON.serialize(wrapper);

            Test.startTest();
            String result = gc_CVA_StagingWizardController.savePriceDetails(jsonWrapper, stagingRecord.Id);
            Test.stopTest();

            Assert.areEqual('Success', result);
            CVA_EBS_Staging__c updatedStaging = [SELECT Id, Revenue_Adjustment__c, Revenue_Adjustment_Reason__c FROM CVA_EBS_Staging__c WHERE Id = :stagingRecord.Id];
            Assert.areEqual(wrapper.revenueAdjustment, String.valueOf(updatedStaging.Revenue_Adjustment__c));
            Assert.areEqual(wrapper.revenueAdjustmentReason, updatedStaging.Revenue_Adjustment_Reason__c);
        }
    }
    

    @isTest
    public static void testGetAddresses() {
        User testUser = [SELECT Id FROM User WHERE Username LIKE 'testUserUS%@fpd.cat.com' LIMIT 1];
        System.runAs(testUser){
            Account testAccount = [SELECT id, Name from Account];
            CVA_EBS_Staging__c stagingRecord = [
                SELECT Id, Name, Serial_Number__c, Quote_Source__c,Install_At_Address_Line_1__c, Install_At_Address_Line_2__c,Install_At_City__c,Install_At_State__c,Install_At_Zip_Postal_Code__c,
                    CVA_EBS_Install_At_Address__c,Install_At_County__c, Install_At_Location_ID__c, CVA_Price__c,
                    Bill_To_Zip_Postal_Code__c, Bill_To_State__c,Bill_To_Location_ID__c, Bill_To_County__c,Bill_To_City__c, 
                    Bill_To_Address_Line_2__c, Bill_To_Address_Line_1__c, Generation__c, Account_Name__c , Opportunity_ID__c, Ship_To_Address_Line_1__c, Ship_To_Address_Line_2__c,Ship_To_City__c,Ship_To_State__c,Ship_To_Zip_Postal_Code__c, CVA_EBS_Ship_To_Address__c,
                    Ship_To_County__c, Ship_To_Location_ID__c, Revenue_Adjustment__c, Revenue_Adjustment_Reason__c  
                FROM  CVA_EBS_Staging__c
            ];

            // Create test data for ebsAddresses
            for(CVA_EBS_Address__c addressRecord : [
                SELECT id, Address_Line_1__c,Address_Line_2__c, City__c, State__c ,Location_ID__c ,
                    Source_Database__c, Site_Use__c, Account__c, Zip_Postal_Code__c  
                FROM CVA_EBS_Address__c
            ]){
                String stageId = stagingRecord.Id;
                String siteUse = addressRecord.Site_Use__c;
                System.debug('Site Use => ' + siteUse);
                String accId = testAccount.id;
                List<gc_CVA_StagingWizardController.StagingAddressWrapper> result = gc_CVA_StagingWizardController.getAddresses(stageId, siteUse, accId);
                Assert.areEqual(2, result.size());
            }
        }
    }

    @isTest 
    public static void testGetAddresses2() {
        User testUser = [SELECT Id FROM User WHERE Username LIKE 'testUserUS%@fpd.cat.com' LIMIT 1];
        System.runAs(testUser){
            Account testAccount = [SELECT id, Name from Account];
            CVA_EBS_Staging__c stagingRecord = [
                SELECT Id, Name, Serial_Number__c, Quote_Source__c,Install_At_Address_Line_1__c, Install_At_Address_Line_2__c,Install_At_City__c,Install_At_State__c,Install_At_Zip_Postal_Code__c,
                    CVA_EBS_Install_At_Address__c,Install_At_County__c, Install_At_Location_ID__c, CVA_Price__c,
                    Bill_To_Zip_Postal_Code__c, Bill_To_State__c,Bill_To_Location_ID__c, Bill_To_County__c,Bill_To_City__c, 
                    Bill_To_Address_Line_2__c, Bill_To_Address_Line_1__c, Generation__c, Account_Name__c , Opportunity_ID__c, Ship_To_Address_Line_1__c, Ship_To_Address_Line_2__c,Ship_To_City__c,Ship_To_State__c,Ship_To_Zip_Postal_Code__c, CVA_EBS_Ship_To_Address__c,
                    Ship_To_County__c, Ship_To_Location_ID__c, Revenue_Adjustment__c, Revenue_Adjustment_Reason__c  
                FROM  CVA_EBS_Staging__c
            ];
            stagingRecord.CVA_EBS_Bill_To_Address__c = null;
            stagingRecord.CVA_EBS_Ship_To_Address__c = null;
            stagingRecord.CVA_EBS_Install_At_Address__c = null;
            update stagingRecord;
            // Create test data for ebsAddresses
            for(CVA_EBS_Address__c addressRecord : [
                SELECT id, Address_Line_1__c,Address_Line_2__c, City__c, State__c ,Location_ID__c ,
                    Source_Database__c, Site_Use__c, Account__c, Zip_Postal_Code__c  
                FROM CVA_EBS_Address__c
            ]){
                String stageId = stagingRecord.Id;
                String siteUse = addressRecord.Site_Use__c;
                System.debug('Site Use => ' + siteUse);
                String accId = testAccount.id;
                List<gc_CVA_StagingWizardController.StagingAddressWrapper> result = gc_CVA_StagingWizardController.getAddresses(stageId, siteUse, accId);
                Assert.areEqual(2, result.size());
            }
        }
    }

    @isTest
    static void testGetShipToAddress() {
        User testUser = [SELECT Id FROM User WHERE Username LIKE 'testUserUS%@fpd.cat.com' LIMIT 1];
        System.runAs(testUser){
            // Create test Account record with Aftermarket Prospect Account Type
            Account testAccount1 = new Account(
                Name = 'Test Account',
                RecordType = [SELECT Id, Name FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Aftermarket Prospect Account Type' LIMIT 1]
                
            );
            testAccount1.BillingStreet = 'chennai guindy';
            insert testAccount1;

            CVA_EBS_Staging__c stagingRecord1 = new CVA_EBS_Staging__c();
                //stagingRecord1.Name = 'Test Staging Record';
                //stagingRecord.Account_Name__c = testAccount.id;
                insert stagingRecord1;

            Test.startTest();
            gc_CVA_StagingWizardController.StagingAddressWrapper result = gc_CVA_StagingWizardController.getShipToAddress(stagingRecord1, true);
            Test.stopTest();
            
            Assert.isNotNull(result);
        }
    }
    
    @isTest
    public static void testFetchDealer() {
        User testUser = [SELECT Id FROM User WHERE Username LIKE 'testUserUS%@fpd.cat.com' LIMIT 1];
        System.runAs(testUser){
            // Create test Account record with Aftermarket Prospect Account Type
            Account testAccount1 = new Account(
                Name = 'Test Account',
                RecordType = [SELECT Id, Name FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Unison Dealer Account Type' LIMIT 1],
                Source__c ='US_CFSC_OU',
                Dealer_Code_del__c = 'B140',
                Supplier_Number__c = '1234'
            );
            testAccount1.BillingStreet = 'chennai guindy';
            insert testAccount1;
            
            Test.startTest();
            List<gc_CVA_StagingWizardController.DealerSearch> dealers = gc_CVA_StagingWizardController.fetchAccounts('Test');
            Test.stopTest();
            
            Assert.isNotNull(dealers);
        }
    }
    
    @isTest
    public static void testEnteredAddress() {
        
        gc_CVA_StagingWizardController.StagingAddressWrapper wrapper = new gc_CVA_StagingWizardController.StagingAddressWrapper();
        wrapper.id = [SELECT Id FROM Opportunity LIMIT 1].Id;
        wrapper.type = 'Home';
        wrapper.addressLine1 = '123 Main St';
        wrapper.addressLine2 = 'Apt 4B';
        wrapper.city = 'SampleCity';
        wrapper.state = 'CA';
        wrapper.zipPostalCode = '12345';
        wrapper.quoteSource = 'Web';
        wrapper.selected = true;
        wrapper.isEditable = false;
        wrapper.county = 'SampleCounty';
        
        String address = JSON.serialize(wrapper);
        
        Test.startTest();
        String resultShipTo = gc_CVA_StagingWizardController.updateEnteredAddress(address, 'SHIP_TO');
        String resultInstallAt = gc_CVA_StagingWizardController.updateEnteredAddress(address, 'INSTALL_AT');
        String resultBillTo = gc_CVA_StagingWizardController.updateEnteredAddress(address, 'BILL_TO');
        //Test.stopTest();
        
        Assert.isNotNull(resultShipTo);
        Assert.isNotNull(resultInstallAt);
        Assert.isNotNull(resultBillTo);
        
        // Test.startTest();
Opportunity opp = [select id,Bill_To_Applied_To_All_Stagings__c,
        Ship_To_Applied_To_All_Stagings__c,
        Install_At_Applied_To_All_Stagings__c from Opportunity ] ;
          // Create test JSON input
       // String testJson = '{"id":opp.id,"addressLine1":"123 Test St","addressLine2":"Suite 100","city":"Test City","state":"TS","zipPostalCode":"12345","county":"Test County"}';

        // Call the method
        String result1 = gc_CVA_StagingWizardController.updateEnteredAddress(address , 'SHIP_TO');
        //  String testJson = '{"id":"a0123456789ABCDE","addressLine1":"123 Test St","addressLine2":"Suite 100","city":"Test City","state":"TS","zipPostalCode":"12345","county":"Test County"}';

        // Call the method
        String result2 = gc_CVA_StagingWizardController.updateEnteredAddress(address , 'INSTALL_AT');
       //   String testJson = '{"id":"a0123456789ABCDE","addressLine1":"123 Test St","addressLine2":"Suite 100","city":"Test City","state":"TS","zipPostalCode":"12345","county":"Test County"}';

        // Call the method
        String result3 = gc_CVA_StagingWizardController.updateEnteredAddress(address , 'BILL_TO');
       
                Test.stopTest();

    }
    
    
public class MockHttpResponse implements HttpCalloutMock {
    public Integer statusCode;
    public String responseBody;

    public MockHttpResponse(Integer statusCode, String responseBody) {
        this.statusCode = statusCode;
        this.responseBody = responseBody;
    }

    public HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setStatusCode(statusCode);
        res.setBody(responseBody);
        return res;
    }
    
}  
   
     /*@IsTest
    static void testGetHeliosAccessToken() {
        Test.startTest();
        CVA_EBS_Staging__c stagingRecord =[select id from CVA_EBS_Staging__c limit 1];
        try {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"assets":[{"address":"Test Location","lastReportedTime":"2025-05-19","serviceMeterReading":"100","serialNumber":"testSerialNumber"}]}'));
            Boolean result = gc_CVA_StagingWizardController.getHeliosAccessToken('testSerialNumber', stagingRecord.Id+'');
            
        
        // Call the actual method that makes the HTTP request
             
            System.assertEquals(true, true, 'Expected true for valid access token');
        } catch (AuraHandledException e) {
            System.assertEquals('Access denied', e.getMessage(), 'Expected access denied exception');
        }
        
        Test.stopTest();
    }*/
    
    @IsTest
    static void testMakeHeliosCallout() {
        Test.startTest();
            CVA_EBS_Staging__c stagingRecord = [SELECT Id, Name, Serial_Number__c, Quote_Source__c, Install_At_Zip_Postal_Code__c, Install_At_State__c, 
                                           Install_At_City__c, Install_At_Address_Line_2__c, Install_At_Address_Line_1__c, CVA_Price__c,
                                           Bill_To_Zip_Postal_Code__c, Bill_To_State__c,Bill_To_Location_ID__c, Bill_To_County__c,Bill_To_City__c, 
                                           Bill_To_Address_Line_2__c, Bill_To_Address_Line_1__c, Generation__c FROM  CVA_EBS_Staging__c];
                                            Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"assets":[{"address":"Test Location","lastReportedTime":"2025-05-19","serviceMeterReading":"100","serialNumber":"testSerialNumber"}]}'));
        Boolean result = gc_CVA_StagingWizardController.makeHeliosCallout( 'testSerialNumber', stagingRecord.Id+'');
        System.assertEquals(true, result, 'Expected true for successful callout');
        
        Test.stopTest();
    }
    
    @IsTest
    static void testVerifyAddresses() {
        Test.startTest();
        
        Opportunity opp = [select id,Bill_To_Applied_To_All_Stagings__c,
        Ship_To_Applied_To_All_Stagings__c,
        Install_At_Applied_To_All_Stagings__c from Opportunity ] ;
         
        Boolean billToResult = gc_CVA_StagingWizardController.verifyAddresses(opp.Id, ConstantsHandler.BILL_TO);
        System.assertEquals(true, billToResult, 'Expected true for Bill To');
        
        Boolean shipToResult = gc_CVA_StagingWizardController.verifyAddresses(opp.Id, ConstantsHandler.SHIP_TO);
        System.assertEquals(false, shipToResult, 'Expected false for Ship To');
        
        Boolean installAtResult = gc_CVA_StagingWizardController.verifyAddresses(opp.Id, ConstantsHandler.INSTALL_AT);
        System.assertEquals(false, installAtResult, 'Expected true for Install At');
        
        Test.stopTest();
    }
    @isTest
    public static void testGetCountryDetails() {
        Account testAccount = new Account(
            Name = 'Test Account',
            RecordType = [SELECT Id, Name FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Aftermarket Prospect Account Type' LIMIT 1],
            Account_Country__c = 'India'
        );
        
        insert testAccount;
        
        TA_Country__c country = new TA_Country__c(Name='India', Country_Code__c = '123');
        insert country;
        
        CVA_EBS_Staging__c stagingRecord = new CVA_EBS_Staging__c();
        //stagingRecord.Name = 'Test Staging Record';
        stagingRecord.Account_Name__c = testAccount.id;
        insert stagingRecord;
        
        test.startTest();
        List<TA_Country__c> countries = gc_CVA_StagingWizardController.getCountryDetails(stagingRecord.Id);
        test.stopTest();
    }

@isTest
    static void testMakeHeliosCallout_Success() {
        // Mock HTTP response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(200, '{"assets":[{"address":"Test Location","lastReportedTime":"2025-05-19","serviceMeterReading":"100","serialNumber":"12345678"}]}'));
        CVA_EBS_Staging__c stagingRecord = [SELECT Id, Name, Serial_Number__c, Quote_Source__c, Install_At_Zip_Postal_Code__c, Install_At_State__c, 
                                           Install_At_City__c, Install_At_Address_Line_2__c, Install_At_Address_Line_1__c, CVA_Price__c,
                                           Bill_To_Zip_Postal_Code__c, Bill_To_State__c,Bill_To_Location_ID__c, Bill_To_County__c,Bill_To_City__c, 
                                           Bill_To_Address_Line_2__c, Bill_To_Address_Line_1__c, Generation__c FROM  CVA_EBS_Staging__c];
         
        // Call the method
        Id recordId = stagingRecord.Id;
        String stgId = recordId.toString();
        Boolean result = gc_CVA_StagingWizardController.makeHeliosCallout('12345678', stgId);
         
        // Verify response
        //System.assertEquals(true, result, 'Expected successful callout');
    }

    @isTest
    static void testMakeHeliosCallout_Failure() {
        // Mock HTTP response with failure
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(500, '{}'));

        // Call the method
        Boolean result = gc_CVA_StagingWizardController.makeHeliosCallout('12345678', 'testStagingId');

        // Verify response
        System.assertEquals(false, result, 'Expected failed callout');
    }
}