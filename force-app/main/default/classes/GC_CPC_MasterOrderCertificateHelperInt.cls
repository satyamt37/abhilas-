public with sharing class GC_CPC_MasterOrderCertificateHelperInt {
    
    
    public static void virtualAccountContactCreate(list<Id> bridgerPassedRecords){
        List<Contact> newContacts = new List<Contact>();
        Map<id,Account> accountCertMap = new Map<id, Account>();
        Id currentUserId= UserInfo.getUserId();
        Map<Id,cpc_Order_Temp__c> fullRecords = 
            new Map<Id,cpc_Order_Temp__c>([SELECT Id, Country__c,Program_Country__c, CurrencyIsoCode,Company_Name__c, Reference__c,Expiration_Date__c, Dealer_Code__c,RR_CCID__c, Model__c,Associated_Mobile_Country_Code__c,
                                           Email__c, Phone_Number__c,  Serial_Number__c, First_Name__c, Last_Name__c, Business_Entity__c,Mobile_Country_Code__c,AmountIssued__c, 
                                           Dealer_Name_Formula__c , Dealer_Eligible_Invoice_Date__c, Dealer_Eligible_Invoice_Number__c , Split_Party_1_Issued_Amts__c,Split_Party_2_Issued_Amts__c,
                                           Cat_Credit_Program_ID__c, Cat_Credit_Program_ID__r.CurrencyISOCode,Cat_Credit_Program_ID__r.source__c
                                           FROM cpc_Order_Temp__c 
                                           WHERE Id in: bridgerPassedRecords AND Cat_Credit_Program_ID__c <> null  
                                           WITH USER_MODE]); 
        Id catCreditAccountRecordType = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type').getRecordTypeId();
        
        Set<String> countriesForCerts = new Set<String>();
        Set<String> emailsOnCerts = new Set<String>();
        Set<String> sourcesforCerts = new Set<String>();
        Set<String> dealerCodes = new Set<String>();

        for(cpc_Order_Temp__c baseRecord : fullRecords.Values()){
            if(!String.isBlank(baseRecord.Email__c)){
                countriesForCerts.add(baseRecord.Program_Country__c);
            }
            if(!String.isBlank(baseRecord.Email__c)){
                emailsOnCerts.add(baseRecord.Email__c);
            }
            if(!String.isBlank(baseRecord.Cat_Credit_Program_ID__r.source__c)){
                sourcesforCerts.add(baseRecord.Cat_Credit_Program_ID__r.source__c);
            } 
            if(!String.isBlank(baseRecord.Dealer_Code__c)){
                dealerCodes.add(baseRecord.Dealer_Code__c);
            } 
              
        }
        Map<String, String> dlnameToId = new Map<String,String>();
        for(Dealer_Location__c dl: [SELECT Id, Name from Dealer_Location__c WHERE Store_Type__c='PRIMARY' AND Name IN :dealerCodes WITH USER_MODE]){
            dlnameToId.put(dl.Name,dl.Id);
        }

        Map<String,Boolean> countryNameToSMCEnableMap = new Map<String,Boolean>();
        
        for(TA_Country__c country : [select Id, Name, Country_Code__c, GC_Enable_Secure_Message_Center__c FROM TA_Country__c 
                                     WHERE GC_Enable_Secure_Message_Center__c = True
                                     AND ( Name IN :countriesForCerts OR Country_Code__c IN :countriesForCerts ) WITH USER_MODE]){
                                       countryNameToSMCEnableMap.put(country.Name, country.GC_Enable_Secure_Message_Center__c);
                                       countryNameToSMCEnableMap.put(country.Country_Code__c, country.GC_Enable_Secure_Message_Center__c);
                                     }
        
        List<AccountContactRelation> matchingAcrlst = [SELECT Id,ContactId,Contact.Email, AccountId,Account.Source__c  FROM AccountContactRelation  
                                                       WHERE Contact.Email In :emailsOnCerts AND Account.Source__c IN :sourcesforCerts 
                                                       AND Account.RecordTypeId =:catCreditAccountRecordType WITH USER_MODE];
        Set<Id> accountIds = new Set<Id>();
        Map<String,Set<String>> conEmailAcountSourceToAccountIdMap= new Map<String,Set<String>>();        
        for(AccountContactRelation acr : matchingAcrlst){
            accountIds.add(acr.AccountId);
            if(!conEmailAcountSourceToAccountIdMap.containskey(acr.Contact.Email+acr.Account.Source__c)){
                conEmailAcountSourceToAccountIdMap.put(acr.Contact.Email+acr.Account.Source__c,new Set<String>());
            }
            conEmailAcountSourceToAccountIdMap.get(acr.Contact.Email+acr.Account.Source__c).add(acr.AccountId);
        }
        
        List<Account> macthingCatCreditAccount = [SELECT Id,Name, RecordTypeId, Business_Entity_ID__c, AccountNumber, RR_CCID__c, 
                                                  Account_Country__c, DCN__c, OwnerId, CurrencyISOCode, Source__c
                                                  FROM Account 
                                                  WHERE Id IN :accountIds WITH USER_MODE];
        Map<String,Account> accIddToAccountMap = new Map<String,Account>();
        for(Account acc: macthingCatCreditAccount){
            accIddToAccountMap.put(acc.Id,acc);
            accountIds.add(acc.Id);
        }
        List<Contact> contactFormacthingCatCreditAccount = [SELECT Id,Name,AccountId,Mobile_Country_Code__c, MobilePhone, Contact_Type__c, Email, FirstName, LastName, OwnerId, 
                                                            PC_Email_Alert_5__c, Role__c, CurrencyISOCode, Contact_Source__c
                                                            FROM Contact 
                                                            WHERE AccountId IN :accountIds AND Email IN :emailsOnCerts WITH USER_MODE];
        Map<Id,Contact> accIdsToContactMap = new Map<Id,Contact>();
        
        for(Contact con : contactFormacthingCatCreditAccount){
            accIdsToContactMap.put(con.AccountId,con);
        }
        
        List<MCF_Setting__mdt> mcfSettinglst = [SELECT Id,MasterLabel,value__c from MCF_Setting__mdt where MasterLabel='Cat Credit Fuzzy Match' WITH USER_MODE];
        List<Account> catCreditAccounts = new List<Account>();
        // Stores the matched Account for each unique combination of source, email, and company name.
        Map<String,Account> keyWithUsedAccountMap = new Map<String,Account>(); 
        // Stores unique Accounts (by name + source) to prevent duplicates during upsert.
        Map<String,Account> keyAccountMap = new Map<String,Account>();
        // Stores the matched Contact for each unique combination of source, email, and company name.
        Map<String,Contact> keyWithUsedContactMap = new Map<String,Contact>();
        // Stores the Cat Credit record for each certificate, keyed by a unique combination (email + company + source + certificate ID).
        Map<String,CPC_Prepaid_Credit__c> keyWithUsedCatCreditMap = new Map<String,CPC_Prepaid_Credit__c>(); 
        // Stores a set of company names associated with each (email + source) combination.
        // Used to enable fuzzy matching during bulk processing of certificate records.
        Map<String,Set<String>> emailSourceToCompanyNameLst = new Map<String,Set<String>>(); 
        // Iterate over all certificate records
        for(cpc_Order_Temp__c baseRecord : fullRecords.Values()){
            
            String keyToIdentityfyOrder =baseRecord.Email__c+baseRecord.Company_Name__c+baseRecord.Cat_Credit_Program_ID__r.Source__c;
            Boolean isAccountFound = false;
            Account matchingAccount;
            Decimal matchVal;
            
            if(!mcfSettinglst.isEmpty()) {
                matchVal = (mcfSettinglst[0].value__c);
            }
// If keyWithUsedAccountMap contains keyToIdentifyOrder,
// it means a matching Account and Contact have already been found for this certificate.
// Otherwise, proceed to find a matching Account in the logic below.
            if(!keyWithUsedAccountMap.containsKey(keyToIdentityfyOrder)){
                String emailWithSource = baseRecord.Email__c+baseRecord.Cat_Credit_Program_ID__r.Source__c;
// emailSourceToCompanyNameLst contains a set of company names for each (email + source) key.
// If the key is not present, it means we haven't processed this combination yet and need to find a matching Account.               
                if(!emailSourceToCompanyNameLst.containsKey(emailWithSource)){
                    emailSourceToCompanyNameLst.put(emailWithSource,new Set<String>{baseRecord.Company_Name__c});
                    // add first time compnany name for email and source in map
                    matchingAccount = getMatchingAccount(accIddToAccountMap,conEmailAcountSourceToAccountIdMap, emailWithSource , baseRecord.Company_Name__c, matchVal);
                }else if(emailSourceToCompanyNameLst.containsKey(emailWithSource)){
                     Boolean isfuzzyMatch = false;
                     // perform fuzzy match with company name for each compnant who's having same email and source
                    for(String cmpName :emailSourceToCompanyNameLst.get(emailWithSource)){
                        isfuzzyMatch = fuzzyMatch(cmpName,baseRecord.Company_Name__c,matchVal);
                        if(isfuzzyMatch){
                            // here we will get the matching account for earlier proccessed company name
                            String tempKeyToIdentityfyOrder =baseRecord.Email__c+cmpName+baseRecord.Cat_Credit_Program_ID__r.Source__c;
                            matchingAccount = keyWithUsedAccountMap.get(tempKeyToIdentityfyOrder);
                            // add the compnany name for new email and source in map 
                            emailSourceToCompanyNameLst.get(baseRecord.Email__c+baseRecord.Cat_Credit_Program_ID__r.Source__c).add(baseRecord.Company_Name__c);
                            break;
                        }
                    }
                }
// If matchingAccount is still null or no fuzzy match was found earlier (see line 118),
// it means the company name is not similar to any previously processed record.
// In that case, we need to find a matching Account using the standard logic.
                if(matchingAccount == null){
// Add the company name for the given email and source, then attempt to find a matching Account. 
                    emailSourceToCompanyNameLst.get(baseRecord.Email__c+baseRecord.Cat_Credit_Program_ID__r.Source__c).add(baseRecord.Company_Name__c);
                    matchingAccount = getMatchingAccount(accIddToAccountMap,conEmailAcountSourceToAccountIdMap, baseRecord.Email__c+baseRecord.Cat_Credit_Program_ID__r.Source__c , baseRecord.Company_Name__c, matchVal);
                }
               
// This condition indicates that either an existing CPC Account was found, or a new one was created for a similar company name, source, and email.
                if(matchingAccount != null){
                    keyWithUsedAccountMap.put(keyToIdentityfyOrder,matchingAccount);
                }                
                
            }
// Indicates that certificates exist with the same company name, source, and email. 
            if(keyWithUsedAccountMap.containsKey(keyToIdentityfyOrder)){
                matchingAccount = keyWithUsedAccountMap.get(keyToIdentityfyOrder);
            }
            
// The isAccountFound flag indicates whether a matching CPC Account was found; used to decide if a new Account needs to be created.
            if(matchingAccount != null){
                isAccountFound = true;
            }
            
            // If no matching Account was found and no similar company name was previously processed, create a new Account and Contact.
            Account newAccount = new Account();
            Contact newContact = new Contact();
            CPC_Prepaid_Credit__c catCredit = new CPC_Prepaid_Credit__c();
            // This condition is true if a matching Account was found or a record with the same source, email, and (same or similar) company name was already processed.
            if(isAccountFound){
                newAccount = matchingAccount;
// If this condition is true, it indicates an existing CPC Account; otherwise, create a new Account and Contact.
                if(newAccount.Id != null && accIdsToContactMap.containsKey(newAccount.Id)){
                    // get contact for matching account
                    newContact = accIdsToContactMap.get(newAccount.Id);

                }
            }
// Populate the RecordTypeId for newly created Accounts. 
// Existing Accounts will already have the correct RecordTypeId set.
            newAccount.RecordTypeId= catCreditAccountRecordType;
            
            // populated all the field related for account,contact and cat credit in below supporting method except ownerId and 
            populateAccountField(newAccount, baseRecord);
            populateContactField(newContact, baseRecord);
            populateCatCreditrecordField(catCredit, baseRecord);
            
            // populating owner for contact and account if it's not populated
            if(newAccount.OwnerId == null || String.isBlank(newAccount.OwnerId)){
              newAccount.OwnerId = currentUserId;
            }
            if(newContact.OwnerId ==null || String.isBlank(newContact.OwnerId)){
                newContact.OwnerId = currentUserId;
            }
            if(!countryNameToSMCEnableMap.containsKey(baseRecord.Program_Country__c)){
                catCredit.CPC_Email_Certificate_Status__c ='Certificate Send';
            }
            if(!String.isBlank(baseRecord.Dealer_Code__c) && dlnameToId.containsKey(baseRecord.Dealer_Code__c)){
                catCredit.Dealer_Location_Code__c = dlnameToId.get(baseRecord.Dealer_Code__c);
            }
            
            keyAccountMap.put(newAccount.Name+newAccount.SOURCE__c,newAccount);
            keyWithUsedAccountMap.put(keyToIdentityfyOrder, newAccount);
            keyWithUsedContactMap.put(keyToIdentityfyOrder, newContact);
// Append baseRecord.Id to the keyToIdentifyOrder to ensure a unique key for each certificate when creating Cat Credit records.
// This is necessary because multiple certificates may share the same company name, source, and email.
            keyWithUsedCatCreditMap.put(keyToIdentityfyOrder+baseRecord.Id, catCredit);
        }
        SObjectAccessDecision cDecision = Security.stripInaccessible(
	                                   AccessType.CREATABLE,
	                                   keyAccountMap.values());
        SObjectAccessDecision uDecision = Security.stripInaccessible(
	                                   AccessType.UPDATABLE,
	                                   keyAccountMap.values());
        System.debug('[DMc]'+ cDecision.getRemovedFields());
        System.debug('[DMu]'+ uDecision.getRemovedFields());
        upsert AS USER keyAccountMap.values();
        
        List<Contact> contactsToUpsert = new List<Contact>();
        Set<Id> accIdSet = new Set<Id>();
        List<CPC_Prepaid_Credit__c> catCreditToInsert = new List<CPC_Prepaid_Credit__c>();
    
        for(String key : keyWithUsedAccountMap.keySet()){
            Account acc = keyWithUsedAccountMap.get(key);
            Account accWithId = keyAccountMap.get(acc.Name+acc.SOURCE__c);
            Contact con = keyWithUsedContactMap.get(key);
            con.AccountId = accWithId.Id;
            if(!accIdSet.contains(accWithId.Id)){
                contactsToUpsert.add(con);
                accIdSet.add(accWithId.Id);
            }
            
        }

        for(cpc_Order_Temp__c order :fullRecords.Values()){
            String key =order.Email__c+order.Company_Name__c+order.Cat_Credit_Program_ID__r.Source__c;
            CPC_Prepaid_Credit__c catCredit = keyWithUsedCatCreditMap.get(key+order.Id);
            Account acc = keyWithUsedAccountMap.get(key);
            Account accWithId = keyAccountMap.get(acc.Name+acc.SOURCE__c);
            catCredit.Account__c = accWithId.Id;
            catCreditToInsert.add(catCredit);
        }
		
        upsert AS USER contactsToUpsert;
        insert AS USER catCreditToInsert;
        
        List<cpc_Order_Temp__c> updatedCertificates = new List<cpc_Order_Temp__c>();
        for(cpc_Order_Temp__c order :fullRecords.Values()){
            cpc_Order_Temp__c orderToUpdate = new cpc_Order_Temp__c();
            orderToUpdate.Id=order.Id;
            String keyToIdentityfyOrder =order.Email__c+order.Company_Name__c+order.Cat_Credit_Program_ID__r.Source__c;
            orderToUpdate.Cat_Prepaid_Credit_ID__c = keyWithUsedCatCreditMap.get(keyToIdentityfyOrder+order.Id).Id;
            updatedCertificates.add(orderToUpdate);
        }
        
        try{
            if(!updatedCertificates.isEmpty() && Schema.SObjectType.cpc_Order_Temp__c.isUpdateable()){
                SObjectAccessDecision securityDecisionUpdateCerts = Security.stripInaccessible(AccessType.UPDATABLE, updatedCertificates);
                update securityDecisionUpdateCerts.getRecords();
                updatedCertificates = securityDecisionUpdateCerts.getRecords();
            }
        }catch(Exception e){
            throw e;
        }
    }
    
    public static Account getMatchingAccount(Map<String,Account> IdToAccountMap, Map<String,Set<String>> conEmailAccSourceToAccIdMap, String key, String companyName, Decimal matchVal ){
// The key is a combination of email and source from the certificate record.
// If there are no account IDs associated with this key, it means no matching account exists — a new Account will need to be created.

        if(!conEmailAccSourceToAccIdMap.containsKey(key) ){
            return null;
        }
		Account acc;
        Boolean isMatchFound = false;
// Iterate over all account IDs and perform a fuzzy match between the input company name and each account's name.
// If a match is found, break the loop and return the matching account.
// Otherwise, return null to indicate no matching account was found for the given company name, email, and source.
        for(String accId : conEmailAccSourceToAccIdMap.get(key)){
            if(IdToAccountMap.containsKey(accId)){
				acc = IdToAccountMap.get(accId);
                isMatchFound = fuzzyMatch(acc.Name,companyName,matchVal);
                if(!isMatchFound){
                    acc = null;
                }
            }
            if(isMatchFound){
             	break;   
            }
        }
        if(acc == null){
            return null;
        }
        return acc;

    }
    
    public static Boolean fuzzyMatch(String sfName, String vName, Decimal matchVal){        
        Boolean matchFound = GC_CPC_FuzzyMatchHelper.isFuzzyMatch(sfName, vName, Math.round(matchVal*100));
        return matchFound;
    }

    public static void populateAccountField(Account acc, cpc_Order_Temp__c tempOrderCert){
        if(acc.Business_Entity_ID__c == null || String.isBlank(acc.Business_Entity_ID__c)){
            acc.Business_Entity_ID__c = tempOrderCert.Business_Entity__c;
        }
        if(acc.Name == null || String.isBlank(acc.Name)){
            acc.Name = tempOrderCert.Company_Name__c;
        }
        if(acc.RR_CCID__c == null || String.isBlank(acc.RR_CCID__c)){
            acc.RR_CCID__c = tempOrderCert.RR_CCID__c;
        }
        if(acc.Account_Country__c == null || String.isBlank(acc.Account_Country__c)){
            acc.Account_Country__c = tempOrderCert.Program_Country__c;
        }
        if(acc.DCN__c == null || String.isBlank(acc.DCN__c)){
            acc.DCN__c = tempOrderCert.Reference__c;
        }
        if(acc.CurrencyISOCode == null || String.isBlank(acc.CurrencyISOCode)){
            acc.CurrencyISOCode = tempOrderCert.Cat_Credit_Program_ID__r.CurrencyISOCode;
        }
        if(acc.Source__c == null || String.isBlank(acc.Source__c)){
            acc.Source__c = tempOrderCert.Cat_Credit_Program_ID__r.source__c;
        }
    }
    
    public static void populateContactField(Contact con, cpc_Order_Temp__c tempOrderCert){
        
        if(con.Mobile_Country_Code__c ==null || String.isBlank(con.Mobile_Country_Code__c)){
            con.Mobile_Country_Code__c = tempOrderCert.Associated_Mobile_Country_Code__c;
        } 
        if(con.MobilePhone ==null || String.isBlank(con.MobilePhone)){
            con.MobilePhone = tempOrderCert.Phone_Number__c?.replaceAll('\\D','');
        } 
        if(con.Contact_Type__c ==null || String.isBlank(con.Contact_Type__c)){
            con.Contact_Type__c = 'Customer';
        } 
        if(con.Email ==null || String.isBlank(con.Email)){
            con.Email = tempOrderCert.Email__c;
        } 
        if(con.FirstName ==null || String.isBlank(con.FirstName)){
            con.FirstName = tempOrderCert.First_Name__c;
        } 
        if(con.LastName ==null || String.isBlank(con.LastName)){
            con.LastName = tempOrderCert.Last_Name__c;
        } 
        con.PC_Email_Alert_5__c = true;
        
        if(con.Role__c ==null || String.isBlank(con.Role__c)){
            con.Role__c = 'Other';
        } 
        if(con.CurrencyISOCode ==null || String.isBlank(con.CurrencyISOCode)){
            con.CurrencyISOCode = tempOrderCert.Cat_Credit_Program_ID__r.CurrencyISOCode;
        } 
        if(con.Contact_Source__c ==null || String.isBlank(con.Contact_Source__c)){
            con.Contact_Source__c = tempOrderCert.Cat_Credit_Program_ID__r.source__c;
        } 
        
    }
    
    public static void populateCatCreditrecordField(CPC_Prepaid_Credit__c catcredit, cpc_Order_Temp__c tempOrderCert){
        catcredit.CPC_Amount_Issued__c = tempOrderCert.AmountIssued__c;
        catcredit.Cat_Responsibility__c =    tempOrderCert.Split_Party_1_Issued_Amts__c;
        catcredit.Dealer_Responsibility__c = tempOrderCert.Split_Party_2_Issued_Amts__c;
        catcredit.CPC_Status__c = 'New';
        //catcredit.CPC_Dealer_Code__c = tempOrderCert.Dealer_Code__c;
        //catcredit.CPC_Dealer_Name__c = tempOrderCert.Dealer_Name_Formula__c;
        catcredit.Eligible_Dealer_Invoice_Date__c = tempOrderCert.Dealer_Eligible_Invoice_Date__c;
        catcredit.Eligible_Dealer_Invoice_Number__c = tempOrderCert.Dealer_Eligible_Invoice_Number__c;
        catcredit.Serial_Number__c = tempOrderCert.Serial_Number__c;
        catcredit.CPC_Prepaid_Program__c = tempOrderCert.Cat_Credit_Program_ID__C;
        catcredit.CurrencyISOCode = tempOrderCert.Cat_Credit_Program_ID__r.CurrencyISOCode;
        catcredit.Source__c = tempOrderCert.Cat_Credit_Program_ID__r.source__c;
        catcredit.CPC_Effective_Start_Date__c = System.today()+1 ;
        catcredit.CPC_Expiration_Date__c = tempOrderCert.Expiration_Date__c;
        catcredit.CPC_Model_Number__c = tempOrderCert.Model__c;
        catcredit.CPC_Credit_Type__c = 'Misc. Prepaids';
    }
    
}