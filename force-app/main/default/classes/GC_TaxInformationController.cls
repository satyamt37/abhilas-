//Enable Tax Information label for GP_TaxInformation__c api name for check box type field in countries object.
//,gp_taxinformation in contract pages of custom setting of GP_properties.
// GP_Tax_letter_Type__c in gp country settings should not be empty. this value is referenced from "letter reference table" in salesforce which will have different letter types for different countries.

global with sharing class GC_TaxInformationController  {

    public static final string MCF_TAXLETTER = 'MCF_TaxLetter_';
    public static final string TAX_LETTER = 'Tax_Letter';
    
     
    public class TaxInformationResponse {
        @AuraEnabled public String downloadUrl {get; set;}
        @AuraEnabled public Boolean isSuccess {get; set;}
        @AuraEnabled public String message {get; set;}
    }
    
    @auraEnabled
    public static Contract_c__c getContractInfo(string contractId){
        Contract_c__c result = new contract_c__c();
        try {
            result = [select id, name, Account__r.Name from contract_c__c where id =: contractId WITH USER_MODE];
        }catch (exception e){
            return result;
        }
        return result;
    }
    
    @auraEnabled
    public static TaxInformationResponse getTaxInformation(String vContractId, String selectedYear, String selectedMonth, string selectedaccount) {
        System.debug('Contract ID = ' + vContractId + ' Year = ' + selectedYear + ' Month = ' + selectedMonth + ' Account = ' + selectedaccount);
        TaxInformationResponse response = new TaxInformationResponse();
        Contract_c__c contract;
        String user_locale = UserInfo.getLocale();
        try {
            list<sObject> contractAccess = new list<sObject>();

            if ( (vContractId != null && vContractId != '')) {
                contractAccess = AccessControllUtil.AccessCheck(vContractId);
                
                if(contractAccess.size() == 0){
                    throw new AuraHandledException(System.Label.GC_Insufficient_access);
                }
            }
            
            id contractid;
            string param = vContractId;
            System.debug('param:' + param);
            if (String.isNotBlank(param)) {
                //Verify that the param is a valid ID
                list<contract_c__c> contCount = [select id, account__c from Contract_c__c where id = :param WITH USER_MODE];
                if (contCount.size() > 0) {
                    contractId = param;
                    if (selectedaccount == null || selectedaccount == ''){
                        selectedaccount = contCount[0].Account__c;
                    }
                } else {
                    contractId = GP_Utility.getFallBackContract();
                }

            } else { //If someone knocks off the URL, pick the last contract viewed
                contractId = GP_Utility.getFallBackContract();
            }
            if (contractId != null) {
                contract = Database.query('select Commencement_date__c, Payment_Amount__c, Next_Due_Date__c, Net_investment__c, Last_Payment_Date__c, ' +
                        'Invoice_Date__c, Contract_Type__c, Final_Payment_Date__c, Term__c, Gross_Equipment_Cost__c, Past_Due_Total__c, Variable_Payment__c, Contract_status_code__c, ' +
                        ' Past_Due_Rental__c, Program_Type__c,  Country_Code__c, source__c, branch__c, Branch_Code__c, name, currencyisocode, Active_Assets__c from contract_c__c where id = \'' + String.escapeSingleQuotes(contractId) + '\''); // SOQL Injection - SM
                string country = GP_Utility.getCountryBySource(contract.source__c, contract.Country_Code__c);
              
       // string CountryCode = contDetails.SOURCE__c.substring(0,2);
        
                System.debug('Country code After conversion Source Database'+ contract.SOURCE__c.substring(0,2));

                system.debug('***********contract.Country_Code__c' + contract.Country_Code__c);
                
                TA_Country__c settings = GP_Utility.getCountrySettings(country);
                                system.debug('***********settings' + settings);

            }
            return getData(response, contract, selectedYear, selectedMonth, selectedaccount);

        } catch (Exception e) {
            system.debug('exception is: ' + e + ' Trace: ' + e.getStackTraceString());
            response.isSuccess = false;
            response.message = e.getMessage();
            return response;
        }
    }

    @AuraEnabled
    public static TaxInformationResponse getData(TaxInformationResponse response, Contract_c__c contract, String selectedYear, String selectedMonth, string selectedaccount) {
    
        string country = GP_Utility.getCountryBySource(contract.source__c, contract.Country_Code__c);//rmeda getting country code  based on contract source and branch codes.
        system.debug('country code is:::::::' + country);
       
        String CountryCode = String.isNotBlank(country)
            ? country
            : (String.isNotBlank(contract.Country_Code__c)
                ? contract.Country_Code__c
                : (String.isNotBlank(contract.SOURCE__c) && contract.SOURCE__c.length() >= 2
                    ? contract.SOURCE__c.substring(0,2)
                    : null));

        if (String.isNotBlank(CountryCode) && CountryCode.toUpperCase() == 'UK') {
            CountryCode = 'GB';
        }
          
        System.debug('Country code After conversion Source Database'+ CountryCode);
        
        TA_Country__c settings = GP_Utility.getCountrySettings(CountryCode); //rmeda getting specified country record details based on country code .
        system.debug('settings:::::::' + settings);

        String letterType = GP_CountrySettings__c.getinstance(settings.name).GP_Tax_Letter_Type__c; //rmeda getting letter type value from country settings for specified country name from country record. ex: for US letter type value is 'US - Audit Letter';
        
        //Move userCountry and query out of if statement to pass to getLetter method 
        //to set As_Of_Date__c field for MED Audit Letter - Stories 96541, 96544 and 96538 - RonT
        String userCountry;
        User user = [SELECT LanguageLocaleKey FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE];
        userCountry = GC_Utility.getCountryCode(user.LanguageLocaleKey);

        if(letterType==null){
            try{
                letterType = userCountry + '_'+ MCF_TAXLETTER + user.LanguageLocaleKey;
                //letterType = MCF_TAXLETTER + usercountry + '_'+ user.LanguageLocaleKey;
                system.debug('New Letter Type' + letterType);
            }
            catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }

        // convert to the date as per UI selection.
        //get the number of days in current month.
        Integer year = integer.valueof(selectedYear);
        Integer month = integer.valueof(selectedMonth);
        Integer day = date.daysInMonth(year, month); //gettting the number of days in month based on selected month and year.
        if (month >= Date.today().month() && year >= Date.today().year()) {
            response.message = Label.Please_select_month_and_year;
            response.isSuccess = false;
            return response;
        }

        if (year == Date.today().year() && month == Date.today().month())
            day = Date.today().day();// sending today's day as integer.
        Date choseDate = date.newInstance(year, month, day);  //creating new instance for date choosen for tax information by user (yyyy-mm-dd hh:mm:ss).

        return getLetter(response, selectedAccount, choseDate, letterType, userCountry);
    }


    @AuraEnabled
    public static List<Account> getAccnts() {
        //For Internal users, just grab the currently searched Account
        system.debug('session data = ' + GP_Session_Data__c.getInstance().text_value__c );
        if (GP_Utility.isInternalPortalUser() && GP_Session_Data__c.getInstance().text_value__c != null) {
            return [select id,name, ccan__c, source__c from account where id = :GP_Session_Data__c.getInstance().text_value__c WITH USER_MODE];
        } else {
            return [
                    select id,name, ccan__c, source__c
                    from account
                    where recordtypeid != :AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
                    and ccan__c != null
            ];
        }
    }

    //Added userCountry parameter to set As_Of_Date__c field for MED Audit Letter - Stories 96541, 96544, and 96538 - RonT
    @AuraEnabled
    public static TaxInformationResponse getLetter(TaxInformationResponse response, String selectedAccount, Date choseDate, String letterType, String userCountry) { //rmeda creating getLetter Method
        salesforcerequestdocumentSfaccountreque.SFAccountRequest request = null;
        salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS =
                new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();

        System.debug('selected documentWS ::::::::::::::::' + documentWS);

        //create SB_Account_Letter object which is needed to build the webcall
        SB_Account_Letter__c acctLetter = new SB_Account_Letter__c();
        acctLetter.Account__c = selectedAccount;
        acctLetter.Audit_Date__c = choseDate;
        acctLetter.Letter_Type__c = letterType;

        //Set As_Of_Date__c for MED Audit Letter only - Story 96541, 96544, and 96538 - RonT
        if (userCountry == 'ES' || userCountry == 'PT' || userCountry == 'IT') {
             acctLetter.As_Of_Date__c = choseDate;
        }

        system.debug(' acctLetter.Account__c' +  acctLetter.Account__c);
        system.debug(' acctLetter.Letter_Type__c' +  acctLetter.Letter_Type__c);
        system.debug(' acctLetter.Audit_Date__c' +  acctLetter.Audit_Date__c);

        //create SB_Ref_Table__c object which is needed to build the webcall
        Letter_Reference_Table__mdt refClass = new Letter_Reference_Table__mdt();
        List<Letter_Reference_Table__mdt> refClassList = [
                select Letter_Name__c, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, Is_Audit__c, Letter_Description__c, Manual_Fields__c
                from Letter_Reference_Table__mdt
                where Letter_Name__c = :letterType
                limit 1
        ];
        String ebsInstance = [select EBS_Instance__c from EBS_Instance__mdt where DeveloperName =: TAX_LETTER WITH USER_MODE].EBS_Instance__c;      
        if(!refClassList.isEmpty()){
            
            refClass = refClassList[0];
        }
        
       
        system.debug(' refClass.refClass' + refClass);

        //create Asset__c object which is needed to build the webcall: Will Stay empty for this call.

        list<Contract_c__c> contractIds = [select Id from Contract_c__c where Account__c = :acctLetter.Account__c WITH USER_MODE];
        system.debug('rmeda****list:contractIds: ' + contractIds);

        list<Asset__c> selectedAssetList = new list<Asset__c>();

        //rmeda Formating payload into the needed xml structure for this webcall -
        //rmeda Due to sharing rules the getXMLRequest will not be-able to get and return asset level data needed for the call.

        list<Contract_c__c> selectedcontractList = new list<Contract_c__c>();
        SB_AccountLetterUtil util = new SB_AccountLetterUtil();
        system.debug('contract list is'+selectedcontractList+' &  acctLetter'+acctLetter);
        system.debug('Asset list is'+selectedAssetList+'& refClass'+refClass);
       
        request = util.getXMLRequest(acctLetter, refClass, selectedAssetList, selectedcontractList);
        System.debug('request is ' + request);
        
        //rmeda Getting asset level data to put into the 'request' before initiating the webservice.
        Get_Assets contract_assets = new Get_Assets();
        selectedAssetList = contract_assets.getAssets(contractIds);//asset level data is now stored in selectedAssetList

        //rmeda building and populating the correct object needed for the asset data
        salesforcerequestdocumentSfaccountreque.SFLetters sfletter = new salesforcerequestdocumentSfaccountreque.SFLetters();
        sfletter.Contracts = new salesforcerequestdocumentSfaccountreque.Contracts();
        sfletter.Contracts.Contract = new list<salesforcerequestdocumentSfaccountreque.Contract>();
        sfletter.Contracts.Contract = Load_Assets(selectedAssetList, acctLetter, refClass, selectedAssetList);//rmeda  formatting asset data for the webcall
        system.debug('rmeda sfletter.Contracts.Contract :' + sfletter.Contracts.Contract);
        request.SFLetters.Contracts.Contract = sfletter.Contracts.Contract;//rmeda Sticking the asset data needed for contract in the webservice 'request' element.
        request.ebsInstance = ebsInstance;
        //Set dwhInstance below for MED Audit Letter - Story 96541, 96544, and 96538 - RonT
        request.dwhInstance = [select DWH_Instance__c from EBS_Instance__mdt where developername = 'Account_Letters' WITH USER_MODE].DWH_Instance__c;
        //////////////////////////////////////////////////////////////////////////////////////

        //Setting up where to send the webservice request and timouts of the call
        documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB_AccountLetter';

        documentWS.timeout_x = 120000;
        String localResponse = documentWS.getAccountLetter(request);

        system.debug('rmeda response call: ' + response);

        SB_Utility toolkit = new SB_Utility();

        String error = toolkit.getError(localResponse);
        System.debug('Error =' + error);
        if (error == null) {
            String att = toolkit.getAttachment(localResponse);
            System.debug('+++++rmeda Start of Attachment...........');
            System.debug(att);
            System.debug('+++++rmeda End of Attachment...........');
            response.downloadUrl = att;
            response.isSuccess = true;
            return response;
        } else {
            System.debug('Error Occured processing the request :' + error);
            response.message = Label.Error_occured_processing_request;
            response.isSuccess = false;
        }
        return response;
    }

//rmeda building and formatting the asset data and associated it with contract
    public static List<salesforcerequestdocumentSfaccountreque.Contract> 
        Load_Assets(list<Asset__c> allAssets, SB_Account_Letter__c serviceLetter, Letter_Reference_Table__mdt letterDetails, 
                    list<Asset__c> selectedAssetList) {

        system.debug('rmeda in Load_Assets');
        system.debug('rmeda assetList' + selectedAssetList);

        list<salesforcerequestdocumentSfaccountreque.Contract> result = new list<salesforcerequestdocumentSfaccountreque.Contract>();
        set<Id> contractSet = new set<Id>();
        list<Contract_c__c> allContracts = new list<Contract_c__c>();


        SB_AccountQueryUtil sb_utl = new SB_AccountQueryUtil();
        allContracts = sb_utl.getContractList(serviceLetter, contractSet, letterDetails);
        //3638 Starts
        
        Set<String> contractid = new set<String>();
       
       for (Contract_c__c c: allContracts)
        {
          contractid.add(c.id);
        }
        
        list <contract_c__c> ConList1 = [select id,Contract_Status__c ,(select id, asset_status__c from Assets2__r where 
                                           asset_status__c = 'Terminated' limit 1 ) from Contract_c__c where id IN : contractid and
                                           Contract_Status__c in ('BOOKED' , 'EVERGREEN') WITH USER_MODE];
                                           
        //3638 Ends                                   

        for (Contract_c__c c : allContracts) {

            salesforcerequestdocumentSfaccountreque.Contract cVO = new salesforcerequestdocumentSfaccountreque.Contract();
            cVO.Assets = new salesforcerequestdocumentSfaccountreque.Assets();
            cVO.Assets.Asset = new list<salesforcerequestdocumentSfaccountreque.Asset>();

            sb_utl.populateContractInfo(c, cVO,ConList1);
            system.debug('rmeda Load_Assets allAssets: ' + allAssets);

            for (Asset__c a : allAssets) {
                if (c.Id == a.Contract_Number__c) {
                    salesforcerequestdocumentSfaccountreque.Asset aVO = new salesforcerequestdocumentSfaccountreque.Asset();
                    aVO = sb_utl.populateAssetInfo (a);
                    cVO.Assets.Asset.add (aVO);
                }
            }
            result.add(cVO);

        }
        return result;
    }

//rmeda Getting around sharing rules.  This is needed to grab the assets when initiated by customer portal user.
//rmeda The class must be 'without sharing' - meaning no sharing rules are being enforced. Data retrieval has not restrictions.
	@testvisible
    private without sharing class Get_Assets {

        public list<Asset__c> aList = new list<Asset__c>();//rmeda

        public list<Asset__c> getAssets(list<Contract_c__c> contractIds) {
//ALM 3109 Purchase_Option__c is added as part of Audit letter changes
            for (Asset__c a : [
                    select Contract_Number__c, Year__c, ASSETDETAILDESCR__c,
                            Manufacturer__c, Model__c,Purchase_Option_Amount__c,
                            SerialNumber__c, Disposition_Date__c,Asset_Status__c, Name, Net_Investment__c, Option_Balloon__c,Purchase_Option__c,
                            Description__c,Equipment_Cost__c,Residual_Amount__c
                    from Asset__c
                    where Contract_Number__c IN:contractIds WITH USER_MODE
            ]) {
// Add MED Changes - SM
                //assetwrapper aw = new assetwrapper(a);
                aList.add(a);
            }
            system.debug('rmeda returning aList from Get_Assets: ' + aList);
            return aList;
        }

    }
}