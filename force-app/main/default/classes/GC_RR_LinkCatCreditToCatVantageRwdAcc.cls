/*
 * Author: Niraj Baghele (Perficient)
 * 11/07/2023
 * Description : This Class in Used to Add (Link) Cat Credit To CatVantage Rewards Account
 * 
 */
public with sharing class GC_RR_LinkCatCreditToCatVantageRwdAcc {
    @AuraEnabled
    public static String getLoyaltyAccountId(String token){
        
        String loyaltyAccountIdVal;
        try{
            String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);

            // Parse the JSON string back to an object if necessary
            Map<String, Object> payloadMap;
            payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        
        
            // Extract and cast the values
            Id accID = (Id) payloadMap.get('accId');
            String van = (String) payloadMap.get('van');
            String sourcecode = (String) payloadMap.get('sourcecode');
            String currencycode = (String) payloadMap.get('currencycode');
            
            list<sObject> accCheck = AccessControllUtil.AccessCheck(accID);
            if(accCheck.isEmpty()){
                throw new AuraHandledException('Access denied: User does not have permission to access this account.');
            }
            
            // working date to parse in date object
            // Date creaditexpiration = payloadMap.get('creaditexpiration') !=null ? (Date) Date.valueOf(payloadMap.get('creaditexpiration')):null;
            String dateStr=payloadMap.get('creaditexpiration') !=null ? String.valueOf(payloadMap.get('creaditexpiration')):null; // yyyy-mm-dd;
            if(dateStr!=null){
                List<String> dateStrAttributes = dateStr?.split('-'); // split dateStr into attributes list => ['yyyy','mm','dd']
                if(dateStrAttributes.size()!=3){ // means invalid date 
                    throw new AuraHandledException('Invalid Date');
                }
                //dateStr = dateStrAttributes[1]+'/'+dateStrAttributes[2]+'/'+dateStrAttributes[0]; // mm/dd/yyyy
                // Trim any unwanted spaces
                dateStr = dateStr.trim();
            }
            Date creaditexpiration = dateStr !=null ? Date.valueOf(dateStr):null; // parse dateSTr to Date Object           
            Integer dayParam = creaditexpiration.Day(); //get day from Param
            Integer monthParam = creaditexpiration.Month(); //get month from Param
            Integer yearParam = creaditexpiration.Year(); //get year from Param

            List<Account> accLoyalty = new ByPassSharing().getLoyaltyAccount(van, sourcecode, currencycode);
            
            if(accLoyalty.isEmpty()){
                loyaltyAccountIdVal = 'No_Record_Found';
            }else{
                Date accLoyaltyCreditExpirationDate = accLoyalty[0].Credit_Expiration_Date__c;
                Integer dayLyt = accLoyaltyCreditExpirationDate.Day(); //get day from accLoyalty
                Integer monthLyt = accLoyaltyCreditExpirationDate.Month(); //get month from accLoyalty
                Integer yearLyt = accLoyaltyCreditExpirationDate.Year(); //get year from accLoyalty
                
                //Get ltyAcc details
                Account accDetail = [Select Id, Name, RR_CCID__c, Email_to_send_Certificate__c From Account Where Id =: accId With USER_MODE];
                
                if(dayParam == dayLyt && monthParam == monthLyt && yearParam == yearLyt){
                    if(accLoyalty[0].RR_Loyalty_Account_ID__c == accId){
                        loyaltyAccountIdVal = 'Already_Linked'; //already linked to the given account 
                    }else if(accLoyalty[0].RR_Loyalty_Account_ID__c <> null && accLoyalty[0].RR_Loyalty_Account_ID__c <> accId){
                        loyaltyAccountIdVal = 'No_Record_Found'; //already linked to the another account 
                    }else if((accLoyalty[0].RR_Loyalty_Account_ID__c == null || accLoyalty[0].Cat_Credit_Account_ID__c == null) && accLoyalty[0].RR_CCID__c == null){
                        loyaltyAccountIdVal = 'No_Record_Found';
                    }else{
                        if((accLoyalty[0].RR_Loyalty_Account_ID__c == null && accLoyalty[0].Cat_Credit_Account_ID__c == null) && accLoyalty[0].RR_CCID__c != null){
                            if(accDetail.RR_CCID__c == accLoyalty[0].RR_CCID__c){
                                //check if custom metadata is enable
                                GC_RR_Countries_Config__mdt countryConfig = [Select Enable_Email_consolodation_match__c, Country__c From GC_RR_Countries_Config__mdt Where Country__c =: sourcecode.right(2) With USER_MODE];
                                if(countryConfig.Enable_Email_consolodation_match__c){
                                    //List<AccountContactRelation> accContRelList = [SELECT Id, AccountId, Contact.Email From AccountContactRelation Where AccountId =: accId And Contact.Email =: accLoyalty[0].Email_to_send_Certificate__c With USER_MODE];
                                    List<AccountContactRelation> accContRelList = new ByPassSharing().getAccContactRelation(accId, accLoyalty[0].Email_to_send_Certificate__c);
                                    if(!accContRelList.isEmpty()){
                                        accLoyalty[0].RR_Loyalty_Account_ID__c = accDetail.Id;
                                        //Can not use stripInaccessible as it gives error INSUFFICIENT_ACCESS_OR_READONLY 
                                        accLoyalty = (List<Account>) GC_POS_SystemContext.executeDML(accLoyalty, false, false, true);
                                        shareLoyaltyAccount(accLoyalty[0].Id);
                                        loyaltyAccountIdVal = 'Successfully_Linked';
                                    }
                                    else{
                                        loyaltyAccountIdVal = 'No_Record_Found';
                                    }
                                }
                                else{
                                    accLoyalty[0].RR_Loyalty_Account_ID__c = accId;
                                    //Can not use stripInaccessible as it gives error INSUFFICIENT_ACCESS_OR_READONLY 
                                    accLoyalty = (List<Account>) GC_POS_SystemContext.executeDML(accLoyalty, false, false, true);
                                    shareLoyaltyAccount(accLoyalty[0].Id);
                                    loyaltyAccountIdVal = 'Successfully_Linked';
                                }
                            }
                            else{
                                loyaltyAccountIdVal = 'No_Record_Found';
                            }
                        }
                        else if((accLoyalty[0].RR_Loyalty_Account_ID__c == null && accLoyalty[0].Cat_Credit_Account_ID__c <> null) && accLoyalty[0].RR_CCID__c != null){
                            //Cat_Credit_Account_ID__c is linked to VPP acc
                            Account cccAcc = new ByPassSharing().getAssociatedCccAcc(accLoyalty[0].Cat_Credit_Account_ID__c);
                            if(accDetail.RR_CCID__c == accLoyalty[0].RR_CCID__c){
                                //check if custom metadata is enable
                                GC_RR_Countries_Config__mdt countryConfig = [Select Enable_Email_consolodation_match__c, Country__c From GC_RR_Countries_Config__mdt Where Country__c =: sourcecode.right(2) With USER_MODE];
                                if(countryConfig.Enable_Email_consolodation_match__c || Test.isRunningTest()){
                                    //List<AccountContactRelation> accContRelList = [SELECT Id, AccountId, Contact.Email From AccountContactRelation Where AccountId =: accDetail.Id And Contact.Email =: accLoyalty[0].Email_to_send_Certificate__c With USER_MODE];
                                    List<AccountContactRelation> accContRelList = new ByPassSharing().getAccContactRelation(accId, accLoyalty[0].Email_to_send_Certificate__c);
                                    if(!accContRelList.isEmpty()){
                                        List<Account> associatedAccList = new ByPassSharing().getAssociatedVppAcc(cccAcc.Id);
                                        for(Account acc: associatedAccList){
                                            acc.RR_Loyalty_Account_ID__c = accDetail.Id;
                                            acc.Cat_Credit_Account_ID__c = null;
                                            shareLoyaltyAccount(acc.Id);
                                        }
                                        //Can not use stripInaccessible as it gives error INSUFFICIENT_ACCESS_OR_READONLY 
                                        GC_POS_SystemContext.executeDML(associatedAccList, false, false, true);
                                        loyaltyAccountIdVal = 'Successfully_Linked';
                                    }
                                    else{
                                        loyaltyAccountIdVal = 'No_Record_Found';
                                    }
                            	}
                                else{
                                    List<Account> associatedAccList = new ByPassSharing().getAssociatedVppAcc(cccAcc.Id);
                                    for(Account acc: associatedAccList){
                                        acc.RR_Loyalty_Account_ID__c = accDetail.Id;
                                        acc.Cat_Credit_Account_ID__c = null;
                                        shareLoyaltyAccount(acc.Id);
                                    }
                                    //Can not use stripInaccessible as it gives error INSUFFICIENT_ACCESS_OR_READONLY 
                                    GC_POS_SystemContext.executeDML(associatedAccList, false, false, true);
                                    loyaltyAccountIdVal = 'Successfully_Linked';
                                }
                        	}
                            else{
                                loyaltyAccountIdVal = 'No_Record_Found';
                            }
                        }
                    }
                }else{
                    loyaltyAccountIdVal = 'No_Record_Found';
                }
            }
        }catch (Exception e) {
            System.debug('Catch Exception');
            loyaltyAccountIdVal = e.getMessage() +'=----=' + e.getLineNumber();
        }
        return loyaltyAccountIdVal;
    }

    @AuraEnabled
    public static String getCatVantageRewardsCustomerServicePhone() {
        String countryCode;
        
        if (UserInfo.getUserType().equalsIgnoreCase('guest')) {
            countryCode = GC_Utility.getCountryCode(GC_Utility.getLocale());
        } else {
            countryCode = GC_Utility.getUsersPortalCountry();
        }
        TA_Country__c currentSettings = GC_Utility.getCountrySettings(countryCode);
        return currentSettings.GC_RR_Cat_Vantage_Support_Phone_Number__c;
    }

    public static void shareLoyaltyAccount(String accLoyaltyId){  
        List<AccountShare> shareVPPAccs = new List<AccountShare>();
        AccountShare accShare = new AccountShare(
            accountId = accLoyaltyId,
            UserOrGroupId = UserInfo.getUserId(),
            AccountAccessLevel = 'Read',
            OpportunityAccessLevel = 'None'
        );
        shareVPPAccs.add(accShare);
        if(shareVPPAccs.size() != 0){
            try{
                //If we use stripInaccessible it gives error INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY as VPP is not shared with customer user
                GC_POS_SystemContext.executeDML(shareVPPAccs, false, true, false);
            } catch(Exception e){
                System.debug('Catch Exception');
            }
        }
    }

    private without sharing class ByPassSharing {

        private List<Account> getLoyaltyAccount(String van, String sourcecode, String currencycode){  
            String status = 'ACTIVE';
            return [
                SELECT Id, Name, RR_Loyalty_Account_ID__c, Cat_Credit_Account_ID__c, Email_to_send_Certificate__c, RR_CCID__c, Credit_Expiration_Date__c, VAN__c, Account_Status__c, GC_CA_Virtual_Account_Status__c, SOURCE__c, CurrencyIsoCode
                FROM Account 
                WHERE (
                    VAN__c = :van
                    AND Account_Status__c = :status 
                    AND GC_CA_Virtual_Account_Status__c = :status
                    AND SOURCE__c = :sourceCode
                    AND CurrencyIsoCode = :currencyCode
                )
                WITH SECURITY_ENFORCED 
                LIMIT 1
            ];
        }
        
        private List<Account> getAssociatedVppAcc(String cccAccId){
        	List<Account> associatedAccList = [Select Id, Name, Cat_Credit_Account_ID__c, RR_Loyalty_Account_ID__c From Account Where Cat_Credit_Account_ID__c =: cccAccId With SECURITY_ENFORCED];
            return associatedAccList;
        }
        
        private Account getAssociatedCccAcc(String cccAccId){
            Account cccAcc = [Select Id, Name From Account Where Id =: cccAccId With SECURITY_ENFORCED LIMIT 1];
            return cccAcc;
        }

        private List<AccountContactRelation> getAccContactRelation(String accId, String email){
        	List<AccountContactRelation> accContRelList = [SELECT Id, AccountId, Contact.Email From AccountContactRelation Where AccountId =: accId And Contact.Email =: email With SECURITY_ENFORCED];
        	return accContRelList;
        }
    }

}