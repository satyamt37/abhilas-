@isTest
    public with sharing class GC_CPC_NewOrderTableControllerTest {
            //Update
        @isTest
        public static void getTestData() {
            String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
            List<Account> lstTstPrograms = new List<Account>();
            for (Integer i = 0; i < 1; i++) {
                Account tstPrgm = new Account();
                tstPrgm.RecordTypeId = commAccountRecId;
                tstPrgm.Name = 'Test Account ' + i;
                tstPrgm.AccountNumber = '54778244' + i;
                lstTstPrograms.add(tstPrgm);            
            }
            insert lstTstPrograms;
    
            String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
            List<Account> availablePrograms = [Select ID, Name from Account where recordtype.developername=:programType LIMIT 1];
            String dealerRecordType = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Dealer'][0].Id;
            List<cpc_Order_Temp__c> orders = new List<cpc_Order_Temp__c>();
            for (Integer i = 0; i < 4; i++) {
                cpc_Order_Temp__c tstOrder = new cpc_Order_Temp__c();
                tstOrder.RecordTypeId = dealerRecordType;
                tstOrder.Program__c = availablePrograms[0].Id;
                tstOrder.Company_Name__c = 'Test Account ' + i;
                tstOrder.First_Name__c = 'Dan' + i;
                tstOrder.Last_Name__c = 'Test' + i;
                tstOrder.Email__c = 'TestAccount@gmail.com';
                tstOrder.AmountIssued__c = i;
                tstOrder.Effective_Start_Date__c = date.today();
                tstOrder.Expiration_Date__c = date.today();
                tstOrder.Selected_Language__c = 'en_US';
                tstOrder.Country__c = 'US';
                tstOrder.Order_Status__c = 'New';
                tstOrder.Business_Entity__c = 'BE-1234';
                orders.add(tstOrder);            
            }
            insert orders;
    
            Integer prgmLstSize = 0;
            String tokenData = '{"program":"' + availablePrograms[0].Id + '"}'; 
            String resString = prepareEncodedData(tokenData);
            Test.startTest();
            List<GC_CPC_NewOrderTableController.wrapNewOrder> prgmList = GC_CPC_NewOrderTableController.getOrders(resString);
            prgmLstSize = prgmList.size();
            Test.stopTest();
    
            System.assertEquals(orders.size(), prgmLstSize);
        }
    
        @isTest
        public static void getTestExportData() {
            String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
            List<Account> lstTstPrograms = new List<Account>();
            for (Integer i = 0; i < 1; i++) {
                Account tstPrgm = new Account();
                tstPrgm.RecordTypeId = commAccountRecId;
                tstPrgm.Name = 'Test Account ' + i;
                tstPrgm.AccountNumber = '54778244' + i;
                lstTstPrograms.add(tstPrgm);            
            }
            insert lstTstPrograms;
    
            String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
            List<Account> availablePrograms = [Select ID, Name from Account where recordtype.developername=:programType LIMIT 1];
            String dealerRecordType = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Dealer'][0].Id;
            List<cpc_Order_Temp__c> orders = new List<cpc_Order_Temp__c>();
            for (Integer i = 0; i < 4; i++) {
                cpc_Order_Temp__c tstOrder = new cpc_Order_Temp__c();
                tstOrder.RecordTypeId = dealerRecordType;
                tstOrder.Program__c = availablePrograms[0].Id;
                tstOrder.Company_Name__c = 'Test Account ' + i;
                tstOrder.First_Name__c = 'Dan' + i;
                tstOrder.Last_Name__c = 'Test' + i;
                tstOrder.Email__c = 'TestAccount@gmail.com';
                tstOrder.AmountIssued__c = i;
                tstOrder.Effective_Start_Date__c = date.today();
                tstOrder.Expiration_Date__c = date.today();
                tstOrder.Selected_Language__c = 'en_US';
                tstOrder.Country__c = 'US';
                tstOrder.Order_Status__c = 'New';
                tstOrder.Business_Entity__c = 'BE-1234';
                orders.add(tstOrder);            
            }
            insert orders;
    
            Integer prgmLstSize = 0;
            Test.startTest();
            List<GC_CPC_NewOrderTableController.wrapNewOrder> prgmList = GC_CPC_NewOrderTableController.getOrdersExport(availablePrograms[0].Id);
            prgmLstSize = prgmList.size();
            Test.stopTest();
    
            System.assertEquals(orders.size(), prgmLstSize);
        }

        @isTest
        public static void deleteTestData() {
            String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
            System.debug('RESULTING RECORD TYPE ID = ' + commAccountRecId);
            List<Account> lstTstPrograms = new List<Account>();
            for (Integer i = 0; i < 1; i++) {
                Account tstPrgm = new Account();
                tstPrgm.RecordTypeId = commAccountRecId;
                tstPrgm.Name = 'Test Account ' + i;
                tstPrgm.AccountNumber = '54778244' + i;
                lstTstPrograms.add(tstPrgm);            
            }
            insert lstTstPrograms;
    
            String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
            List<Account> availablePrograms = [Select ID, Name from Account where recordtype.developername=:programType LIMIT 1];
    
            List<cpc_Order_Temp__c> orders = new List<cpc_Order_Temp__c>();
            for (Integer i = 0; i < 4; i++) {
                cpc_Order_Temp__c tstOrder = new cpc_Order_Temp__c();
                tstOrder.Program__c = availablePrograms[0].Id;
                tstOrder.Company_Name__c = 'Test Account ' + i;
                tstOrder.First_Name__c = 'Dan' + i;
                tstOrder.Last_Name__c = 'Test' + i;
                tstOrder.Email__c = 'TestAccount@gmail.com';
                tstOrder.AmountIssued__c = i;
                tstOrder.Effective_Start_Date__c = date.today();
                tstOrder.Expiration_Date__c = date.today();
                tstOrder.Selected_Language__c = 'en_US';
                tstOrder.Country__c = 'US';
                tstOrder.Business_Entity__c = 'BE-1234';
                orders.add(tstOrder);            
            }
            try{
                insert orders;
            }
            catch(Exception e){
                System.debug('Exception during Insert');
            }
    
            Integer prgmLstSize = 0;

            List<String> orderIdLst = new List<String>();
            String ordId = '';
            for (cpc_Order_Temp__c o : orders) {
                ordId = o.Id;
                orderIdLst.add(ordId);
            }
            //String tokenData = '{"orderList":"' + JSON.serialize(orderIdLst) + '"}'; 
            Map<String,Object> dataMap = new Map<String,Object>();
            dataMap.put('orderList',orderIdLst);
            String resString = prepareEncodedData(JSON.serialize(dataMap));
            Test.startTest();
            GC_CPC_NewOrderTableController.deleteSelectedOrders(resString);
            Test.stopTest();
        }

        @isTest
        public static void testCertificateUpdateMasterOrder() {
            
            String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
            String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = :programType][0].Id;
            List<Account> lstTstPrograms = new List<Account>();
            for (Integer i = 0; i < 1; i++) {
                Account tstPrgm = new Account();
                tstPrgm.RecordTypeId = commAccountRecId;
                tstPrgm.Name = 'Test Account ' + i;
                tstPrgm.AccountNumber = '54778244' + i;
                tstPrgm.SOURCE__c = 'TSYS_US';
                lstTstPrograms.add(tstPrgm);            
            }
            insert lstTstPrograms;
    
           // String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
            List<Account> availablePrograms = [Select ID, Name from Account where recordtype.developername=:programType AND Source__c <> null LIMIT 1];
            String dealerRecordType = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Dealer'][0].Id;    
            List<cpc_Order_Temp__c> orders = new List<cpc_Order_Temp__c>();
            for (Integer i = 0; i < 4; i++) {
                cpc_Order_Temp__c tstOrder = new cpc_Order_Temp__c();
                tstOrder.RecordTypeId = dealerRecordType;
                tstOrder.Program__c = availablePrograms[0].Id;
                tstOrder.Company_Name__c = 'Test Account ' + i;
                tstOrder.First_Name__c = 'Dan' + i;
                tstOrder.Last_Name__c = 'Test' + i;
                tstOrder.Email__c = 'TestAccount@gmail.com';
                tstOrder.AmountIssued__c = 50.0;
                tstOrder.Effective_Start_Date__c = date.today();
                tstOrder.Expiration_Date__c = date.today();
                tstOrder.Selected_Language__c = 'en_US';
                tstOrder.Country__c = 'US';
                tstOrder.Order_Status__c = 'New';
                tstOrder.Business_Entity__c = 'BE-1234';
                orders.add(tstOrder);            
            }
            insert orders;
    
            Integer prgmLstSize = 0;
            String tokenData = '{"program":"' + availablePrograms[0].Id + '"}'; 
            String resString = prepareEncodedData(tokenData);
            Test.startTest();
            GC_CPC_NewOrderTableController.updateAllOrders(resString);
            Test.stopTest();
        }
        @isTest
        public static void testCertificateUpdateMasterOrderBatch() {
            String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
            List<Account> lstTstPrograms = new List<Account>();
            for (Integer i = 0; i < 1; i++) {
                Account tstPrgm = new Account();
                tstPrgm.RecordTypeId = commAccountRecId;
                tstPrgm.Name = 'Test Account ' + i;
                tstPrgm.AccountNumber = '54778244' + i;
                lstTstPrograms.add(tstPrgm);            
            }
            insert lstTstPrograms;
    
            String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
            List<Account> availablePrograms = [Select ID, Name from Account where recordtype.developername=:programType LIMIT 1];
            String dealerRecordType = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Dealer'][0].Id;    
            List<cpc_Order_Temp__c> orders = new List<cpc_Order_Temp__c>();
            for (Integer i = 0; i < 4; i++) {
                cpc_Order_Temp__c tstOrder = new cpc_Order_Temp__c();
                tstOrder.RecordTypeId = dealerRecordType;
                tstOrder.Program__c = availablePrograms[0].Id;
                tstOrder.Company_Name__c = 'Test Account ' + i;
                tstOrder.First_Name__c = 'Dan' + i;
                tstOrder.Last_Name__c = 'Test' + i;
                tstOrder.Email__c = 'TestAccount@gmail.com';
                tstOrder.AmountIssued__c = 50.0;
                tstOrder.Effective_Start_Date__c = date.today();
                tstOrder.Expiration_Date__c = date.today();
                tstOrder.Selected_Language__c = 'en_US';
                tstOrder.Country__c = 'US';
                tstOrder.Business_Entity__c = 'BE-1234';
                tstOrder.Order_Status__c = 'Submitted';
                orders.add(tstOrder);            
            }
            insert orders;
    
            Integer prgmLstSize = 0;
            set<id> setOrdId = new set<Id>();
            setOrdId.add(orders[0].Id);
            Test.startTest();
           	Database.executeBatch(new gc_CPC_OrderBridgerCallBatch(setOrdId),1);
            Test.stopTest();
        }
        
        static String prepareEncodedData(String tokenData) {
            Blob jsonBlob = Blob.valueOf(tokenData);
            String rawDataForToken = EncodingUtil.base64Encode(jsonBlob);
            return MCF_EncryptionUtility.getsignedEncryption(rawDataForToken);
        }
    }