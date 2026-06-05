public with sharing class GC_CP_CatCreditNASMCProcessBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful{
    String cycleBatch;
    
    //Secure Save Definition
    GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
    
    String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
    
    public GC_CP_CatCreditNASMCProcessBatch(String cycleBatch){
        /* Parameter from 'GC_CP_BatchCountryConfigs__mdt -> Cat Credit SMC_NA Batch' */
        this.cycleBatch = cycleBatch;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc){
        System.debug('In start');
        /* Get Country code from 'GC_CP_BatchCountryConfigs__mdt -> Cat Credit SMC_NA Batch' */
        List<GC_CP_BatchCountryConfigs__mdt> getSource = [SELECT Label, Source_Value__c FROM GC_CP_BatchCountryConfigs__mdt WHERE Label =: cycleBatch WITH USER_MODE];
        List<String> sourceStringList = new List<String>();
        sourceStringList = getSource[0].Source_Value__c.split(';');
		return Database.getQueryLocator([Select Id, Name, Source__c, GC_CA_Email_Certificate_Status__c, RR_Loyalty_Account_ID__c from Account where GC_CA_Email_Certificate_Status__c = null AND GC_CA_Virtual_Account_Status__c = 'Active' AND Account_Status__c = 'Active' and Van__c != null And Id = '001O200000wXZLmIAO' AND RecordType.DeveloperName = 'Virtual_Account_Type' And Source__c IN :sourceStringList WITH USER_MODE]);        
    }
    
    public void execute(Database.BatchableContext bc, List<Account> vppList){
        System.debug('In execute');
        //Collect associated LTY account ids and Vpp ids from list of vpp account
        List<String> associatedLtyAccIdList = new List<String>();
        List<String> associatedVppAccIdList = new List<String>();
        Map<String,String> vppIdLtyAccIdMap = new Map<String,String>();
        List<String> allContactIds = new List<String>();
        List<String> allContactEmail = new List<String>();
       
        for(Account account : vppList){
            if(account.RR_Loyalty_Account_ID__c != null){
                associatedLtyAccIdList.add(account.RR_Loyalty_Account_ID__c);
                vppIdLtyAccIdMap.put(account.Id, account.RR_Loyalty_Account_ID__c);
            }
            else{
                associatedVppAccIdList.add(account.Id);
            }
        }
                
        Map<String,Contact> vppIdContMap = new Map<String,Contact>();
        if(!associatedVppAccIdList.isEmpty()){
             List<AccountContactRelation> accConRelList = new List<AccountContactRelation>();
            //Get AccountContactRelationship for collected LTY accounts
            accConRelList = [Select Id, AccountId, ContactId From AccountContactRelation Where AccountId In :associatedVppAccIdList WITH USER_MODE];
            
            Map<Id,Id> conIdAccIdMap = new Map<Id,Id>();
            List<String> contactIdList = new List<String>();
            
            for(AccountContactRelation accConRel : accConRelList){
                contactIdList.add(accConRel.ContactId);
                conIdAccIdMap.put(accConRel.ContactId,accConRel.AccountId);
            }
            
            List<Contact> vppContactList = new List<Contact>();
            vppContactList = [Select Id, Name, Email, GC_MCF_Created_Contact__c, Eligible_for_SMC__c From Contact Where Id In :contactIdList 
                            And Contact_Type__c = 'Other'
                			AND Role__c = 'Rewards'
                			AND Email <> null
                			AND Inactive__c = false WITH USER_MODE];
            //List<String> allContactIds = new List<String>();
            for(Contact contact : vppContactList){
                allContactIds.add(contact.Id);
                allContactEmail.add(contact.Email);
            	vppIdContMap.put(conIdAccIdMap.get(contact.Id),contact);   
            }
        }
       
        
        //Collect rewards contact associated with LTY account
        List<Contact> rewardsContactList = new List<Contact>();
        //allContactList = [Select Id, Name, Email, GC_MCF_Created_Contact__c, Eligible_for_SMC__c From Contact Where Id In :contactIdList WITH SECURITY_ENFORCED];
    	rewardsContactList = [SELECT Id, Email, Name, Eligible_for_SMC__c, Account.SOURCE__c, Account.RR_Loyalty_Account_ID__c FROM Contact WHERE (
                            (AccountId In: associatedLtyAccIdList)
                            OR
                            (
                                Account.RR_Loyalty_Account_ID__c In: associatedLtyAccIdList
                                AND
                                Account.RecordType.DeveloperName = 'Commercial_Account_Type'
                            )
                        )
                AND Contact_Type__c = 'Other'
                AND Role__c = 'Rewards'
                AND Email <> null
                AND Inactive__c = false
                WITH USER_MODE
                ORDER BY Account.RecordType.DeveloperName DESC];
                
        //List<String> allContactIds = new List<String>();
        Map<String, Contact> ltyIdContMap = new Map<String, Contact>();
        for(Contact contact : rewardsContactList){
            allContactIds.add(contact.Id);
            allContactEmail.add(contact.Email);
            String databaseLastChr = contact.Account.SOURCE__c.right(3);
            if(databaseLastChr == 'LTY'){
                ltyIdContMap.put(contact.AccountId, contact);
            }
            else{
                ltyIdContMap.put(contact.Account.RR_Loyalty_Account_ID__c, contact);
            }
        }
        
        //Collect all user for contactIds  
        Map<String,User> contIdUserMap = new Map<String,User>(); 
        Map<String,User> nonMcfContEmailUserMap = new Map<String,User>(); 
        List<String> nonMcfContIdList = new List<String>();
        List<User> allMCFUsers = new List<User>();
        allMCFUsers = [Select Id, Email, ContactId, Portal_Country__c, LanguageLocaleKey, Contact.Email From User Where IsActive = true And ProfileId = :profileId AND Email In : allContactEmail WITH USER_MODE];
        
        for(User user : allMCFUsers){
            if(!allContactIds.contains(user.ContactId)){
                nonMcfContIdList.add(user.ContactId);
                nonMcfContEmailUserMap.put(user.Email, user);
            }
            else{
                contIdUserMap.put(user.ContactId, user);
            }
        }
                
        List<Contact> nonMcfContactList = [Select Id, Name, Email, GC_MCF_Created_Contact__c, Eligible_for_SMC__c From Contact Where Id In :nonMcfContIdList 
                			AND Email <> null
                			AND Inactive__c = false WITH USER_MODE];
        
        Map<String,Contact> contEmailContactMap = new Map<String,Contact>();
        for(Contact contact : nonMcfContactList){
            contEmailContactMap.put(contact.Email,contact);
        }
            
        Map<User, List<String>> userVppIdMap = new Map<User, List<String>>();
        List<Account> vppAccListToUpdate = new List<Account>();
        List<Contact> contListToUpdate = new List<Contact>();
        
        for(Account vppAcc : vppList){
            if(vppAcc.RR_Loyalty_Account_ID__c != null){
                //Vpp has LTY account associated with it
                String loyaltyId = vppIdLtyAccIdMap.get(vppAcc.Id);
                Contact associatedCont = ltyIdContMap.get(loyaltyId);
                if(associatedCont != null){
                    //userVppIdMap.put(contIdUserMap.get(associatedCont.Id),vppAcc.Id);
                    if(contIdUserMap.get(associatedCont.Id) != null){
                        if(!userVppIdMap.containsKey(contIdUserMap.get(associatedCont.Id))){
                            userVppIdMap.put(contIdUserMap.get(associatedCont.Id), new List<String>());
                        }
                        userVppIdMap.get(contIdUserMap.get(associatedCont.Id)).add(vppAcc.Id);
                        vppAcc.GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SENT;
                        vppAccListToUpdate.add(vppAcc);
                        
                        if(!contListToUpdate.contains(associatedCont)){
                            associatedCont.Eligible_for_SMC__c = true;
                            contListToUpdate.add(associatedCont);
                        }
                    }
                    else{
                        User associatedUser = nonMcfContEmailUserMap.get(associatedCont.Email);
                        if(associatedUser != null){
                            if(!userVppIdMap.containsKey(associatedUser)){
                                userVppIdMap.put(associatedUser, new List<String>());
                            }
                            userVppIdMap.get(associatedUser).add(vppAcc.Id);
                            Contact con = contEmailContactMap.get(associatedCont.Email);
                            if(con != null){
                                if(!contListToUpdate.contains(con)){
                                    con.Eligible_for_SMC__c = true;
                                    associatedCont.Eligible_for_SMC__c = true;
                                    contListToUpdate.add(con);
                                    contListToUpdate.add(associatedCont);
                                }
                                vppAcc.GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SENT;
                                vppAccListToUpdate.add(vppAcc);
                            }
                            else{
                                if(!contListToUpdate.contains(associatedCont)){
                                    associatedCont.Eligible_for_SMC__c = false;
                                    contListToUpdate.add(associatedCont);
                                }
                                vppAcc.GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SEND;
                                vppAccListToUpdate.add(vppAcc);
                            }
                        }
                        else{
                            vppAcc.GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SEND;
                            vppAccListToUpdate.add(vppAcc);
                        }
                    }
                }
                else{
                   	vppAcc.GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SEND;
                	vppAccListToUpdate.add(vppAcc);
                }
                
            }
            else{
                //Vpp does not have LTY account
                Contact associatedCont = vppIdContMap.get(vppAcc.Id);
                if(associatedCont != null){
                    User vppAssociatedUser = contIdUserMap.get(associatedCont.Id);
                    if(vppAssociatedUser != null){
                        if(!userVppIdMap.containsKey(vppAssociatedUser)){
                            userVppIdMap.put(vppAssociatedUser, new List<String>());
                        }
                        userVppIdMap.get(vppAssociatedUser).add(vppAcc.Id);
                        vppAcc.GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SENT;
                        vppAccListToUpdate.add(vppAcc);
                        
                        if(!contListToUpdate.contains(associatedCont)){
                            associatedCont.Eligible_for_SMC__c = true;
                            contListToUpdate.add(associatedCont);
                        }
                    }
                    else{
                        vppAssociatedUser = nonMcfContEmailUserMap.get(associatedCont.Email);
                        if(vppAssociatedUser != null){
                            if(!userVppIdMap.containsKey(vppAssociatedUser)){
                                userVppIdMap.put(vppAssociatedUser, new List<String>());
                            }
                            userVppIdMap.get(vppAssociatedUser).add(vppAcc.Id);
                            Contact con = contEmailContactMap.get(associatedCont.Email);
                            if(con != null){
                                if(!contListToUpdate.contains(con)){
                                    con.Eligible_for_SMC__c = true;
                                    associatedCont.Eligible_for_SMC__c = true;
                                    contListToUpdate.add(con);
                                    contListToUpdate.add(associatedCont);
                                }
                                vppAcc.GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SENT;
                                vppAccListToUpdate.add(vppAcc);
                            }
                            else{
                                if(!contListToUpdate.contains(associatedCont)){
                                    associatedCont.Eligible_for_SMC__c = false;
                                    contListToUpdate.add(associatedCont);
                                }
                                vppAcc.GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SEND;
                                vppAccListToUpdate.add(vppAcc);
                            }
                        }
                        else{
                            vppAcc.GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SEND;
                            vppAccListToUpdate.add(vppAcc);
                        }
                    }
                }
                else{
                    vppAcc.GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_SEND;
                    vppAccListToUpdate.add(vppAcc);
                }
                
            }            
            
        }
        
        	//System.debug('vppAccListToUpdate: '+ vppAccListToUpdate);
            //System.debug('userVppIdMap: '+ userVppIdMap);
            //System.debug('contListToUpdate: '+ contListToUpdate);
        	//Insert SMC record 
            if(!userVppIdMap.isEmpty()){
                try{
                    GC_RR_smcController.sendSMC(userVppIdMap, GC_Constants.CAT_CREDIT_SENT, 'CVR');
                } catch(Exception e){
                    System.debug('Error at line ' + String.valueOf(e.getLineNumber()) + ' while inserting MCF_Secure_Message_Center__c');
                }
            }
            
            //Update Certificate value for vpp accounts
            if(!vppAccListToUpdate.isEmpty()){
                try{
                    ssv.doUpdate(vppAccListToUpdate);
                } catch(Exception e){
                    System.debug('Error at line ' + String.valueOf(e.getLineNumber()) + ' while updating VPP account');
                }
            }  
            
            //Update Eligible for SMC field for Contacts associated with vpp
            if(!contListToUpdate.isEmpty()){
                try{
                    ssv.doUpdate(contListToUpdate);
                } catch(Exception e){
                    System.debug('Error at line ' + String.valueOf(e.getLineNumber()) + ' while updating Conact');
                }
            }

    }
    
     public void finish(Database.BatchableContext bc){
        system.debug('***End Time in Finish****'+system.now());
    } 
}