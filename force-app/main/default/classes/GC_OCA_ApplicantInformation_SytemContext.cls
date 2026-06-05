public without sharing class GC_OCA_ApplicantInformation_SytemContext {
    public GC_OCA_ApplicantInformation_SytemContext() {

    }
    public static void updateOCA(Online_Credit_Application__c ocaApp){
        update ocaApp;
        //update acc; 
    }

    public static void updateAccount(Account acc){
        
        upsert acc;
    }    
    public static list<Online_Credit_Application_Owner__c> getRelatedParty(Id ocaAppId){
        list<Online_Credit_Application_Owner__c> ownerList = new list<Online_Credit_Application_Owner__c>();
              ownerList = [SELECT Id, First_Name__c, Middle_Name__c, Last_Name__c, Date_of_Birth__c,
                    Is_Primary__c, Business_Email__c, Title__c, Contact__c, Contact__r.FirstName, Contact__r.LastName 
                    FROM Online_Credit_Application_Owner__c 
                    WHERE Online_Credit_Application__c = :ocaAppId WITH SYSTEM_MODE];
        return ownerList; 
    }
    public static Online_Credit_Application__c executeDMLQuery(Id ocaID){
        Online_Credit_Application__c ocaApp = new Online_Credit_Application__c(); 
        ocaApp = [
                SELECT Id, Primary_Applicant_Email__c, Federal_Tax_ID_Number__c, OCA_Submitted_Date__c, Dealer_Name__c, Dealer_Name__r.Dealer_Code_del__c, Dealer_Name__r.Name, Status__c,
                Account__c, Account__r.RecordTypeId, Account__r.AccountNumber, Account__r.Fiserv_Related_Number__c,
                Account__r.Id, Account__r.Payer_ID__c, Account__r.Name, Account__r.Phone, Account__r.RecordType.DeveloperName,
                Account__r.BillingAddress, Account__r.BillingStreet, Account__r.BillingCity, Account__r.BillingCountry,
                Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Account_AR_Address__c,
                Account__r.Account_AR_City__c, Account__r.Account_AR_Zip__c, Account__r.Account_AR_Country__c,
                Account__r.Account_AR_State__c, Account__r.ShippingStreet, Account__r.ShippingState, Account__r.ShippingCity,
                Account__r.ShippingPostalCode, Account__r.ShippingCountry, Account__r.Billing_Cycle_Day_TSYS__c,Additional_Authorized_User_Name_2__c,
                Account__r.Credit_Limit_CAFI_TSYS__c, Account__r.Country__c, Account__r.Phone_Number__c,Additional_Authorized_User_Name__c,
                Account__r.County__c, Account__r.Credit_Limit__c, Account__r.Dealer_Name__c, Account__r.Dealer_Code_del__c
                FROM Online_Credit_Application__c
                WHERE Id = :ocaID WITH SYSTEM_MODE
            ];
        return ocaApp;
    }
    // This class has DML and query which runs on system mode so adding with sharing or user_mode to DMLs or query would result
    // in errors. Hence, this class would be on without sharing and continue without user_mode.
    public static Sobject executeDML(Sobject obj,Boolean isUpsert, Boolean isInsert, Boolean isUpdate){
        if (obj != null){
            if(isUpsert == true){
                upsert obj;          
            }else if (isInsert == true){
                system.debug('opp in isInsert'+obj);

                insert obj;
            }else if (isUpdate == true){
                update obj;
            }
        }
        return obj;
    } 
    public static List<Sobject> executeDML(List<Sobject> objList,Boolean isUpsert, Boolean isInsert, Boolean isUpdate){
        if (objList != null){
            if(isUpsert == true){
                upsert objList;          
            }else if (isInsert == true){
                insert objList;
            }else if (isUpdate == true){
                update objList;
            }
        }
        return objList;
    }  
     //Adding this method as part of story #56454 changes
    public static List<Sobject> executeDynamicQuery(String query, Id filterId){
        List<Sobject> objList = new  List<Sobject>();
        if (query != ''){
            objList = Database.query(query);
        }   
        return objList;
    }      
    
    
    public static List<Sobject> executeDealerQuery(String query, list<string> dealerCodes, String country){
        List<Sobject> objList = new  List<Sobject>();
        if (query != ''){
            objList = Database.query(query);
        }   
        return objList;
    }  

    public static List<Sobject> executeDealerPilotQuery(String query, Id dealerId){
        List<Sobject> objList = new  List<Sobject>();
        if (query != ''){
            objList = Database.query(query);
        }   
        return objList;
    }     
    public static List<Sobject> executeContentDocument(String query, Id termId){
        List<Sobject> objList = new  List<Sobject>();
        if (query != ''){
            objList = Database.query(query);
        }   
        return objList;
      }

    public static List<Sobject> executeContentVersion(String query, Id condocId){
        List<Sobject> objList = new  List<Sobject>();
        if (query != ''){
            objList = Database.query(query);
        }   
        return objList;
      }     

    public static Sobject setFieldValue(Sobject obj,String fieldAPIName, Object fieldValue){
        obj.put(fieldAPIName,fieldValue);
        return obj;
    }

    public static Account getMyDealerCardInfo(Id accId) {
        Account acc = [select id, name, Dealer_Main_Phone__c, Dealer_Email__c, BillingCountry,
        BillingState, BillingCity, BillingStreet, BillingPostalCode
        from Account where id =: accId WITH SYSTEM_MODE 
        limit 1];
        return acc;
    }
}