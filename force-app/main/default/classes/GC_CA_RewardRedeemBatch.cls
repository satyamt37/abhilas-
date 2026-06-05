/*
* Shankar : This class for Auto redemtion of accounts on year end 
*/
global class GC_CA_RewardRedeemBatch implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful, Schedulable{
    public static final String VIRTUAL_ACCOUNT_TYPE_Id = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type'); 
    public static final Integer LEAP_YEARS_DAYS=366;
    public static final Integer NON_LEAP_YEARS_DAYS=365;
    public static final string CREDIT_TYPE = 'Rewards';
    public static final string REWARDS = 'Rewards';
    public static final string ACTIVE = 'ACTIVE';
    public static final String CERTIFICATE_SEND='Certificate Send';
    public static Map<Id,Account> lstAccErrorUpdate = new Map<Id,Account>();
    public static list<Account> InsertVPPAcc = new list<Account>();
    public static List<AccountContactRelation> listACR = new List<AccountContactRelation>();
    public static Map<Id,contact> mapAccVsCon = new map<Id,contact>();
    public static List<Account> accountscreateVPPList = new List<Account>();
    global void execute(SchedulableContext ctx){}
    private  string query;
    global GC_CA_RewardRedeemBatch(){
        
    }
    global GC_CA_RewardRedeemBatch(string query){
        system.debug('**query constructor**'+query);
        this.query = query;
    }
    global Database.QueryLocator start(Database.BatchableContext bc){
        system.debug('**In start query**'+query);
        if(query == null || query == '' ){
              GC_CA_RewardsRedeem__mdt GCR = [select Id,Account_Days_Past_Due__c,Reward_Balance__c from GC_CA_RewardsRedeem__mdt where DeveloperName = 'AutoRedeem'];
              query= 'Select ID,name,CCAN__c,Rewards_Balance__c,Account.Account_AR_Country__c,CurrencyIsoCode, GC_CA_Account_Email_Address__c, Contact_Email__c, Dealer_Name__c,PAN__c from account where RecordType.Name = \'Commercial Account Type\' and VIP_Name_TSYS__c = \'\' and Account_Classification_TSYS__c = \'Corporate\' and (SOURCE__c = \'TSYS_US\' or SOURCE__c = \'TSYS_CA\') and Rewards_Balance__c >= ' +GCR.Reward_Balance__c+ ' and Actual_Days_Past_Due_TSYS__c < '+ GCR.Account_Days_Past_Due__c + ' and (Not Name like \'%closed%\') and GC_CA_ManagedAccount__c = false and (Not Name like \'%duplicate%\') and Id IN (select accountId from contact where Role__c = \'Rewards\' and email != \'\' ) Order By Rewards_Balance__c DESC ';
        }
        system.debug('**In start query 2**'+query);
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        system.debug('***Start Time****'+system.now());
        List<Account> scopeList = new List<Account> ();
        
        List<Account> accountsupdateList = new List<Account>();
        system.debug('**scope size**'+scope.size());
        set<id> setAccId = new Set<Id>();
        set<string> setArCountry = new set<string>();
        Map<String, Object> paramMap=new Map<String, Object>();
        for(Account s:(List<Account>)scope){
            setAccId.add(s.ID);
            setArCountry.add(s.Account_AR_Country__c);
        }
        
        mapAccVsCon.putAll(getContactEmail(setAccId));
        system.debug('***mapAccVsCon**'+mapAccVsCon);
        for(Account s:(List<Account>)scope)
        {
            system.debug('**Account S***'+s);
            try{
                paramMap.put('cardNumber',s.CCAN__c);
                paramMap.put('rewardsValue',s.Rewards_Balance__c);
                String payload =  GC_CA_RewardRedeemBatchController.buildReqBody(s);
                scopeList.add(s);
                accountsupdateList.add(s);
                String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
                String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
                String addUri = GP_Properties__c.getInstance('GC_CA_Web_SubmitRedemptionURL').long_value__c;
                String endpoint = namedCred + addEnv + addUri;
                HttpRequest req = new HttpRequest();
                req.setMethod('POST');
                req.setEndpoint(endpoint);
                req.setTimeout(120000);  //max time
                req.setBody(payload);
                Http http1 = new Http();
                HttpResponse res = new HttpResponse();
                res = http1.send(req);
                System.debug('++ call response ' + res.getBody());
                String jsonStr = res.getBody();
                system.debug('**jsonStr**'+jsonStr);
                jsonStr = jsonStr.replace('"type":', '"typev":'); // type is a reserved word in Apex
                WebResponse webresp = (WebResponse) JSON.deserialize(res.getBody(), WebResponse.class);
                System.debug('***webresp**'+webresp);
                if((webresp.confirmationNumber != '' && webresp.confirmationNumber != null ) ){
                    accountscreateVPPList.add(s);
                }
                else{
                    Account AccErrresp = new Account();
                    AccErrresp.Id = S.Id;
                    AccErrresp.Auto_Redemption_Errors__c = res.getBody();
                    lstAccErrorUpdate.put(AccErrresp.Id,AccErrresp);
                }
            }catch(exception e){
                system.debug('***Error***'+e.getStackTraceString()); 
                
                if(lstAccErrorUpdate.containsKey(S.Id)){
                	 lstAccErrorUpdate.get(S.Id).Auto_Redemption_Errors__c +=  e.getMessage()+'-' +e.getStackTraceString();
                }else{
                    Account Acc = new Account();
                    Acc.Id = S.Id;
                	Acc.Auto_Redemption_Errors__c = e.getMessage()+'-' +e.getStackTraceString();
                     system.debug('**In exception***'+Acc);
                    lstAccErrorUpdate.put(Acc.Id,Acc);
                }
            }
            
        }
        if(!accountscreateVPPList.isEmpty()){
            redeem(accountscreateVPPList,mapAccVsCon,setArCountry);
        }
        
        system.debug('**lstAccErrorUpdate**'+lstAccErrorUpdate);
        if(!lstAccErrorUpdate.isEmpty()){
            update lstAccErrorUpdate.values();
        }
        system.debug('**InsertVPPAcc**'+InsertVPPAcc);
        if(!InsertVPPAcc.isEmpty()){
            insert InsertVPPAcc;
        }
        map<Id,Id> mapAccVsVpp = new map<Id,Id>();
        for(Account vppAcc : [select Id,parentId from Account where Id IN:InsertVPPAcc]){
            mapAccVsVpp.put(vppAcc.parentId,vppAcc.Id);
        }
        list<contact> contList=[SELECT AccountId, Name, Email, Role__c FROM Contact where AccountId IN: accountscreateVPPList and Role__c=: REWARDS];
        for (Contact con : contList) {
            listACR.add(new AccountContactRelation(AccountId = mapAccVsVpp.get(con.AccountId), ContactId = con.Id , Roles = REWARDS)); 
        }
        system.debug('**listACR**'+listACR);
        if (listACR.size() > 0) {
            insert listACR;
        }
       system.debug('***End Time in Execute****'+system.now());
        
    }
    
    global void finish(Database.BatchableContext bc){
        
        system.debug('***End Time in FInish****'+system.now());
    }
    public void  redeem(list<Account> lstAcc,Map<Id,contact> mapAccVsCon,set<string> setArCountry) {
        system.debug('***Redeem lstAcc***'+lstAcc);
        system.debug('***Redeem mapAccVsCon***'+mapAccVsCon);
        system.debug('***Redeem setArCountry***'+setArCountry);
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
            Map<string,TA_Country__c> mapCountries=new Map<string,TA_Country__c>();
            for(TA_Country__c TAC:  [select Id,GC_CA_PAN__c,GC_CA_Rewards_Source_DB__c,Country_Code__c from TA_Country__c where Country_Code__c IN: setArCountry ]){
                mapCountries.put(TAC.Country_Code__c,TAC);
            }
            system.debug('**mapCountries**'+mapCountries);
            if(!lstAcc.isEmpty()) {
                
                for(Account acc: lstAcc) {
                    try{
                        Decimal rewardsBal = acc.Rewards_Balance__c;
                        if(rewardsBal != null){
                            rewardsBal =  rewardsBal.round(System.RoundingMode.DOWN);
                        }
                        Account newAccount = new Account();
                        newAccount.RecordTypeId = VIRTUAL_ACCOUNT_TYPE_Id;
                        newAccount.ParentId = acc.Id;
                        newAccount.Name = acc.Name;
                        newAccount.CurrencyIsoCode = acc.CurrencyIsoCode;
                        newAccount.Account_AR_Country__c = acc.Account_AR_Country__c;
                        newAccount.Prepaid_Currency__c = acc.CurrencyIsoCode;
                        newAccount.Email_to_send_Certificate__c = mapAccVsCon.containsKey(acc.Id) ? mapAccVsCon.get(acc.Id).Email: ''; //lstAccount[0].GC_CA_Account_Email_Address__c; // updated with contact's Email Address
                        newAccount.Account_Status__c = ACTIVE; 
                        //newAccount.Credit_Expiration_Date__c = Date.today().addDays(365); //commented by Amit
                        newAccount.Credit_Expiration_Date__c = Date.today().addDays(tempDays);//added by Amit with Leap Year Caluclation Date
                        newAccount.Effective_Start_Date__c = Date.today().addDays(1);
                        newAccount.Prepaid_Credit_Amount__c = rewardsBal;
                        newAccount.Available_Amount__c = rewardsBal;
                        newAccount.GC_CA_Email_Certificate_Status__c = CERTIFICATE_SEND; // added virtual account 'Email Certificate Status' field value
                        newAccount.Program_Name__c = acc.Name;
                        if( acc.Dealer_Name__c != null && acc.Dealer_Name__c != ''){
                            newAccount.Dealer_Name__c = acc.Dealer_Name__c;
                        }else{
                            newAccount.Dealer_Name__c = system.label.GC_TYSYS_None;    
                        }
                        
                        // get PAN from country object
                        String arCountry = acc.Account_AR_Country__c;
                        
                        
                        newAccount.PAN__c = (mapCountries.containsKey(acc.Account_AR_Country__c) && mapCountries.get(acc.Account_AR_Country__c).GC_CA_PAN__c != null) ? mapCountries.get(acc.Account_AR_Country__c).GC_CA_PAN__c :acc.PAN__c; // Need to confirm this, in original code it is NewAccount.PAN__c 
                        
                        //updated SOURCE__c on virtual Account with Country object GC_CA_Rewards_Source_DB__c field (for bug 8617) by Amit Behere
                        newAccount.SOURCE__c=(mapCountries.containsKey(acc.Account_AR_Country__c)  &&  mapCountries.get(acc.Account_AR_Country__c).GC_CA_Rewards_Source_DB__c != null)? mapCountries.get(acc.Account_AR_Country__c).GC_CA_Rewards_Source_DB__c:'';
                        newAccount.Credit_Type__c = CREDIT_TYPE;
                        InsertVPPAcc.add(newAccount);
                        
                    } catch(Exception e){
                        System.debug(Logginglevel.ERROR, e.getMessage());
                        if(lstAccErrorUpdate.containsKey(acc.Id)){
                            lstAccErrorUpdate.get(acc.Id).Auto_Redemption_Errors__c +=  e.getMessage()+'-' +e.getStackTraceString();
                        }else{
                            Account acct = new Account();
                            acct.Id = acc.Id;
                            acct.Auto_Redemption_Errors__c = e.getMessage()+'-' +e.getStackTraceString();
                            system.debug('**In Redeem Excep***'+acct);
                            lstAccErrorUpdate.put(Acct.Id,Acct);
                        }
                        
                    }
                    
                }
            }
            
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
           // return e.getMessage();
        }
    }
    public static map<Id,Contact> getContactEmail(set<Id> accId) {
        map<Id,Contact> mapAccIdVsCon = new Map<Id,contact>();
        for (Account account : [SELECT Id, Name, (SELECT AccountId, Name, Email, Role__c FROM Contacts where Role__c =: REWARDS) FROM Account WHERE ID IN: accId ])
        {
            for (Contact contact : account.Contacts){
                mapAccIdVsCon.put(account.Id,contact);
            }   
        }
        return mapAccIdVsCon;
    }
    // start wrapper classes here
    public class WebResponse{
        public Identifiers identifiers;
        public String confirmationNumber;
        public rewardsBalance rewardsBalance;
        public date redemptionDate;
        public string transactionId;
        public string errorText;
        public string title;
        public string status;
         public string detail;
    } 
    public class rewardsBalance {
        public string value;
        public string rewardscurrency;
    }
    
    public class Identifiers {
        public String accountId;
        public String cardLast4;
        public Identifiers(){}
    }
    
    // end wrapper classes
}