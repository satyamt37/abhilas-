public virtual class GC_WesternUnion {
    public static String amountToPay { get; set; }
    public static String westernUnionUrl { get; set; }
    public static String accountNumber { get; set; }
    public static String firstName { get; set; }
    public static String lastName { get; set; }
    public static String address { get; set; }
    public static String city { get; set; }
    public static String state { get; set; }
    public static String zip { get; set; }
    public static String paymentDate { get; set; }
    public static String clientId { get; set; }
    public static String payee { get; set; }
    public static String emailAddress { get; set; }
    public static Decimal paymentMade {get; set;}
    public static String transType = 'CHECKING';
    public static String customerFirstName { get; set; }
    public static String customerLastName { get; set; }
    public static String customerEmail {get; set;}
    public static String description { get; set; }
    public static Decimal additionalAmount {get; set;}
    public static TA_Country__c settings {get;set;}
    
    public static void setParametersForWesternUnion(String contractName, String contractSource, String contractBranch) {
        //set constants
        String country = GP_Utility.getPortalCountry1(contractSource, contractBranch);
        westernUnionUrl = CP_CountrySettings__c.getInstance(country).WU_URL__c;
        
        clientId = CP_CountrySettings__c.getInstance(country).WU_Client_ID__c;
        payee = '000008';
        
        //setup values based on user, contract and time
        paymentDate = System.now().format('MM/dd/yyyy');
        accountNumber = contractName.replaceAll('-', '');
        firstName = UserInfo.getFirstName();
        lastName = UserInfo.getLastName();
        emailAddress = GC_Utility.currentUser.Contact.Email;
    }
    
    @AuraEnabled
    public static boolean isInternalUser()
    {
        return GC_Utility.isInternalPortalUser();
    } 
    
    public static String getOvernightAddress(String contractSource, String contractBranch) {
        String country = GP_Utility.getPortalCountry1(contractSource, contractBranch);
        return CP_CountrySettings__c.getInstance(country).Overnight_Address__c;
    }
    
    public static String getWireAddress(String contractSource, String contractBranch) {
        String country = GP_Utility.getPortalCountry1(contractSource, contractBranch);
        return CP_CountrySettings__c.getInstance(country).WireAddress__c;
    }
    
    public static Boolean getIsSpeedpay(String contractSource, String contractBranch) {
        String country = GP_Utility.getPortalCountry1(contractSource, contractBranch);
        return CP_CountrySettings__c.getInstance(country).CP_WU_SpeedPay_Services__c;
    }
    
    public static String getSpeedpayURLForWesternUnion(String contractSource, String contractBranch) {
        String country = GP_Utility.getPortalCountry1(contractSource, contractBranch);
        String url;
        system.debug('country in WU: ' + country);
        Organization orgDetails = [SELECT Id, InstanceName, IsSandbox, Name FROM Organization];
        system.debug('orgDetails in WU: ' + orgDetails);
        if (orgDetails.IsSandbox) {
            if (country.equalsIgnoreCase('US')) {
                url = System.Label.CP_WU_SpeedPay_TestInstance_URL;
                System.debug('URL is'+url);
            }
            else {
                url = System.Label.CP_WU_SpeedPay_TestInstance_URL_FCC;
            }
        }
        else {
            url = CP_CountrySettings__c.getInstance(country).WU_Speedpay_URL__c;
        }
        system.debug('url in WU: ' + url);
        return url;
    }
    // update wsdl for DWH oracle data 
    //this existing service added newly to make sure the customer payment records in IL before they hit WU.
    /*public static void setContractPaymentInInfoLease(Contract_c__c contract, String paymentAmount) {
CP_IL_Service.ContractServiceExport_ContractServiceHttpPort service = new CP_IL_Service.ContractServiceExport_ContractServiceHttpPort();

CP_IL_MakePaymentReq.MakeContractPaymentRequest request = new CP_IL_MakePaymentReq.MakeContractPaymentRequest();
CP_IL_MakePaymentReq.paymentUpdate paymentUpdate = new CP_IL_MakePaymentReq.paymentUpdate();
request.paymentUpdate = paymentUpdate;
paymentUpdate.contractNumber = contract.Name;
paymentUpdate.pymtAmtSent = paymentAmount;
paymentUpdate.pymtType = 'Payment';
paymentUpdate.datePymtSent = System.now().format('MM/dd/yyyy');

String source = 'AE';
String currency_x = '';

CP_IL_MakePaymentResp.MakeContractPaymentResponse response;
response = service.setContractPaymentObject(request, source, contract.SOURCE__c, currency_x);
System.debug('set contract payment object response is:' + response);
if (response.ErrorReturn != null && response.ErrorReturn.size() > 0) {
System.debug('Failed calling setContractPayment - Error code was:' + response.ErrorReturn[0].ErrorCode
+ ' Error message was:' + response.ErrorReturn[0].ErrorMessage);
}
}*/
    
    @AuraEnabled
    public static WesternUnionInitPayResponse initSpeedPay(String contractId, Boolean speedpay) {
        Contract_c__c contract = getContract(contractId);
        
        WesternUnionInitPayResponse response = new WesternUnionInitPayResponse();
        response.speedpay = speedpay;
        
        if (response.speedpay) {
            String wuSpeedpayURL = getSpeedpayURLForWesternUnion(contract.SOURCE__c, contract.Branch__c);
            String contractNumber = contract.Name.replaceAll('-', '');
            list<string> prExclusionList = GC_Setting__mdt.getInstance('Exclude_PR').Value__c.split(';');
            if (prExclusionList.contains(contract.Book_Classification__c)){
                response.allowPR = false;
            }
            // fetch the wallet records
            try {
                List<CP_WU_Speedpay.WalletRecord> walletRecords = getWalletInfo(contractNumber, null, wuSpeedpayURL);
                
                if (walletRecords != null) {
                    for (CP_WU_Speedpay.WalletRecord wr : walletRecords) {
                        response.walletOptions.add(new GC_Utility.PicklistOption(wr.walletId, wr.accountNickName + ' - ' + wr.debitAccount));
                    }
                }

            }
            catch (Exception e) {
                throw new AuraHandledException(System.Label.Error_occured_processing_request);
            }
        }
        
        return response;
    }
    
    // Public Note Future Payment method

    public static String futurepaySFPublicNote(String contractId, String accountId, String confNo) {
        String returnvalue;
        try {
            Public_Note__c note = new Public_Note__c();
            note.Contract__c = contractId;
            note.Account__c = accountId;
            note.Note_Type__c = 'Payment Information';
            note.Subject__c = 'Future Pay';
            note.Comments__c = 'Future Pay Application Needed. Confirmation# '+ confNo;
			
            GC_WesternUnion.saveUtility su = new GC_WesternUnion.saveUtility();
            su.insertPublicNote(note);
            returnvalue = 'Success';
        } catch(Exception e) {
            System.debug('Error>>'+e.getMessage() +'--'+e.getLineNumber());
            returnvalue =  e.getMessage() +'--'+e.getLineNumber();
        }
        return returnvalue;
    }
    
    @AuraEnabled
    public static GC_Utility.DetailedResponse pay(String contractId, Boolean isBuyout, String throughDateString, String walletId, Boolean authorized, Decimal paymentAmount, List<PayHistoryItems> payHistoryItems, String customerFirstName, String customerLastName, String customerEmail, Decimal totalAmountToPay,Decimal additionalAmount, String description, Decimal prAmount) { 
        Contract_c__c contract = getContract(contractId);
        
        Integer futureScheduleDays = 30;
        
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        
        setParametersForWesternUnion(contract.Name.replaceAll('-', ''), contract.SOURCE__c, contract.Branch__c);
        Date throughDate = Date.valueOf(throughDateString);
        if (throughDate != null && (throughDate < System.today() || throughDate > System.today().addDays(futureScheduleDays))) {
            response.isSuccess = false;
            response.message = String.format(System.Label.GP_Buyout_Date_must_be_greater_than_todays_date,new List<String>{String.valueOf(futureScheduleDays)});
            return response;
        }
        
        if(paymentAmount > 250000){
            response.isSuccess = false;
            response.message = System.Label.CP_WU_Payments_above_limit;
            return response;
        }
        try {
            if (!Test.isRunningTest()) {
                //setContractPaymentInInfoLease(contract, String.valueOf(paymentAmount));
            }
            
            
            CP_WU_Speedpay.CustomerInformation customerInformation = new CP_WU_Speedpay.CustomerInformation();
            customerInformation.creditAccount = contract.Name.replaceAll('-', '');
            
            //rmeda ALM 2175 this code is to just pass the max of no of characters accepted by wu Systems for each of the below tags.
            String addressline = contract.Contract_Bill_To_Address1__c;
            if (addressline != null && addressline.length() > 36) {
                customerInformation.debitAddress1 = addressline.substring(0, 35);//wu accepts max of 36 characters in address line 1.
                
                if (addressline.length() > 72) {
                    customerInformation.debitAddress2 = addressline.substring(35, 71);
                }
                else {
                    customerInformation.debitAddress2 = addressline.substring(35);
                }
            }
            else {
                customerInformation.debitAddress1 = addressline;
                customerInformation.debitAddress2 = '';
            }
            
            //wu accepts max of 25 characters in city field.
            if (contract.Contract_Bill_To_City__c != null && contract.Contract_Bill_To_City__c.length() > 25) {
                contract.Contract_Bill_To_City__c = contract.Contract_Bill_To_City__c.substring(0, 24);
            }
            else {
                customerInformation.creditCity = contract.Contract_Bill_To_City__c;
            }
            
            firstName = String.isNotBlank(firstName) && firstName.length() > 15 ?
                firstName.substring(0, 14) : firstName;
            lastName = String.isNotBlank(firstName) && lastName.length() > 50 ?
                lastName.substring(0, 49) : lastName;
            
            
            string contractzip = contract.Contract_Bill_To_Zip_Postal_Code__c;
            //ALM3274
            //String postalcontractzip = contractzip.split('-').get(0);
            String postalcontractzip = contractzip != null ? contractzip.substring(0, 5) : contractzip;
            
            //rmeda ALM 2175 code changes ends.
            customerInformation.debitCity = contract.Contract_Bill_To_City__c;
            customerInformation.debitState = contract.Contract_Bill_To_State_Province__c;
            customerInformation.debitZip = postalcontractzip;
            customerInformation.creditZip = postalcontractzip;
            //ALM3274 SP 10/06/2021
            if (contract.SOURCE__c == 'US') {
                
                String addresslineUS = contract.Contract_Address__c;
                if (addresslineUS != null && addresslineUS.length() > 36) {
                    customerInformation.debitAddress1 = addresslineUS.substring(0, 35);//wu accepts max of 36 characters in address line 1.
                    
                    if (addressline.length() > 72) {
                        customerInformation.debitAddress2 = addresslineUS.substring(35, 71);
                    }
                    else {
                        customerInformation.debitAddress2 = addresslineUS.substring(35);
                    }
                }
                else {
                    customerInformation.debitAddress1 = addresslineUS;
                    customerInformation.debitAddress2 = '';
                }
                
                customerInformation.debitCity = contract.Contract_City__c;
                customerInformation.debitState = contract.Contract_State_Province__c;
                string contractzipUS = contract.Contract_Zip_Postal_Code__c;   
                if(contractzipUS != null)
                customerInformation.debitZip = contractzipUS.substring(0, 5);
            }
            //ALM3274 Changes end.
            
            // western union does not accepts dashes "-" in zip code and it should be only 9 digits.
            if (contract.Contract_AR_Zip_Postal_Code__c != null && contract.Contract_AR_Zip_Postal_Code__c.contains('-')) {
                customerInformation.debitZip = customerInformation.debitZip.replaceAll('-', '');
                customerInformation.creditZip = customerInformation.creditZip.replaceAll('-', '');
            }
            
            if(GC_Utility.isInternalPortalUser()){
                customerInformation.creditFirstname = customerFirstName;
                customerInformation.creditLastname = customerLastName;
                customerInformation.debitName = customerFirstName + ' ' + customerLastName;
                firstName = customerFirstName;
                lastName = customerLastName;
            }
            else{ 
                customerInformation.creditFirstname = firstName;
                customerInformation.creditLastname = lastName;
                customerInformation.debitName = firstName + ' ' + lastName;
            }
            customerInformation.creditState = contract.Contract_Bill_To_State_Province__c;
            //rmeda ALM 2175 code changes begins.
            if (customerInformation.debitName != null && customerInformation.debitName.length() > 50) {
                customerInformation.debitName = customerInformation.debitName.substring(0, 49);
            }
            //rmeda ALM 2175 code changes ends.
            
            // find the current wallet record
            String wuSpeedpayURL = getSpeedpayURLForWesternUnion(contract.SOURCE__c, contract.Branch__c);
            List<CP_WU_Speedpay.WalletRecord> wr_lst = getWalletInfo(accountNumber, null, wuSpeedpayURL);
            CP_WU_Speedpay.WalletRecord currentWalletRecord;
            for(CP_WU_Speedpay.WalletRecord wr : wr_lst){
                if(wr.walletId.equalsIgnoreCase(walletId)){
                    currentWalletRecord = wr;
                    break;
                }
            }
            // setup the debit information
            CP_WU_Speedpay.DebitInformation debitInformation = new CP_WU_Speedpay.DebitInformation();
            if (String.isNotBlank(walletId) && currentWalletRecord != null) {
                debitInformation.paymentType = currentWalletRecord.paymentType;
                debitInformation.debitRouting = currentWalletRecord.debitRouting;
                
                //wu requested to send astrik before bank account. so wu can retrive full bank account number on their tables.
                debitInformation.debitAccount = 'X' + currentWalletRecord.debitAccount;
                
                debitInformation.expDate = currentWalletRecord.expirationDate;
                debitInformation.transtype = currentWalletRecord.transType;
                
                //wu needs this to be true to retrieve full debit information when we are sending only last 4 digits of debit account number.
                debitInformation.retrieveWallet = true;
            }
            
            CP_WU_Speedpay.PaymentInformation paymentInformation = new CP_WU_Speedpay.PaymentInformation();
            paymentInformation.paymentAmount = paymentAmount;
            paymentInformation.scheduledPaymentDate = throughDate;
            if(GC_Utility.isInternalPortalUser()){
                paymentInformation.emailAddress = customerEmail;
            }
            else{
            paymentInformation.emailAddress = emailAddress;
            }
            //these values should be static and hardcoded.
            paymentInformation.feeAmount = 0;//this is required tag.
            paymentInformation.feeChargeType = 'INCLUDED';
            paymentInformation.collectorId = 'webservice';//wu expecting value webservice for payments to processed.
            paymentInformation.collectorGroup = 'WEB';//collector group is name of group/contract number to which payment will be posted. web
            
            CP_WU_Speedpay.PaymentProcessingDirections paymentProcessingDirections = new CP_WU_Speedpay.PaymentProcessingDirections();
            if (contract.SOURCE__c.startsWith('US')) {
                paymentProcessingDirections.creditSiteId = 'PROD';//this field should be PROD then only western union Systems can pick the payments with this site id for nightly file in their Systems for US contracts.
            }
            if (contract.SOURCE__c.startsWith('FCC')) {
                paymentProcessingDirections.creditSiteId = 'FCCC';//this field should be FCCC then only western union Systems can pick the payments with this site id for nightly file in their Systems for FCC contracts.
            }
            paymentProcessingDirections.creditInstId = 'WEB';//this field indicates the mode of payment(payment was submitted through).
            paymentProcessingDirections.payeecode = 'WEB';//this field indicates the mode of payment(payment was submitted through).
            //these values should be static and hardcoded changes ends.
            
            CP_WU_Speedpay.PaymentInsertRecord payment = new CP_WU_Speedpay.PaymentInsertRecord();
            payment.customerInformation = customerInformation;
            payment.debitInformation = debitInformation;
            payment.paymentInformation = paymentInformation;
            payment.paymentProcessingDirections = paymentProcessingDirections;
            
            CP_WU_Speedpay.SpeedpayPaymentPostResult spresult = new CP_WU_Speedpay.SpeedpayPaymentPostResult();
            spresult.responseCode = 0;
            
            CP_WU_Speedpay.SpeedpayExtendedServiceSoap service = new CP_WU_Speedpay.SpeedpayExtendedServiceSoap();
            service.timeout_x = 120000;
            service.endpoint_x = 'callout:GISDataPower_FPDMiddleware_WU_insertPayment';//rmeda wu iib
            
            CP_WU_Speedpay.InsertPaymentResponse_element paymentResponse = service.InsertPayment(payment, spresult, wuSpeedpayURL);
            
            String paymentId = paymentResponse.spresult.paymentId;
            List<String> payments = new List<String>();
            Integer count = 0;
            if( description == NULL||(description=='[]'))
            {
                count=0;
            }
            else{
            for(String p: description.split('",'))
            {
                if(!(p.contains('PAYMENT')))
                {
                    count+=1;
                }
            }
            }
            
            if (String.isNotBlank(paymentId) && String.isBlank(paymentResponse.spresult.errorText)) {
                response.isSuccess = true;
                response.message = System.Label.CP_WU_Payment_Confirmation + ' ' + paymentId;
                settings = GC_Utility.getCountrySettings(); 
                if(settings.Enable_Make_Payment_Case__c){
                    try{
                        String d='';        
                        List<String> data = (List<String>) JSON.deserialize(description, List<String>.class);
                        for(String des1: data)
                        {
                            d +=des1+'\r\n';
                        }
                        String des = d+'\r\n';
                        des += 'Additional/Other Amount USD ' + additionalAmount+'\r\n';
                        des += 'Total Amount to pay USD ' + paymentAmount+'\r\n';
                        des += 'Payment Conf# ' + paymentId+'\r\n';
                        des += 'Payment from : ' + firstName+' '+lastName;
                        String loggedinfirstName = UserInfo.getFirstName();
                        String loggedinlastName = UserInfo.getLastName();
                        string subject = 'MCF Make a Payment : '+contract.Name+' : '+paymentAmount;
                        string summary = 'Portal User : '+loggedinfirstName+' '+loggedinlastName;
                        GC_WesternUnion.createCase('Customer Services', 'NABC_CUSTOMERSOLUTIONS', '', 'Contract Modification', 'Non-Payment Relief', 'Principal Reduction', 'Portal', '', 'Principal Reduction on Contract ' + contract.Name, '', 
                                            contract.Id, contract.Country_Code__c, contract.Account__c, totalAmountToPay, contract.source__c, contract.CurrencyIsoCode, paymentAmount, 
                                            throughDate, contract.Name, additionalAmount, paymentId, null);
                    }
                    catch(Exception e)
                    {
                        
                    }
                    if (prAmount >0){
                        try{
                            GC_WesternUnion.createCase('Customer Services', 'NABC_CUSTOMERSOLUTIONS', '', 'Contract Modification', 'Non-Payment Relief', 'Principal Reduction', 'Portal', '', 'Principal Reduction on Contract ' + contract.Name, '', 
                                            contract.Id, contract.Country_Code__c, contract.Account__c, totalAmountToPay, contract.source__c, contract.CurrencyIsoCode, paymentAmount, 
                                            throughDate, contract.Name, additionalAmount, paymentId, null);
                        }catch(Exception e)
                        {
                            
                        }
                    }
                }
            }
            //wu accepts only 2 payments per day to be paid same day or scheduled for future. so added user friendly error message.
            else if (String.isNotBlank(paymentResponse.spresult.errorText) && (paymentResponse.spresult.errorText == 'CREDIT: Velocity Warning Msg - Count=2 Days=1' || paymentResponse.spresult.responseCode == 3802)) {
                response.isSuccess = false;
                response.message = System.Label.CP_WU_Maximum_payments;
            }
            else if (String.isNotBlank(paymentResponse.spresult.errorText) && (paymentResponse.spresult.errorText == 'Payment Amount must be greater than 0.' || paymentResponse.spresult.responseCode == 3006)) {
                
                response.isSuccess = false;
                response.message = System.Label.CP_WU_Total_Amount_To_Pay;
            }
            else if (String.isNotBlank(paymentResponse.spresult.errorText) && (paymentResponse.spresult.responseCode == 3823)) {//for invalid user email address error.
                
                response.isSuccess = false;
                response.message = System.Label.CP_WU_Invalid_User_Email_Address;
            }
            else if (String.isNotBlank(paymentResponse.spresult.errorText) && (paymentResponse.spresult.responseCode == 3307)) {
                
                response.isSuccess = false;
                response.message = System.Label.CP_WU_Unable_to_Process_duplicate_payments;
            }
            else if (String.isNotBlank(paymentResponse.spresult.errorText)) {
                
                response.isSuccess = false;
                response.message = System.Label.Error_occured_processing_request;
            }
            
        }
        catch (Exception e) {
            
            throw new AuraHandledException(System.Label.Error_occured_processing_request);
        }
        
        return response;                   
    }
    
    @AuraEnabled
    public static GC_Utility.DetailedResponse pay(String contractId, Boolean isBuyout, String throughDateString, String walletId, Boolean authorized, Decimal paymentAmount, List<PayHistoryItems> payHistoryItems, String customerFirstName, String customerLastName, String customerEmail, Decimal totalAmountToPay,Decimal additionalAmount, String description, List<PayHistoryDetails> selectedRowsDetail, Decimal prAmount, string prReason) { 
       
        Contract_c__c contract = getContract(contractId);
        
        //Split invoice numbers 
        List<String> invoiceNumbers = new List<String>();        
        for(PayHistoryDetails payHistory : selectedRowsDetail){
            String[] temp = (payHistory.invoiceNumbers).split(',');
            if(!temp.isEmpty()){
            	invoiceNumbers.addAll(temp);
            }
        }
        System.debug('invoiceNumbers: '+ invoiceNumbers);
        
        CP_WU_Speedpay.ArrayOfSplit arrayOfSplit = new CP_WU_Speedpay.ArrayOfSplit();
        List<CP_WU_Speedpay.Split> splitList = new List<CP_WU_Speedpay.Split>();
        
        //Split invoice number and amount
        for(String invoiceData : invoiceNumbers){
            String[] temp = (invoiceData).split(':');
            CP_WU_Speedpay.Split split = new CP_WU_Speedpay.Split();
            split.splitAccount = contract.Name;
            if(!temp.isEmpty() && temp.size() >= 2){
                split.postingInfoMapAccount = temp[0];
            	split.splitAmount = Decimal.valueOf(temp[1]);
            }
            splitList.add(split);
        }
        if(additionalAmount != null && additionalAmount != 0){
            CP_WU_Speedpay.Split splitOthr = new CP_WU_Speedpay.Split();
            splitOthr.splitAccount = contract.Name; 
            splitOthr.postingInfoMapAccount = '';
            splitOthr.postingInfoAccount = 'PAY';
            splitOthr.splitAmount = additionalAmount; 
            splitList.add(splitOthr);
        }
        if(prAmount != null && prAmount != 0){
            CP_WU_Speedpay.Split splitPr = new CP_WU_Speedpay.Split();
            splitPr.splitAccount = contract.Name; 
            splitPr.postingInfoMapAccount = '';
            splitPr.postingInfoAccount = 'PAY';
            splitPr.splitAmount = prAmount; 
            splitList.add(splitPr);
        }
               
        arrayOfSplit.Split = splitList;
        
        System.debug('arrayOfSplit: '+ arrayOfSplit);
        
        Integer futureScheduleDays = 30;
        
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        
        setParametersForWesternUnion(contract.Name.replaceAll('-', ''), contract.SOURCE__c, contract.Branch__c);
        Date throughDate = Date.valueOf(throughDateString);
        if (throughDate != null && (throughDate < System.today() || throughDate > System.today().addDays(futureScheduleDays))) {
            response.isSuccess = false;
            response.message = String.format(System.Label.GP_Buyout_Date_must_be_greater_than_todays_date,new List<String>{String.valueOf(futureScheduleDays)});
            return response;
        }
        
        if(paymentAmount > 250000){
            response.isSuccess = false;
            response.message = System.Label.CP_WU_Payments_above_limit;
            return response;
        }
        try {
            if (!Test.isRunningTest()) {
                //setContractPaymentInInfoLease(contract, String.valueOf(paymentAmount));
            }
            
            
            CP_WU_Speedpay.CustomerInformation customerInformation = new CP_WU_Speedpay.CustomerInformation();
            customerInformation.creditAccount = contract.Name.replaceAll('-', '');
            
            //rmeda ALM 2175 this code is to just pass the max of no of characters accepted by wu Systems for each of the below tags.
            String addressline = contract.Contract_Bill_To_Address1__c;
            if (addressline != null && addressline.length() > 36) {
                customerInformation.debitAddress1 = addressline.substring(0, 35);//wu accepts max of 36 characters in address line 1.
                
                if (addressline.length() > 72) {
                    customerInformation.debitAddress2 = addressline.substring(35, 71);
                }
                else {
                    customerInformation.debitAddress2 = addressline.substring(35);
                }
            }
            else {
                customerInformation.debitAddress1 = addressline;
                customerInformation.debitAddress2 = '';
            }
            
            //wu accepts max of 25 characters in city field.
            if (contract.Contract_Bill_To_City__c != null && contract.Contract_Bill_To_City__c.length() > 25) {
                contract.Contract_Bill_To_City__c = contract.Contract_Bill_To_City__c.substring(0, 24);
            }
            else {
                customerInformation.creditCity = contract.Contract_Bill_To_City__c;
            }
            
            firstName = String.isNotBlank(firstName) && firstName.length() > 15 ?
                firstName.substring(0, 14) : firstName;
            lastName = String.isNotBlank(firstName) && lastName.length() > 50 ?
                lastName.substring(0, 49) : lastName;
            
            
            string contractzip = contract.Contract_Bill_To_Zip_Postal_Code__c;
            //ALM3274
            //String postalcontractzip = contractzip.split('-').get(0);
            String postalcontractzip = contractzip != null ? contractzip.substring(0, 5) : contractzip;
            
            //rmeda ALM 2175 code changes ends.
            customerInformation.debitCity = contract.Contract_Bill_To_City__c;
            customerInformation.debitState = contract.Contract_Bill_To_State_Province__c;
            customerInformation.debitZip = postalcontractzip;
            customerInformation.creditZip = postalcontractzip;
            //ALM3274 SP 10/06/2021
            if (contract.SOURCE__c == 'US') {
                
                String addresslineUS = contract.Contract_Address__c;
                if (addresslineUS != null && addresslineUS.length() > 36) {
                    customerInformation.debitAddress1 = addresslineUS.substring(0, 35);//wu accepts max of 36 characters in address line 1.
                    
                    if (addressline.length() > 72) {
                        customerInformation.debitAddress2 = addresslineUS.substring(35, 71);
                    }
                    else {
                        customerInformation.debitAddress2 = addresslineUS.substring(35);
                    }
                }
                else {
                    customerInformation.debitAddress1 = addresslineUS;
                    customerInformation.debitAddress2 = '';
                }
                
                customerInformation.debitCity = contract.Contract_City__c;
                customerInformation.debitState = contract.Contract_State_Province__c;
                string contractzipUS = contract.Contract_Zip_Postal_Code__c;   
                if(contractzipUS != null)
                customerInformation.debitZip = contractzipUS.substring(0, 5);
            }
            //ALM3274 Changes end.
            
            // western union does not accepts dashes "-" in zip code and it should be only 9 digits.
            if (contract.Contract_AR_Zip_Postal_Code__c != null && contract.Contract_AR_Zip_Postal_Code__c.contains('-')) {
                customerInformation.debitZip = customerInformation.debitZip.replaceAll('-', '');
                customerInformation.creditZip = customerInformation.creditZip.replaceAll('-', '');
            }
            
            if(GC_Utility.isInternalPortalUser()){
                customerInformation.creditFirstname = customerFirstName;
                customerInformation.creditLastname = customerLastName;
                customerInformation.debitName = customerFirstName + ' ' + customerLastName;
                firstName = customerFirstName;
                lastName = customerLastName;
            }
            else{ 
                customerInformation.creditFirstname = firstName;
                customerInformation.creditLastname = lastName;
                customerInformation.debitName = firstName + ' ' + lastName;
            }
            customerInformation.creditState = contract.Contract_Bill_To_State_Province__c;
            //rmeda ALM 2175 code changes begins.
            if (customerInformation.debitName != null && customerInformation.debitName.length() > 50) {
                customerInformation.debitName = customerInformation.debitName.substring(0, 49);
            }
            //rmeda ALM 2175 code changes ends.
            
            // find the current wallet record
            String wuSpeedpayURL = getSpeedpayURLForWesternUnion(contract.SOURCE__c, contract.Branch__c);
            List<CP_WU_Speedpay.WalletRecord> wr_lst = getWalletInfo(accountNumber, null, wuSpeedpayURL);
            CP_WU_Speedpay.WalletRecord currentWalletRecord;
            for(CP_WU_Speedpay.WalletRecord wr : wr_lst){
                if(wr.walletId.equalsIgnoreCase(walletId)){
                    currentWalletRecord = wr;
                    break;
                }
            }
            // setup the debit information
            CP_WU_Speedpay.DebitInformation debitInformation = new CP_WU_Speedpay.DebitInformation();
            if (String.isNotBlank(walletId) && currentWalletRecord != null) {
                debitInformation.paymentType = currentWalletRecord.paymentType;
                debitInformation.debitRouting = currentWalletRecord.debitRouting;
                
                //wu requested to send astrik before bank account. so wu can retrive full bank account number on their tables.
                debitInformation.debitAccount = 'X' + currentWalletRecord.debitAccount;
                
                debitInformation.expDate = currentWalletRecord.expirationDate;
                debitInformation.transtype = currentWalletRecord.transType;
                
                //wu needs this to be true to retrieve full debit information when we are sending only last 4 digits of debit account number.
                debitInformation.retrieveWallet = true;
            }
            
            CP_WU_Speedpay.PaymentInformation paymentInformation = new CP_WU_Speedpay.PaymentInformation();
            paymentInformation.paymentAmount = paymentAmount;
            paymentInformation.scheduledPaymentDate = throughDate;
            boolean isSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
            if(GC_Utility.isInternalPortalUser()){
                paymentInformation.emailAddress = customerEmail;
            }
            else if (isSandbox){
                paymentInformation.emailAddress = GC_Setting__mdt.getInstance('Speedpay_Customer_Email').Value__c;
            }
            else{
                paymentInformation.emailAddress = emailAddress;
            }
            //these values should be static and hardcoded.
            paymentInformation.feeAmount = 0;//this is required tag.
            paymentInformation.feeChargeType = 'INCLUDED';
            paymentInformation.collectorId = 'webservice';//wu expecting value webservice for payments to processed.
            paymentInformation.collectorGroup = 'WEB';//collector group is name of group/contract number to which payment will be posted. web
            
            CP_WU_Speedpay.PaymentProcessingDirections paymentProcessingDirections = new CP_WU_Speedpay.PaymentProcessingDirections();
            if (contract.SOURCE__c.startsWith('US')) {
                paymentProcessingDirections.creditSiteId = 'PROD';//this field should be PROD then only western union Systems can pick the payments with this site id for nightly file in their Systems for US contracts.
            }
            if (contract.SOURCE__c.startsWith('FCC')) {
                paymentProcessingDirections.creditSiteId = 'FCCC';//this field should be FCCC then only western union Systems can pick the payments with this site id for nightly file in their Systems for FCC contracts.
            }
            paymentProcessingDirections.creditInstId = 'WEB';//this field indicates the mode of payment(payment was submitted through).
            paymentProcessingDirections.payeecode = 'WEB';//this field indicates the mode of payment(payment was submitted through).
            //these values should be static and hardcoded changes ends.
            
            CP_WU_Speedpay.PaymentInsertRecord payment = new CP_WU_Speedpay.PaymentInsertRecord();
            payment.customerInformation = customerInformation;
            payment.debitInformation = debitInformation;
            payment.paymentInformation = paymentInformation;
            payment.paymentProcessingDirections = paymentProcessingDirections;
            payment.splits = arrayOfSplit;
            
            System.debug('payment request: '+ payment);
            
            CP_WU_Speedpay.SpeedpayPaymentPostResult spresult = new CP_WU_Speedpay.SpeedpayPaymentPostResult();
            spresult.responseCode = 0;
            
            CP_WU_Speedpay.SpeedpayExtendedServiceSoap service = new CP_WU_Speedpay.SpeedpayExtendedServiceSoap();
            service.timeout_x = 120000;
            service.endpoint_x = 'callout:GISDataPower_FPDMiddleware_WU_insertPayment';//rmeda wu iib
            
            CP_WU_Speedpay.InsertPaymentResponse_element paymentResponse = service.InsertPayment(payment, spresult, wuSpeedpayURL);
            
            String paymentId = paymentResponse.spresult.paymentId;
            List<String> payments = new List<String>();
            Integer count = 0;
            if( description == NULL||(description=='[]'))
            {
                count=0;
            }
            else{
            for(String p: description.split('",'))
            {
                if(!(p.contains('PAYMENT')))
                {
                    count+=1;
                }
            }
            }
            
            if (String.isNotBlank(paymentId) && String.isBlank(paymentResponse.spresult.errorText)) {
                response.isSuccess = true;
                response.message = System.Label.CP_WU_Payment_Confirmation + ' ' + paymentId;
                try{
                    String resultPublicNote;
                    if(additionalAmount != null && additionalAmount != 0)
                    resultPublicNote = futurepaySFPublicNote(contract.Id, contract.Account__c, paymentId);
                    System.debug('resultPublicNote---->'+resultPublicNote);
                	}
                catch(Exception e) {
            	System.debug('Error>>'+e.getMessage() +'--'+e.getLineNumber());
        		}
                settings = GC_Utility.getCountrySettings(); 
                if(settings.Enable_Make_Payment_Case__c){
                    try{
                        if((paymentAmount < totalAmountToPay)&& count>0){
                            String d='';        
                            List<String> data = (List<String>) JSON.deserialize(description, List<String>.class);
                            for(String des1: data)
                            {
                                d +=des1+'\r\n';
                            }
                            String des = d+'\r\n';
                            des += 'Additional/Other Amount USD ' + additionalAmount+'\r\n';
                            des += 'Total Amount to pay USD ' + paymentAmount+'\r\n';
                            des += 'Payment Conf# ' + paymentId+'\r\n';
                            des += 'Payment from : ' + firstName+' '+lastName;
                            String loggedinfirstName = UserInfo.getFirstName();
                            String loggedinlastName = UserInfo.getLastName();
                            string subject = 'MCF Make a Payment : '+contract.Name+' : '+paymentAmount;
                            string summary = 'Portal User : '+loggedinfirstName+' '+loggedinlastName;
                            
                            GC_WesternUnion.createCase('Portfolio Management', 'NABC_Payment_Application', des, 'Cash Apps Instructions', 'Speedpay Instructions', '', 'Portal', 'Customer', subject, summary, 
                                            contract.Id, contract.Country_Code__c, contract.Account__c, totalAmountToPay, contract.source__c, contract.CurrencyIsoCode, paymentAmount, 
                                            throughDate, contract.Name, additionalAmount, paymentId, null);                            
                            }
                    }
                    catch(Exception e)
                    {
                        
                    }
                }
                if (prAmount >0){
                    try{
                        GC_WesternUnion.createCase('Customer Services', 'NABC_CUSTOMERSOLUTIONS', prReason, 'Contract Modification', 'Non-Payment Relief', 'Principal Reduction', 'Portal', '', 'Principal Reduction on Contract ' + contract.Name, '', 
                                            contract.Id, contract.Country_Code__c, contract.Account__c, totalAmountToPay, contract.source__c, contract.CurrencyIsoCode, paymentAmount, 
                                            throughDate, contract.Name, additionalAmount, paymentId, null);
                        
                        /*caseWrapper cw2 = new caseWrapper();
                        cw2.recordTypeName = 'Customer Services';
                        cw2.groupName = 'NABC_CUSTOMERSOLUTIONS';
                        cw2.caseType = 'Contract Modification'; 
                        cw2.caseSubType = 'Non-Payment Relief'; 
                        cw2.caseSubTypeOne = 'Principal Reduction'; 
                        cw2.origin = 'Internal';
                        cw2.subject = 'Principal Reduction on Contract ' + contract.Name;
                        cw2.contractId = contract.Id;
                        cw2.contractSource = contract.Country_Code__c;
                        cw2.Account = contract.Account__c;
                        cw2.totalAmountToPay = totalAmountToPay;
                        cw2.source = contract.source__c;
                        cw2.contractCurrency = contract.CurrencyIsoCode;
                        cw2.paymentAmount = paymentAmount;
                        cw2.throughDate = throughDate;
                        cw2.contractName = contract.Name;
                        cw2.additionalAmount = additionalAmount;
                        cw2.paymentId = paymentId;
                        System.enqueueJob(new insertCasesQueueable(cw2));
                        /*caseWrapper cw = new caseWrapper();
                        cw.recordTypeName = 'Portfolio Management';
                        cw.groupName = 'NABC_CUSTOMERSOLUTIONS';
                        cw.caseType = 'Unapplied Suspense Item'; 
                        cw.origin = 'Internal';
                        cw.subject = 'Principal Reduction on Contract ' + contract.Name;
                        cw.contractId = contract.Id;
                        cw.contractSource = contract.Country_Code__c;
                        cw.Account = contract.Account__c;
                        cw.totalAmountToPay = totalAmountToPay;
                        cw.source = contract.source__c;
                        cw.contractCurrency = contract.CurrencyIsoCode;
                        cw.paymentAmount = paymentAmount;
                        cw.throughDate = throughDate;
                        cw.contractName = contract.Name;
                        cw.additionalAmount = additionalAmount;
                        cw.paymentId = paymentId;
                        System.enqueueJob(new insertCasesQueueable(cw));*/
                    }catch(Exception e)
                    {
                        
                    }
                }

            }
            //wu accepts only 2 payments per day to be paid same day or scheduled for future. so added user friendly error message.
            else if (String.isNotBlank(paymentResponse.spresult.errorText) && (paymentResponse.spresult.errorText == 'CREDIT: Velocity Warning Msg - Count=2 Days=1' || paymentResponse.spresult.responseCode == 3802)) {
                response.isSuccess = false;
                response.message = System.Label.CP_WU_Maximum_payments;
            }
            else if (String.isNotBlank(paymentResponse.spresult.errorText) && (paymentResponse.spresult.errorText == 'Payment Amount must be greater than 0.' || paymentResponse.spresult.responseCode == 3006)) {
                
                response.isSuccess = false;
                response.message = System.Label.CP_WU_Total_Amount_To_Pay;
            }
            else if (String.isNotBlank(paymentResponse.spresult.errorText) && (paymentResponse.spresult.responseCode == 3823)) {//for invalid user email address error.
                
                response.isSuccess = false;
                response.message = System.Label.CP_WU_Invalid_User_Email_Address;
            }
            else if (String.isNotBlank(paymentResponse.spresult.errorText) && (paymentResponse.spresult.responseCode == 3307)) {
                
                response.isSuccess = false;
                response.message = System.Label.CP_WU_Unable_to_Process_duplicate_payments;
            }
            else if (String.isNotBlank(paymentResponse.spresult.errorText)) {
                
                response.isSuccess = false;
                response.message = System.Label.Error_occured_processing_request;
            }
            
        }
        catch (Exception e) {
            
            throw new AuraHandledException(System.Label.Error_occured_processing_request);
        }
        
        return response;                   
    }
    /*public class insertCasesQueueable implements Queueable {
        private GC_WesternUnion.caseWrapper caseWrapper;
        
        public insertCasesQueueable(GC_WesternUnion.caseWrapper newCase){
			this.caseWrapper = newCase;
		}
        public void execute(QueueableContext context){
            string recordTypeName = this.caseWrapper.recordTypeName;
            string groupName = this.caseWrapper.GroupName;
            string description = this.caseWrapper.description;
            string caseType = this.caseWrapper.caseType;
            string caseSubType = this.caseWrapper.caseSubType;
            string caseSubTypeOne = this.caseWrapper.caseSubTypeOne;
            string origin = this.caseWrapper.origin;
            string requestedBy = this.caseWrapper.requestedBy;
            string subject = this.caseWrapper.subject;
            string summary = this.caseWrapper.summary;
            Id contractId = this.caseWrapper.contractId;
            String contractSource = this.caseWrapper.contractSource;
            ID Account = this.caseWrapper.Account;
            Decimal totalAmountToPay = this.caseWrapper.totalAmountToPay;
            String source = this.caseWrapper.source;
            String contractCurrency = this.caseWrapper.contractCurrency;
            Decimal paymentAmount = this.caseWrapper.paymentAmount;
            Date throughDate = this.caseWrapper.throughDate;
            String contractName = this.caseWrapper.contractName;
            Decimal additionalAmount = this.caseWrapper.additionalAmount;
            String paymentId = this.caseWrapper.paymentId;
			GC_WesternUnion.createCase(recordTypeName, groupName, description, caseType, caseSubType, caseSubTypeOne, origin, requestedBy, subject, summary, 
                                            contractId, contractSource, Account, totalAmountToPay, source, contractCurrency, paymentAmount, 
                                            throughDate, contractName, additionalAmount, paymentId,null);
		}
    }*/
    @future
    public static void createCase(string recordTypeName, string groupName, string description, string caseType, string caseSubType, string caseSubTypeOne, string origin, string requestedBy, string subject, string summary, 
                                    Id contractId, String contractSource, ID Account, Decimal totalAmountToPay, String source, String contractCurrency, Decimal paymentAmount, 
                                    Date throughDate,String contractName,Decimal additionalAmount,String paymentId, String parentId)
    {
        Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();
        
        Group queue=[SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName =: groupName];
        Account a = getaccount(Account);
        list<Case> newCases = new list<Case>();
        Case c = new Case();
        c.Country__c = contractSource;
        c.Status = 'Open';
        c.RecordTypeId = recordTypeId;
        c.AccountId = a.Id;
        c.Contract__c = contractId;
        if(caseType != 'Contract Modification'){
            c.Description = description;
        }
        c.Type = caseType;
        c.Sub_Type__c = caseSubType;
        c.Sub_Type_1__c = caseSubTypeOne;
        c.Origin = origin;
        c.Requested_By__c = requestedBy;
        c.Subject = subject;
        c.Summary__c = summary;
        c.CurrencyIsoCode = contractCurrency;
        c.Date_Due__c = throughDate;
        c.OwnerId = queue.Id;
        c.Speedpay_Confirmation_Number__c = paymentId;
        c.source__c = source;
        c.FPD_Division__c = 'NA';   // US 48239 - Added Division and Office fields
        c.FPD_Office__c = 'NABC';
        c.FPD_Department__c = 'Contract Modification';
        
        database.insert(c, false);
        newCases.add(c);
        if(caseType == 'Contract Modification'){
            Id uaRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Portfolio Management').getRecordTypeId();
            Group uaQueue=[SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'NABC_CUSTOMERSOLUTIONS'];
            Case uc = new Case();
            uc.Country__c = contractSource;
            uc.Status = 'Open';
            uc.RecordTypeId = uaRecordTypeId;
            uc.AccountId = a.Id;
            uc.Contract__c = contractId;
            uc.Type = 'Unapplied Suspense Item';
            uc.Origin = 'Portal';
            uc.Subject = subject;
            uc.Requested_By__c = requestedBy;
            uc.CurrencyIsoCode = contractCurrency;
            uc.Outstanding_UA_Amount__c = paymentAmount;
            uc.Date_Due__c = throughDate;
            uc.OwnerId = uaQueue.Id;
            uc.Speedpay_Confirmation_Number__c = paymentId;
            uc.source__c = source;
            uc.parentId = c.Id;
            uc.description = description;
            uc.FPD_Division__c = 'NA';   // US 48239 - Added Division and Office fields
            uc.FPD_Office__c = 'NABC';
            uc.FPD_Department__c = 'Contract Modification';
            database.insert(uc, false);
            newCases.add(uc);
        }
        
        //database.insert(newCases, false);

        list<CaseContract__c> ccList = new list<CaseContract__c>();
        for (Case nc: newCases){
            CaseContract__c cc = new CaseContract__c();
            cc.Contract__c = contractId;
            cc.Case__c = nc.Id;
            ccList.add(cc);
        }
        
        database.insert (ccList, false);
    }
    
    @AuraEnabled
    public static PayHistoryItemsWrapper getPaymentHistory(Id contractId) {

        Contract_c__c contract = getContract(contractId);
        PayHistoryItemsWrapper phItemsWrapper = new PayHistoryItemsWrapper();
        
        List<PayHistoryItems> phItems_lst = new List<PayHistoryItems>();

        
        phItemsWrapper.contract = contract;
        
        String accountNumber = contract.Name.replaceAll('-', '');
        Boolean schedulePayments; 
        
        Integer daysBackToSearch = 60; // we are allowing user to schedule payments for 60 days only in advance with insert payment.
        
        CP_WU_Speedpay.ArrayOfPaymentRecord history = new CP_WU_Speedpay.ArrayOfPaymentRecord ();
        
        CP_WU_Speedpay.GetPaymentHistoryResponse_element response = new CP_WU_Speedpay.GetPaymentHistoryResponse_element ();
        try {
            CP_WU_Speedpay.SpeedpayExtendedServiceSoap service = new CP_WU_Speedpay.SpeedpayExtendedServiceSoap();
            service.timeout_x = 30000;
            service.endpoint_x = 'callout:GISDataPower_FPDMiddleware_WU_getpayhistory';//rmeda wu iib
            
            String urlString = GC_WesternUnion.getSpeedpayURLForWesternUnion(contract.SOURCE__c, contract.Branch__c);
            
            response = service.GetPaymentHistory(accountNumber, daysBackToSearch, history, urlString);
            
            
            List<CP_WU_Speedpay.PaymentRecord> pay_hist = response.history.PaymentRecord;
            
            
            if ((pay_hist != null) && (response.errorText == null || response.errorText == '' || response.errorText == 'null')) {
                
                for (CP_WU_Speedpay.PaymentRecord pr : response.history.PaymentRecord) {
                    PayHistoryItems ph_items = new PayHistoryItems();
                    ph_items.paymentId = pr.paymentId;
                    ph_items.scheduleDate = pr.paymentInformation.scheduledPaymentDate;
                   
                    
                    Decimal payAmount = pr.paymentInformation.paymentAmount;
                    paymentMade = pr.paymentInformation.paymentAmount;
                    ph_items.PaymentAmount = payAmount.setScale(2);//this will display only 2 digits after decimal point.
                    ph_items.entreyDate = pr.processedPaymentInformation.paymentEnteredDate;
                    ph_items.source = pr.paymentProcessingDirections.creditInstId;
                    /*schedule payments section should display all the payments made in last 60 days that is not yet processed by western union. code change starts.*/
                    //payment actuated date is the date that payment will be processed by wu systems to banks.
                    //If payment is not processed by wu systems yet then this tag will be set to null (in datetime field is 0001-01-01 00:00:00) in wu systems
                    Datetime min_dt = Datetime.newInstance(0001, 01, 01, 00, 00, 00);
                    min_dt = min_dt.date();
                    
                    if (pr.processedPaymentInformation.paymentActuatedDate == min_dt) {
                        
                        phItems_lst.add(ph_items);
                    }
                
                    /*schedule payments section should display all the payments made in last 60 days that is not yet processed by western union. code change ends.*/
                }
            }
            /*else if (response.errorText != null) {
phItemsWrapper.isSuccess = false;
phItemsWrapper.message = System.Label.Error_occured_processing_request;
System.debug('get payment history error is::' + response.errorText);
}*/
            else if (response.errorText == 'This is a duplicate payment') {
                phItemsWrapper.isSuccess = false;
                phItemsWrapper.message = System.Label.CP_WU_Unable_to_Process_duplicate_payments;
                
            }else {
                phItemsWrapper.isSuccess = false;
                phItemsWrapper.message = System.Label.Error_occured_processing_request;
                System.debug('get payment history error is::' + response.errorText);
                
            }
            
            
            // comback to this later
            // if this is not a buyout, check for duplicate payments scheduled for future date with same amount same day
            /*	if(!isBuyout){
for(PayHistoryItems phi : payHistoryItems){
System.debug('comparing : ' + throughDate);
System.debug('$' + paymentAmount);
System.debug('$' + phi.PaymentAmount);
System.debug('to ' + phi.scheduleDate.DateGMT());


System.debug('comparing : ' + throughDate + ' ($' + paymentAmount + ') to ' + phi.scheduleDate.DateGMT() + ' ($' + phi.PaymentAmount + ')');
if(throughDate.isSameDay(phi.scheduleDate.DateGMT()) && phi.PaymentAmount == paymentAmount){
response.isSuccess = false;
response.message = System.Label.CP_WU_Unable_to_Process_duplicate_payments;
return response;
}
}
}*/
            
            
            phItemsWrapper.isSuccess = true;
            
            if (response.history.PaymentRecord == null) {
                schedulePayments = false;
            }
            else {
                schedulePayments = true;
            }
        }
        catch (Exception e) {
            phItemsWrapper.isSuccess = false;
            
            phItemsWrapper.message = System.Label.Error_occured_processing_request;
        }
        phItemsWrapper.phItems = phItems_lst;
        return phItemsWrapper;
    }
    /**
     * @description       : Retail API: Full payment history (all payments in 60 days) with full mapping for Cat Central.
     *                      Returns paymentId, contractNumber (creditAccount), paymentDetails, processedPaymentInfo, paymentAllocations (splits).
     */
    public static RetailPaymentHistoryWrapper getRetailPaymentHistory(Id contractId) {
        System.debug('contractId in WU:'+contractId);
        Contract_c__c contract = getContract(contractId);
        RetailPaymentHistoryWrapper wrapper = new RetailPaymentHistoryWrapper();
        wrapper.payments = new List<RetailPaymentHistoryItem>();
        wrapper.contractNumber = contract.Name;

        String accountNumber = contract.Name.replaceAll('-', '');
        Integer daysBackToSearch = 60;

        CP_WU_Speedpay.ArrayOfPaymentRecord history = new CP_WU_Speedpay.ArrayOfPaymentRecord();
        CP_WU_Speedpay.GetPaymentHistoryResponse_element response = new CP_WU_Speedpay.GetPaymentHistoryResponse_element();
        try {
            CP_WU_Speedpay.SpeedpayExtendedServiceSoap service = new CP_WU_Speedpay.SpeedpayExtendedServiceSoap();
            service.timeout_x = 30000;
            service.endpoint_x = 'callout:GISDataPower_FPDMiddleware_WU_getpayhistory';
            System.debug('bef urlstring:');
            String urlString = GC_WesternUnion.getSpeedpayURLForWesternUnion(contract.SOURCE__c, contract.Branch__c);
            response = service.GetPaymentHistory(accountNumber, daysBackToSearch, history, urlString);
            System.debug('response in WU:'+response);
            List<CP_WU_Speedpay.PaymentRecord> payHist = response.history != null ? response.history.PaymentRecord : null;
            if (payHist == null || response.errorText != null && response.errorText != '' && response.errorText != 'null') {
                if (response.errorText == 'This is a duplicate payment') {
                    wrapper.isSuccess = false;
                    wrapper.message = System.Label.CP_WU_Unable_to_Process_duplicate_payments;
                } else {
                    wrapper.isSuccess = false;
                    wrapper.message = System.Label.Error_occured_processing_request;
                }
                return wrapper;
            }

            Datetime minDt = Datetime.newInstance(0001, 01, 01, 00, 00, 00);
            for (CP_WU_Speedpay.PaymentRecord pr : payHist) {
                RetailPaymentHistoryItem item = new RetailPaymentHistoryItem();
                item.paymentId = pr.paymentId;
                item.contractNumber = (pr.customerInformation != null && String.isNotBlank(pr.customerInformation.creditAccount))
                    ? pr.customerInformation.creditAccount
                    : contract.Name;

                item.scheduledPaymentDate = (pr.paymentInformation != null) ? pr.paymentInformation.scheduledPaymentDate : null;
                item.paymentAmount = (pr.paymentInformation != null && pr.paymentInformation.paymentAmount != null)
                    ? pr.paymentInformation.paymentAmount.setScale(2)
                    : null;

                item.paymentEnteredDate = (pr.processedPaymentInformation != null) ? pr.processedPaymentInformation.paymentEnteredDate : null;
                item.paymentActuatedDate = null;
                if (pr.processedPaymentInformation != null && pr.processedPaymentInformation.paymentActuatedDate != null
                    && pr.processedPaymentInformation.paymentActuatedDate != minDt) {
                    item.paymentActuatedDate = pr.processedPaymentInformation.paymentActuatedDate;
                }

                item.paymentAllocations = new List<RetailPaymentAllocation>();
                if (pr.splits != null && pr.splits.Split != null) {
                    for (CP_WU_Speedpay.Split sp : pr.splits.Split) {
                        RetailPaymentAllocation alloc = new RetailPaymentAllocation();
                        alloc.allocatedAmount = sp.splitAmount != null ? sp.splitAmount.setScale(2) : null;
                        alloc.applyTo = sp.postingInfoMapAccount;
                        item.paymentAllocations.add(alloc);
                    }
                }

                wrapper.payments.add(item);
            }
            wrapper.isSuccess = true;
        } catch (Exception e) {
            wrapper.isSuccess = false;
            wrapper.message = System.Label.Error_occured_processing_request;
            System.debug(LoggingLevel.ERROR, 'getRetailPaymentHistory: ' + e.getStackTraceString());
        }
        return wrapper;
    }

    /**
     * @description       : Wrapper for getRetailPaymentHistory result.
     */
    public class RetailPaymentHistoryWrapper {
        public Boolean isSuccess;
        public String message;
        public String contractNumber;
        public List<RetailPaymentHistoryItem> payments;
    }

    /**
     * @description       : Single payment item for Retail API (full WU mapping).
     */
    public class RetailPaymentHistoryItem {
        public String paymentId;
        public String contractNumber;
        public Datetime scheduledPaymentDate;
        public Decimal paymentAmount;
        public Datetime paymentEnteredDate;
        public Datetime paymentActuatedDate;
        public List<RetailPaymentAllocation> paymentAllocations;
    }

    /**
     * @description       : Split allocation for Retail API.
     */
    public class RetailPaymentAllocation {
        public Decimal allocatedAmount;
        public String applyTo;
    }
    @AuraEnabled
    public static GC_Utility.DetailedResponse deletePayment(String paymentId_del, Id contractId) {
        system.debug('contractId: ' + contractId);
        GC_Utility.DetailedResponse detailedResponse = new GC_Utility.DetailedResponse();
        
        // Access check on contractId
        list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
        if (accCheck.size() > 0) {     
            try {
                Contract_c__c contract = getContract(contractId);
                String accountNumber = contract.Name.replaceAll('-', '');
                system.debug('contractss: ' + contract);
                CP_WU_Speedpay.SpeedpayResult spresult = new CP_WU_Speedpay.SpeedpayResult ();
                spresult.responseCode = 0;
                
                String urlString = GC_WesternUnion.getSpeedpayURLForWesternUnion(contract.SOURCE__c, contract.Branch__c);
                system.debug('urlString: ' + urlString);
                CP_WU_Speedpay.DeletePaymentResponse_element response = new CP_WU_Speedpay.DeletePaymentResponse_element ();
                
                CP_WU_Speedpay.SpeedpayExtendedServiceSoap service = new CP_WU_Speedpay.SpeedpayExtendedServiceSoap();
                service.timeout_x = 120000;
                service.endpoint_x = 'callout:GISDataPower_FPDMiddleware_WU_deletePayment';//rmeda wu iib
                response = service.DeletePayment(paymentId_del, accountNumber, spresult, urlString);
                
                system.debug('response: ' + response);
                if ((response.spresult.responseCode == 0) && (response.spresult.errorText == '' || response.spresult.errorText == null)) {
                    settings = GC_Utility.getCountrySettings(); 
                    system.debug('response here');
                    try{
                        if(settings.Enable_Make_Payment_Cancel_Case__c){
                            deleteCase(paymentId_del,contractId);
                        }
                    }
                    catch(Exception e)
                    {
                        
                    }                
                    detailedResponse.isSuccess = true;
                    detailedResponse.message = System.Label.Cancel_Schedule_payment;                
                }
                else {
                    detailedResponse.isSuccess = false;
                    detailedResponse.message = System.Label.Error_occured_processing_request;
                }
            }
            catch (Exception e) {
    
                throw new AuraHandledException(System.Label.Error_occured_processing_request);
            }
        }
        else{
           System.debug('Access check : Insufficient Access');
        }
        return detailedResponse;
    }
    
    
    @future
    public static void deleteCase(String paymentId_del,Id contractId)
    {
        
        Case c = [select id,Status,CaseNumber,Amount_Due__c,Date_Due__c,Speedpay_Confirmation_Number__c from Case where Speedpay_Confirmation_Number__c =:paymentId_del AND Type = 'Cash Apps Instructions' AND Sub_Type__c = 'Speedpay Instructions' AND Contract__c = :contractId];
        c.Status = 'Cancelled';
        Contract_c__c cc = [select Name from Contract_c__c where Id =: contractId];
        try
        {
            update c;
        }
        catch(DmlException e){
            
        }
    }
		    
    public static Contract_c__c getContract(String contractId) {
        System.debug('Contract Id = ' + contractId);
        //ALM3274 SP Included IL fields to the query.
        Contract_c__c contract = [
            SELECT Id, Name, SOURCE__c, Branch__c, Last_Payment_Received_Amount__c, Last_Payment_Date__c,Contract_State_Province__c,Contract_City__c,Contract_Zip_Postal_Code__c,Contract_Address__c,Contract_Bill_To_Address1__c,Contract_Bill_To_Address2__c,Contract_Bill_To_Address3__c,
            Contract_Bill_To_Address4__c, Contract_Bill_To_City__c, Contract_Bill_To_Country__c,Contract_Bill_To_State_Province__c, Contract_Bill_To_Zip_Postal_Code__c	, Contract_Bill_To_County__c, Contract_AR_Address__c, Contract_AR_City__c, Contract_AR_State_Province__c, Contract_AR_Zip_Postal_Code__c,
            Account__r.Name, Account__r.Account_Country__c, Next_Due_Date__c, Oldest_Reportable_Open_Billable_Date__c, Direct_Debit__c,Country_Code__c,CurrencyIsoCode,Total_Contract_Future_Paid__c,Product_Name__c,SHARING_CPF__c, Payment_Method__c, SHARING_CMF__c, GC_Payment_Icon__c, Book_Classification__c
            FROM Contract_c__c
            WHERE Id = :contractId WITH USER_MODE
            LIMIT 1 FOR Update];
        system.debug('contractresult: ' + contract);
        return contract;
    }

    public static Account getAccount(String acctId) {
        Account acc = [SELECT Id from Account Where Id =: acctId For Update ];
        return acc;
    }
    
    @AuraEnabled public static List<WalletRecord> getWalletInfo(String contractId) { //ALM 3157 changed from private to public
        contract_c__c contract = [select name, SOURCE__c from contract_c__c where id =:contractId WITH USER_MODE limit 1];
        String country = contract.SOURCE__c.substring(0, 2);
      
        String URL = CP_CountrySettings__c.getInstance(country).WU_Speedpay_URL__c;
        accountNumber = contract.Name;
        accountnumber = accountnumber.replaceAll('-', '');
        
        List<CP_WU_Speedpay.WalletRecord> walletRecords = getWalletInfo(accountNumber, null, URL);
        List<WalletRecord> returnWalletRecords = new List<WalletRecord>();
        
        if (walletRecords != null) {
            for (CP_WU_Speedpay.WalletRecord wr : walletRecords) {
                returnWalletRecords.add(new WalletRecord(wr.walletId, wr.accountNickName, wr.debitRouting, wr.debitAccount, wr.transType));
            }
        }
        return returnWalletRecords;
    }
    
    public static List<CP_WU_Speedpay.WalletRecord> getWalletInfo(String contractNumber, Integer walletId, String url) { //ALM 3157 changed from private to public
        CP_WU_Speedpay.WalletResult WalletInfo = new CP_WU_Speedpay.WalletResult();
        WalletInfo.responseCode = 0;
        
        CP_WU_Speedpay.SpeedpayExtendedServiceSoap service = new CP_WU_Speedpay.SpeedpayExtendedServiceSoap();
        service.timeout_x = 60000;
        service.endpoint_x = 'callout:GISDataPower_FPDMiddleware_WU_getwalletinfo';
      
        CP_WU_Speedpay.GetWalletInfoResponse_element walletResponse = service.GetWalletInfo(contractNumber, walletId, null, url);
        
        
        if (String.isBlank(walletResponse.walletInfo.errorText) && walletResponse.walletInfo.walletRecord.WalletRecord != NULL) {
            return walletResponse.walletInfo.walletRecord.WalletRecord;
        }
        else if (walletResponse?.walletInfo?.errorText == 'No Wallet Accounts Exist.' || walletResponse?.walletInfo?.responseCode == 18059 || walletResponse?.walletInfo?.walletRecord?.WalletRecord == NULL) {
            return null;
        }
        else if (walletResponse.walletInfo.errorText != 'No Wallet Accounts Exist.' || walletResponse.walletInfo.responseCode != 18059) {
            
            throw new GC_Exception(System.Label.Error_occured_processing_request);
        }
        
        return null;
    }
    
    @AuraEnabled
    public static GC_Utility.DetailedResponse updateWallet(Id contractId, String debitAccount, String debitAccountConfirm, String debitRouting, String accountNickName, Long walletId) {
        String responseWalletId;
        String responseMessage;
        
        GC_Utility.DetailedResponse detailedResponse = new GC_Utility.DetailedResponse();
        try {
            if(GC_Utility.decryptParameters(debitAccount) != GC_Utility.decryptParameters(debitAccountConfirm)){
                detailedResponse.isSuccess = false;
                detailedResponse.message = system.Label.Account_number_mismatch_checking;
                return detailedResponse;
            }
            
            contract_c__c contract = [select name, SOURCE__c from contract_c__c where id =:contractId WITH USER_MODE limit 1];
            List<WalletRecord> wallets = getWalletInfo(contract.Id);
            String country = contract.SOURCE__c.substring(0, 2);
            String URL = CP_CountrySettings__c.getInstance(country).WU_Speedpay_URL__c;
            CP_WU_Speedpay.WalletRecord WalletRecord = new CP_WU_Speedpay.WalletRecord ();
            WalletRecord.debitAccount = GC_Utility.decryptParameters(debitAccount);
            WalletRecord.debitRouting = debitRouting;
            WalletRecord.paymentType = 'ACH';
            WalletRecord.transType = transType;
            WalletRecord.accountNickName = accountNickName;
            WalletRecord.creditaccount = contract.Name.replaceAll('-', '');
            WalletRecord.createdBy = 'WebService';//this is static and pre defined by WU.
            
            CP_WU_Speedpay.SpeedpayWalletPostResult spresult = new CP_WU_Speedpay.SpeedpayWalletPostResult ();
            spresult.accountType = transType;
            spresult.paymentType = 'ACH';
            spresult.responseCode = 0;
            
            // Add Bank Account
            if (walletId == null) {
                CP_WU_Speedpay.InsertWallet_element request = new CP_WU_Speedpay.InsertWallet_element();
                request.Wallet = WalletRecord;
                request.spresult = spresult;
                request.URL = URL;
                CP_WU_Speedpay.InsertWalletResponse_element response = new CP_WU_Speedpay.InsertWalletResponse_element();
                
                CP_WU_Speedpay.SpeedpayExtendedServiceSoap service = new CP_WU_Speedpay.SpeedpayExtendedServiceSoap();
                service.timeout_x = 120000;
                service.endpoint_x = 'callout:GISDataPower_FPDMiddleware_WU_insertwallet';//rmeda wu iib
              
                
                
                response = service.InsertWallet(WalletRecord, spresult, URL);
                
                responseMessage = response.spresult.errorText;
                responseWalletId = response.spresult.walletId;
                
                //Update Bank Account
            } else {
                CP_WU_Speedpay.UpdateWallet_element request = new CP_WU_Speedpay.UpdateWallet_element();
                request.walletID = walletID;
                request.wallet = WalletRecord;
                request.spresult = spresult;
                request.URL = URL;
                CP_WU_Speedpay.UpdateWalletResponse_element response = new CP_WU_Speedpay.UpdateWalletResponse_element();
                
                CP_WU_Speedpay.SpeedpayExtendedServiceSoap service = new CP_WU_Speedpay.SpeedpayExtendedServiceSoap();
                service.timeout_x = 120000;
                service.endpoint_x = 'callout:GISDataPower_FPDMiddleware_WU_updatewallet';//rmeda wu iib
                
                for(WalletRecord wallet : wallets){
                if(wallet.walletId == String.valueof(walletID)){
                    // only allow the call for allowed wallets csirt (#890)
                     response = service.UpdateWallet(walletID, WalletRecord, spresult, URL);

                } else {
                    continue;
                }
          	  }
                
                             
                responseMessage = response.spresult.errorText;
                responseWalletId = response.spresult.walletId;
            }
            
            if (responseMessage != null && responseWalletId == null) {
               
                if (responseMessage == 'Account nickname already exists for this credit account.') {
                    detailedResponse.message = system.label.CP_WU_Account_Name_exists;
                }
                if (responseMessage == 'The Routing Number you entered was not found.') {
                    detailedResponse.message = system.label.CP_WU_Valid_Routing_Numb;
                }
                if (responseMessage != 'The Routing Number you entered was not found.' && responseMessage != 'Account nickname already exists for this credit account.') {
                    detailedResponse.message = responseMessage;
                }
                detailedResponse.isSuccess = false;
                
            } else if (responseWalletId != null) {
                
                detailedResponse.isSuccess = true;
                detailedResponse.message = System.label.CP_WU_Bank_Acc_Saved;
            }
        } catch (exception e) {
            
            detailedResponse.isSuccess = false;
            detailedResponse.message = System.Label.Error_occured_processing_request;
        }
        return detailedResponse;
    }
    
    @AuraEnabled
    public static GC_Utility.DetailedResponse deleteWallet(String walletIdString, Id contractId) {
        GC_Utility.DetailedResponse detailedResponse = new GC_Utility.DetailedResponse();
        
        string paymentType = 'ACH';
        try{
            Contract_c__c contract = [select id, name, SOURCE__c from contract_c__c where id =:contractId WITH USER_MODE limit 1];
            
            List<WalletRecord> wallets = getWalletInfo(contract.Id);
            
            String country = contract.SOURCE__c.substring(0, 2);
            String URL = CP_CountrySettings__c.getInstance(country).WU_Speedpay_URL__c;
           
            long walletId = long.valueOf(walletIdString);
            
            CP_WU_Speedpay.SpeedpayWalletPostResult spresult = new CP_WU_Speedpay.SpeedpayWalletPostResult();
            spresult.accountType = transType;
            spresult.paymentType = paymentType;
            spresult.responseCode = 0;
            
            CP_WU_Speedpay.DeleteWallet_element request = new CP_WU_Speedpay.DeleteWallet_element();
            request.walletID = walletId;
            request.spresult = spresult;
            request.URL = URL;
            CP_WU_Speedpay.DeleteWalletResponse_element response = new CP_WU_Speedpay.DeleteWalletResponse_element ();
            
            CP_WU_Speedpay.SpeedpayExtendedServiceSoap service = new CP_WU_Speedpay.SpeedpayExtendedServiceSoap();
            service.timeout_x = 120000;
            service.endpoint_x = 'callout:GISDataPower_FPDMiddleware_WU_deletewallet';//rmeda wu iib
            
            for(WalletRecord wallet : wallets){
                if(wallet.walletId == walletIdString){
                    // only allow the call for allowed wallets csirt (#890)
                    response = service.DeleteWallet(walletId, spresult, URL); 
                    break;
                } else {
                    continue;
                }
            }
            
            
            if(response.spresult.responseCode == 0 && response.spresult.errorText == null && response.spresult.walletid !=  null || response.spresult.walletid != ''){
                detailedResponse.isSuccess = true;
                detailedResponse.message = System.label.CP_WU_Bank_Acc_Deleted;                
                
            }else if(response.spresult.errorText != null && response.spresult.errorText != '') {
                detailedResponse.isSuccess = false;
                detailedResponse.message = response.spresult.errorText;
            }
        }catch (exception e){
            detailedResponse.isSuccess = false;
            detailedResponse.message = system.Label.Error_occured_processing_request;
        }
        return detailedResponse;
    }
    
    @AuraEnabled
    public static Contract_c__c getContractinfo(String contractId) {
        String cID = String.escapeSingleQuotes(contractId);
        Contract_c__c contract = [
            SELECT Id, Name, SOURCE__c, Next_Payment_Amount__c, Account__r.Name, Account__r.Total_Past_Due_Contracts__c
            FROM Contract_c__c
            WHERE Id = :cID WITH USER_MODE
            LIMIT 1];
        return contract;
    }
    @AuraEnabled
	public static ContentDocumentLink getPrincipalReductionFAQ(string userLocal) {
        string usersPortalLocale = userLocal == null ? UserInfo.getLocale() : userLocal;
        string fileName = 'Principal Reduction FAQ - en_US.pdf';
        ContentDocumentLink PRFAQ = [Select Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink 
          WHERE LinkedEntityId IN (SELECT Id FROM TA_Country__c WHERE Country_Code__c = :GC_Utility.getUsersPortalCountry() AND TA_Locale__c = :usersPortalLocale) AND ContentDocument.Title = :fileName WITH USER_MODE LIMIT 1];
        return PRFAQ;   
    }
    @AuraEnabled
    public static string getPathPrefix() {
        String sitePrefix = Site.getPathPrefix();
        return sitePrefix;
    }
	@AuraEnabled
    public static string getLocale() {
        return UserInfo.getLocale();
    }
    public class WalletRecord {
        @AuraEnabled public String walletId {get;set;}
        @AuraEnabled public String nickName {get;set;}
        @AuraEnabled public String routingNumber {get;set;}
        @AuraEnabled public String accountNumber {get;set;}
        @AuraEnabled public String accountType {get;set;}
        
        public WalletRecord(String walletId, String nickName, String routingNumber, String accountNumber, String accountType) {
            this.walletId = walletId;
            this.nickName =  nickName;
            this.routingNumber =  GC_Utility.mask(routingNumber);
            this.accountNumber =  GC_Utility.mask(accountNumber);
            this.accountType = accountType;
        }
    }
    
    public class WesternUnionInitPayResponse {
        @AuraEnabled public Boolean isSuccess { get; set; }
        @AuraEnabled public String message { get; set; }
        @AuraEnabled public Boolean speedpay { get; set; }
        @AuraEnabled public List<GC_Utility.PicklistOption> walletOptions { get; set; }
        @AuraEnabled public Boolean allowPR { get; set; }

        public WesternUnionInitPayResponse() {
            isSuccess = true;
            message = '';
            speedpay = false;
            walletOptions = new List<GC_Utility.PicklistOption>();
            allowPR = true;
        }
    }
    
    public class PayHistoryItems {
        @AuraEnabled public String paymentId { get; set; }
        @AuraEnabled public Datetime scheduleDate { get; set; }
        @AuraEnabled public Decimal PaymentAmount { get; set; }
        @AuraEnabled public Datetime entreyDate { get; set; }
        @AuraEnabled public String source { get; set; }
    }
    
    public class PayHistoryItemsWrapper {
        @AuraEnabled public List<PayHistoryItems> phItems { get; set; }
        @AuraEnabled public Contract_c__c contract { get; set; }
        @AuraEnabled public String message { get; set; }
        @AuraEnabled public Boolean isSuccess { get; set; }
    }
    
    public class PayHistoryDetails {
        @AuraEnabled public String dueDate { get; set; }
        @AuraEnabled public String Id { get; set; }
        @AuraEnabled public String invoiceLineType { get; set; }
        @AuraEnabled public String invoiceNumbers { get; set; }
        @AuraEnabled public String lineAmount { get; set; }
        @AuraEnabled public String lineAmountApplied { get; set; }
        @AuraEnabled public String lineTaxAmount { get; set; }
        @AuraEnabled public String quickpayamount { get; set; }
        @AuraEnabled public String remainingAmount { get; set; }
        @AuraEnabled public String totalDueAmount { get; set; }
    }
    
     private without sharing class saveUtility{
		private void insertPublicNote(Public_Note__c publicNote){
            insert publicNote;
		}
    }
    /*public class caseWrapper{
        string recordTypeName {get; set;}
        string groupName {get; set;}
        string description {get; set;}
        string caseType {get; set;}
        string caseSubType {get; set;}
        string caseSubTypeOne {get; set;}
        string origin {get; set;}
        string requestedBy {get; set;}
        string subject {get; set;}
        string summary {get; set;}
        Id contractId {get; set;}
        String contractSource {get; set;}
        ID Account {get; set;}
        Decimal totalAmountToPay {get; set;}
        String source {get; set;}
        String contractCurrency {get; set;}
        Decimal paymentAmount {get; set;}
        Date throughDate {get; set;}
        String contractName {get; set;}
        Decimal additionalAmount {get; set;}
        String paymentId  {get; set;}
        String parentId {get; set;}
    }*/
}