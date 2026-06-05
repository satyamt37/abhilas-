public class GC_CP_CatCreditSMCProcessBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful{
	String cycleBatch;
    //String query = 'Select Id, Name, Source__c, Account__c from CPC_Prepaid_Credit__c where CPC_Email_Certificate_Status__c = null ';
    //Secure Save Definition
    GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
    
    String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
    
    Map<String, User> contactIdUserMap = new Map<String, User>();
    List<Contact> modifiedContactList = new List<Contact>();
    List<CPC_Prepaid_Credit__c> modifiedCatCreditList = new List<CPC_Prepaid_Credit__c>();
    Map<User, List<String>> userCatCreditIdMap = new Map<User, List<String>>();
    
    Set<String> nonMCFUserEmail = new Set<String>();
    Map<String,Contact> nonMCFUserContIdMap = new Map<String,Contact>();
    
    public GC_CP_CatCreditSMCProcessBatch(String cycleBatch){
        /* Parameter from 'GC_CP_BatchCountryConfigs__mdt -> Cat Credit SMC Batch' */
        this.cycleBatch = cycleBatch;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc){
        System.debug('In start');
        /* Get Country code from 'GC_CP_BatchCountryConfigs__mdt -> Cat Credit SMC Batch' */
        List<GC_CP_BatchCountryConfigs__mdt> getSource = [SELECT Label, Source_Value__c FROM GC_CP_BatchCountryConfigs__mdt WHERE Label =: cycleBatch WITH USER_MODE];
        List<String> sourceStringList = new List<String>();
        sourceStringList = getSource[0].Source_Value__c.split(';');
        
        return Database.getQueryLocator([Select Id, Name, Source__c, Account__c from CPC_Prepaid_Credit__c where CPC_Email_Certificate_Status__c = null AND CPC_Status__c = 'Active' AND Account__r.AccountNumber != null AND Source__c IN :sourceStringList  WITH SECURITY_ENFORCED]);
    }
    
    public void execute(Database.BatchableContext bc, List<CPC_Prepaid_Credit__c> catCreditList){
        System.debug('In execute');
        //Collect CPC account ids from list of CatCredit
        List<String> cpcAccIdList = new List<String>();
        for(CPC_Prepaid_Credit__c catCredit : catCreditList){
            cpcAccIdList.add(catCredit.Account__c);
        }
        
        List<AccountContactRelation> accConRelList = new List<AccountContactRelation>();
        //Get AccountContactRelationship for collected CPC accounts
        accConRelList = [Select Id, AccountId, ContactId From AccountContactRelation Where AccountId In :cpcAccIdList WITH SECURITY_ENFORCED];
        
        Map<Id,Id> conIdAccIdMap = new Map<Id,Id>();
        List<String> contactIdList = new List<String>();
        for(AccountContactRelation accConRel : accConRelList){
            contactIdList.add(accConRel.ContactId);
            conIdAccIdMap.put(accConRel.ContactId,accConRel.AccountId);
        } 
        
        //Collect contact associated with CPC account
        List<String> nonMCFcontactEmailList = new List<String>();
        List<String> nonMCFcontactIdList = new List<String>();
        List<String> allContactIds = new List<String>();
        List<Contact> allContactList = new List<Contact>();
        Map<Id,List<Contact>> cpcAccConMap = new Map<Id,List<Contact>>();
        allContactList = [Select Id, Name, Email, GC_MCF_Created_Contact__c, Eligible_for_SMC__c From Contact Where Id In :contactIdList WITH SECURITY_ENFORCED];
        for(Contact contact : allContactList){
            allContactIds.add(contact.Id);
            if(!cpcAccConMap.containsKey(conIdAccIdMap.get(contact.Id))){
            	cpcAccConMap.put(conIdAccIdMap.get(contact.Id), new List<Contact>());
            }
            cpcAccConMap.get(conIdAccIdMap.get(contact.Id)).add(contact);
            
            //Collect non-MCF contact associated with CPC account 
            if(!contact.GC_MCF_Created_Contact__c){
                nonMCFcontactEmailList.add(contact.Email);
                nonMCFcontactIdList.add(contact.Id);
            }
        }
        //Collect all user for contactIds
        List<User> allMCFUsers = new List<User>();
        allMCFUsers = [Select Id, Email, ContactId, Portal_Country__c, LanguageLocaleKey From User Where IsActive = true And ProfileId = :profileId AND ContactId In : allContactIds WITH SECURITY_ENFORCED];
        for(User user : allMCFUsers){
            contactIdUserMap.put(user.ContactId, user);
        }
        
        //Collect all active customer(FPD-Global Portal Manager Overage) users who's email matches with non-MCF contact's email   
        List<User> nonMCFuserList = new List<User>();
        nonMCFuserList = [Select Id, Contact.Email, Email, IsActive, ProfileId, ContactId, Contact.Id, Portal_Country__c, LanguageLocaleKey From User Where Email In :nonMCFcontactEmailList And IsActive = true And ProfileId = :profileId WITH SECURITY_ENFORCED];
        
        List<String> nonMCFContactId = new List<String>();
        if(!nonMCFuserList.isEmpty()){
            for(User user : nonMCFuserList){
                if(nonMCFcontactEmailList.contains(user.Email) && !nonMCFcontactIdList.contains(user.Contact.Id)){
                    contactIdUserMap.put(user.ContactId, user);
                    nonMCFUserEmail.add(user.Email);
                    nonMCFContactId.add(user.ContactId);
                }
            }
            
            //Fetch nonMCF contacts matches with user contact
            List<Contact> nonMCFUserContact = new List<Contact>();
            nonMCFUserContact = [Select Id, Name, Email From Contact Where Id In :nonMCFContactId WITH SECURITY_ENFORCED];
            for(Contact con : nonMCFUserContact){
                nonMCFUserContIdMap.put(con.Email, con);
            }
        }
        
        //Map CatCredits with respected contacts
        Map<CPC_Prepaid_Credit__c,List<Contact>> catCreditConMap = new Map<CPC_Prepaid_Credit__c,List<Contact>>(); 
        for(CPC_Prepaid_Credit__c catCredit : catCreditList){
            catCreditConMap.put(catCredit, cpcAccConMap.get(catCredit.Account__c));
        }
        //System.debug('catCreditConMap: '+catCreditConMap);
        catCreditProcess(catCreditConMap);
    }
    
    public void catCreditProcess(Map<CPC_Prepaid_Credit__c,List<Contact>> catCreditContactMap){
        if(!catCreditContactMap.isEmpty()){
            for(CPC_Prepaid_Credit__c key : catCreditContactMap.keySet()){
                List<Contact> relatedConList = catCreditContactMap.get(key);
                if(relatedConList != null && relatedConList.size() >= 1){
                    //Multiple contact link
                    Integer mcfCounter = 0;
                    for(Contact con : relatedConList){
                        if(con.GC_MCF_Created_Contact__c){
                            mcfCounter++;
                            if(!modifiedContactList.contains(con)){
                                con.Eligible_for_SMC__c = true;
                                modifiedContactList.add(con);
                            }
                            if(!userCatCreditIdMap.containsKey(contactIdUserMap.get(con.Id))){
                                userCatCreditIdMap.put(contactIdUserMap.get(con.Id), new List<String>());
                            }
                            userCatCreditIdMap.get(contactIdUserMap.get(con.Id)).add(key.Id);
                        }
                        else{
                            if(!nonMCFUserEmail.isEmpty()){
                                if(nonMCFUserEmail.contains(con.Email)){
                                    Contact nonMCFcon = nonMCFUserContIdMap.get(con.Email);
                                    if(nonMCFcon != null){
                                        if(!modifiedContactList.contains(con)){
                                            con.Eligible_for_SMC__c = true;
                                            nonMCFcon.Eligible_for_SMC__c = true;
                                            modifiedContactList.add(con);
                                            modifiedContactList.add(nonMCFcon);
                                        }
                                        mcfCounter++;
                                        if(!userCatCreditIdMap.containsKey(contactIdUserMap.get(nonMCFcon.Id))){
                                            userCatCreditIdMap.put(contactIdUserMap.get(nonMCFcon.Id), new List<String>());
                                        }
                                        userCatCreditIdMap.get(contactIdUserMap.get(nonMCFcon.Id)).add(key.Id);
                                    }
                                    else{
                                        if(!modifiedContactList.contains(con)){
                                            con.Eligible_for_SMC__c = false;
                                            modifiedContactList.add(con);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    if(mcfCounter == relatedConList.size()){
                        //All MCF contacts
                        key.CPC_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SENT;
                        modifiedCatCreditList.add(key);
                    }
                    else if(mcfCounter == 0){
                        //All non-MCF contact
                        key.CPC_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SEND;
                        modifiedCatCreditList.add(key);
                    }
                    else{
                        //MCF and non-MCF contact
                        validateMixContacts(key, relatedConList);
                        key.CPC_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SEND;
                        modifiedCatCreditList.add(key);
                    }
                }
                else{
                    //Single contact link
                    if(relatedConList!= null && relatedConList[0].GC_MCF_Created_Contact__c){
                        relatedConList[0].Eligible_for_SMC__c = true;
                        modifiedContactList.add(relatedConList[0]);
                        key.CPC_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SENT;
                        modifiedCatCreditList.add(key);
                        if(!userCatCreditIdMap.containsKey(contactIdUserMap.get(relatedConList[0].Id))){
                        	userCatCreditIdMap.put(contactIdUserMap.get(relatedConList[0].Id), new List<String>());
                        }
                        userCatCreditIdMap.get(contactIdUserMap.get(relatedConList[0].Id)).add(key.Id);
                        
                    }
                    else{
                        key.CPC_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SEND;
                        modifiedCatCreditList.add(key);
                        if(!nonMCFUserEmail.isEmpty()){
                            if(nonMCFUserEmail.contains(relatedConList[0].Email)){
                                Contact nonMCFcon = nonMCFUserContIdMap.get(relatedConList[0].Email);
                                if(nonMCFcon != null){
                                    if(!userCatCreditIdMap.containsKey(contactIdUserMap.get(nonMCFcon.Id))){
                                        userCatCreditIdMap.put(contactIdUserMap.get(nonMCFcon.Id), new List<String>());
                                    }
                                    userCatCreditIdMap.get(contactIdUserMap.get(nonMCFcon.Id)).add(key.Id);
                                    relatedConList[0].Eligible_for_SMC__c = true;
                                    nonMCFcon.Eligible_for_SMC__c = true;
                                    modifiedContactList.add(relatedConList[0]);
                                    modifiedContactList.add(nonMCFcon);
                                }
                                else{
                                    relatedConList[0].Eligible_for_SMC__c = false;
                                    modifiedContactList.add(relatedConList[0]);
                                }
                            }
                        }
                    }
                }
            }
            
            //Update Eligible for SMC field for Contacts associated with CatCredits
            if(!modifiedContactList.isEmpty()){
                try{
                    ssv.doUpdate(modifiedContactList);
                } catch(Exception e){
                    System.debug('Error at line ' + String.valueOf(e.getLineNumber()) + ' while updating Conact');
                }
            }
            
            //Insert SMC record 
            //if(!smcList.isEmpty()){
            if(!userCatCreditIdMap.isEmpty()){
                try{
                    GC_RR_smcController.sendSMC(userCatCreditIdMap, 'Cat Credit Sent');
                } catch(Exception e){
                    System.debug('Error at line ' + String.valueOf(e.getLineNumber()) + ' while inserting MCF_Secure_Message_Center__c');
                }
            }
             
            //Update Certificate value for CatCredits
            if(!modifiedCatCreditList.isEmpty()){
                try{
                    ssv.doUpdate(modifiedCatCreditList);
                } catch(Exception e){
                    System.debug('Error at line ' + String.valueOf(e.getLineNumber()) + ' while updating CPC_Prepaid_Credit__c');
                }
            }                        
        }
    }
        
    public void validateMixContacts(CPC_Prepaid_Credit__c catCredit, List<Contact> catCreditRelatedContacts){
        if(!catCreditRelatedContacts.isEmpty()){
            //populate unique set of contact emails for MCF contacts
            set<String> contactEmails = new set<String>();
            for(Contact relatedContact : catCreditRelatedContacts){
                if(relatedContact.GC_MCF_Created_Contact__c == true){
                    contactEmails.add(relatedContact.email);               
                }
            }
            
            //Loop through the non MCF contacts and Identify the duplicate emails
            for(Contact relatedContact : catCreditRelatedContacts){
                if(contactEmails.contains(relatedContact.email) && relatedContact.GC_MCF_Created_Contact__c != true){
                    if(!modifiedContactList.contains(relatedContact)){
                        relatedContact.Eligible_for_SMC__c = true;
                    	modifiedContactList.add(relatedContact);
                    }
                }
            }
        }
    }
    
    public void finish(Database.BatchableContext bc){
        system.debug('***End Time in Finish****'+system.now());
    } 
}