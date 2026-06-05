/*
- @author  CAT FI Perficient
- @date    23 DEC 2020
- @group 
-
- @description
- This class is used for Make Payment component  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 23 DEC 2020     CAT FI Perficient(Amol)          Initial Creation 
SM :- Removed all the unwanted method and logic to optimize the code
Amit: Added web servie logic for statment and Invoice
- 4 Oct 2024      CAT FI Perficient (Clay Phillips)      Security updates
*/
public with sharing class GC_CA_MakePayment extends GC_CA_DomainLayer {
    static final String EN_US = 'en_US';
    
    @AuraEnabled
    public static List<Account> getAccountData(String accId){
        accId = String.escapeSingleQuotes(accId); //added for US 51636 10/04/24 Clay Phillips
        try{  
            List<Account> accountData=new List<Account>();
            String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            
            //lines 28-33 were added for US 51636 10/04/24 Clay Phillips
            List<Account> lstAccount=new List<Account>();
            if(accId!=null){
                accId = String.escapeSingleQuotes(accId);
                lstAccount = [select Name, Id, Minimum_Payment_Date__c, Past_Due_Total__c, Minimum_Payment_Due__c, Previous_Balance__c, Outstanding_Balance__c,SIC_Code__c, CurrencyIsoCode, Comm_Acct_Num__c,CCAN__c, AccountNumber, SOURCE__c, Direct_Debit__c
                FROM Account where Id =: accId WITH USER_MODE ];
            }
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

    @AuraEnabled
    public static TA_Country__c getCountrySettings(){
        return GC_Utility.getCountrySettings();
    }

    @AuraEnabled
    public static GC_CA_Web_MakePayment.WebResponse makePayment(String paymentData,String accSourceDb, String payor){
        system.debug(accSourceDb + 'accSourceDb GC_CA_MAKEPAYMENT');

        try{ 
            
            Map<String, Object> paramMap=(Map<String, Object>) JSON.deserializeUntyped(paymentData);
            String accCardNum = String.valueOf(paramMap.get('cardNumber'));
            accCardNum = String.escapeSingleQuotes(accCardNum);
            String accQueryFields = ' Id ';
            
            //lines 65-68 were added for US 51636 10/04/24 Clay Phillips
            list<Account> lstAcc = [select Id FROM Account where AccountNumber =: accCardNum WITH USER_MODE ];
            if(lstAcc.isEmpty()){
                throw new AuraHandledException('No data');
            }   
            //Contain Only Selected Account Payor Data
            GC_CA_Web_MakePayment.PayorItem payorData = (GC_CA_Web_MakePayment.PayorItem)JSON.deserialize(payor,GC_CA_Web_MakePayment.PayorItem.class);
            System.debug('payorData');
            System.debug(payorData);
            /* commented by shankar as payorAccCardNum is not accountNumber
             * String payorAccCardNum = payorData.accountNumber;
            payorAccCardNum = String.escapeSingleQuotes(payorAccCardNum);
            list<Account> lstAccTwo = [select Id from Account where AccountNumber =:payorAccCardNum with USER_MODE ];
            if(lstAccTwo.isEmpty()){
                throw new AuraHandledException('No data');
            }*/
            GC_CA_Web_MakePayment.WebResponse response;
            if(!String.isBlank(paymentData)){
                
                Map<String, Object> requestMap=new  Map<String, Object>{
                    'payor' => payorData,
                        'cardNumber' => accCardNum,
                        'date' => Date.valueOf(String.valueOf(paramMap.get('date'))),
                        'currency' => String.valueOf(paramMap.get('currency')),
                        'value' => String.valueOf(paramMap.get('value'))
                        };


                        response =GC_CA_Web_MakePayment.submitMakePayment(requestMap, accSourceDb); 
                return response;
            }
            return response;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'makePayment','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    
    //to submit payment for Invoice Bill
    @AuraEnabled
    public static GC_CA_Web_MakePaymentIB.WebResponse makePaymentIB(String payorData, String invoiceData, String paymentDetails, String accSourceDb){
        system.debug(accSourceDb + 'accSourceDb GC_CA_MAKEPAYMENT');
        try{ 
            List<GC_CA_Web_MakePaymentIB.InvoicePmtItem> pmtList= (List<GC_CA_Web_MakePaymentIB.InvoicePmtItem>) JSON.deserialize(invoiceData, List<GC_CA_Web_MakePaymentIB.InvoicePmtItem>.class);
            Map<String, Object> paymentDetailMap=(Map<String, Object>) JSON.deserializeUntyped(paymentDetails);

            String accCardNum = String.valueOf(paymentDetailMap.get('cardNumber'));
            accCardNum = String.escapeSingleQuotes(accCardNum);
            String accQueryFields = ' Id ';
            list<Account> lstAcc = [select ID from Account where AccountNumber =: accCardNum WITH USER_MODE];
            if(lstAcc.isEmpty()){
                throw new AuraHandledException('No data');
            } 

            //Contain Only Selected Account Payor Data
            GC_CA_Web_MakePaymentIB.PayorItem payorDetails = (GC_CA_Web_MakePaymentIB.PayorItem)JSON.deserialize(payorData,GC_CA_Web_MakePaymentIB.PayorItem.class);
            System.debug('payorDetails');
            System.debug(payorDetails);
            /*commented by shankar as payorAccCardNum is not accountNumber
             * String payorAccCardNum = payorDetails.accountNumber;
            payorAccCardNum = String.escapeSingleQuotes(payorAccCardNum);
            //QueryEditor queryAccResultTwo = new QueryEditor('Account', 'where AccountNumber =\''+payorAccCardNum+'\' WITH USER_MODE','Select ', accQueryFields);
           system.debug('**payorAccCardNum***'+payorAccCardNum);
            list<Account> lstAccTwo = [select Id from Account where AccountNumber =:payorAccCardNum WITH USER_MODE ];//(List<Account> ) queryAccResultTwo.ResultSet;
            if(lstAccTwo.isEmpty()){
                throw new AuraHandledException('No data');
            }*/
            //ALM3235 pudurs1
            Decimal pmtAmt = (Decimal) paymentDetailMap.get('totalPaidAmount');
            pmtAmt = pmtAmt.setScale(2, RoundingMode.HALF_UP);
            String pmtAmtStr = pmtAmt.toPlainString(); 
			//ALm3235 Changes ends.
            Map<String, Object> paramMap = new Map<String, Object>{
                    'accountNumber' => accCardNum,
                    'payor' => payorDetails,
                    'invoicePmtList' => pmtList,
                    'FeeWasWaived' => true,
                    'PaymentAmount' => pmtAmtStr,//ALM3235 pudurs1
                    'PaymentDate' => Date.valueOf(String.valueOf(paymentDetailMap.get('paymentDate')))
                    };
                        GC_CA_Web_MakePaymentIB.WebResponse invoicePayResp = GC_CA_Web_MakePaymentIB.submitMakePaymentIB(paramMap, accSourceDb);
            System.debug('invoicePayResp');
            System.debug(invoicePayResp);
            return invoicePayResp;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'makePaymentIB','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //to fetch Invoice Bill data
    @AuraEnabled
    public static GC_CA_Web_GetInvoicesIB.WebResponse getInvoicePaymentData(String accountData){
        try{ 
            Map<String, Object> accDetailMap=(Map<String, Object>) JSON.deserializeUntyped(accountData);
            String accCardNum = String.valueOf(accDetailMap.get('cardNumber'));
            accCardNum = String.escapeSingleQuotes(accCardNum);

            //lines 165-168 were added for US 51636 10/04/24 Clay Phillips
            list<Account> lstAcc = [select Id from Account where AccountNumber =:accCardNum WITH USER_MODE];
            if(lstAcc.isEmpty()){
                throw new AuraHandledException('No data');
            } 

            Map<String, Object> paramMap=new Map<String, Object>{
                'cardNumber'=> accCardNum
                    };
                        GC_CA_Web_GetInvoicesIB.WebResponse IBPaymentResp=GC_CA_Web_GetInvoicesIB.getInvoicesDWH(paramMap);
            return IBPaymentResp;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getInvoicePaymentData','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static TA_Country__c getAccountCountrySettings(String countryName){
        try{
            countryName = String.escapeSingleQuotes(countryName);
            return GC_Utility.getCountrySettings(countryName);
        }catch(exception e){
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    
    @AuraEnabled
    public static String getCatCardWireInstructions(String accSourceDb,string accId){
        accSourceDb = String.escapeSingleQuotes(accSourceDb);
        try{
            //get current user language
            User user = [SELECT LanguageLocaleKey FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE];
            accId = String.escapeSingleQuotes(accId); //added for US 51636 Shankar.V
            list<Account> lstAcc = [select Id from Account where Id =:accId WITH USER_MODE];
            if(lstAcc.isEmpty()){
                throw new AuraHandledException('No data');
            } 

            List < GC_WireInstruction_Mapping__mdt > paymentInstructionList = new List < GC_WireInstruction_Mapping__mdt > ();
        	QueryEditor queryResult = new QueryEditor('GC_WireInstruction_Mapping__mdt', 'WHERE Account_Source_DB__c =\'' + accSourceDb + '\' AND isCatCard__c = true' ); 
        	paymentInstructionList = (List < GC_WireInstruction_Mapping__mdt > ) queryResult.ResultSet;
            String finalInstructions;
            
            Set<String> configuredLocalSet = new Set<String>();
            for (GC_WireInstruction_Mapping__mdt currentMtd : paymentInstructionList) {
            	configuredLocalSet.add(currentMtd.Language__c);             
            }
            String defaultUserLocal = EN_US;
            String userLocale = GC_CA_CCA_AccountDetailsHandler.isAPIRequest ? GC_CA_CCA_AccountDetailsHandler.currentUser.LanguageLocaleKey : user.LanguageLocaleKey;
            if(configuredLocalSet.contains(userLocale)){
                defaultUserLocal = userLocale;
            }
            for (GC_WireInstruction_Mapping__mdt paymentInstruction : paymentInstructionList) {
                if(paymentInstruction.Language__c == defaultUserLocal){
                    finalInstructions = paymentInstruction.Payment_Instructions__c;
                }
            }
        	return finalInstructions;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getCatCardWireInstructions','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
}