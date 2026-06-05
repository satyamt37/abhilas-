public with sharing class GC_CPC_NewOrderTableController {
            //Query may need additional filters based upon Program visibility work being completed. Currently, with sharing should limit program records returned for current user
            //Update
            static Boolean  IS_USER_INTERNATIONAL_USER =false;
            static Boolean  IS_USER_CHECK =false;

            @AuraEnabled
            public static List<wrapNewOrder> getOrders(String token) {
                Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
                String program = String.valueOf(paramMap.get('program'));   
                List<cpc_Order_Temp__c> orders = new List<cpc_Order_Temp__c>();
                List<wrapNewOrder> ordersToReturn = new List<wrapNewOrder>();
                String userId = UserInfo.getUserId();

                // Check if the program is null or empty
                if (String.isBlank(program)) {
                    return ordersToReturn; // Return empty list if program is null
                }

                User userCountry = [SELECT Id, Portal_Country__c, Country__c FROM User WHERE Id =: userId WITH USER_MODE LIMIT 1];
                IS_USER_INTERNATIONAL_USER = isUserFromIntCountry();
                
                if(!IS_USER_INTERNATIONAL_USER){
                    orders = [
                        SELECT Id, Name, Company_Name__c, First_Name__c, Last_Name__c, Email__c, Phone_Number__c, Mobile_Country_Code__c, 
                        AmountIssued__c, Dealer_Responsibility__c, CAT_Responsibility__c, Expiration_Date__c, Dealer__c, Dealer_Code__c, Branch__c, Dealer_Sales_Rep__c, Model__c, Serial_Number__c,
                        Product_Group__c, Reference__c, PhoneNumber2__c, StreetAddress__c, City__c, State_Province__c, Zip_Postal_Code__c, Country__c, 
                        CurrencyIsoCode, Selected_Language__c,Primary_Language__c,Dealer__r.Name, Dealer_Name_Formula__c, Dealer_Formula_ID__c,
                        Split_Party_1_Issued_Amts__c,Split_Party_2_Issued_Amts__c,
                        Dealer_Eligible_Invoice_Date__c, 
                        Dealer_Eligible_Invoice_Number__c,
                        RR_CCID__c
                        FROM cpc_Order_Temp__c
                        WHERE program__c=:program AND Order_Status__c = 'New'
                        WITH USER_MODE
                        ORDER BY lastmodifieddate DESC
                    ];
                }
                else{
                    orders = [
                        SELECT Id, Name, Company_Name__c, First_Name__c, Last_Name__c, Email__c, Phone_Number__c, Mobile_Country_Code__c, 
                        AmountIssued__c, Dealer_Responsibility__c, CAT_Responsibility__c, Expiration_Date__c, Dealer__c, Dealer_Code__c, Branch__c, Dealer_Sales_Rep__c, Model__c, Serial_Number__c,
                        Product_Group__c, Reference__c, PhoneNumber2__c, StreetAddress__c, City__c, State_Province__c, Zip_Postal_Code__c, Country__c, 
                        CurrencyIsoCode, Selected_Language__c,Primary_Language__c,Dealer__r.Name, Dealer_Name_Formula__c, Dealer_Formula_ID__c,
                        Split_Party_1_Issued_Amts__c,Split_Party_2_Issued_Amts__c,
                        Dealer_Eligible_Invoice_Date__c,
                        Dealer_Eligible_Invoice_Number__c,
                        RR_CCID__c, Business_Entity__c
                        FROM cpc_Order_Temp__c
                        WHERE Cat_Credit_Program_ID__c=:program AND Order_Status__c = 'New'
                        WITH USER_MODE
                        ORDER BY lastmodifieddate DESC
                    ];
                }
                
               
                Map<String, String> currencyMapping = new Map<String, String>();
                List<GC_CPC_CurrencyMapping__mdt> currencyMappingMdtRecords = [SELECT Id, Label, Currency__c FROM GC_CPC_CurrencyMapping__mdt WITH USER_MODE];

                for(GC_CPC_CurrencyMapping__mdt mdtRecord : currencyMappingMdtRecords){
                    currencyMapping.put(mdtRecord.Label, mdtRecord.Currency__c);
                }

                for(cpc_Order_Temp__c orderRecord : orders){
                    wrapNewOrder order = new wrapNewOrder(orderRecord, currencyMapping, userCountry);
                    ordersToReturn.add(order);
                }
                
                return ordersToReturn;
            }

           @AuraEnabled (cacheable = true)
            public static List<wrapNewOrder> getOrdersExport(String program) {
                List<cpc_Order_Temp__c> orders = new List<cpc_Order_Temp__c>();
                List<wrapNewOrder> ordersToReturn = new List<wrapNewOrder>();
                String userId = UserInfo.getUserId();
                
                User userCountry = [SELECT Id, Portal_Country__c, Country__c FROM User WHERE Id =: userId WITH USER_MODE LIMIT 1];
                IS_USER_INTERNATIONAL_USER  = isUserFromIntCountry();
                
                if(!IS_USER_INTERNATIONAL_USER){
                    orders = [
                        SELECT Id, Name, Company_Name__c, First_Name__c, Last_Name__c, Email__c, Phone_Number__c, Mobile_Country_Code__c, 
                        AmountIssued__c, Expiration_Date__c, Dealer__c, Dealer_Code__c, Branch__c, Dealer_Sales_Rep__c, Dealer_Responsibility__c, CAT_Responsibility__c, Model__c, Serial_Number__c,
                        Product_Group__c, Reference__c, PhoneNumber2__c, StreetAddress__c, City__c, State_Province__c, Zip_Postal_Code__c, Country__c, 
                        CurrencyIsoCode, Selected_Language__c,Primary_Language__c,Dealer__r.Name, Dealer_Name_Formula__c, Dealer_Formula_ID__c,
                        Split_Party_1_Issued_Amts__c,Split_Party_2_Issued_Amts__c,
                        Dealer_Eligible_Invoice_Date__c,
                        Dealer_Eligible_Invoice_Number__c,
                        RR_CCID__c
                        FROM cpc_Order_Temp__c
                        WHERE program__c=:program AND Order_Status__c = 'New'
                        WITH USER_MODE
                        ORDER BY lastmodifieddate DESC
                    ];
                }
                else{
                    orders = [
                        SELECT Id, Name, Company_Name__c, First_Name__c, Last_Name__c, Email__c, Phone_Number__c, Mobile_Country_Code__c, 
                        AmountIssued__c, Dealer_Responsibility__c, CAT_Responsibility__c, Expiration_Date__c, Dealer__c, Dealer_Code__c, Branch__c, Dealer_Sales_Rep__c, Model__c, Serial_Number__c,
                        Product_Group__c, Reference__c, PhoneNumber2__c, StreetAddress__c, City__c, State_Province__c, Zip_Postal_Code__c, Country__c, 
                        CurrencyIsoCode, Selected_Language__c,Primary_Language__c,Dealer__r.Name, Dealer_Name_Formula__c, Dealer_Formula_ID__c,
                        Split_Party_1_Issued_Amts__c,Split_Party_2_Issued_Amts__c,
                        Dealer_Eligible_Invoice_Date__c,
                        Dealer_Eligible_Invoice_Number__c,
                        RR_CCID__c, Business_Entity__c
                        FROM cpc_Order_Temp__c
                        WHERE Cat_Credit_Program_ID__c=:program AND Order_Status__c = 'New'
                        WITH USER_MODE
                        ORDER BY lastmodifieddate DESC
                    ];
                }
               
                Map<String, String> currencyMapping = new Map<String, String>();
                List<GC_CPC_CurrencyMapping__mdt> currencyMappingMdtRecords = [SELECT Id, Label, Currency__c FROM GC_CPC_CurrencyMapping__mdt WITH USER_MODE];

                for(GC_CPC_CurrencyMapping__mdt mdtRecord : currencyMappingMdtRecords){
                    currencyMapping.put(mdtRecord.Label, mdtRecord.Currency__c);
                }
                
                for(cpc_Order_Temp__c orderRecord : orders){
                    wrapNewOrder order = new wrapNewOrder(orderRecord, currencyMapping, userCountry);
                    ordersToReturn.add(order);
                }
                
                return ordersToReturn;
            }
            
            @AuraEnabled
            public static void deleteSelectedOrders(String token) {
                Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
                //List<String> orderList = (List<string>) paramMap.get('orderList');
                List<String> orderList = (List<String>)JSON.deserialize(JSON.serialize(paramMap.get('orderList')),List<String>.Class);


                List<cpc_Order_Temp__c> deleteLst = [SELECT Id FROM cpc_Order_Temp__c WHERE Id IN : orderList WITH USER_MODE];
                
                if(!deleteLst.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isDeletable()){
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, deleteLst);
                    delete AS USER securityDecision.getRecords();
                }
            }
            
            @AuraEnabled
            public static void updateAllOrders(String token) {
                Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
                String program = String.valueOf(paramMap.get('program'));
                set<id> setOrdId = new set<Id>();
                try{
                    List<cpc_Order_Temp__c> updateLst  = new List<cpc_Order_Temp__c>() ;
                   
                    IS_USER_INTERNATIONAL_USER = isUserFromIntCountry();
                    if(IS_USER_INTERNATIONAL_USER){
                        updateLst = [SELECT Id, Cat_Credit_Program_ID__c, Order_Status__c, AmountIssued__c, Country__c, Name, Company_Name__c 
                                        FROM cpc_Order_Temp__c WHERE Cat_Credit_Program_ID__c =: program AND Order_Status__c = 'New' WITH USER_MODE];
                    
                    }else{
                        updateLst = [SELECT Id, Program__c, Order_Status__c, AmountIssued__c, Country__c, Name, Company_Name__c 
                                     FROM cpc_Order_Temp__c WHERE Program__c =: program AND Order_Status__c = 'New' WITH USER_MODE];
                    
                    }
                    for (cpc_Order_Temp__c o : updateLst) {
                        o.Order_Status__c = 'Submitted';
                        o.SubmittedDate__c = System.now();
                        setOrdId.add(o.Id);
                    }
                   // update updateLst;
                   List<cpc_Order_Temp__c> updatedCerts = createMasterOrder(updateLst);
                    if(!updatedCerts.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isUpdateable()){
                        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, updatedCerts);
                        update AS USER securityDecision.getRecords();                        
                    }
                    GC_CPC_Parameter__mdt ordMDT = [select Id,DoBridgerCheck__c,BridgerBatchSize__c from GC_CPC_Parameter__mdt WITH USER_MODE limit 1 ];
                    if(ordMDT.DoBridgerCheck__c){
                        Id jobId = Database.executeBatch(new gc_CPC_OrderBridgerCallBatch(
                            setOrdId),Integer.valueOf(ordMDT.BridgerBatchSize__c));
                    }
                    

                } catch(Exception e){
                    throw new AuraHandledException(e.getMessage());
                }
            }

            @AuraEnabled
            public static List<cpc_Order_Temp__c> createMasterOrder(List<cpc_Order_Temp__c> lstSubmittedOrders) {

                try{
                    String masterRecordTypeName = [SELECT MasterLabel, DeveloperName FROM gc_CPC_OrderRecordType__mdt WHERE MasterLabel = 'Master Order' WITH USER_MODE LIMIT 1][0].DeveloperName;
                    String masterRecordTypeId = [SELECT Id, DeveloperName FROM RecordType WHERE SobjectType = 'cpc_Order_Temp__c' AND DeveloperName =: masterRecordTypeName][0].Id;
                    Double tempTotalAmount = 0.0;
                    IS_USER_INTERNATIONAL_USER = isUserFromIntCountry();
                    for (cpc_Order_Temp__c submitOrder : lstSubmittedOrders) {
                        tempTotalAmount = submitOrder.AmountIssued__c + tempTotalAmount;
                    }
                    cpc_Order_Temp__c newMasterOrder = new cpc_Order_Temp__c();
                    newMasterOrder.RecordTypeId = masterRecordTypeId;
                    newMasterOrder.Name = lstSubmittedOrders[0].Name;
                    if(IS_USER_INTERNATIONAL_USER){
                        newMasterOrder.Cat_Credit_Program_ID__c = lstSubmittedOrders[0].Cat_Credit_Program_ID__c;
                    }
                    else{
                        newMasterOrder.Program__c = lstSubmittedOrders[0].Program__c;
                    }
                    newMasterOrder.Total_Amount_Issued__c = tempTotalAmount;
                    newMasterOrder.AmountIssued__c = tempTotalAmount;
                    newMasterOrder.Company_Name__c = lstSubmittedOrders[0].Company_Name__c;
                    newMasterOrder.Expiration_Date__c = System.now().date().addDays(30);
                    newMasterOrder.Country__c = lstSubmittedOrders[0].Country__c;
                    newMasterOrder.SubmittedDate__c = System.now();
                    try{
                        if(Schema.SObjectType.cpc_Order_Temp__c.isCreateable()){
                            List<cpc_Order_Temp__c> securityMasterOrderList = new List<cpc_Order_Temp__c>();
                            securityMasterOrderList.add(newMasterOrder);
                            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, securityMasterOrderList);
                            insert AS USER securityDecision.getRecords();
                            securityMasterOrderList = securityDecision.getRecords(); //Reapply the ID to the List
                            newMasterOrder = securityMasterOrderList[0];
                        }
                    }catch (Exception e) {
                           throw new AuraHandledException(e.getMessage());
                    }
                    for (cpc_Order_Temp__c submittedOrder : lstSubmittedOrders) {
                        submittedOrder.Master_Order__c = newMasterOrder.Id;
                    }
                    try{
                        if(Schema.SObjectType.cpc_Order_Temp__c.isUpdateable()){
                            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, lstSubmittedOrders);
                            update AS USER securityDecision.getRecords();
                        }
                    }catch (Exception e) {
                    	throw new AuraHandledException(e.getMessage());
                    }
                    try{
                        sendInitialApprovalMail(newMasterOrder.Id);
                    }catch (Exception e) {
                    	throw new AuraHandledException(e.getMessage());
                    }
                    return lstSubmittedOrders;
                }catch (Exception e) {
                    throw new AuraHandledException(e.getMessage());
                }
            }

            private static void sendInitialApprovalMail(String masterOrderId) {
                
                Messaging.SingleEmailMessage initialApprovalMail = new Messaging.SingleEmailMessage();
                
                IS_USER_INTERNATIONAL_USER = isUserFromIntCountry();
                cpc_Order_Temp__c masterOrder ;
                String programCountry;
                if(IS_USER_INTERNATIONAL_USER){
                        masterOrder = [SELECT Id, Cat_Credit_Program_ID__r.Name, Cat_Credit_Program_ID__r.Source__c, Owner_FullName__c FROM cpc_Order_Temp__c WHERE Id =: masterOrderId WITH USER_MODE LIMIT 1];
                        if(!String.isBlank(masterOrder.Cat_Credit_Program_ID__r.Source__c)){
                            programCountry = masterOrder.Cat_Credit_Program_ID__r.Source__c.split('_')[0];
                        }
                }else{
                    masterOrder = [SELECT Id, Program__r.Name, Owner_FullName__c,Program__r.Source__c FROM cpc_Order_Temp__c WHERE Id =: masterOrderId WITH USER_MODE LIMIT 1];
                    if(!String.isBlank(masterOrder.Program__r.Source__c)){
                            programCountry = masterOrder.Program__r.Source__c.split('_')[1];
                    }
                }
                 GC_CPC_Parameter__mdt mdt=   [SELECT  Country__c, Order_Submission_Emails__c 
                                                FROM GC_CPC_Parameter__mdt WHERE Country__c =:programCountry WITH USER_MODE];

                // String recipient = [SELECT MasterLabel, Manager_Email__c FROM GC_CPC_Parameter__mdt WHERE MasterLabel = 'Approval parameters' WITH USER_MODE] LIMIT 1][0].Manager_Email__c;
                   
                // String [] mailRecipient = new String [] {recipient};
                if(String.isBlank(mdt.Order_Submission_Emails__c)) return;  
                String [] mailRecipient = mdt.Order_Submission_Emails__c.split(',');
                String baseURL = Url.getOrgDomainUrl().toExternalForm();//URL.getSalesforceBaseUrl().toExternalForm();
                String listViewId = System.Label.GC_CPC_ListViewId; //[SELECT Id, DeveloperName, SobjectType FROM ListView WHERE SobjectType = 'cpc_Order_Temp__c' AND DeveloperName = 'GC_CPC_Submitted_Orders'][0].Id;
                String progName = '';
                if(IS_USER_INTERNATIONAL_USER){
                    progName = masterOrder.Cat_Credit_Program_ID__r.Name;
                }else{
                   progName =  masterOrder.Program__r.Name;
                }
                String ownerName = masterOrder.Owner_FullName__c;
                String listViewUrl = baseURL + '/lightning/o/cpc_Order_Temp__c/list?filterName=' + listViewId;
                String mailSubject =  String.format(System.Label.GC_CPC_ManagerEmailSubject, new List<String>{ownerName, progName});
                String mailBody = String.format(System.Label.GC_CPC_ManagerEmailBody, new List<String>{progName, ownerName, listViewUrl});
                initialApprovalMail.setToAddresses(mailRecipient);
                initialApprovalMail.setSubject(mailSubject);
                initialApprovalMail.setHtmlBody(mailBody);
                try {
                    Messaging.sendEmail(new Messaging.SingleEmailMessage[] { initialApprovalMail });
                } catch(Exception err) {
                    throw new AuraHandledException(err.getMessage());
                }
            }
            // Method to get Custom Metadata for internation Check
            private static Boolean isInternationalCountry(String country){
                if(String.isBlank(country)){
                    return false;
                }
                GC_CPC_Countries_Config__mdt userCountryRecord = [SELECT Id, DeveloperName, Source__c, Is_International__c 
                                                                    FROM GC_CPC_Countries_Config__mdt 
                                                                        WHERE DeveloperName =: country 
                                                                            WITH USER_MODE LIMIT 1];
                return userCountryRecord.Is_International__c;
            }

            @AuraEnabled(cacheable=true)
            public static Boolean isUserFromIntCountry(){
                if(IS_USER_CHECK){
                    return  IS_USER_INTERNATIONAL_USER;
                }
                IS_USER_CHECK = true;
                User userDetails = [SELECT Portal_Country__c from User Where Id =: UserInfo.getUserId() WITH USER_MODE LIMIT 1];
                IS_USER_INTERNATIONAL_USER = isInternationalCountry(userDetails.Portal_Country__c);
                return IS_USER_INTERNATIONAL_USER;
            }
            
            public class wrapNewOrder{
                @AuraEnabled
                public String Id {get;set;}
                @AuraEnabled
                public String Name {get;set;}
                @AuraEnabled
                public String Company_Name {get;set;}
                @AuraEnabled
                public String First_Name {get;set;}
                @AuraEnabled
                public String Last_Name {get;set;}
                @AuraEnabled
                public String Email {get;set;}
                @AuraEnabled
                public String Phone_Number {get;set;}
                @AuraEnabled
                public String Amount_Issued {get;set;}
                @AuraEnabled
                public String Expiration_Date {get;set;}
                @AuraEnabled
                public String Dealer {get;set;}
                @AuraEnabled
                public String DealerId {get;set;}
                @AuraEnabled
                public String Dealer_Code {get;set;}
                @AuraEnabled
                public String Branch {get;set;}
                @AuraEnabled
                public String Dealer_Sales_Rep {get;set;}
                @AuraEnabled
                public String Model {get;set;}
                @AuraEnabled
                public String Serial_Number {get;set;}
                @AuraEnabled
                public String Product_Group {get;set;}
                @AuraEnabled
                public String Reference {get;set;}
                @AuraEnabled
                public String PhoneNumber2 {get;set;}
                @AuraEnabled
                public String Street_Address {get;set;}
                @AuraEnabled
                public String City {get;set;}
                @AuraEnabled
                public String State_Province {get;set;}
                @AuraEnabled
                public String Zip_Postal_Code {get;set;}
                @AuraEnabled
                public String Country {get;set;}
                @AuraEnabled
                public String CurrencyIsoCode {get;set;}
                @AuraEnabled
                public String Selected_Language {get;set;}
                @AuraEnabled
                public String Primary_Language {get;set;}
                @AuraEnabled
                public String mobileNumberEditCode {get;set;}
                @AuraEnabled
                public String mobileNumberEditPhone {get;set;}
                @AuraEnabled
                public String CurrencyOverride{get;set;}
                @AuraEnabled
                public  String DealerForm{get;set;}
                @AuraEnabled
                public  String DealerFormID{get;set;}
                @AuraEnabled
                public  String catRespons{get;set;} 
                @AuraEnabled
                public  String dealerRespons{get;set;}
            
                @AuraEnabled
                public  String sp1IssuedAmt{get;set;} 

                @AuraEnabled
                public  String sp2IssuedAmt{get;set;} 
                @AuraEnabled
                public  String dealerInvoiceDate{get;set;}
                
                @AuraEnabled
                public  String dealerInvoiceNumber{get;set;}
            
                @AuraEnabled
                public  String ccid{get;set;}

                @AuraEnabled
                public  String cellPhone{get;set;}

                @AuraEnabled
                public string businessEntity{get;set;}
                
                public wrapNewOrder(cpc_Order_Temp__c order, Map<String, String> currencyMap, User userCountry){
                    String encrptedLangString;
                    if(order.Selected_Language__c!=null){
                         Map<String,Object> orderLangMap= new Map<String,Object>{'langCode' => order.Selected_Language__c};
                         encrptedLangString=MCF_EncryptionUtility.getsignedEncryption(EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(orderLangMap))));
                    }

                    Id = (order.Id != null) ? order.Id : '';
                    mobileNumberEditCode = (order.Mobile_Country_Code__c != null) ?order.Mobile_Country_Code__c : '';
                    mobileNumberEditPhone =(order.Phone_Number__c != null) ? order.Phone_Number__c : '';
                    Name = (order.Name != null) ? order.Name : '';
                    Company_Name = (order.Company_Name__c != null) ? order.Company_Name__c : '';
                    First_Name = (order.First_Name__c != null) ? order.First_Name__c : '';
                    Last_Name = (order.Last_Name__c != null) ? order.Last_Name__c : '';
                    Email = (order.Email__c != null) ? order.Email__c : '';
                    Phone_Number = (order.Phone_Number__c != null) ? ((order.Mobile_Country_Code__c != null) ? order.Mobile_Country_Code__c : '')  + ' ' + ((order.Phone_Number__c != null) ? order.Phone_Number__c : '') : '';
                    Amount_Issued = (String.valueOf(order.AmountIssued__c) != null) ? String.valueOf(order.AmountIssued__c) : '';
                    Expiration_Date = (string.valueof(order.Expiration_Date__c) != null) ? string.valueof(order.Expiration_Date__c) : '';
                    Dealer = (order.Dealer__r.Name != null) ? order.Dealer__r.Name : '';
                    DealerId = order.Dealer__c;
                    Dealer_Code = (order.Dealer_Code__c != null) ? order.Dealer_Code__c : '';
                    Branch = (order.Branch__c != null) ? order.Branch__c : '';
                    Dealer_Sales_Rep = (order.Dealer_Sales_Rep__c != null) ? order.Dealer_Sales_Rep__c : '';
                    Model = (order.Model__c != null) ? order.Model__c : '';
                    Serial_Number = (order.Serial_Number__c != null) ? order.Serial_Number__c : '';
                    Product_Group = (order.Product_Group__c != null) ? order.Product_Group__c : '';
                    Reference = (order.Reference__c != null) ? order.Reference__c : '';
                    PhoneNumber2 = (order.PhoneNumber2__c != null) ? order.PhoneNumber2__c : '';
                    Street_Address = (order.StreetAddress__c != null) ? order.StreetAddress__c : '';
                    City = (order.City__c != null) ? order.City__c : '';
                    State_Province = (order.State_Province__c != null) ? order.State_Province__c : '';
                    Zip_Postal_Code = (order.Zip_Postal_Code__c != null) ? order.Zip_Postal_Code__c : '';
                    Country = (order.Country__c != null) ? order.Country__c : '';
                    CurrencyIsoCode = (order.CurrencyIsoCode != null) ? order.CurrencyIsoCode : '';
                    Selected_Language = (order.Selected_Language__c != null) ? GC_CPC_ProgramSelectionController.getLanguageStr(encrptedLangString) : '';
                    CurrencyOverride = (!currencyMap.isEmpty() && userCountry != null) ? currencyMap.get(userCountry.Country__c) : '';
                    DealerForm = ( order.Dealer_Name_Formula__c != null) ?  order.Dealer_Name_Formula__c : '';
                    DealerFormID = ( order.Dealer_Formula_ID__c != null) ?  order.Dealer_Formula_ID__c : '';
                    Primary_Language = (order.Primary_Language__c != null) ? order.Primary_Language__c : '';
                    catRespons = (String.valueOf(order.CAT_Responsibility__c) != null) ? String.valueOf(order.CAT_Responsibility__c) : '';
                    dealerRespons = (String.valueOf(order.Dealer_Responsibility__c) != null) ? String.valueOf(order.Dealer_Responsibility__c) : '';
                    //CurrencyOverride = (!currencyMap.isEmpty() && currencyMap.containsKey(order.Country__c)) ? currencyMap.get(order.Country__c).Currency__c : (order.CurrencyIsoCode != null) ? order.CurrencyIsoCode : '' ;
                    
                    sp1IssuedAmt= order.Split_Party_1_Issued_Amts__c!=null ? String.valueOf(order.Split_Party_1_Issued_Amts__c): '0';
                    sp2IssuedAmt= order.Split_Party_2_Issued_Amts__c!=null ? String.valueOf(order.Split_Party_2_Issued_Amts__c): '0';
                    
                    dealerInvoiceDate= order.Dealer_Eligible_Invoice_Date__c!=null ? String.valueOf(order.Dealer_Eligible_Invoice_Date__c): null;
                    dealerInvoiceNumber= order.Dealer_Eligible_Invoice_Number__c!=null ? String.valueOf(order.Dealer_Eligible_Invoice_Number__c): null;
                    ccid= order.RR_CCID__c!=null ? String.valueOf(order.RR_CCID__c): null;
                    cellPhone= (order.Phone_Number__c != null) ? ((order.Mobile_Country_Code__c != null) ? order.Mobile_Country_Code__c : '')  + ' ' + ((order.Phone_Number__c != null) ? order.Phone_Number__c : '') : '';       
                    if(IS_USER_INTERNATIONAL_USER){
                    	businessEntity= (order.Business_Entity__c != null) ? order.Business_Entity__c : '';
                    }
                }
                 
                // CurrencyOverride = Currency asociated with the User Country Defined on the Metadata (GC_CPC_CurrencyMapping__mdt)
            }
        }