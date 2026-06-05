/*
 - @author  CAT FI Perficient
 - @date    23 NOV 2020
 - @group 
 -
 - @description
 - This class is used to get Statement_Bill and Invoice_Bill data   
 - @log
 - =======================================================================================
 - Date            Developer                               Description       
 - =======================================================================================
 - 23 NOV 2020     CAT FI Perficient(Amol)          Initial Creation 
 - 26 JAN 2023     CAT FI Perficient(Sean)          Added fields: Available_Amount__c, RR_Loyalty_Account_ID__c
 - 28 FEB 2023     CAT FI Perficient(Sean)          Added fields: VIP_Name_TSYS__c
 - 23 MARCH 2023   CAT FI Perficient(Sean)          Added sanitizeAccountQuery() helper method
 - 02 FEB 2024     CAT FI Perficient(Sanfiya)       Added getLoginUserPortalCountry() method
 SM :- Removed all the unwanted method and logic to optimize the code
*/
public with sharing class GC_CA_List_CatCardController extends GC_CA_DomainLayer{
    public GC_CA_List_CatCardController() {

    }
    public static TA_Country__c settings {get;set;}
    public static List<Account> executeAccountQuery() {
        Integer page_lim = 100;
        List<Account> accounts = [
            SELECT id, name, CCAN__c, comm_acct_num__c, Available_Credit__c, Outstanding_Balance__c, Credit_Limit__c,GC_CA_MCF_Custom_Title__c,
            Available_Amount__c, RR_Loyalty_Account_ID__c, VIP_Name_TSYS__c,
            Past_Due_Total__c,Past_Due_TSYS__c, Minimum_Payment_Due__c, Minimum_Payment_Date__c, Available_Credit_Comm_Acct__c, Next_Due_Date__c, Previous_Balance__c, SIC_Code__c, status__c, Legal__c, Direct_Debit__c,
            Rewards_Balance__c,Closed_TSYS__c,Credit_Revoked_TSYS__c, Product_Type_TSYS__c,Account_Classification_TSYS__c,AccountNumber,Actual_Days_Past_Due_TSYS__c,Interest_Minimiser_Amount__c, Outstanding_Balance_CAFI_TSYS__c, SOURCE__c
            FROM Account
            WHERE recordTypeId = :AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
            AND (Cust_Type_of_Business__c = 'C' OR Cust_Type_of_Business__c = 'F') 
            AND Legal__c != true
            WITH USER_MODE
            ORDER BY Cust_Type_of_Business__c
            LIMIT :page_lim
        ];
        return sanitizeAccountQuery(accounts);
    }
    public static List<Account> sanitizeAccountQuery(List<Account> accounts) {
        List<Account> sanitizedAcctList = new List<Account>();
        if (accounts.size() > 0) {
            //System.debug(LoggingLevel.INFO, '#@tempAccts: ' + accounts);
            //System.debug(LoggingLevel.INFO, '##Account size b4 bad status check: ' + accounts.size());

            String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey; 
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(GC_Utility.getCountryCode(locale));

            for (Integer i = 0; i < accounts.size(); i++) {
                Account acct = accounts[i];
                if (GC_CA_Utility.checkCommAcctStatusCode(acct , settings)) {
                    //System.debug('#The Account is: { ' + i + ' } ' + acct);
                    sanitizedAcctList.add(acct);
                    //System.debug('#Account being Built is:' + sanitizedAcctList);

                }
            }
            //System.debug(LoggingLevel.INFO, '##Account size after bad status check: ' + sanitizedAcctList.size());
        }
        return sanitizedAcctList;
    } 

    @AuraEnabled
    public static List < AccountsWrapper > getstatmentaccount() {
        List < AccountsWrapper > statmentAccountWrapper = new List < AccountsWrapper > ();
        /*settings = GC_Utility.getCountrySettings();
        List<String> currencyList = settings.GP_Currency_Format__c.split(';');
        List<String> args = new List<String>();
        if(!currencyList.isEmpty())
            args = new String[]{'0','number',currencyList[0]}; */
        try {
            List < Account > accountList = executeAccountQuery();
            //system.debug('In Method' + accountList);
            for (Account a: accountList) {

                if (a.SIC_Code__c != GC_CA_DomainLayer.IBU && a.SIC_Code__c != GC_CA_DomainLayer.IBC) {
                    //system.debug('Account ' + accountList);
                    // statmentaccounts.add(a); 
                    //AccountsWrapper objAcc = new AccountsWrapper(a.Comm_Acct_Num__c.right(4), a.Name, a.Outstanding_Balance__c, a.Credit_Limit__c, a.Minimum_Payment_Date__c,args);
                    AccountsWrapper objAcc = new AccountsWrapper(a.Id, a.Comm_Acct_Num__c.right(4), a.Name,  a.SOURCE__c.contains('FISV')? a.Outstanding_Balance_CAFI_TSYS__c : a.Outstanding_Balance__c, a.Credit_Limit__c, a.Minimum_Payment_Date__c);
                    statmentAccountWrapper.add(objAcc);
                }
            }
            return statmentAccountWrapper;
        } catch (Exception e) {
            System.debug('Generic Catch Error');
            logError(e, 'Statement Bill', '');
            throw new AuraHandledException(e.getMessage());
        }

    }
    @AuraEnabled
    public static List < AccountsWrapper > getinvoiceaccount() {
        List < AccountsWrapper > invoiceAccountWrapper = new List < AccountsWrapper > ();
        try {
            List < Account > accountList = executeAccountQuery();
            for (Account a: accountList) {

                if (a.SIC_Code__c == GC_CA_DomainLayer.IBU || a.SIC_Code__c == GC_CA_DomainLayer.IBC) {

                    AccountsWrapper objAcc = new AccountsWrapper(a.Id, a.Comm_Acct_Num__c.right(4), a.Name, a.Outstanding_Balance__c, a.Credit_Limit__c, a.Minimum_Payment_Date__c);
                    invoiceAccountWrapper.add(objAcc);
                }
            }

            return invoiceAccountWrapper;
        } catch (Exception e) {
            System.debug('Generic Catch Error');
            logError(e, 'Invoice Bill', '');
            throw new AuraHandledException(e.getMessage());
        }

    }
    @AuraEnabled
    public static List < AccountsWrapper > getAcctList(Boolean invoicetab) {
        if(invoicetab){
            return getinvoiceaccount();
        } else {
            return getstatmentaccount();
        }
    }
    @AuraEnabled
    public static List < AccountsWrapper > getFullAcctList(Boolean invoicetab) {
        List < AccountsWrapper > fullAccountWrapper = new List < AccountsWrapper > ();
        try {
            List < Account > accountList = executeAccountQuery();
            for (Account a: accountList) {
                    AccountsWrapper objAcc = new AccountsWrapper(a.Id, a.Comm_Acct_Num__c.right(4), a.Name, a.Outstanding_Balance__c, a.Credit_Limit__c, a.Minimum_Payment_Date__c);
                    fullAccountWrapper.add(objAcc);
            }

            return fullAccountWrapper;
        } catch (Exception e) {
            System.debug('Generic Catch Error');
            logError(e, 'full list', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    public class AccountsWrapper {
         @AuraEnabled
        public String id;
        @AuraEnabled
        public String accNumber;
        @AuraEnabled
        public String name;
        @AuraEnabled
        public Decimal outAmt;
        @AuraEnabled
        public String outAmtStr;
        @AuraEnabled
        public Decimal creditLimit;
       // @AuraEnabled
       // public String creditLimitStr;
        @AuraEnabled
        public Date paymentDate;
       // @AuraEnabled
       // public String paymentDateStr;
        public AccountsWrapper(String id,String accNumber, String name, Decimal outAmt, Decimal creditLimit, Date paymentDate) {
            this.id=id;
            this.accNumber = accNumber;
            this.name = name;
            this.outAmt = outAmt;
            this.creditLimit = creditLimit;
            this.paymentDate = paymentDate;
            /*DateTime dt = this.paymentDate ;
            this.paymentDateStr = dt.format('dd/MM/yyyy');
            System.debug('check this date--'+this.paymentDateStr); */
           

        }
       /* public AccountsWrapper(String accNumber, String name, Decimal outAmt, Decimal creditLimit, Date paymentDate, List<String> args) {
            this.accNumber = accNumber;
            this.name = name;
            this.outAmt = outAmt;
            this.creditLimit = creditLimit;
            this.paymentDate = paymentDate;
            DateTime dt = this.paymentDate ;
            this.paymentDateStr = dt.format('dd/MM/yyyy');
            System.debug('check this date--'+this.paymentDateStr);
            this.outAmtStr = String.format(outAmt.format(), args);
            System.debug('check format--'+this.outAmtStr);
            this.creditLimitStr = String.format(creditLimit.format(), args);
            System.debug('check format creditLimit --'+this.creditLimitStr);

        }*/
    }
   /* @AuraEnabled
    public static TA_Country__c getCountrySettings() {
        settings = GC_Utility.getCountrySettings();
        return settings;
    } */

    @AuraEnabled
  public static Boolean getLoginUserPortalCountry()
   {
      Boolean userresult =false;
     string currentusercountry = GC_Utility.currentUser.Portal_Country__c;//
      List<GC_CCMX_Setting__mdt> MXMetadata = New List<GC_CCMX_Setting__mdt>();
      MXMetadata=[Select Country_Code__c,Active__c from GC_CCMX_Setting__mdt where Active__c=true AND 
                    Country_Code__c =: currentusercountry WITH USER_MODE];
                    if(MXMetadata.size()>0)
                    {
                        userresult=true;
                    }
                    else{
                        userresult=false;
                    }
     return userresult;
   }


}