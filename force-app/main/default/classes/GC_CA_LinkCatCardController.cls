/*
<!--
- @author  CAT FI Perficient
- @date    27 NOV 2020
- @group 
-
- @description
- This Apex is used as Link Contract  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 27 NOV 2020     CAT FI Perficient(Amit Behere)          Initial Creation 
- SM - Code review
- 02 DEC 2021     fusteeb                                 Add OCA link per user story 9810. Refactor method to setMenuByCountry
- 28-OCT-2024     CAT FI Perficient (Clay Phillips)       US 52626
-->
*/
public with sharing class GC_CA_LinkCatCardController extends GC_CA_DomainLayer {
	private static String key='';
    //Show and Hide Link Cat Card // this is used by GC_CA_SummarySideBarMenu so dont remove unless it gets refactored
    @AuraEnabled
    public static Boolean showHideCatCardMenu() {
        try {
            Boolean showHideMenu = false;
            String menuType =
                GC_Utility.isCustomerPortalUser() ? 'Customer' :
                GC_Utility.isProspectivePortalUser() ? 'Prospective Customer' :
                GC_Utility.isCommercialCustomerPortalUser() ? 'Commercial Customer' :
                GC_Utility.isDealerPortalUser() ? 'Dealer' :
                GC_Utility.isInternalPortalUser() ? 'Internal' :
                GC_Utility.isGuestUser() ? 'Guest' : 'Unknown';
            // if we didn't get a locale from the Lightning component, grab it from the current user

            String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;

            // get the settings for the current country
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(GC_Utility.getCountryCode(locale));

            Main_Menu_Setting__mdt[] menuItemsToShow = new Main_Menu_Setting__mdt[] {};
            //Replaced SECURITY_ENFORCE with USER_MODE for US 52626-Clay Phillips 10/28/2024
            Main_Menu_Setting__mdt[] menuItems = [
                SELECT Label, Page_Reference__c, Sort_Order__c
                FROM Main_Menu_Setting__mdt
                WHERE Menu_Type__c =: menuType WITH USER_MODE
                ORDER BY Sort_Order__c ASC
            ];

            for (Main_Menu_Setting__mdt mi: menuItems) {
                // to omit a menuItem, continue the loop without adding to the list-to-show.
                if (settings.GC_CA_Enable_Cat_Card__c && mi.Page_Reference__c.containsIgnoreCase('gc-ca-list-cca')) {
                    showHideMenu = true;
                }
            }

            return showHideMenu;

        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'showHideCatCardMenu', '');
            throw new AuraHandledException(e.getMessage());
        }
    }


    // cant replace "showHideCatCardMenu" since its needed by GC_CA_SummarySideBarMenu 12/6/21
    // and OCA link User Story 9810 - fusteeb
    @AuraEnabled
    public static Map<String, Boolean> setMenuByCountry() {
        Map<String, Boolean> resultMap = new Map<String, Boolean>();
        
        try {
            String menuType =
                GC_Utility.isCustomerPortalUser() ? 'Customer' :
                GC_Utility.isProspectivePortalUser() ? 'Prospective Customer' :
                GC_Utility.isCommercialCustomerPortalUser() ? 'Commercial Customer' :
                GC_Utility.isDealerPortalUser() ? 'Dealer' :
                GC_Utility.isInternalPortalUser() ? 'Internal' :
                GC_Utility.isGuestUser() ? 'Guest' : 'Unknown';
            // if we didn't get a locale from the Lightning component, grab it from the current user

            String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;

            // get the settings for the current country
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(GC_Utility.getCountryCode(locale));

            Main_Menu_Setting__mdt[] menuItemsToShow = new Main_Menu_Setting__mdt[] {};
            //Replaced SECURITY_ENFORCE with USER_MODE for US 52626-Clay Phillips 10/28/2024
            Main_Menu_Setting__mdt[] menuItems = [
                SELECT Label, Page_Reference__c, Sort_Order__c
                FROM Main_Menu_Setting__mdt
                WHERE Menu_Type__c =: menuType WITH USER_MODE
                ORDER BY Sort_Order__c ASC
            ];

            if(settings.GC_Credit_Application_Enabled__c){
                // true or false for has OCA based on country
                resultMap.put('hasOCA', settings.GC_Credit_Application_Enabled__c);
            }

            if(settings.GC_CatCard_Application_Enabled__c){
                // true or false for has OCA based on country
                resultMap.put('hasCatCardOCA', settings.GC_CatCard_Application_Enabled__c);
            }

            if(settings.GC_RR_Enable_Rewards_Menu__c){
                resultMap.put('hasRewards', settings.GC_RR_Enable_Rewards_Menu__c);
            }
            if(settings.GC_RR_Enroll_Cat_Vantage__c){
                resultMap.put('hasEnroll', settings.GC_RR_Enroll_Cat_Vantage__c);
            }

            if(settings.GC_Insurance_Enable__c){
                resultMap.put('hasInsurance', settings.GC_Insurance_Enable__c);
            }

            
            resultMap.put('hascontract', true);


          for (Main_Menu_Setting__mdt mi: menuItems) {
              //  ? why do we need to check the menu items too?
               if (settings.GC_CA_Enable_Cat_Card__c && mi.Page_Reference__c.containsIgnoreCase('gc-ca-list-cca')) {
                  resultMap.put('hasCatCard', true);
                   break; // break the loop if/when we find it
               } else {
                  resultMap.put('hasCatCard', false);
              }
          }

            return resultMap;

        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'setMenuByCountry', '');
            throw new AuraHandledException(e.getMessage());
        }
    }

    
    @AuraEnabled
    public static GC_Utility.DetailedResponse isEligible(String token) {
        try{
            String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);

            //system.debug(decryptedString + 'decryptedString');
            
            // Parse the JSON string back to an object if necessary
            Map<String, Object> payloadMap;
            try {
                payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            } catch (Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                return GC_CA_Utility.initialiseResponse(false, Label.GC_CA_AccountNotFound);
            }
            //system.debug(payloadMap + 'payloadMap');

            // Extract and cast the values
            Boolean authorized = (Boolean) payloadMap.get('authorized');
            String cardName = (String) payloadMap.get('cardName');
            String cardNumber = (String) payloadMap.get('cardNumber');
            
            // Continue with the rest of your logic...
            
            List<Account> accList = new List<Account>();
            List<Account> accountPresentList = new List<Account>();
            GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
            User currentUser = new User();
            currentUser.Id = UserInfo.getUserId();
            String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            if (isAccountExists(cardNumber.replace('-', '').replace(' ', ''), cardName.toUpperCase().trim(), accountPresentList)) {
                System.debug('Sharing is Already Added');
                return GC_CA_Utility.initialiseResponse(false, Label.GC_CA_AlreadyCardLink);
            } else {
                // accList value will be set by the below method which can be used in sharing  
                response = GC_CA_Utility.isEligibleCommercialAccount(accList, cardNumber, cardName, authorized, locale); 
            }
            
            if (response.isSuccess != null && response.isSuccess) {
                
                // Add Sharing
                GC_CA_Utility.createAccountShare(currentUser, accList[0]);
                
                //Update Contact's Account of it is prospect //Added this conditon on 02 June 2021 Amit Behere
                if(GC_Utility.isProspectivePortalUser()){
                    // Added for US 51673 to restrict multiple attempts : SV
                    if(!accList.isEmpty() && accList!=null){
                        if(MCF_Rate_Limit_Utility.requestLogExceedsLimit()){
                            response.message =system.Label.GC_RequestLimitErrorMessage;
                            return response;
                        }
                        //End US 51673 SV
                        //18644 san - portal role optimization change to not delete or replace the prospect account. 05 Jan 2023
                        
                        // GC_CA_Utility.updateContactsAccount(accList[0]);  
                        GC_CA_Utility.addAccountToAccountContactRelationship(accList[0].Id);  
                        
                    }
                } else {
                    //this is used to add account to AccountContactRelationship on contact
                    if(!accList.isEmpty() && accList!=null){
                        GC_CA_Utility.addAccountToAccountContactRelationship(accList[0].Id);  
                    }
                }
            }
            
            return response;
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'isEligible', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    

    // check given Account exist or not on basis of Card Number and Card Name and return account record with sharing
    private static Boolean isAccountExists(String cardNumber, String cardName, List < Account > accountPresentList) {
        try {
            List < Account > accountList = new List < Account > ();
            Account accObj = new Account();
            if (cardNumber != null && cardName != null) {
                // shankar.V updated to static query and not using any other fields in the query at other places
        	    /*QueryEditor accountQueryResult = new QueryEditor('Account', ' WHERE CCAN__c =  \'' + cardNumber + '\'' + ' WITH USER_MODE');// Removed CardName for ALM 3196
                accountList = (List < Account > ) accountQueryResult.ResultSet;*/
                accountList = [SELECT Id from Account where CCAN__c =: cardNumber WITH USER_MODE];
                System.debug(accountList);
                if (accountList.size() != 0) {
                    accObj = accountList[0];
                    accountPresentList.add(accObj);
                    return true;
                }

            } else {
                System.debug('Card Number or Card Name is Null');
                System.debug('cardNumber>>' + cardNumber);
                System.debug('cardName>>' + cardName);

            }
            return false;

        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'isAccountExists', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    //used to check and is any contract link or not. And used in gc_CA_RefreshContractAfterLink LWC
    @AuraEnabled
    public static Boolean isContractLink(){
        try{
            Integer retailAccountCount=0;
            retailAccountCount=GC_Utility.getRetailAccountCount();
            if(retailAccountCount>0){
                return true;
            } else {
                return false;
            }
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'isContractLink', '');
            throw new AuraHandledException(e.getMessage());
        }
    }

    /** to below methods getOCAStatus() and getCCID() Tech Debt - checkmarx validation not added - Not sure about the usage*/
    @AuraEnabled
    public static String getOCAStatus() {
        try{
            String status = '';
            //Added WITH USER_MODE for US 52626-Clay Phillips 10/28/2024
            Id accId = [SELECT Id, Contact.AccountId,Contact.Account.Name FROM User WHERE Id = :UserInfo.getUSerId() WITH USER_MODE].Contact.AccountId;
             Account acc = GC_OCA_Utils.getAccountByID(accId);
            String ocaStatus = Admin_Setting__c.getInstance('OCA_Status').text_value__c;
            //Added WITH USER_MODE for US 52626-Clay Phillips 10/28/2024
            List<Online_Credit_Application__c> ocaRec =[select id,Status__c from Online_Credit_Application__c where account__c =  :accId and Status__c  <> 'To be Deleted' WITH USER_MODE limit 1];
            TA_Country__c taCountry = GC_Utility.getCountrySettings(); //Added under story :62847 to fetch the country settings
            
            if(ocaRec.size()>0)
                status = ocaRec[0].status__c; 
                //Added condition for AU as part of story 62847
                if(acc.Billing_Country_OCA__c =='US' ||(taCountry.Enable_Dual_Design__c && acc.Billing_Country_OCA__c =='AU')){
                  return 'dual';
            }
             else   if(status !=null && status !='' && ocaStatus!=null && ocaStatus!='')
            {
                List<String> arrStatus = ocaStatus.split('\\,');
                if(arrStatus.contains(status)){
                return 'final';
                } 
                else
                {
                    return 'process';
                }
            }
            return 'process';
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getOCAStatus', '');
            throw new AuraHandledException(e.getMessage());
        }
    }


    @AuraEnabled
    public static String getCCID() {
        try{
            String ccid;
            Id currentcontactid = GC_Utility.currentUser.ContactId;
            //Added WITH USER_MODE for US 52626-Clay Phillips 10/28/2024
            Contact contact = [SELECT Id, Contact.RR_CCID__c from Contact WHERE Id = :currentcontactid WITH USER_MODE LIMIT 1];
            ccid = contact.RR_CCID__c;
            system.debug(ccid + 'ccid');
            
            return ccid;
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getCCID', '');
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true) 
    public static String getCustomSettings(){
        try{
            String ocaURL = Admin_Setting__c.getInstance('OCA_URL_CAT').text_value__c;
            if(ocaURL != null && ocaURL != '') 
            return ocaURL;
            else
            return 'gc-oca-tab';
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getCustomSettings', '');
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String getCantProvideAccessCustomLabel(){
        try{
            Id userId = UserInfo.getUserId();
            List<User> userData = new List<User>();
            //Added WITH USER_MODE for US 52626-Clay Phillips 10/28/2024
            userData = [SELECT Portal_Country__c FROM User WHERE Id =: userId WITH USER_MODE];
            String userPortalCountry = userData[0].Portal_Country__c;
            // Get the Cat Vantage Support number and email
            TA_Country__c userSupportData = new TA_Country__c(); 
            //Added WITH USER_MODE for US 52626-Clay Phillips 10/28/2024
            userSupportData = [SELECT Id,
                                    GC_RR_Cat_Vantage_Rewards_Email__c,
                                    GC_RR_Cat_Vantage_Support_Phone_Number__c
                                    FROM TA_Country__c
                                    WHERE Country_Code__c = :userPortalCountry
                                    WITH USER_MODE
                                    LIMIT 1];
            String supportPhone = userSupportData.GC_RR_Cat_Vantage_Support_Phone_Number__c;
            String supportEmail = userSupportData.GC_RR_Cat_Vantage_Rewards_Email__c;
            String accessLabel = String.valueOf(System.Label.GC_RR_Cant_Provide_Access);
            List<String> labelParameters = new List<String>{supportPhone, supportEmail};
            String customLabel = String.format(accessLabel, labelParameters);

            return customLabel;
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getCantProvideAccessCustomLabel', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
}