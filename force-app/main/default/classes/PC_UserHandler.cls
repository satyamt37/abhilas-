public class PC_UserHandler { 
    public Static boolean runTrigger = true;
    
    public static void stopTrigger() {
        runTrigger = false;
    }
    
    public static boolean executeTrigger() {
        return runTrigger;
    }
    
    public static void pushUserValuesToContact(Map<Id, User> newMap, Map<Id, User> oldMap){
        User usr;
        Contact oldCT;
        List<Contact> oldCTList = new List<Contact>();
        Contact ct; 
        system.debug('Contact ID newMap' + newMap);
        system.debug('User - Contact ID oldMap' + oldMap);
        
        List<Contact> contactsToUpdate = new List<Contact>();
        
        for(Id uId : newMap.keySet()){
            // Avoid updating on user activation/deactivation and username change. Need to avoid mixed DML exception
            if(oldMap == null || newMap.get(uId).isActive != oldMap.get(uId).isActive || oldMap.get(uId).Username != newMap.get(uId).Username) {
                continue;
            }
            usr = newMap.get(uId);
            
            if(usr.contactId != NULL ) {    // Check user Contact ID for null Avinash INC1461419
                oldCTList = [SELECT Id, Name, MobilePhone, Email, PC_Email_Alert_1__c, PC_Email_Alert_2__c, PC_Email_Alert_3__c, PC_Email_Alert_4__c, 
                             PC_Email_Alert_5__c, PC_Email_Alert_6__c, PC_Email_Alert_7__c, PC_Email_Alert_8__c, PC_Email_Alert_9__c, PC_Email_Alert_10__c, 
                             PC_Text_Alert_1__c, PC_Text_Alert_2__c, PC_Text_Alert_3__c, PC_Text_Alert_4__c, PC_Text_Alert_5__c, PC_Text_Alert_6__c, 
                             PC_Text_Alert_7__c, PC_Text_Alert_8__c, PC_Text_Alert_9__c, PC_Text_Alert_10__c,PC_Email_Alert_11__c, PC_Text_Alert_11__c, 
                             PC_Email_Alert_12__c, PC_Text_Alert_12__c, Dealer_Unsubscribe__c, Unsubscribe__c,PC_Email_Alert_13__c	
                             FROM Contact WHERE id =: usr.contactId LIMIT 1];
                
                if(oldCTList != null && oldCTList.size() > 0){
                    // we can continue
                    oldCT = oldCTList[0];
                } else {
                    return;
                }
                
                ct = new Contact();
                ct.Id = usr.contactId;
                ct.Email = usr.Email;
                ct.MobilePhone = usr.MobilePhone;
                // BFX 24629 Code Change Starts
                ct.Mobile_Country_Code__c=usr.Mobile_Country_Code__c;
                //BFX 24629 Code Change Ends
                //ct.Contact_Portal_Country__c = usr.Portal_Country__c;
                //ct.Portal_User_Id__c = usr.Id;
                system.debug('CT is: ' + ct);
                System.debug('oldCT: ' + oldCT);        
                System.debug('user email1: ' + usr.AlertsEmail1__c );
                
                // we're not keeping the user record up to date, so we have to compare old Contact values instead
                if(usr.AlertsEmail1__c != oldCT.PC_Email_Alert_1__c || 
                   usr.AlertsText1__c != oldCT.PC_Text_Alert_1__c) 
                {
                    ct.PC_Email_Alert_1__c = usr.AlertsEmail1__c; 
                    ct.PC_Text_Alert_1__c = usr.AlertsText1__c;
                    ct.PC_Alert1_LastModified__c = usr.Id;  
                    ct.PC_Alert1_ModifiedTime__c = DateTime.now();
                    ct.Unsubscribe__c = false;  // need to uncheck the unsubscribe box if the user has now decided they do want alerts
                }
                
                if(usr.AlertsEmail2__c != oldCT.PC_Email_Alert_2__c || 
                   usr.AlertsText2__c != oldCT.PC_Text_Alert_2__c) 
                {
                    ct.PC_Email_Alert_2__c = usr.AlertsEmail2__c; 
                    ct.PC_Text_Alert_2__c = usr.AlertsText2__c;
                    ct.PC_Alert2_LastModified__c = usr.Id;  
                    ct.PC_Alert2_ModifiedTime__c = DateTime.now();
                    ct.Unsubscribe__c = false;
                }
                
                if(usr.AlertsEmail3__c != oldCT.PC_Email_Alert_3__c || 
                   usr.AlertsText3__c != oldCT.PC_Text_Alert_3__c) 
                {
                    ct.PC_Email_Alert_3__c = usr.AlertsEmail3__c; 
                    ct.PC_Text_Alert_3__c = usr.AlertsText3__c;
                    ct.PC_Alert3_LastModified__c = usr.Id;  
                    ct.PC_Alert3_ModifiedTime__c = DateTime.now();
                    ct.Unsubscribe__c = false;
                }
                
                if(usr.AlertsEmail4__c != oldCT.PC_Email_Alert_4__c || 
                   usr.AlertsText4__c != oldCT.PC_Text_Alert_4__c) 
                {
                    ct.PC_Email_Alert_4__c = usr.AlertsEmail4__c; 
                    ct.PC_Text_Alert_4__c = usr.AlertsText4__c;
                    ct.PC_Alert4_LastModified__c = usr.Id;  
                    ct.PC_Alert4_ModifiedTime__c = DateTime.now();
                    ct.Unsubscribe__c = false;
                }
                
                if(usr.AlertsEmail5__c != oldCT.PC_Email_Alert_5__c || 
                   usr.AlertsText5__c != oldCT.PC_Text_Alert_5__c) 
                {
                    ct.PC_Email_Alert_5__c = usr.AlertsEmail5__c; 
                    ct.PC_Text_Alert_5__c = usr.AlertsText5__c;
                    ct.PC_Alert5_LastModified__c = usr.Id;  
                    ct.PC_Alert5_ModifiedTime__c = DateTime.now();
                    ct.Unsubscribe__c = false;
                }
                
                if(usr.AlertsEmail6__c != oldCT.PC_Email_Alert_6__c || 
                   usr.AlertsText6__c != oldCT.PC_Text_Alert_6__c) 
                {
                    ct.PC_Email_Alert_6__c = usr.AlertsEmail6__c; 
                    ct.PC_Text_Alert_6__c = usr.AlertsText6__c;
                    ct.PC_Alert6_LastModified__c = usr.Id;  
                    ct.PC_Alert6_ModifiedTime__c = DateTime.now();
                    ct.Unsubscribe__c = false;
                }
                
                if(usr.AlertsEmail7__c != oldCT.PC_Email_Alert_7__c || 
                   usr.AlertsText7__c != oldCT.PC_Text_Alert_7__c) 
                {
                    ct.PC_Email_Alert_7__c = usr.AlertsEmail7__c; 
                    ct.PC_Text_Alert_7__c = usr.AlertsText7__c;
                    ct.PC_Alert7_LastModified__c = usr.Id;  
                    ct.PC_Alert7_ModifiedTime__c = DateTime.now();
                    ct.Unsubscribe__c = false;
                }
                
                if(usr.AlertsEmail8__c != oldCT.PC_Email_Alert_8__c || 
                   usr.AlertsText8__c != oldCT.PC_Text_Alert_8__c) 
                {
                    ct.PC_Email_Alert_8__c = usr.AlertsEmail8__c; 
                    ct.PC_Text_Alert_8__c = usr.AlertsText8__c;
                    ct.PC_Alert8_LastModified__c = usr.Id;  
                    ct.PC_Alert8_ModifiedTime__c = DateTime.now();
                    ct.Dealer_Unsubscribe__c = false;
                }
                
                if(usr.AlertsEmail9__c != oldCT.PC_Email_Alert_9__c || 
                   usr.AlertsText9__c != oldCT.PC_Text_Alert_9__c) 
                {
                    ct.PC_Email_Alert_9__c = usr.AlertsEmail9__c; 
                    ct.PC_Text_Alert_9__c = usr.AlertsText9__c;
                    ct.PC_Alert9_LastModified__c = usr.Id;  
                    ct.PC_Alert9_ModifiedTime__c = DateTime.now();
                    ct.Dealer_Unsubscribe__c = false;
                }
                
                if(usr.AlertsEmail10__c != oldCT.PC_Email_Alert_10__c || 
                   usr.AlertsText10__c != oldCT.PC_Text_Alert_10__c) 
                {
                    ct.PC_Email_Alert_10__c = usr.AlertsEmail10__c; 
                    ct.PC_Text_Alert_10__c = usr.AlertsText10__c;
                    ct.PC_Alert10_LastModified__c = usr.Id;  
                    ct.PC_Alert10_ModifiedTime__c = DateTime.now();
                    ct.Dealer_Unsubscribe__c = false;
                }
                
                if(usr.AlertsEmail11__c != oldCT.PC_Email_Alert_11__c || 
                   usr.AlertsText11__c != oldCT.PC_Text_Alert_11__c) 
                {
                    ct.PC_Email_Alert_11__c = usr.AlertsEmail11__c; 
                    ct.PC_Text_Alert_11__c = usr.AlertsText11__c;
                    ct.PC_Alert11_LastModified__c = usr.Id;  
                    ct.PC_Alert11_ModifiedTime__c = DateTime.now();
                    ct.Unsubscribe__c = false;  // need to uncheck the unsubscribe box if the user has now decided they do want alerts
                }
                
                if(usr.AlertsEmail12__c != oldCT.PC_Email_Alert_12__c || 
                   usr.AlertsText12__c != oldCT.PC_Text_Alert_12__c) 
                {
                    ct.PC_Email_Alert_12__c = usr.AlertsEmail12__c; 
                    ct.PC_Text_Alert_12__c = usr.AlertsText12__c;
                    ct.PC_Alert12_LastModified__c = usr.Id;  
                    ct.PC_Alert12_ModifiedTime__c = DateTime.now();
                    ct.Unsubscribe__c = false;  // need to uncheck the unsubscribe box if the user has now decided they do want alerts
                }
                
                if(usr.AlertsEmail13__c != oldCT.PC_Email_Alert_13__c) 
                {
                    ct.PC_Email_Alert_13__c	 = usr.AlertsEmail13__c; 
                    ct.Unsubscribe__c = false;  // need to uncheck the unsubscribe box if the user has now decided they do want alerts
                }
                
                
                System.debug('Should update contact: ' + ct.Id + ' to email from user: ' + usr.Email);
                contactsToUpdate.add(ct);
            }
            
        }
        if (contactsToUpdate.size()>0){
            Database.update(contactsToUpdate);
        }
        
    }
    
    @future
    public static void contactsToUpdate (List<Id> userIds) {
        List<Contact> oldCTList = new List<Contact>();
        
        
        //Database.update(contactsToUpdate);
        
    }
    
    /*
* LastmodifiedValuesToContact()
*       Update the last modified date and user for any preference center field update on Contact.
*   Also, check if we should trigger the double opt-in API for mobile phones.
*/
    public static void LastmodifiedValuesToContact(Map<Id, Contact> newMap, Map<Id, Contact> oldMap){
        Contact ct;
        Boolean getsTextAlerts;
        Boolean hasAddedTextAlert;
        Id uID = UserInfo.getUserId();
        List<Contact> contactsToUpdate = new List<Contact>();
        
        system.debug('User - Contact ID' + uID);
        system.debug('Contact ID newMap' + newMap);
        system.debug('User - Contact ID oldMap' + oldMap);
        
        for(Id cId : newMap.keySet()){
            getsTextAlerts = false;
            hasAddedTextAlert = false;
            ct = new Contact(id = cId, Unsubscribe__c = newMap.get(cId).Unsubscribe__c, Dealer_Unsubscribe__c = newMap.get(cId).Dealer_Unsubscribe__c );
            
            if((newMap.get(cId).Unsubscribe__c == true || newMap.get(cId).Dealer_Unsubscribe__c == true)){        
                system.debug('Unsubscribe Contact ID: ' + ct);
                unsubscribeAll(ct);
            }
            
            // determine if we should send text if the phone changes
            getsTextAlerts = newMap.get(cId).PC_Text_Alert_1__c ? TRUE : getsTextAlerts;
            if(newMap.get(cId).PC_Text_Alert_1__c != oldMap.get(cId).PC_Text_Alert_1__c ||
               newMap.get(cId).PC_Email_Alert_1__c != oldMap.get(cID).PC_Email_Alert_1__c)
            {
                // handle the last modified requirement regardless 
                ct.PC_Alert1_LastModified__c = uID;  
                ct.PC_Alert1_ModifiedTime__c = DateTime.now();
                
                if(newMap.get(cId).PC_Text_Alert_1__c != oldMap.get(cId).PC_Text_Alert_1__c && newMap.get(cId).PC_Text_Alert_1__c){
                    // determine if we should send text iff the the phone is the same, but adds an alert
                    hasAddedTextAlert = TRUE;
                }
            }
            
            getsTextAlerts = newMap.get(cId).PC_Text_Alert_2__c ? TRUE : getsTextAlerts;
            if(newMap.get(cId).PC_Text_Alert_2__c != oldMap.get(cId).PC_Text_Alert_2__c ||
               newMap.get(cId).PC_Email_Alert_2__c != oldMap.get(cID).PC_Email_Alert_2__c)
            {
                ct.PC_Alert2_LastModified__c = uID;  
                ct.PC_Alert2_ModifiedTime__c = DateTime.now();
                
                if(newMap.get(cId).PC_Text_Alert_2__c != oldMap.get(cId).PC_Text_Alert_2__c && newMap.get(cId).PC_Text_Alert_2__c){
                    hasAddedTextAlert = TRUE;                    
                }
            }
            
            getsTextAlerts = newMap.get(cId).PC_Text_Alert_3__c ? TRUE : getsTextAlerts;
            if(newMap.get(cId).PC_Text_Alert_3__c != oldMap.get(cId).PC_Text_Alert_3__c ||
               newMap.get(cId).PC_Email_Alert_3__c != oldMap.get(cID).PC_Email_Alert_3__c)
            {
                ct.PC_Alert3_LastModified__c = uID;  
                ct.PC_Alert3_ModifiedTime__c = DateTime.now();
                
                if(newMap.get(cId).PC_Text_Alert_3__c != oldMap.get(cId).PC_Text_Alert_3__c && newMap.get(cId).PC_Text_Alert_3__c){
                    hasAddedTextAlert = TRUE;                    
                }
            }
            
            getsTextAlerts = newMap.get(cId).PC_Text_Alert_4__c ? TRUE : getsTextAlerts;
            if(newMap.get(cId).PC_Text_Alert_4__c != oldMap.get(cId).PC_Text_Alert_4__c ||
               newMap.get(cId).PC_Email_Alert_4__c != oldMap.get(cID).PC_Email_Alert_4__c)
            {
                ct.PC_Alert4_LastModified__c = uID;  
                ct.PC_Alert4_ModifiedTime__c = DateTime.now();
                
                if(newMap.get(cId).PC_Text_Alert_4__c != oldMap.get(cId).PC_Text_Alert_4__c && newMap.get(cId).PC_Text_Alert_4__c){
                    hasAddedTextAlert = TRUE;                    
                }
            }
            
            getsTextAlerts = newMap.get(cId).PC_Text_Alert_5__c ? TRUE : getsTextAlerts;
            if(newMap.get(cId).PC_Text_Alert_5__c != oldMap.get(cId).PC_Text_Alert_5__c ||
               newMap.get(cId).PC_Email_Alert_5__c != oldMap.get(cID).PC_Email_Alert_5__c)
            {
                ct.PC_Alert5_LastModified__c = uID;  
                ct.PC_Alert5_ModifiedTime__c = DateTime.now();
                
                if(newMap.get(cId).PC_Text_Alert_5__c != oldMap.get(cId).PC_Text_Alert_5__c && newMap.get(cId).PC_Text_Alert_5__c){
                    hasAddedTextAlert = TRUE;                    
                }
            }
            
            getsTextAlerts = newMap.get(cId).PC_Text_Alert_6__c ? TRUE : getsTextAlerts;
            if(newMap.get(cId).PC_Text_Alert_6__c != oldMap.get(cId).PC_Text_Alert_6__c ||
               newMap.get(cId).PC_Email_Alert_6__c != oldMap.get(cID).PC_Email_Alert_6__c)
            {
                ct.PC_Alert6_LastModified__c = uID;  
                ct.PC_Alert6_ModifiedTime__c = DateTime.now();
                
                if(newMap.get(cId).PC_Text_Alert_6__c != oldMap.get(cId).PC_Text_Alert_6__c && newMap.get(cId).PC_Text_Alert_6__c){
                    hasAddedTextAlert = TRUE;                    
                }
            }
            
            getsTextAlerts = newMap.get(cId).PC_Text_Alert_7__c ? TRUE : getsTextAlerts;
            if(newMap.get(cId).PC_Text_Alert_7__c != oldMap.get(cId).PC_Text_Alert_7__c ||
               newMap.get(cId).PC_Email_Alert_7__c != oldMap.get(cID).PC_Email_Alert_7__c)
            {
                ct.PC_Alert7_LastModified__c = uID;  
                ct.PC_Alert7_ModifiedTime__c = DateTime.now();
                
                if(newMap.get(cId).PC_Text_Alert_7__c != oldMap.get(cId).PC_Text_Alert_7__c && newMap.get(cId).PC_Text_Alert_7__c){
                    hasAddedTextAlert = TRUE;                    
                }
            }
            
            getsTextAlerts = newMap.get(cId).PC_Text_Alert_8__c ? TRUE : getsTextAlerts;
            if(newMap.get(cId).PC_Text_Alert_8__c != oldMap.get(cId).PC_Text_Alert_8__c ||
               newMap.get(cId).PC_Email_Alert_8__c != oldMap.get(cID).PC_Email_Alert_8__c)
            {
                ct.PC_Alert8_LastModified__c = uID;  
                ct.PC_Alert8_ModifiedTime__c = DateTime.now();
                
                if(newMap.get(cId).PC_Text_Alert_8__c != oldMap.get(cId).PC_Text_Alert_8__c && newMap.get(cId).PC_Text_Alert_8__c){
                    hasAddedTextAlert = TRUE;                    
                }
            }
            
            getsTextAlerts = newMap.get(cId).PC_Text_Alert_9__c ? TRUE : getsTextAlerts;
            if(newMap.get(cId).PC_Text_Alert_9__c != oldMap.get(cId).PC_Text_Alert_9__c ||
               newMap.get(cId).PC_Email_Alert_9__c != oldMap.get(cID).PC_Email_Alert_9__c)
            {
                ct.PC_Alert9_LastModified__c = uID;  
                ct.PC_Alert9_ModifiedTime__c = DateTime.now();
                
                if(newMap.get(cId).PC_Text_Alert_9__c != oldMap.get(cId).PC_Text_Alert_9__c && newMap.get(cId).PC_Text_Alert_9__c){
                    hasAddedTextAlert = TRUE;                    
                }
            }
            
            getsTextAlerts = newMap.get(cId).PC_Text_Alert_10__c ? TRUE : getsTextAlerts;
            if(newMap.get(cId).PC_Text_Alert_10__c != oldMap.get(cId).PC_Text_Alert_10__c ||
               newMap.get(cId).PC_Email_Alert_10__c != oldMap.get(cID).PC_Email_Alert_10__c)
            {
                ct.PC_Alert10_LastModified__c = uID;  
                ct.PC_Alert10_ModifiedTime__c = DateTime.now();
                
                if(newMap.get(cId).PC_Text_Alert_10__c != oldMap.get(cId).PC_Text_Alert_10__c && newMap.get(cId).PC_Text_Alert_10__c){
                    hasAddedTextAlert = TRUE;                    
                }
            }
            
            getsTextAlerts = newMap.get(cId).PC_Text_Alert_11__c ? TRUE : getsTextAlerts;
            if(newMap.get(cId).PC_Text_Alert_11__c != oldMap.get(cId).PC_Text_Alert_11__c ||
               newMap.get(cId).PC_Email_Alert_11__c != oldMap.get(cID).PC_Email_Alert_11__c)
            {
                // handle the last modified requirement regardless 
                ct.PC_Alert11_LastModified__c = uID;  
                ct.PC_Alert11_ModifiedTime__c = DateTime.now();
                
                if(newMap.get(cId).PC_Text_Alert_11__c != oldMap.get(cId).PC_Text_Alert_11__c && newMap.get(cId).PC_Text_Alert_11__c){
                    // determine if we should send text iff the the phone is the same, but adds an alert
                    hasAddedTextAlert = TRUE;
                }
            }
            
            getsTextAlerts = newMap.get(cId).PC_Text_Alert_12__c ? TRUE : getsTextAlerts;
            if(newMap.get(cId).PC_Text_Alert_12__c != oldMap.get(cId).PC_Text_Alert_12__c ||
               newMap.get(cId).PC_Email_Alert_12__c != oldMap.get(cID).PC_Email_Alert_12__c)
            {
                // handle the last modified requirement regardless 
                ct.PC_Alert12_LastModified__c = uID;  
                ct.PC_Alert12_ModifiedTime__c = DateTime.now();
                
                if(newMap.get(cId).PC_Text_Alert_12__c != oldMap.get(cId).PC_Text_Alert_12__c && newMap.get(cId).PC_Text_Alert_12__c){
                    // determine if we should send text iff the the phone is the same, but adds an alert
                    hasAddedTextAlert = TRUE;
                }
            }
            
            if(newMap.get(cId).MobilePhone != oldMap.get(cId).MobilePhone){                
                //callRemovePhoneAPI(cId, oldMap.get(cId).MobilePhone); // always remove the old phone// Determined not needed so far
                if(getsTextAlerts){
                    // handle the case where the phone is new
                    callOptInAPI(cId, newMap.get(cId).MobilePhone);
                }
            } else if(hasAddedTextAlert){ // note we need else if so that this doesn't happen in both cases
                // handle the case where the text alert is new
                callOptInAPI(cId, newMap.get(cId).MobilePhone);
            }
            if(newMap.get(cId).PC_Email_Alert_13__c != oldMap.get(cId).PC_Email_Alert_13__c)
            {
                ct.SMA_Last_Modified_By__c = uID;  
                ct.SMA_Last_Modified_Time__c = DateTime.now();
            }
            contactsToUpdate.add(ct);
        }
        System.debug('LastmodifiedValuesToContact method: Should update contact: ' + ct.Id );
        stopTrigger();
        Database.update(contactsToUpdate);        
    }
    
    /*
*   unsubscribeAll()
*@param Contact ct - the contact to unsubscribe 
* 1. uncheck all the boxes
* 2. update the last modified
* 3. update the contact record
*/
    public static void unsubscribeAll(Contact ct){
        if(ct.Unsubscribe__c){
            // handle unsubscribing the customer fields
            ct.PC_Text_Alert_1__c = false;
            ct.PC_Text_Alert_2__c = false;
            ct.PC_Text_Alert_3__c = false;
            ct.PC_Text_Alert_4__c = false;
            ct.PC_Text_Alert_5__c = false;
            ct.PC_Text_Alert_6__c = false;
            ct.PC_Text_Alert_7__c = false;
            ct.PC_Text_Alert_11__c = false;
            ct.PC_Text_Alert_12__c = false;
            
            ct.PC_Email_Alert_1__c = false;
            ct.PC_Email_Alert_2__c = false;
            ct.PC_Email_Alert_3__c = false;
            ct.PC_Email_Alert_4__c = false;
            ct.PC_Email_Alert_5__c = false;
            ct.PC_Email_Alert_6__c = false;
            ct.PC_Email_Alert_7__c = false;
            ct.PC_Email_Alert_11__c = false;
            ct.PC_Email_Alert_12__c = false;
            
            ct.PC_Alert1_LastModified__c = UserInfo.getUserId();
            ct.PC_Alert2_LastModified__c = UserInfo.getUserId();
            ct.PC_Alert3_LastModified__c = UserInfo.getUserId();
            ct.PC_Alert4_LastModified__c = UserInfo.getUserId();
            ct.PC_Alert5_LastModified__c = UserInfo.getUserId();
            ct.PC_Alert6_LastModified__c = UserInfo.getUserId();
            ct.PC_Alert7_LastModified__c = UserInfo.getUserId();
            ct.PC_Alert11_LastModified__c = UserInfo.getUserId();
            ct.PC_Alert12_LastModified__c = UserInfo.getUserId();
            
            ct.PC_Alert1_ModifiedTime__c = DateTime.now();
            ct.PC_Alert2_ModifiedTime__c = DateTime.now();
            ct.PC_Alert3_ModifiedTime__c = DateTime.now();
            ct.PC_Alert4_ModifiedTime__c = DateTime.now();
            ct.PC_Alert5_ModifiedTime__c = DateTime.now();
            ct.PC_Alert6_ModifiedTime__c = DateTime.now();
            ct.PC_Alert7_ModifiedTime__c = DateTime.now();
            ct.PC_Alert11_ModifiedTime__c = DateTime.now();
            ct.PC_Alert12_ModifiedTime__c = DateTime.now();
            
            ct.PC_CustUnsub_LastModified__c = UserInfo.getUserId();
            ct.PC_CustUnsub_ModifiedTime__c = DateTime.now();
            
            
        } else if(ct.Dealer_Unsubscribe__c) {
            // h andle unsubscribing the dealer fields
            ct.PC_Text_Alert_8__c = false;
            ct.PC_Text_Alert_9__c = false;
            ct.PC_Text_Alert_10__c = false;
            
            ct.PC_Email_Alert_8__c = false;
            ct.PC_Email_Alert_9__c = false;
            ct.PC_Email_Alert_10__c = false;            
            
            ct.PC_Alert8_LastModified__c = UserInfo.getUserId();
            ct.PC_Alert9_LastModified__c = UserInfo.getUserId();
            ct.PC_Alert10_LastModified__c = UserInfo.getUserId();
            
            ct.PC_Alert8_ModifiedTime__c = DateTime.now();
            ct.PC_Alert9_ModifiedTime__c = DateTime.now();
            ct.PC_Alert10_ModifiedTime__c = DateTime.now();
            
            ct.PC_DealerUnsub_LastModified__c = UserInfo.getUserId();
            ct.PC_DealerUnsub_ModifiedTime__c = DateTime.now();
        }        
        
        System.debug('unsubscribeAll method: Should update contact: ' + ct.Id );
        stopTrigger();
        Database.update(ct);   
    }
    /*
    *   callRemovePhoneAPI()
    *       **Determined this isn't needed right now. 
            *       Remove an existing mobile phone contact from MobileConnect
            *@param String ct - the contact Id to operate on 
            *@param String mPhone - the phone number to opt out.
            * 1. Call out for auth token
            * 2. Parse the token from the response
            * 3. Get contact info
            * 3. Get contact's portal country's phone code from TA Country
            * 4. Call out to SMS service 
            * 
            @future(callout=true)
            public static void callRemovePhoneAPI(String cId, String mPhone){
            String token;
            String messageText;
            String endpoint; 
            String contentType;
            String crmiId;
            String acctCountry;
            String phoneCountryCode;
            String phone;
            TA_Country__c userCountryDetails;
            Contact ct;
            
            endpoint = GP_Properties__c.getInstance('PC_AuthV2URL').Long_Value__c;
            contentType = GP_Properties__c.getInstance('PC_AuthV2ContentType').Long_Value__c;
            HttpRequest req1 = new HttpRequest();
            req1.setMethod('POST');
            req1.setHeader('Content-Type', contentType);
            req1.setEndpoint(endpoint);        
            req1.setBody(buildURLEncode());
            
            Http http1 = new Http();
            HttpResponse res1 = new HttpResponse();
            try {
            res1 = http1.send(req1);            
            } catch (System.CalloutException e) {
            System.debug('Callout error: ' + e);
            System.debug(res1.toString());
            }
            
            if(res1 == null){
            System.debug('PC_UserHandler.callRemovePhoneAPI -- exiting with null auth call response');
            return;
            }
            
            token = parseTokenResp(res1.getBody());
            System.debug('+++ token is: ' + token);
            
            ct = [SELECT Id, Name, CRMi_Contact_Id__c, AccountId, Account.Source__c 
            FROM Contact WHERE Id=:cId LIMIT 1 ];
            acctCountry = ct.Account.Source__c.left(2);
            crmiId = ct.CRMi_Contact_Id__c;
            
            if(crmiId == null){
            System.debug('PC_UserHandler.callRemovePhoneAPI -- exiting with null CRMi_Contact_Id__c on ' + cId);
            return;
            }
            if(mPhone == null){
            System.debug('PC_UserHandler.callRemovePhoneAPI -- exiting with null MobilePhone on ' + cId);
            return;
            }
            if(acctCountry == null || acctCountry == 'FCC'){
            // Get the phone country code. Default to US if we didn't find an account country.
            acctCountry = 'US';
            }
            
            userCountryDetails = GC_Utility.getCountrySettings(acctCountry);
            phoneCountryCode = userCountryDetails.Phone_Country_Code__c;
            phone = phoneCountryCode + mPhone;
            
            contentType = GP_Properties__c.getInstance('PC_SMSQMO_ContentType').Long_Value__c;
            endpoint = GP_Properties__c.getInstance('PC_SMSQMO_URL').Long_Value__c;
            messageText = mPhone + ' has been opted out of Cat Financial marketing alerts. Thank you for working with us';
            HttpRequest req2 = new HttpRequest();
            req2.setMethod('POST');
            req2.setHeader('Content-Type', contentType);
            req2.setHeader('Authorization', 'Bearer ' + token);
            req2.setEndpoint(endpoint);
            req2.setBody(buildUnsubBody(phone, messageText));
            
            Http http2 = new Http();
            HttpResponse res2 = new HttpResponse();
            try {
            res2 = http1.send(req2);
            } catch (System.CalloutException e) {
            System.debug('Callout error: ' + e);
            System.debug(res2.toString());
            }
            
            if(res2 != null) {
            System.debug('result: ' + res2.getBody());
            }    
            }
            */
    /*
            *  callOptInAPI()
            *      Need to send an SMS to the phone number provided and opt in to the alerts service
                *@param String cId - the contact Id to operate on 
                *@param String mPhone - the phone number to opt in
                * 1. Call out for auth token
                * 2. Parse the token from the response
                * 3. Get contact info
                * 3. Get contact's portal country's phone code from TA Country
                * 4. Call out to SMS service 
    		*/
    @future(callout=true)
    public static void callOptInAPI(String cId, String mPhone){
        String token;
        String shortCode;
        String messageText;
        String endpoint; 
        String contentType;
        String crmiId;
        String acctCountry;
        String phoneCountryCode;
        String phone;
        TA_Country__c userCountryDetails;
        Contact ct;
        
        
        ct = [SELECT Id, Name, CRMi_Contact_Id__c, AccountId, Account.Source__c, SFDC_Contact_Id__c
              FROM Contact WHERE Id=:cId LIMIT 1];
        // Added by Avinash for ALM 2939 , changed field CRMi_Contact_Id__c to SFDC_Contact_Id__c
        //crmiId = ct.CRMi_Contact_Id__c;
        crmiId = ct.SFDC_Contact_Id__c;
        
        if(crmiId == null){
            System.debug('PC_UserHandler.callOptInAPI -- exiting with null CRMi_Contact_Id__c on ' + cId);
            return;
        }
        if(mPhone == null){
            System.debug('PC_UserHandler.callOptInAPI -- exiting with null MobilePhone on ' + cId);
            return;
        }
        if(ct.Account.Source__c == null || ct.Account.Source__c == 'FCC'){
            // Get the phone country code. Default to US if we didn't find an account country.
            acctCountry = 'US';
        } else{
            acctCountry = ct.Account.Source__c.left(2);
        }
        
        endpoint = GP_Properties__c.getInstance('PC_AuthV2URL').Long_Value__c;
        contentType = GP_Properties__c.getInstance('PC_AuthV2ContentType').Long_Value__c;
        HttpRequest req1 = new HttpRequest();
        req1.setMethod('POST');
        req1.setHeader('Content-Type', contentType);
        req1.setEndpoint(endpoint);        
        req1.setBody(buildURLEncode());
        
        Http http1 = new Http();
        HttpResponse res1 = new HttpResponse();
        try {
            res1 = http1.send(req1);            
        } catch (System.CalloutException e) {
            System.debug('Callout error: ' + e);
            System.debug(res1.toString());
        }
        
        if(res1 == null){
            System.debug('PC_UserHandler.callOptInAPI -- exiting with null auth call response');
            return;
        }
        
        token = parseTokenResp(res1.getBody());
        
        userCountryDetails = GC_Utility.getCountrySettings(acctCountry);
        phoneCountryCode = userCountryDetails.Phone_Country_Code__c;
        phone = phoneCountryCode + mPhone;
        
        contentType = GP_Properties__c.getInstance('PC_SMSQMO_ContentType').Long_Value__c;
        endpoint = GP_Properties__c.getInstance('PC_SMSQMO_URL').Long_Value__c;
        
        /*Added by Asha As part of ALM3480 -- Start*/
        List<GP_Properties__c> gpList = GP_Properties__c.getall().values();
        for(GP_Properties__c gpProp : gpList){
            if (acctCountry != null && acctCountry == gpProp.Account_Country__c){
                shortCode = gpProp.Long_Value__c;
                Break;
            }else{
                shortCode = GP_Properties__c.getInstance('PC_SMSQMO_ShortCode1').Long_Value__c;
            }
        }       
        /*Added by Asha As part of ALM3480 -- End*/
        
        //ALM3454 - Keith Baker - 5/22 Release - OptInText for Singapore
        /*if (acctCountry == 'SG'){
        	shortCode = GP_Properties__c.getInstance('PC_SMSQMO_ShortCode2_Singapore').Long_Value__c;
        }
        else{
        	shortCode = GP_Properties__c.getInstance('PC_SMSQMO_ShortCode1').Long_Value__c;
        }*/
        System.debug('Account Country: ' + acctCountry + ' Short Code: ' + shortCode);
        //ALM3454
        
        messageText = GP_Properties__c.getInstance('PC_SMSQMO_mText1').Long_Value__c;
        HttpRequest req2 = new HttpRequest();
        req2.setMethod('POST');
        req2.setHeader('Content-Type', contentType);
        req2.setHeader('Authorization', 'Bearer ' + token);
        req2.setEndpoint(endpoint);
        req2.setBody(buildQMOBody(crmiId, phone, shortCode, messageText));
        
        Http http2 = new Http();
        HttpResponse res2 = new HttpResponse();
        try {
            res2 = http1.send(req2);
        } catch (System.CalloutException e) {
            System.debug('Callout error: ' + e);
            System.debug(res2.toString());
        }
        
        if(res2 != null) {
            System.debug('result: ' + res2.getBody());
        }    
    }
    
    
    public static String buildURLEncode(){
        String grantType = GP_Properties__c.getInstance('PC_AuthV2_GrantType').Long_Value__c;
        String clientId = GP_Properties__c.getInstance('PC_AuthV2_ClientId').Long_Value__c;
        String clientSecret = GP_Properties__c.getInstance('PC_AuthV2_ClientSecret').Long_Value__c;
        return 
            'grant_type=' + EncodingUtil.urlEncode(grantType, 'UTF-8') +
            '&client_id=' + EncodingUtil.urlEncode(clientId, 'UTF-8') + 
            '&client_secret=' + EncodingUtil.urlEncode(clientSecret, 'UTF-8');            
    }
    /*
    public static String buildUnsubBody(String mPhone, String mTxt){
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        gen.writeFieldName('mobileNumbers');
        gen.writeStartArray();
        gen.writeString(mPhone);
        gen.writeEndArray();
        gen.writeBooleanField('Subscribe', false);
        gen.writeBooleanField('Resubscribe', false);
        gen.writeBooleanField('Override', true);
        gen.writeStringField('messageText', mTxt);
        gen.writeEndObject();
        
        System.debug('json payload\n' + gen.getAsString());        
        return gen.getAsString();
    }
    */
    public static String buildQMOBody(String crmiId, String phone,  String sCode, String mTxt){
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        gen.writeFieldName('subscribers');
        gen.writeStartArray();
        gen.writeStartObject();
        gen.writeStringField('mobilenumber', phone);
        gen.writeStringField('subscriberkey', crmiId);
        gen.writeEndObject();
        gen.writeEndArray();
        gen.writeStringField('shortCode', sCode);
        gen.writeStringField('messageText', mTxt);
        gen.writeEndObject();
        
        System.debug('json payload\n' + gen.getAsString());        
        return gen.getAsString();
    }    
    
    public static String parseTokenResp(String respBody){
        authCallResponse resp = 
            (authCallResponse) JSON.deserialize(respBody, authCallResponse.class);
        return resp.access_token;
    }
    
    public with sharing class authCallResponse {
        String access_token;
        String token_type;
        Integer expires_in;
        String scope;
        String soap_instance_url;
        String rest_instance_url;
    }
    
    //Added by Asha K as part of 3478
    public static void updateContactFields(List<Contact> conList){
        try{
            if(conList != null){
                for(Contact con : conList){
                    if(con.Contact_Type__c == 'CVA Contact'){
                        con.PC_Email_Alert_12__c = true;
                    }
                }
            }
        }catch(Exception ex){
            System.debug('Exception Occured in updateContactFields method '+ex.getMessage());
        }
    }
}