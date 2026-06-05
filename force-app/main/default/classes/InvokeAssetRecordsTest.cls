@isTest
public class InvokeAssetRecordsTest {
     @testSetup
    static void setupTestData(){
       
        
        Profile p = [Select Id from profile where Name ='FPD-Integration User' limit 1];      
        //Create user
        User testUser = new User(
             Username = 'a' + Math.random() + '@emple.com',
            ProfileId = p.Id,
            Alias = 'test1234',
            Email = 'test123@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty',
            CommunityNickname = 'test12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            FederationIdentifier = 'test123User'
        );
        Insert testUser;
    }
  
    static testMethod void testAutomationSendingEMails(){
        Id rtId =[Select Id from recordType where DeveloperName ='Managed'].Id;
        
        Account testAccount = new Account(Name = 'test account', Customer_Classification__c = 'Sole Trader');
        testAccount.source__c = 'US';
        testAccount.Account_Country__c = 'US';
        insert testAccount;
        
        
        Contract_c__c cc = new Contract_c__c();
        cc.SOURCE__c = 'US';
        cc.Contract_Status__c ='BOOKED';
        cc.Product_Name__c ='CFSC.OL.FXD';
        cc.Termination_Date__c = Date.today();
        insert cc;
         
        Asset__c testAsset= new Asset__c();
        testAsset.Name= 'Test1';
        testAsset.RecordTypeId = rtId;
        testAsset.SOURCE__c ='US';
        testAsset.SerialNumber__c ='J3R00595';
        testAsset.Model__c ='938M';
        testAsset.SOURCE__c ='US';
        testAsset.Profit_Center_Code__c = '050';
        testAsset.Contract_Number__c = cc.Id;
        testAsset.Account__c = testAccount.Id;
        testAsset.Longitude__c = '-85.66748';
        testAsset.Latitude__c = '42.82008';
        testAsset.Manufacturer__c = 'Cat';
        insert testAsset;

        User testUser = [Select Id, Portal_Country__c from User where Email =: 'test123@test.com'];
        Map<Id, List<AutomationServiceWrapper.dealerInformation>>  mapResult = new Map<Id, List<AutomationServiceWrapper.dealerInformation>> ();
        System.runas(testUser){
            Test.startTest();
            List<Asset__c> lstAWC =  [Select Id, Manufacturer__c,Longitude__c, Latitude_formula__c, Latitude__c, Profit_Center_Code__c,
                                      Account__c,Account__r.Name, SerialNumber__c, Contract_Term_Date__c, Contract_Number__c,Contract_Number__r.Name, Send_email_check__c from Asset__c
                                      where Id =: testAsset.Id AND Manufacturer__c <> null 
                                      AND Longitude__c <> null AND Latitude__c <> null
                                      order by createdDate desc];
            List<AutomationServiceWrapper.dealerInformation>  lstdealerInfo = new List<AutomationServiceWrapper.dealerInformation> ();
            for(Asset__c ass: lstAWC){                    
                AutomationServiceWrapper.dealerInformation dealer = new AutomationServiceWrapper.dealerInformation();
                dealer.AssetId = ass.Id;
                dealer.dealerLocationId = 10001;
                dealer.dealerLocationName = 'Test 001';
                dealer.dealerName = 'Test 001';
                dealer.profitCenterCode = String.IsNotBlank(ass.Profit_Center_Code__c) ? ass.Profit_Center_Code__c.substring(0,3).Trim(): ''; 
                dealer.SerialNumber = 'Test 001';
                decimal distance = decimal.valueOf(500).setscale(2);
                dealer.distance = string.valueof(distance);
                dealer.Account = testAccount.Name;
                dealer.Model ='Test001';
                dealer.Contract_Term_Date = String.valueOf(Date.today());
                dealer.Contract_Number = cc.Id;
                
                lstdealerInfo.add(dealer); 
                 mapResult.put(ass.Id, lstdealerInfo);
            }
           
             system.debug('@@@@ '+ mapResult.values());
            DataBase.executeBatch(new AutomationSendingEMails(mapResult.values()), 1);
            Test.stopTest();
            Asset__c Ass = [Select Id,Send_email_check__c from Asset__c where Id =: testAsset.Id];
            system.debug(Ass);
            //system.assertEquals(false, ass.Send_email_check__c);
        }
        
    }
   
    static testMethod void testInvokeAssetRecords(){
        Id rtId =[Select Id from recordType where DeveloperName ='Managed'].Id;
        
        Account testAccount = new Account(Name = 'test account', Customer_Classification__c = 'Sole Trader');
        testAccount.source__c = 'US';
        testAccount.Account_Country__c = 'US';
        insert testAccount;
        
        
        Contract_c__c cc = new Contract_c__c();
        cc.SOURCE__c = 'US';
        cc.Contract_Status__c ='BOOKED';
        cc.Product_Name__c ='CFSC.OL.FXD';
        cc.Termination_Date__c = Date.today();
        insert cc;
         
        Asset__c testAsset= new Asset__c();
        testAsset.Name= 'Test1';
        testAsset.RecordTypeId = rtId;
        testAsset.SOURCE__c ='US';
        testAsset.SerialNumber__c ='J3R00595';
        testAsset.Model__c ='938M';
        testAsset.SOURCE__c ='US';
        testAsset.Profit_Center_Code__c = '050';
        testAsset.Contract_Number__c = cc.Id;
        testAsset.Account__c = testAccount.Id;
        testAsset.Longitude__c = '-85.66748';
        testAsset.Latitude__c = '42.82008';
        testAsset.Manufacturer__c = 'Cat';
        insert testAsset;

        User testUser = [Select Id, Portal_Country__c from User where Email =: 'test123@test.com'];
        Map<Id, List<AutomationServiceWrapper.dealerInformation>>  mapResult = new Map<Id, List<AutomationServiceWrapper.dealerInformation>> ();
        System.runas(testUser){
            Test.startTest();
            set<Id> assetIds = new set<Id>();
            assetIds.add(testAsset.Id);
            Test.setMock(HttpCalloutMock.class, new Invoke_DealerLocatorAPIMockHttp(Invoke_DealerLocatorAPIMockHttp.SUCCESS_RESPONSE1));
            DataBase.executeBatch(new InvokeAssetRecords(assetIds), 100);
            Test.stopTest();
             Asset__c Ass = [Select Id,Send_email_check__c from Asset__c where Id =: testAsset.Id];
            //system.assertEquals(false, ass.Send_email_check__c);
        }
    }
    
    static testMethod void testInvokeAssetRepair(){
        Id rtId =[Select Id from recordType where DeveloperName ='Managed'].Id;
        
        Account testAccount = new Account(Name = 'test account', Customer_Classification__c = 'Sole Trader');
        testAccount.source__c = 'US';
        testAccount.Account_Country__c = 'US';
        insert testAccount;
        
        
        Contract_c__c cc = new Contract_c__c();
        cc.SOURCE__c = 'US';
        cc.Contract_Status__c ='BOOKED';
        cc.Product_Name__c ='CFSC.OL.FXD';
        cc.Termination_Date__c = Date.today();
        insert cc;
         
        Asset__c testAsset= new Asset__c();
        testAsset.Name= 'Test1';
        testAsset.RecordTypeId = rtId;
        testAsset.SOURCE__c ='US';
        testAsset.SerialNumber__c ='J3R00595';
        testAsset.Model__c ='938M';
        testAsset.SOURCE__c ='US';
        testAsset.Profit_Center_Code__c = '050';
        testAsset.Contract_Number__c = cc.Id;
        testAsset.Account__c = testAccount.Id;
        testAsset.Longitude__c = '-122.711256';
        testAsset.Latitude__c = '38.3809293';
        testAsset.Manufacturer__c = 'Cat';
        insert testAsset;

        User testUser = [Select Id, Portal_Country__c from User where Email =: 'test123@test.com'];
        Map<Id, List<AutomationServiceWrapper.dealerInformation>>  mapResult = new Map<Id, List<AutomationServiceWrapper.dealerInformation>> ();
        System.runas(testUser){
            Test.startTest();
            set<Id> assetIds = new set<Id>();
            assetIds.add(testAsset.Id);
            Test.setMock(HttpCalloutMock.class, new Invoke_DealerLocatorAPIMockHttp(Invoke_DealerLocatorAPIMockHttp.SUCCESS_RESPONSE4));
            DataBase.executeBatch(new InvokeAssetRecords(assetIds), 100);
            Test.stopTest();
             Asset__c Ass = [Select Id,Send_email_check__c from Asset__c where Id =: testAsset.Id];
            system.assertEquals(false, ass.Send_email_check__c);
        }
    }
    
  
   
    public class Request {
        
        public List<Asset__c> varAssets;
    }
   
}