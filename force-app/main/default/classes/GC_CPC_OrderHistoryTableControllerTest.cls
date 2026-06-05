@isTest
public with sharing class GC_CPC_OrderHistoryTableControllerTest {
    @isTest
    public static void getMasterOrdersTest() {
       User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'OEBS Standard Users' AND isActive = True AND Portal_Country__c = 'US' AND Id IN (
                SELECT AssigneeId 
                    FROM PermissionSetAssignment 
                        WHERE PermissionSet.Name = 'Cat_PrePaid_Credit_Master'
                        ) LIMIT 1];
          System.RunAs(oebsUser){
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
         String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;      
            List<Account> lstTstPrograms = new List<Account>();
            for (Integer i = 0; i < 1; i++) {
                Account tstPrgm = new Account();
                tstPrgm.RecordTypeId = commAccountRecId;
                tstPrgm.Name = 'Test Account ' + i;
                tstPrgm.AccountNumber = '54778244' + i;
                tstPrgm.Product_Type_TSYS__c = prodType;
                lstTstPrograms.add(tstPrgm);            
            }
            insert lstTstPrograms;
    
            String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
        
        	RecordType recordType = [SELECT Id FROM RecordType WHERE DeveloperName = :programType AND SObjectType = 'Account' LIMIT 1];
        
            List<Account> availablePrograms = [Select ID, Name from Account where RecordTypeId = :recordType.Id LIMIT 1]; // recordtype.developername=:programType
    
        String masterRecordTypeId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Order'][0].Id;
        List<cpc_Order_Temp__c>  masterOrders = new List<cpc_Order_Temp__c>();
        for (Integer i = 0; i < 4; i++) {
            cpc_Order_Temp__c orderRecord = new cpc_Order_Temp__c();
                orderRecord.RecordTypeId = masterRecordTypeId;
                orderRecord.Name = 'Test' + i;
                orderRecord.Program__c = availablePrograms[0].id;
                orderRecord.Total_Amount_Issued__c = 100;
                orderRecord.AmountIssued__c = 100;
                orderRecord.Company_Name__c = 'google';
                orderRecord.Expiration_Date__c = System.now().date().addDays(30);
                orderRecord.Country__c = 'US';
                orderRecord.SubmittedDate__c = System.now();
            masterOrders.add(orderRecord);
        }
        CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = UserInfo.getUserId(),
            Program__c = lstTstPrograms[0].Id
        );
        
        insert programAccessRecord; 

        insert masterOrders;
        List<cpc_Order_Temp__c> returnOrders = new List<cpc_Order_Temp__c>();
        Test.startTest();
        returnOrders=GC_CPC_OrderHistoryTableController.getHistoryOrdersInfo();
        Test.stopTest();
        //System.assertEquals(true, returnOrders.isEmpty());      
        }
        
    }
    
     @isTest
     public static void isUserFromIntCountryTest() {        
        List<GC_CPC_Countries_Config__mdt> userCountryRecords = [SELECT Id, DeveloperName, Source__c, Is_International__c 
                                                          FROM GC_CPC_Countries_Config__mdt
                                                          WITH USER_MODE];
        Test.startTest();
        GC_CPC_OrderHistoryTableController.isUserFromIntCountry();   
        Test.stopTest();
    }
    
    @isTest
    public static void getMasterOrdersTestIntl() {
        //OEBS Standard User     
        User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'OEBS Standard Users' AND isActive = True AND Portal_Country__c = 'MX' AND Id IN (
                SELECT AssigneeId 
                    FROM PermissionSetAssignment 
                        WHERE PermissionSet.Name = 'Cat_PrePaid_Credit_Master'
                        ) LIMIT 1];
        
        System.RunAs(oebsUser){
        //Insert Cat Credit Program record
        CPC_Prepaid_Program__c program = new CPC_Prepaid_Program__c(
            Name = 'Test Program MX',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            //Distribution_Expense_Code_Fees__c = 'Test',
            Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            Distribution_Expense_Code__c= 'AZ',
            Allow_Cat_Credits_Upload__c = true
            
           
        );
        insert program;
        
        String masterRecordTypeId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Order'][0].Id;
        List<cpc_Order_Temp__c>  masterOrders = new List<cpc_Order_Temp__c>();
        for (Integer i = 0; i < 4; i++) {
            cpc_Order_Temp__c orderRecord = new cpc_Order_Temp__c();
                orderRecord.RecordTypeId = masterRecordTypeId;
                orderRecord.Name = 'Test' + i;
                orderRecord.Cat_Credit_Program_ID__c = Program.id;
                orderRecord.Total_Amount_Issued__c = 100;
                orderRecord.AmountIssued__c = 100;
                orderRecord.Company_Name__c = 'google';
                orderRecord.Expiration_Date__c = System.now().date().addDays(30);
                orderRecord.Country__c = 'MX';
                orderRecord.SubmittedDate__c = System.now();
            masterOrders.add(orderRecord);
        }
        insert masterOrders;
        
        List<cpc_Order_Temp__c> returnOrders = new List<cpc_Order_Temp__c>();
        Test.startTest();
        returnOrders = GC_CPC_OrderHistoryTableController.getHistoryOrdersInfo();
        Test.stopTest();
        }
    }
    /*
    @isTest
    public static void getMasterOrdersTestIntlNoCountry() {
        //OEBS Standard User     
        User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'System Administrator' AND isActive = True AND  Portal_Country__c = ''   AND Id IN (
                SELECT AssigneeId 
                    FROM PermissionSetAssignment 
                        WHERE PermissionSet.Name = 'Cat_PrePaid_Credit_Master'
                        ) LIMIT 1];
        
        System.RunAs(oebsUser){
        //Insert Cat Credit Program record
        CPC_Prepaid_Program__c program = new CPC_Prepaid_Program__c(
            Name = 'Test Program MX',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            //Distribution_Expense_Code_Fees__c = 'Test',
            Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            Distribution_Expense_Code__c= 'AZ'
           
        );
        insert program;
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;      
            List<Account> lstTstPrograms = new List<Account>();
            for (Integer i = 0; i < 1; i++) {
                Account tstPrgm = new Account();
                tstPrgm.RecordTypeId = commAccountRecId;
                tstPrgm.Name = 'Test Account ' + i;
                tstPrgm.AccountNumber = '54778244' + i;
                tstPrgm.Product_Type_TSYS__c = prodType;
                lstTstPrograms.add(tstPrgm);            
            }
        insert lstTstPrograms;    
        
        String masterRecordTypeId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Order'][0].Id;
        List<cpc_Order_Temp__c>  masterOrders = new List<cpc_Order_Temp__c>();
        for (Integer i = 0; i < 4; i++) {
            cpc_Order_Temp__c orderRecord = new cpc_Order_Temp__c();
                orderRecord.RecordTypeId = masterRecordTypeId;
                orderRecord.Name = 'Test' + i;
                orderRecord.Cat_Credit_Program_ID__c = Program.id;
                orderRecord.Total_Amount_Issued__c = 100;
                orderRecord.AmountIssued__c = 100;
                orderRecord.Company_Name__c = 'google';
                orderRecord.Expiration_Date__c = System.now().date().addDays(30);
                orderRecord.Country__c = 'MX';
                orderRecord.SubmittedDate__c = System.now();
                orderRecord.Program__c =lstTstPrograms[0].Id;
            
            masterOrders.add(orderRecord);
        }
        insert masterOrders;
        
        List<cpc_Order_Temp__c> returnOrders = new List<cpc_Order_Temp__c>();
        Test.startTest();
        returnOrders = GC_CPC_OrderHistoryTableController.getHistoryOrdersInfo();
        Test.stopTest();
        }
    }*/
}