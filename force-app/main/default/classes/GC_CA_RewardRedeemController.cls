/*
<!--
- @author  CAT FI Perficient
- @date    18 March 2021
- @group 
-
- @description
- This Controller is used in Reward Redeem  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 18 March 2021     CAT FI Perficient(Amit Behere)          Initial Creation 
- 28 Sept 2022      CAT FI Perficient(Sean Begna)           Updated Account Status filter
-->
*/
public class GC_CA_RewardRedeemController extends GC_CA_DomainLayer {
    public static final String VIRTUAL_ACCOUNT_TYPE_Id = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type');   
    public static final String ACCOUNT_STATUS_ACTIVE ='ACTIVE';
    public static final String ACCOUNT_STATUS_EXPIRED ='EXPIRED';
    public static final String ACCOUNT_STATUS_CANCELLED ='CANCELLED';
    public static final String CAT_PREPAID_CAMPAIGN_NAME = 'Cat Prepaid Campaign';
    public static final string FOACCOUNT = 'FO';
    public static final string SUBACCOUNT = 'Sub Account';
    public static final string CORPORATE = 'Corporate';
    public static final string REWARDS = 'Rewards';
    public static final string ACTIVE = 'ACTIVE';
    // public static final string PROGRAM_NAME = 'Test'; // Commented for ALM 3374
    // public static final string DEALER_NAME = 'Test';  // Commented for ALM 3374
    public static final string CREDIT_TYPE = 'Rewards';
    public static final Integer LEAP_YEARS_DAYS=366;
    public static final Integer NON_LEAP_YEARS_DAYS=365;
    public static final String CERTIFICATE_SEND='Certificate Send';
    public static final String EMAIL_CERTIFICATE_STATUS='Certificate Resend';
    
    
    public static final String INDIVIDUALACCOUNT = 'Individual';

    private static String parentId;
    @AuraEnabled
    public static List<Account> getAccountData(String accId){
        try{  
            
            List<Account> accountData=new List<Account>();
            //String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            
            List<Account> lstAccount=new List<Account>();
            if(accId!=null){
                QueryEditor queryAccResult = new QueryEditor('Account', 'where Id=\''+accId+'\'');
                lstAccount=(List<Account> ) queryAccResult.ResultSet;   
            }
            system.debug(lstAccount + 'lstAccount getAccountData');
            if(Test.isRunningTest() && accId==null){
                CalloutException e = new CalloutException();
                e.setMessage('This is a constructed exception for test class!');
                throw e;
            }
            return lstAccount;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getAccountData','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //used to get rewards more info url from custom metdata GC_CA_GlobalSettings__mdt
    @AuraEnabled
    public static String getMoreInfoUrl(){
        try{
            String rewardMoreInfoUrl;
            List<GC_CA_GlobalSettings__mdt> gp_ca_globalSettinglst=new List<GC_CA_GlobalSettings__mdt>();
             String currentLanguage=GC_Utility.currentUserLanguage;
            if(!String.isBlank(currentLanguage)){
                QueryEditor userActivityQuery = new QueryEditor('GC_CA_GlobalSettings__mdt', 'where Label=\''+currentLanguage+'\'');
                gp_ca_globalSettinglst = (List<GC_CA_GlobalSettings__mdt> ) userActivityQuery.ResultSet;
                
                rewardMoreInfoUrl=gp_ca_globalSettinglst[0].RewardsMoreInfoUrl__c;
            }
             if(gp_ca_globalSettinglst.isEmpty()){
                System.debug('Get Rewards More Info Url from Custom metadata Error: List is Empty');
            }
            return rewardMoreInfoUrl;
        }catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getMoreInfoUrl','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled
    public static PrepaidCreditsWrapper getPrepaidCreditsData(String accId){
        try{  
            parentId='';
            List<Account> activeCreditsLst=new List<Account>();
            List<Account> inActiveCreditsLst=new List<Account>();
            List<Account> lstAccount=new List<Account>();
            Datetime todayDate = System.now();
            Date currentDate =Date.newinstance(todayDate.Year(), todayDate.Month(), todayDate.Day());
            
            system.debug(accId + 'accId getPrepaidCreditsData');
            getParentId(accId);
            accId=parentId;
            system.debug(accId + 'accId parentId getPrepaidCreditsData');

            if(accId!=null){  
                lstAccount=GC_CA_Utility.getAllVirtualAccount(accId);
                Datetime dateBefore12MonthsFromTodayDate=todayDate.addYears(-1);
                System.debug('System.debug(lstAccount);');
                System.debug(lstAccount);
                
                /* 8374
Credits should no longer show on ACTIVE TABLE on EXPIRATION DATE + 366 DAYS (leap years + 367 days). Certificates are valid for 365 days. 
On the day following the expiration date, the certificate is no longer valid for use and should show on the INACTIVE table. 
Example:
1. certificate expires on 4/15/2022. On 4/15/2022 it is still SHOWING on the ACTIVE TABLE. 
2. On 4/16/2022 the certificate now shows on the INACTIVE table as it is no longer valid for use.
*/
                for(Account acc:lstAccount){
                    
                    // [09/28/2022] - Sean Begna - Filter based on Account_Status__c. Either ACTIVE or EXPIRED. Skip anything else.
                    Boolean isStatusActive = acc.Account_Status__c.equals(ACCOUNT_STATUS_ACTIVE) ? true : false;
                    Boolean isStatusExpired = acc.Account_Status__c.equals(ACCOUNT_STATUS_EXPIRED) ? true : false;
                    if (!isStatusActive && !isStatusExpired) {
                        continue;
                    }

                    Boolean isBalanceRemaning= acc.Available_Amount__c>0? true:false;
                    Boolean isExpired=(acc.Credit_Expiration_Date__c >= currentDate)?false:true;
                    Integer tempDays=0;
                    //Calculation for Leap Year and Days START
                    Boolean isCurrentYearLeapYearOrNot=Date.isLeapYear(todayDate.Year())?true:false;
                    Boolean isNextYearLeapYearOrNot=Date.isLeapYear(todayDate.Year())?true:false;
                    
                    if(isCurrentYearLeapYearOrNot && todayDate.Month()<=2){
                        tempDays=LEAP_YEARS_DAYS;
                    }else if(isNextYearLeapYearOrNot && acc.Credit_Expiration_Date__c.Month()>=2){
                        tempDays=LEAP_YEARS_DAYS;
                    }else{
                        tempDays=NON_LEAP_YEARS_DAYS;
                    }                    
                    //Calculation for Leap Year and Days END

                    Datetime dateAfterExpiration=acc.Credit_Expiration_Date__c.addDays(tempDays);
                    
                    //to check is Expiration Date is after Credit_Expiration_Date__c and below 366 from Credit_Expiration_Date__c
                    Boolean isCurrentDateValidForInactive=dateAfterExpiration>=currentDate? true:false;
                   
                    // isAfterOrPriorIssueDate is used to check to show is pending or not, for VAN nightly job update
                    Boolean isAfterOrPriorIssueDate= acc.Effective_Start_Date__c>todayDate? true:false; 
                    System.debug(isBalanceRemaning +' ACC '+isExpired);
                    System.debug('isBalanceRemaning && !isExpired'+isBalanceRemaning +' ACC Cond'+ !isExpired);
                    //Check Active PrepaidCredits
                    if(isBalanceRemaning && isStatusActive && !isExpired){//&& !isAfterOrPriorIssueDate
                        activeCreditsLst.add(acc);
                    }else{
                        // [09/28/2022] - Sean Begna - For Inactive PrepaidCredits, first check if Account_Status__c = "EXPIRED"
                        // And then preserve the legacy behavior for other inactive scenarios.
                        if (isStatusExpired) {
                            inActiveCreditsLst.add(acc);
                        } else {
                            //Check InActive PrepaidCredits
                            if(isExpired && isCurrentDateValidForInactive ){
                                inActiveCreditsLst.add(acc);
                            }
                            //When Account is expiration range and Balance is zero show in Inactive Table
                            else if(!isBalanceRemaning && isCurrentDateValidForInactive){
                                inActiveCreditsLst.add(acc); 
                            }
                        }
                    }
                    
                }
            }
            
            
            if(Test.isRunningTest() && accId==null){
                CalloutException e = new CalloutException();
                e.setMessage('This is a constructed exception for test class!');
                throw e;
            }
            
            return new PrepaidCreditsWrapper(activeCreditsLst,inActiveCreditsLst,currentDate,getMoreInfoUrl());
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getPrepaidCreditsData','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String getParentId(String accId) {
        try{
            List<Account> lstAccountCheck=getAccountData(accId);
            system.debug(lstAccountCheck + 'lstAccountCheck getParentId ');
            Boolean isFOorSubAccount=  lstAccountCheck[0].Account_Classification_TSYS__c.equals(FOACCOUNT)||lstAccountCheck[0].Account_Classification_TSYS__c.equals(SUBACCOUNT)?true:false;
            
            if(isFOorSubAccount){
                if(lstAccountCheck[0].ParentId!=null){
                    parentId= lstAccountCheck[0].ParentId;
                    getParentId(lstAccountCheck[0].ParentId);
                }
                
            }else{
                parentId= lstAccountCheck[0].Id;
                
            }
            system.debug(parentId + 'parentId getParentId ');

            return parentId;
        }catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getParentId','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //Used to get Rewards Balance on Rewards Component.
    @AuraEnabled 
    public static GC_CA_Web_GetRewardBalance.WebResponse getRewardsBalance(String cardNum){
        try{ 
            
            Map<String, Object> paraMap=new Map<String, Object>{'cardNumber' => String.valueOf(cardNum)};
                        
            //GC_CA_Web_GetRewardBalance.WebResponse rewardsResponse=GC_CA_Web_GetRewardBalance.getEarnSummaryByCard(paraMap);
            GC_CA_Web_GetRewardBalance.WebResponse rewardsResponse=GC_CA_Web_GetRewardBalance.getRewardAcctByCard(paraMap);
            System.debug('Reward Resp\n');
            System.debug(rewardsResponse);            
            return rewardsResponse;
                }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getRewardsBalance','');
            throw new AuraHandledException(e.getMessage());
        }
    }

     //Used to Enroll loyalty account. //helios api  
     @AuraEnabled 
     public static List<String> getEnrollOrgnizationDetails(String ccid){
         try{ 
                                     
            GC_RR_Web_Enroll_CCID_API.WebResponse getenroll=GC_RR_Web_Enroll_CCID_API.getEnrollOrgDetails(ccid);
            //  System.debug('list 244 '+getenroll.resp.customerAddresses
             GC_RR_Web_Enroll_CCID_API.CustomerOrganizationDetails cod = getenroll.resp.customerOrganizationDetails;//1
             List<GC_RR_Web_Enroll_CCID_API.customerAddresses> cda= getenroll.resp.customerAddresses;//5
             List< String> enrlResult =New  List<String>();
             String businessname= cod.customerOrganizationBusinessName;
             enrlResult.add(businessname);
             if(cda.size()>0)
             {
             String address1 = cda[0].address1;
             enrlResult.add(address1);
             String cityname= cda[0].cityName;
             enrlResult.add(cityname);
             String stateName= cda[0].stateOrProvinceCode;
             enrlResult.add(stateName);
             String postalcode= cda[0].postalCode;
             enrlResult.add(postalcode);
             String countrycode= cda[0].countryCode;
             enrlResult.add(countrycode);
             }
             return enrlResult;
                 }
         catch(Exception e){
             System.debug(Logginglevel.ERROR, e.getMessage());
             logError(e,'getenroll','');
             throw new AuraHandledException(e.getMessage());
         }
     }


    //Used to update Rewards Balance.
    @AuraEnabled
    public static GC_CA_Web_RedeemPoints.webResponse updateRewardsBalance(String cardNum, String redeemAmount){
        try{ 
            
            Map<String, Object> paramMap=new Map<String, Object>{'cardNumber' => String.valueOf(cardNum), 'rewardsValue' => String.valueOf(redeemAmount)};
            GC_CA_Web_RedeemPoints.webResponse rewardsUpdateResponse = GC_CA_Web_RedeemPoints.submitRedemption(paramMap);
            System.debug('Reward Resp\n');
            System.debug(rewardsUpdateResponse);            
            return rewardsUpdateResponse;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'updateRewardsBalance','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    //to get Account Details and Rewards Balance
    @AuraEnabled
    public static RewardsBalAndAccountDetailWrapper getRewardsBalAndAccountDetails(String accId) 
    {
        try{ 
            List<Account> accountList=getAccountData(accId);
            String contactEmail;
             GC_CA_Web_GetRewardBalance.WebResponse rewardsBalResponse;
            if(!accountList.isEmpty()){
               rewardsBalResponse=getRewardsBalance(accountList[0].CCAN__c);
                contactEmail=getContactEmail(accId);
            }
            boolean isAutoRedeem = getAutoRedeem();
            return new RewardsBalAndAccountDetailWrapper(rewardsBalResponse,accountList,contactEmail,isAutoRedeem);
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getRewardsBalAndAccountDetails','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String redeem(String accId, Decimal amount) {
        try{
            //Calculation for Leap Year and Days START  Added by Amit 
                    Datetime todayDate = System.now();
            		Integer tempDays=0;
                    Boolean isCurrentYearLeapYearOrNot=Date.isLeapYear(todayDate.Year())?true:false;
                    Boolean isNextYearLeapYearOrNot=Date.isLeapYear(todayDate.Year())?true:false;
                    
                    if(isCurrentYearLeapYearOrNot && todayDate.Month()<=2){
                        tempDays=LEAP_YEARS_DAYS+1;
                    }else if(isNextYearLeapYearOrNot && todayDate.Month()>=2){
                        tempDays=LEAP_YEARS_DAYS+1;
                    }else{
                        tempDays=NON_LEAP_YEARS_DAYS+1;
                    }                    
                    //Calculation for Leap Year and Days END
                    //
            List<Account> lstAccount=new List<Account>();
            List<TA_Country__c> listCountries=new List<TA_Country__c>();
            
            if(accId != null) {
                String queryFields = ' Name, Id, Account_AR_Country__c, CurrencyIsoCode, GC_CA_Account_Email_Address__c, Contact_Email__c, Dealer_Name__c   ';
                QueryEditor queryAccResult = new QueryEditor('Account', 'where Id=\''+accId+'\'','Select ', queryFields);
                lstAccount=(List<Account> ) queryAccResult.ResultSet;
                
                system.debug(lstAccount + 'lstAccount lstAccount lstAccount');
                if (lstAccount.size() > 0) {
                    //Id vaRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Virtual_Account_Type').getRecordTypeId();
                    
                   
                    
                    Account newAccount = new Account(RecordTypeId = VIRTUAL_ACCOUNT_TYPE_Id, ParentId = accId);
                    newAccount.Name = lstAccount[0].Name;
                    newAccount.Account_AR_Country__c = lstAccount[0].Account_AR_Country__c;
                    newAccount.Prepaid_Currency__c = lstAccount[0].CurrencyIsoCode;
                   
                    newAccount.CurrencyIsoCode = lstAccount[0].CurrencyIsoCode;
                    system.debug(newAccount.CurrencyIsoCode + 'newAccount.CurrencyIsoCode');


                    system.debug(newAccount.Prepaid_Currency__c + 'newAccount.Prepaid_Currency__c');
                    newAccount.Email_to_send_Certificate__c = getContactEmail(accId); //lstAccount[0].GC_CA_Account_Email_Address__c; // updated with contact's Email Address

                    newAccount.Account_Status__c = ACTIVE; 
                    //newAccount.Credit_Expiration_Date__c = Date.today().addDays(365); //commented by Amit
                    newAccount.Credit_Expiration_Date__c = Date.today().addDays(tempDays);//added by Amit with Leap Year Caluclation Date
                    newAccount.Effective_Start_Date__c = Date.today().addDays(1);
                    newAccount.Prepaid_Credit_Amount__c = amount;
                    newAccount.Available_Amount__c = amount;
                    newAccount.GC_CA_Email_Certificate_Status__c = CERTIFICATE_SEND; // added virtual account 'Email Certificate Status' field value
					newAccount.Program_Name__c = lstAccount[0].Name;
                    if( lstAccount[0].Dealer_Name__c != null &&  lstAccount[0].Dealer_Name__c != ''){
                        newAccount.Dealer_Name__c = lstAccount[0].Dealer_Name__c;
                    }else{
                    	newAccount.Dealer_Name__c = system.label.GC_TYSYS_None;    
                    }
                    
                    // get PAN from country object
                    String arCountry = lstAccount[0].Account_AR_Country__c;
                    
                     QueryEditor queryCountryResult = new QueryEditor('TA_Country__c', 'where Country_Code__c=\''+arCountry+'\'');
                     listCountries=(List<TA_Country__c> ) queryCountryResult.ResultSet; 
                    
                    newAccount.PAN__c = (listCountries.size() > 0 && listCountries[0].GC_CA_PAN__c != null)?listCountries[0].GC_CA_PAN__c:newAccount.PAN__c;
                    
                    //updated SOURCE__c on virtual Account with Country object GC_CA_Rewards_Source_DB__c field (for bug 8617) by Amit Behere
                    newAccount.SOURCE__c=(listCountries.size() > 0 && listCountries[0].GC_CA_Rewards_Source_DB__c != null)?listCountries[0].GC_CA_Rewards_Source_DB__c:'';
                    
                    //newAccount.Program_Name__c = PROGRAM_NAME; // Commented for ALM 3374
                    //newAccount.Dealer_Name__c = DEALER_NAME; // Commented for ALM 3374
                    newAccount.Credit_Type__c = CREDIT_TYPE;
                   system.debug(newAccount + 'newAccount');
                    insert newAccount;

                   // QueryEditor queryConResult = new QueryEditor('Contact', 'where AccountId=\''+accId+'\' and Role__c =\''+REWARDS+'\' LIMIT 1');
                   // List<Contact> lstContacts=(List<Contact> ) queryConResult.ResultSet;
                    //List<Contact> lstContacts =[SELECT AccountId, Name, Email, Role__c FROM Contact where AccountId=: accId and Role__c=: REWARDS];
                    
                    List<Contact> lstContacts = GC_CA_Utility.getAssociateContact(accId);
                    List<AccountContactRelation> listACR = new List<AccountContactRelation>();
                    
                    Set<Id> setContactIds = new Set<Id>();
                    
                    for (Contact con : lstContacts) {
                        listACR.add(new AccountContactRelation(AccountId = newAccount.Id, ContactId = con.Id , Roles = REWARDS)); 
                        setContactIds.add(con.Id);
                    }

                    if (listACR.size() > 0) {
                        insert listACR;
                    }
                     
                    system.debug(newAccount.Id + 'newAccount.Id');

                    //For 7876 Moved this to a future call
                    callTSYS(newAccount.Id);
                    
                    return null;
                }
            }
            
            //return 'Invalid Account Id: ' + accId;
            return Label.GC_CA_Invalid_Account_Id;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'redeem','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @future(callout=true)
    private static void callTSYS(String accId) {
        String responseString = Test.isRunningTest()?Label.GC_CA_PrepaidButton:GC_CA_PrepaidAccCButtonController.callPrepaidAccount(accId);
        
        System.debug('Done webservice call. Response: ' + responseString);
        
        if (responseString == Label.GC_CA_PrepaidButton) {
            System.debug('Success in calling webservice');
        }
        
        //return 'Virtual Account created but Error occured calling Web Service. Error: ' + responseString;
        //return Label.GC_CA_VAN_Error; 
    }
    
  // The method to get the contact email id that is associate with the account. 0012i00000Vtn30AAB
  @AuraEnabled
    public static String getContactEmail(String accId) {
        String contactEmailId='';
        try{
            for (Account account : [SELECT Id, Name, (SELECT AccountId, Name, Email, Role__c FROM Contacts where AccountId =: accId and Role__c =: REWARDS) FROM Account WHERE Id =: accId LIMIT 1])
            {
                for (Contact contact : account.Contacts){
                    contactEmailId=contact.Email;
                    //System.debug('Email ID: '+ contact.Email );
                }   
            }
            
            return contactEmailId;
        }catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getContactEmail','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    // end 
    @AuraEnabled
    public static Boolean getAutoRedeem(){
        GC_CA_AutoRedemption__mdt autoRedeem = [select Id,AutoRedeemProcess__c from GC_CA_AutoRedemption__mdt where developerName = 'AutoRedeemProcess'];
        return autoRedeem.AutoRedeemProcess__c;
    }
     // created by amol for virtual account 'Email Certificate Status' field
    @AuraEnabled
    public static void updateEmailCertificateStatus(String accId){
        try{  
            GC_CA_Utility.updateCertificateEmailStatus( accId,EMAIL_CERTIFICATE_STATUS);
        }
        catch(Exception e){
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'updateEmailCertificateStatus','');
            throw new AuraHandledException(e.getMessage());
        }
    }
     //used to get rewards Transactions for model in Rewards tab from Transaction History object
    @AuraEnabled
    public static List<Transaction_History__c> getRewardTransactionsModelData (String virtualAccountData){
        try{
            Map<String, Object> paramMap=(Map<String, Object>) JSON.deserializeUntyped(virtualAccountData);
            if(Test.isRunningTest() && virtualAccountData==null){
                CalloutException e = new CalloutException();
                e.setMessage('This is a constructed exception for test class!');
                throw e;
            }
            List<Transaction_History__c> transactionHistoryData =new RedeemUtil().getRewardTransactionsHistoryData(paramMap);
            return transactionHistoryData;
        }catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getRewardTransactionsModelData','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    //wrapper class
    public class PrepaidCreditsWrapper{
        @AuraEnabled public List<Account> activeCredits;
        @AuraEnabled public List<Account> inActiveCredits;
        @AuraEnabled public Date systemCurrentDate;
        @AuraEnabled public String moreInfoUrl;
        public PrepaidCreditsWrapper(List<Account> activeCredits,List<Account> inActiveCredits,Date systemCurrentDate,String moreInfoUrl){
            this.activeCredits = activeCredits;
            this.inActiveCredits = inActiveCredits;
            this.systemCurrentDate=systemCurrentDate;
            this.moreInfoUrl=moreInfoUrl;
        }
        
    }
    public class RewardsBalAndAccountDetailWrapper{
        @AuraEnabled public GC_CA_Web_GetRewardBalance.WebResponse rewardsBalance;
        @AuraEnabled public List<Account> accountDetailList;
        @AuraEnabled public String contactEmail;
        @AuraEnabled public boolean isAutoRedeem;
        public RewardsBalAndAccountDetailWrapper(GC_CA_Web_GetRewardBalance.WebResponse rewardsBalance,List<Account> accountDetailList,String contactEmail,boolean isAutoRedeem){
            this.rewardsBalance= rewardsBalance;
            this.accountDetailList= accountDetailList;
            this.contactEmail= contactEmail;
            this.isAutoRedeem = isAutoRedeem;
        }
        
    }
    private without sharing class RedeemUtil {
        public List<Transaction_History__c> getRewardTransactionsHistoryData (Map<String, Object> paramMap){
            try{
                List<Transaction_History__c> transactionHistoryData=new List<Transaction_History__c>();
                String panNum=String.valueOf(paramMap.get('panNumber'));
                String vanNum=String.valueOf(paramMap.get('vanNumber'));
                string accId = string.valueOf(paramMap.get('id'));
                if(!String.isBlank(vanNum) || !String.isBlank(panNum)){
                    //QueryEditor userActivityQuery = new QueryEditor('Transaction_History__c', 'where VAN__c=\''+vanNum+'\' AND Account__r.Account_Classification_TSYS__c=\'' + INDIVIDUALACCOUNT + '\'');
                    //transactionHistoryData = (List<Transaction_History__c> ) userActivityQuery.ResultSet;
                    // Querying data for Transaction History associated with Virtual Account
                    transactionHistoryData = [SELECT Transaction_Date__c, Transacting_Dealer_Number_TSYS__c, Transacting_Dealer_Name_TSYS__c, Dealer_Inv_Number_TSYS__c, Original_Amount_TSYS__c, Transaction_Type_TSYS__c, Transaction_Description_TSYS__c, Virtual_Account__c From Transaction_History__c WHERE Virtual_Account__c =: accId AND Account__r.Account_Classification_TSYS__c =: INDIVIDUALACCOUNT WITH SECURITY_ENFORCED];   
                 }
                 if(transactionHistoryData.isEmpty()){
                    System.debug('Get Rewards Transactions Model Data Error: List is Empty');
                }
                return transactionHistoryData;
            }catch(Exception e){
                System.debug(Logginglevel.ERROR, e.getMessage());
                logError(e,'getRewardTransactionsHistoryData','');
                throw new AuraHandledException(e.getMessage());
            }
        }
   }
}