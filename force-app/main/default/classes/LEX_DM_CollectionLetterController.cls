public class LEX_DM_CollectionLetterController {

    @AuraEnabled
    public static List<GC_Utility.PicklistOption> getLetterTypes(Id contractId) {

        List<GC_Utility.PicklistOption> result = new List<GC_Utility.PicklistOption>();
        result.add(new GC_Utility.PicklistOption('None','--' + Label.None + '--'));

        string source = contractSource(contractId);
        Schema.DescribeFieldResult fieldResult = Contract_Letter__c.Letter_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for(Schema.PicklistEntry p : ple)
        {
            if(source == 'CN')
            {
                if(p.getValue().startsWith('CN') || p.getValue().startsWith('CPF'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(chinaRecord):' + result);
                }
            }
            if(source == 'JP')
            {
                if(p.getValue().startsWith('JN') || p.getValue().startsWith('CPF'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(japanRecord): ' + result);
                }
            }
            if(source == 'CL')
            {
                if(p.getValue().startsWith('CL') || p.getValue().startsWith('AR')
                        || p.getValue().startsWith('PE') || p.getValue().startsWith('SC') || p.getValue().startsWith('CPF'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(chileRecord): ' + result);
                }
            }
            if(source == 'MX')
            {
                if(p.getValue().startsWith('MX') || p.getValue().startsWith('CPF'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(mexicoRecord): ' + result);
                }
            }
            if(source == 'SEA')
            {
                if(p.getValue().startsWith('SEA') || p.getValue().startsWith('CPF'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(SEARecord): ' + result);
                }
            }
            if(source == 'FR')
            {
                if(p.getValue().startsWith('FR') || p.getValue().startsWith('CPF'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(franceRecord): ' + result);
                }
            }
            if(source == 'BR')
            {
                if(p.getValue().startsWith('BR') || p.getValue().startsWith('CPF'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(brazilRecord): ' + result);
                }
            }
            if(source == 'NEUR')
            {
                if(!p.getValue().startsWith('CN')&&!p.getValue().startsWith('JN')&&!p.getValue().startsWith('CL')&&!p.getValue().startsWith('MX')&&!p.getValue().startsWith('SEA')&&!p.getValue().startsWith('FR')&&!p.getValue().startsWith('BR'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getValue()));
                    system.debug('picklist from else of the picklist sections: ' + result);
                }
            }
            //Anzi
            if(source == 'Anzi')
            {
                if(p.getValue().startsWith('AU') || p.getValue().startsWith('NZ.') ||p.getValue().startsWith('ID.'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(ANZI - Record):' + result);
                }
            }//Anzi
            //CEA
            if(source == 'CEA')
            {
                if(p.getValue().startsWith('CEA'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(CEA - Record):' + result);
                }
            }//CEA
            //NACA
            if(source == 'CA-OEBS')
            {
            if(p.getValue().startsWith('CA')|| p.getValue().startsWith('SA') || p.getValue().startsWith('US -') || p.getValue().startsWith('CPF –')) // USOracle 54273 added '-'
            {

             result.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
            system.debug('picklist from if(OEBS Canada - Record):' + result);
            }   
            }//NACA
        }
        return result;
    }

    // Get values for picklist
    @AuraEnabled
    public static List<GC_Utility.PicklistOption> getDealerAddressList() {
        List<GC_Utility.PicklistOption> plo = new List<GC_Utility.PicklistOption>();
        plo.add(new GC_Utility.PicklistOption('','--' + Label.None + '--'));

        Schema.DescribeFieldResult fieldResult = Contract_Letter__c.Dealer_Address__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for( Schema.PicklistEntry f : ple)
        {
            plo.add(new GC_Utility.PicklistOption(f.getValue(), f.getLabel()));
        }
        return plo;
    }

    // Get values for picklist
    @AuraEnabled
    public static List<GC_Utility.PicklistOption> getContractTypeList() {
        List<GC_Utility.PicklistOption> plo = new List<GC_Utility.PicklistOption>();
        plo.add(new GC_Utility.PicklistOption('','--' + Label.None + '--'));

        Schema.DescribeFieldResult fieldResult = Contract_Letter__c.Contract_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for( Schema.PicklistEntry f : ple)
        {
            plo.add(new GC_Utility.PicklistOption(f.getValue(), f.getLabel()));
        }
        return plo;
    }

    // Get values for picklist
    @AuraEnabled
    public static List<GC_Utility.PicklistOption> getAgreementInstructionList() {
        List<GC_Utility.PicklistOption> plo = new List<GC_Utility.PicklistOption>();
        plo.add(new GC_Utility.PicklistOption('','--' + Label.None + '--'));

        Schema.DescribeFieldResult fieldResult = Contract_Letter__c.Agreement_Instruction__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for( Schema.PicklistEntry f : ple)
        {
            plo.add(new GC_Utility.PicklistOption(f.getValue(), f.getLabel()));
        }
        return plo;
    }

    // Get values for picklist
    @AuraEnabled
    public static List<GC_Utility.PicklistOption> getDealerList() {
        List<GC_Utility.PicklistOption> plo = new List<GC_Utility.PicklistOption>();
        plo.add(new GC_Utility.PicklistOption('','--' + Label.None + '--'));

        Schema.DescribeFieldResult fieldResult = Contract_Letter__c.Dealer_List__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for( Schema.PicklistEntry f : ple)
        {
            plo.add(new GC_Utility.PicklistOption(f.getValue(), f.getLabel()));
        }
        return plo;
    }

    @testVisible
    private static String contractSource (String contractId)
    {
        string result = null;
        try {
            String contractPk = contractId;
            Contract_c__c contractObj = [select Source__c from Contract_c__c where id=:contractPk];
            String source = null;
            if(contractObj != null && contractObj.source__c != null)
            {
                source = contractObj.source__c;
            }

            if(source.startsWith('CN_'))
            {
                result = 'CN';
            }
            else if (source.startsWith('JP_'))
            {
                result = 'JP';
            }
            else if (source.startsWith('CL_') || source.startsWith('PE_') || source.startsWith('AR_'))
            {
                result = 'CL';
            }
            else if (source.startsWith('BR'))
            {
                result = 'BR';
            }
            else if (source.startsWith('MX') || source.startsWith('PA'))
            {
                result = 'MX';
            }
            else if (source.startsWith('TH_') || source.startsWith('SG_') || source.startsWith('PH_') || source.startsWith('MY_'))
            {
                result = 'SEA';
            }
            else if (source.startsWith('FR_'))
            {
                result = 'FR';
            }
            //Anzi
            else if (source.startsWith('AU_') || source.startsWith('NZ_')|| source.startsWith('ID_') )
            {
                result = 'Anzi';
            }   //Anzi
            //CEA
            else if (source.startsWith('DE_'))
            {
                result = 'CEA';
            } 
             //NACA
            else if (source.startsWith('CA_') || source.startsWith('US_') ) //USOracle
            {
            result = 'CA-OEBS';
            }   //NACA
            else
            {
                result = 'NEUR';
            }
        }
        catch(Exception e)
        {
            System.debug(e);
        }
        return result;
    }

    @AuraEnabled
    public static SelectedLetterWrapper getSelectedLetter(String selectedLetterType, Id contractId)
    {
        SelectedLetterWrapper letterResponse = new SelectedLetterWrapper();
//        letterResponse.isS
        try{
            letterResponse.refClass = queryRefClass(selectedLetterType);
            if (letterResponse.refClass!= null && letterResponse.refClass.Is_Repo__c == true)
            {
                letterResponse.assets = queryAssets(contractId);
                if(letterResponse.assets.isEmpty()){
                    letterResponse.messages.add(system.label.No_Contract);
                    letterResponse.isSuccess = false;
                }
            }
            if (letterResponse.refClass!= null && (letterResponse.refClass.class__c == '1'))
            {
                letterResponse.insurances = queryInsurances(contractId);
                if(letterResponse.insurances.isEmpty()){
                    letterResponse.messages.add(system.label.Missing_Insurance);
                    letterResponse.isSuccess = false;
                }

            }
            return letterResponse;
        }
        catch(exception e){
            letterResponse.isSuccess = false;
            letterResponse.messages.add(e.getMessage());
        }
        return letterResponse;
    }

    @TestVisible
    private static List<AssetWrapper> queryAssetWrappers(Id ContractId){

        List<AssetWrapper> aList = new List<AssetWrapper>();

        for(Asset__c a: [select Id, Name, Contract_Number__c, Contract_Number__r.Name, Equipment_Type__c, SerialNumber__c,
                Model__c, Disposition_Date__c, Description__c, Repossession_agent__c, Year__c, Residual_Amount__c, Manufacturer__c, Motor_Number__c

        from Asset__c where Contract_Number__c =: contractID order by Name]){

            AssetWrapper aw = new assetwrapper(a);
            aList.add(aw);
        }
        return aList;
    }

    @TestVisible
    //private static SB_Ref_Table__c queryRefClass(String selectedLetterType) {
    //    return [select Name, class__c, Is_Repo__c, Letter_Code__c, Manual_Fields__c from SB_Ref_Table__c where Name =: selectedLetterType limit 1];
    //}
    
    private static Letter_Reference_Table__mdt queryRefClass(String selectedLetterType) {
        return [select Letter_Name__c, class__c, Is_Repo__c, Letter_Code__c, Manual_Fields__c from Letter_Reference_Table__mdt where Letter_Name__c =: selectedLetterType limit 1];
    }

    @TestVisible
    private static List<Asset__c> queryAssets(Id contractID) {
        return [select Id, Name, Contract_Number__c, Contract_Number__r.Name, Equipment_Type__c, SerialNumber__c,
                Model__c, Disposition_Date__c, Description__c, Repossession_agent__c, Year__c, Residual_Amount__c, Manufacturer__c, Motor_Number__c
        from Asset__c where Contract_Number__c =: contractID order by Name];
    }

    public class SelectedLetterWrapper {
        @AuraEnabled public List<Asset__c> assets {get;set;}
        @AuraEnabled public List<Insurance_Coverage__c> insurances {get;set;}
        //@AuraEnabled public SB_Ref_Table__c refClass {get;set;}
        @AuraEnabled public Letter_Reference_Table__mdt refClass {get;set;}
        @AuraEnabled public Boolean isSuccess {get;set;}
        @AuraEnabled public List<String> messages {get;set;}
        public SelectedLetterWrapper() {
            messages = new List<String>();
            isSuccess = true;
        }
    }

    public class AssetWrapper { //implements Comparable{
        @AuraEnabled public Asset__c asset { get; set; }
        @AuraEnabled public Boolean selected { get; set; }
        public AssetWrapper(Asset__c a) {
            asset = a;
            selected = false;
        }
    }

    @TestVisible
    private static List<Insurance_Coverage__c> queryInsurances(Id contractId) {
        return [select Id, Name, Coverage_Type__c, Order_Number__c, Expiration_Date__c, Insurance_Company__c  from Insurance_Coverage__c where Contract__c =: contractId and Coverage_Type__c !=  null and Expiration_Date__c != null order by Name];
    }

    @AuraEnabled
    public static GC_Utility.DetailedResponse generateLetter(Contract_Letter__c contractLetter, Id contractId, String selectedLetterType, List<Asset__c> selectedAssetList, List<Insurance_Coverage__c> selectedInsuranceList)
    {
        System.debug('letter = ' + contractLetter);
        System.debug('selectedLetterType = ' + selectedLetterType);

        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        response.isSuccess = false;

        try{
            contractLetter.Contract__c = contractId;
            contractLetter.Letter_Type__c = selectedLetterType;
            system.debug('Letter Type in generateLetter()-Entered try: '+contractLetter.Letter_Type__c);
            if(contractLetter.Letter_Type__c == 'None')
            {
                system.debug('The selected letter is '+contractLetter.Letter_Type__c);
                response.message = Label.Invalid_Letter_Type;
                return response;
            }

            //SB_Ref_Table__c refClass = queryRefClass(selectedLetterType);
            Letter_Reference_Table__mdt refClass = queryRefClass(selectedLetterType);

            if(refClass.Letter_Code__c == 'CNDEMANDEGUAR')
            {
                DM_CollectionQueryUtil qryUtil = new DM_CollectionQueryUtil();
                List<Guarantors__c> gurList = qryUtil.getGuarantorList(contractLetter);
                if(gurList.isEmpty()){
                    response.message = Label.No_Guarantors;
                    return response;
                }
            }

            if(refClass.Is_Repo__c == true && selectedAssetList != null && selectedAssetList.size() <= 0)
            {
                response.message = Label.No_Assets;
                return response;
            }
            if((refClass.Class__c != null && refClass.Class__c == '1') && selectedInsuranceList.size() <= 0)
            {
                response.message = Label.Insurance_Error;
                return response;
            }
            response = saveLetter(response, contractLetter, selectedAssetList, selectedInsuranceList);
        }
        catch(Exception e){
            response.message =  e.getMessage();
        }

        return response;
    }

    private static GC_Utility.DetailedResponse saveLetter(GC_Utility.DetailedResponse response, Contract_Letter__c contractLetter, List<Asset__c> selectedAssetList, List<Insurance_Coverage__c> selectedInsuranceList)
    {
        Boolean result = true;
        DM_CollectionLetterUtil util = new DM_CollectionLetterUtil();
        salesforcerequestdocumentSalesforcedmre.Contract request = null;
        list<Buyout__c> Buyoutlist = new list<Buyout__c>();
        request = util.getXMLRequest(contractLetter, selectedAssetList, selectedInsuranceList, Buyoutlist);
        system.debug ('the request class you get is: ' + result);
        salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();
        System.debug('salesforcee document...........' + documentWS );
        documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_DM_CollectionLetter';//josh change un comment after test
        documentWS.timeout_x = 60000;
        String serviceResponse = documentWS.getCollectionLetter(request);
        system.debug('Response ++ '+ serviceResponse);//mudugkk
        system.debug('Request ++ '+ request);//mudugkk

        SB_Utility toolkit = new SB_Utility();

        String error = toolkit.getError(serviceResponse);
        System.debug('Error ='+error);
        if(error == null) {
            insert contractLetter;

            String att = toolkit.getAttachment(serviceResponse);
            System.debug('Start of Attachment...........');
            System.debug(att);
            System.debug('End of Attachment...........');
            response = saveAttachment(response, contractLetter, att);
        }
        else
        {
            response.message = 'Error Occured processing the request ['+error+']';
        }
        return response;
    }

    @TestVisible
    public static GC_Utility.DetailedResponse saveAttachment(GC_Utility.DetailedResponse response, Contract_Letter__c letterObj, String att)
    {
        Blob data = EncodingUtil.base64Decode(att);

        letterObj.Letter_Date__c = System.Today();

        Attachment attachment = new Attachment();
        attachment.Body = data;
        attachment.Name = letterObj.Letter_Type__c+'.pdf';
        attachment.ContentType = 'application/pdf';
        attachment.IsPrivate = false;
        attachment.ParentId = letterObj.Id;
        insert attachment;
        response.isSuccess = true;
        return response;
    }

    public class ContractLetterVO
    {
        @AuraEnabled public Contract_Letter__c letter {get;set;}
        @AuraEnabled public DateTime createDateTime {get;set;}
        @AuraEnabled public String label {get;set;}
        @AuraEnabled public String attId {get;set;}
        @AuraEnabled public String link {get; set;}
    }


    // Get list of letters for a contract
    @AuraEnabled
    public static List<ContractLetterVO> getLetterList(Id contractId)
    {
        List<ContractLetterVO> result = new List<ContractLetterVO>();
        List<Contract_Letter__c> letterList = new List<Contract_Letter__c>();
        String attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;

        if(contractId != null)
        {
            letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, createddate,(select Id from Attachments)
            from Contract_Letter__c where Contract__c =:contractId
            order by createddate desc] ;
        }

        for(Contract_Letter__c cl:letterList)
        {
            ContractLetterVO vo = new ContractLetterVO();
            vo.letter = cl;
            vo.label = cl.Letter_Type__c;
            vo.createDateTime = cl.createddate;
            List<Attachment> attachments = cl.attachments;
            if(attachments != null && attachments.size() > 0)
            {
                vo.attId = attachments[0].id;
                vo.link = attLink+vo.attId;
            }
            result.add(vo);
        }
        return result;
    }


    /*a wrapper class to represent field labels used in the lighting component.*/
    public class FieldLabels implements GC_Aattributeable
    {
        @AuraEnabled public String agingDate {get;set;}
        @AuraEnabled public String agreedDueDate {get;set;}
        @AuraEnabled public String agreementDate {get;set;}
        @AuraEnabled public String agreementInstruction {get;set;}
        @AuraEnabled public String amount {get;set;}
        @AuraEnabled public String amountDue {get;set;}
        @AuraEnabled public String amountDueWords {get;set;}
        @AuraEnabled public String amountfield {get;set;}
        @AuraEnabled public String amountfromTerminationUnderRights {get;set;}
        @AuraEnabled public String amountminusrebateonSettlement {get;set;}
        @AuraEnabled public String amountPaidtoDate {get;set;}
        @AuraEnabled public String amountPayableafterRebate {get;set;}
        @AuraEnabled public String amountPayableonAgreement {get;set;}
        @AuraEnabled public String attnTo {get;set;}
        @AuraEnabled public String attorneyAtLaw {get;set;}
        @AuraEnabled public String branchNameOfDealer {get;set;}
        @AuraEnabled public String buyoutDate {get;set;}
        @AuraEnabled public String caterpillarName {get;set;}
        @AuraEnabled public String caterpillarPhoneNumber {get;set;}
        @AuraEnabled public String city {get;set;}
        @AuraEnabled public String cNPJDealer {get;set;}
        @AuraEnabled public String collateral {get;set;}
        @AuraEnabled public String commencementDate {get;set;}
        @AuraEnabled public String connectionReceivedId {get;set;}
        @AuraEnabled public String connectionSentId {get;set;}
        @AuraEnabled public String contactName {get;set;}
        @AuraEnabled public String contactPhone {get;set;}
        @AuraEnabled public String contract {get;set;}
        @AuraEnabled public String contractDate {get;set;}
        @AuraEnabled public String contractStatusDate {get;set;}
        @AuraEnabled public String contractType {get;set;}
        @AuraEnabled public String createdBy {get;set;}
        @AuraEnabled public String createdById {get;set;}
        @AuraEnabled public String createdDate {get;set;}
        @AuraEnabled public String cSR {get;set;}
        @AuraEnabled public String currencyIsoCode {get;set;}
        @AuraEnabled public String currentMonthlyPaymentValue {get;set;}
        @AuraEnabled public String customerContact {get;set;}
        @AuraEnabled public String customerEmailDate {get;set;}
        @AuraEnabled public String customerName {get;set;}
        @AuraEnabled public String customerServiceRepEmail {get;set;}
        @AuraEnabled public String customerServiceRepName {get;set;}
        @AuraEnabled public String customerServiceRepPhone {get;set;}
        @AuraEnabled public String datec {get;set;}
        @AuraEnabled public String dateofDefault {get;set;}
        @AuraEnabled public String dateofIssuance {get;set;}
        @AuraEnabled public String dateofRepossession {get;set;}
        @AuraEnabled public String dateonTermofRightsRegulated {get;set;}
        @AuraEnabled public String dealerAddress {get;set;}
        @AuraEnabled public String dealerList {get;set;}
        @AuraEnabled public String dealerName {get;set;}
        @AuraEnabled public String detailofDefault {get;set;}
        @AuraEnabled public String detailofEvent {get;set;}
        @AuraEnabled public String docName {get;set;}
        @AuraEnabled public String documentDueDate {get;set;}
        @AuraEnabled public String documentNo {get;set;}
        @AuraEnabled public String dueDate {get;set;}
        @AuraEnabled public String engineNo {get;set;}
        @AuraEnabled public String expirationDate {get;set;}
        @AuraEnabled public String fairMarketValue {get;set;}
        @AuraEnabled public String fax {get;set;}
        @AuraEnabled public String firstPaymentDate {get;set;}
        @AuraEnabled public String fullPaymentBeforeDate {get;set;}
        @AuraEnabled public String fullPaymentDate {get;set;}
        @AuraEnabled public String generate {get;set;}
        @AuraEnabled public String hirePurchaseAgreementDate {get;set;}
        @AuraEnabled public String id {get;set;}
        @AuraEnabled public String insDocNo {get;set;}
        @AuraEnabled public String installmentsRefinance {get;set;}
        @AuraEnabled public String insuranceAmount {get;set;}
        @AuraEnabled public String insuranceAmountWords {get;set;}
        @AuraEnabled public String insuranceCompanyName {get;set;}
        @AuraEnabled public String insuranceDate {get;set;}
        @AuraEnabled public String isDeleted {get;set;}
        @AuraEnabled public String lastModifiedById {get;set;}
        @AuraEnabled public String lastModifiedDate {get;set;}
        @AuraEnabled public String lastReferencedDate {get;set;}
        @AuraEnabled public String lastViewedDate {get;set;}
        @AuraEnabled public String latestMonthofPastDue {get;set;}
        @AuraEnabled public String lawFirm {get;set;}
        @AuraEnabled public String legalAddress {get;set;}
        @AuraEnabled public String legalEntity {get;set;}
        @AuraEnabled public String letterDate {get;set;}
        @AuraEnabled public String letterSentDate {get;set;}
        @AuraEnabled public String letterType {get;set;}
        @AuraEnabled public String mailReason {get;set;}
        @AuraEnabled public String monthtostartpayments {get;set;}
        @AuraEnabled public String monthlyInterestRate {get;set;}
        @AuraEnabled public String monthlyPaymentAmount {get;set;}
        @AuraEnabled public String mxEmail {get;set;}
        @AuraEnabled public String mxTollFree {get;set;}
        @AuraEnabled public String name {get;set;}
        @AuraEnabled public String neighborhood {get;set;}
        @AuraEnabled public String numberofAssets {get;set;}
        @AuraEnabled public String numberOfMonthsPastDue {get;set;}
        @AuraEnabled public String oldestMonthofPastDue {get;set;}
        @AuraEnabled public String omanPastDue {get;set;}
        @AuraEnabled public String outstandingAmount {get;set;}
        @AuraEnabled public String pastDueChargeAmount {get;set;}
        @AuraEnabled public String phone {get;set;}
        @AuraEnabled public String rebateAmountcalculatedonSettlement {get;set;}
        @AuraEnabled public String repoAgency {get;set;}
        @AuraEnabled public String repoAgencyAddressLine {get;set;}
        @AuraEnabled public String repoAgencyCounty {get;set;}
        @AuraEnabled public String repoAgencyPostcode {get;set;}
        @AuraEnabled public String repoAgencyVillage1 {get;set;}
        @AuraEnabled public String repoAgencyVillage2 {get;set;}
        @AuraEnabled public String repoAgent {get;set;}
        @AuraEnabled public String repoAgentName {get;set;}
        @AuraEnabled public String settleByDate {get;set;}
        @AuraEnabled public String settlementDate {get;set;}
        @AuraEnabled public String state {get;set;}
        @AuraEnabled public String street {get;set;}
        @AuraEnabled public String streetNumber {get;set;}
        @AuraEnabled public String systemModstamp {get;set;}
        @AuraEnabled public String telephonenumberoftheLawFirm {get;set;}
        @AuraEnabled public String term {get;set;}
        @AuraEnabled public String terminationAmount {get;set;}
        @AuraEnabled public String terminationDate {get;set;}
        @AuraEnabled public String terminationTax {get;set;}
        @AuraEnabled public String terminationTotal {get;set;}
        @AuraEnabled public String termsofContract {get;set;}
        @AuraEnabled public String title {get;set;}
        @AuraEnabled public String totalAmountWords {get;set;}
        @AuraEnabled public String totalArrearsonTermofRightRegulated {get;set;}
        @AuraEnabled public String totalBalanceonTermofRightRegulated {get;set;}
        @AuraEnabled public String totalPastDue {get;set;}
        @AuraEnabled public String totalPastDueUnpaid {get;set;}
        @AuraEnabled public String yeartostartpayments {get;set;}
        @AuraEnabled public String principalPaymentAmount {get; set;}
        @AuraEnabled public String newPaymentAmount {get; set;}
        @AuraEnabled public String newTerminationDate {get; set;}
        @AuraEnabled public String GrossSalesPrice{get;set;}//2957
        @AuraEnabled public String AdditionalExtendedWarranty{get;set;}
        @AuraEnabled public String LateCharges{get;set;}
        @AuraEnabled public String SalesTax{get;set;}
        @AuraEnabled public String PersonalPropertyTaxPPT{get;set;}
        @AuraEnabled public String RemainingRent{get;set;}
        @AuraEnabled public String Other{get;set;}
        @AuraEnabled public String Total{get;set;}
        @AuraEnabled public String PO{get;set;}
        @AuraEnabled public String DueDate1{get;set;}
        
        
    }

    /*method populates all labesl used in the lighting component by using a field describe call on each of them.*/
    @Auraenabled
    public static FieldLabels getFieldLabels(){
        FieldLabels labels = new FieldLabels();

        labels.agingDate = Schema.Contract_Letter__c.fields.Aging_Date__c.getDescribe().getLabel();
        labels.agreedDueDate = Schema.Contract_Letter__c.fields.Agreed_Due_Date__c.getDescribe().getLabel();
        labels.agreementDate = Schema.Contract_Letter__c.fields.Agreement_Date__c.getDescribe().getLabel();
        labels.agreementInstruction = Schema.Contract_Letter__c.fields.Agreement_Instruction__c.getDescribe().getLabel();
        labels.amount = Schema.Contract_Letter__c.fields.Amount__c.getDescribe().getLabel();
        labels.amountDue = Schema.Contract_Letter__c.fields.Amount_Due__c.getDescribe().getLabel();
        labels.amountDueWords = Schema.Contract_Letter__c.fields.Amount_Due_Words__c.getDescribe().getLabel();
        labels.amountfield = Schema.Contract_Letter__c.fields.Amount_field__c.getDescribe().getLabel();
        labels.amountfromTerminationUnderRights = Schema.Contract_Letter__c.fields.Amount_from_Termination_Under_Rights__c.getDescribe().getLabel();
        labels.amountminusrebateonSettlement = Schema.Contract_Letter__c.fields.Amount_minus_rebate_on_Settlement__c.getDescribe().getLabel();
        labels.amountPaidtoDate = Schema.Contract_Letter__c.fields.Amount_Paid_to_Date__c.getDescribe().getLabel();
        labels.amountPayableafterRebate = Schema.Contract_Letter__c.fields.Amount_Payable_after_Rebate__c.getDescribe().getLabel();
        labels.amountPayableonAgreement = Schema.Contract_Letter__c.fields.Amount_Payable_on_Agreement__c.getDescribe().getLabel();
        labels.attnTo = Schema.Contract_Letter__c.fields.Attn_To__c.getDescribe().getLabel();
        labels.attorneyAtLaw = Schema.Contract_Letter__c.fields.Attorney_At_Law__c.getDescribe().getLabel();
        labels.branchNameOfDealer = Schema.Contract_Letter__c.fields.Branch_Name_Of_Dealer__c.getDescribe().getLabel();
        labels.buyoutDate = Schema.Contract_Letter__c.fields.Buyout_Date__c.getDescribe().getLabel();
        labels.caterpillarName = Schema.Contract_Letter__c.fields.Caterpillar_Name__c.getDescribe().getLabel();
        labels.caterpillarPhoneNumber = Schema.Contract_Letter__c.fields.Caterpillar_Phone_Number__c.getDescribe().getLabel();
        labels.city = Schema.Contract_Letter__c.fields.City__c.getDescribe().getLabel();
        labels.cNPJDealer = Schema.Contract_Letter__c.fields.CNPJ_Dealer__c.getDescribe().getLabel();
        labels.collateral = Schema.Contract_Letter__c.fields.Collateral__c.getDescribe().getLabel();
        labels.commencementDate = Schema.Contract_Letter__c.fields.Commencement_Date__c.getDescribe().getLabel();
        labels.connectionReceivedId = Schema.Contract_Letter__c.fields.ConnectionReceivedId.getDescribe().getLabel();
        labels.connectionSentId = Schema.Contract_Letter__c.fields.ConnectionSentId.getDescribe().getLabel();
        labels.contactName = Schema.Contract_Letter__c.fields.Contact_Name__c.getDescribe().getLabel();
        labels.contactPhone = Schema.Contract_Letter__c.fields.Contact_Phone__c.getDescribe().getLabel();
        labels.contract = Schema.Contract_Letter__c.fields.Contract__c.getDescribe().getLabel();
        labels.contractDate = Schema.Contract_Letter__c.fields.Contract_Date__c.getDescribe().getLabel();
        labels.contractStatusDate = Schema.Contract_Letter__c.fields.Contract_Status_Date__c.getDescribe().getLabel();
        labels.contractType = Schema.Contract_Letter__c.fields.Contract_Type__c.getDescribe().getLabel();
        labels.createdBy = Schema.Contract_Letter__c.fields.Created_By__c.getDescribe().getLabel();
        labels.createdById = Schema.Contract_Letter__c.fields.CreatedById.getDescribe().getLabel();
        labels.createdDate = Schema.Contract_Letter__c.fields.CreatedDate.getDescribe().getLabel();
        labels.cSR = Schema.Contract_Letter__c.fields.CSR__c.getDescribe().getLabel();
        labels.currencyIsoCode = Schema.Contract_Letter__c.fields.CurrencyIsoCode.getDescribe().getLabel();
        labels.currentMonthlyPaymentValue = Schema.Contract_Letter__c.fields.Current_Monthly_Payment_Value__c.getDescribe().getLabel();
        labels.customerContact = Schema.Contract_Letter__c.fields.Customer_Contact__c.getDescribe().getLabel();
        labels.customerEmailDate = Schema.Contract_Letter__c.fields.Customer_Email_Date__c.getDescribe().getLabel();
        labels.customerName = Schema.Contract_Letter__c.fields.Customer_Name__c.getDescribe().getLabel();
        labels.customerServiceRepEmail = Schema.Contract_Letter__c.fields.Customer_Service_Rep_Email__c.getDescribe().getLabel();
        labels.customerServiceRepName = Schema.Contract_Letter__c.fields.Customer_Service_Rep_Name__c.getDescribe().getLabel();
        labels.customerServiceRepPhone = Schema.Contract_Letter__c.fields.Customer_Service_Rep_Phone__c.getDescribe().getLabel();
        labels.datec = Schema.Contract_Letter__c.fields.Date__c.getDescribe().getLabel();
        labels.dateofDefault = Schema.Contract_Letter__c.fields.Date_of_Default__c.getDescribe().getLabel();
        labels.dateofIssuance = Schema.Contract_Letter__c.fields.Date_of_Issuance__c.getDescribe().getLabel();
        labels.dateofRepossession = Schema.Contract_Letter__c.fields.Date_of_Repossession__c.getDescribe().getLabel();
        labels.dateonTermofRightsRegulated = Schema.Contract_Letter__c.fields.Date_on_Term_of_Rights_Regulated__c.getDescribe().getLabel();
        labels.dealerAddress = Schema.Contract_Letter__c.fields.Dealer_Address__c.getDescribe().getLabel();
        labels.dealerList = Schema.Contract_Letter__c.fields.Dealer_List__c.getDescribe().getLabel();
        labels.dealerName = Schema.Contract_Letter__c.fields.Dealer_Name__c.getDescribe().getLabel();
        labels.detailofDefault = Schema.Contract_Letter__c.fields.Detail_of_Default__c.getDescribe().getLabel();
        labels.detailofEvent = Schema.Contract_Letter__c.fields.Detail_of_Event__c.getDescribe().getLabel();
        labels.docName = Schema.Contract_Letter__c.fields.Doc_Name__c.getDescribe().getLabel();
        labels.documentDueDate = Schema.Contract_Letter__c.fields.Document_Due_Date__c.getDescribe().getLabel();
        labels.documentNo = Schema.Contract_Letter__c.fields.Document_No__c.getDescribe().getLabel();
        labels.dueDate = Schema.Contract_Letter__c.fields.Due_Date__c.getDescribe().getLabel();
        labels.engineNo = Schema.Contract_Letter__c.fields.Engine_No__c.getDescribe().getLabel();
        labels.expirationDate = Schema.Contract_Letter__c.fields.Expiration_Date__c.getDescribe().getLabel();
        labels.fairMarketValue = Schema.Contract_Letter__c.fields.Fair_Market_Value__c.getDescribe().getLabel();
        labels.fax = Schema.Contract_Letter__c.fields.Fax__c.getDescribe().getLabel();
        labels.firstPaymentDate = Schema.Contract_Letter__c.fields.First_Payment_Date__c.getDescribe().getLabel();
        labels.fullPaymentBeforeDate = Schema.Contract_Letter__c.fields.Full_Payment_Before_Date__c.getDescribe().getLabel();
        labels.fullPaymentDate = Schema.Contract_Letter__c.fields.Full_Payment_Date__c.getDescribe().getLabel();
        labels.generate = Schema.Contract_Letter__c.fields.Generate__c.getDescribe().getLabel();
        labels.hirePurchaseAgreementDate = Schema.Contract_Letter__c.fields.Hire_Purchase_Agreement_Date__c.getDescribe().getLabel();
        labels.id = Schema.Contract_Letter__c.fields.Id.getDescribe().getLabel();
        labels.insDocNo = Schema.Contract_Letter__c.fields.Ins_Doc_No__c.getDescribe().getLabel();
        labels.installmentsRefinance = Schema.Contract_Letter__c.fields.Installments_Refinance__c.getDescribe().getLabel();
        labels.insuranceAmount = Schema.Contract_Letter__c.fields.Insurance_Amount__c.getDescribe().getLabel();
        labels.insuranceAmountWords = Schema.Contract_Letter__c.fields.Insurance_Amount_Words__c.getDescribe().getLabel();
        labels.insuranceCompanyName = Schema.Contract_Letter__c.fields.Insurance_Company_Name__c.getDescribe().getLabel();
        labels.insuranceDate = Schema.Contract_Letter__c.fields.Insurance_Date__c.getDescribe().getLabel();
        labels.isDeleted = Schema.Contract_Letter__c.fields.IsDeleted.getDescribe().getLabel();
        labels.lastModifiedById = Schema.Contract_Letter__c.fields.LastModifiedById.getDescribe().getLabel();
        labels.lastModifiedDate = Schema.Contract_Letter__c.fields.LastModifiedDate.getDescribe().getLabel();
        labels.lastReferencedDate = Schema.Contract_Letter__c.fields.LastReferencedDate.getDescribe().getLabel();
        labels.lastViewedDate = Schema.Contract_Letter__c.fields.LastViewedDate.getDescribe().getLabel();
        labels.latestMonthofPastDue = Schema.Contract_Letter__c.fields.Latest_Month_of_Past_Due__c.getDescribe().getLabel();
        labels.lawFirm = Schema.Contract_Letter__c.fields.Law_Firm__c.getDescribe().getLabel();
        labels.legalAddress = Schema.Contract_Letter__c.fields.Legal_Address__c.getDescribe().getLabel();
        labels.legalEntity = Schema.Contract_Letter__c.fields.Legal_Entity__c.getDescribe().getLabel();
        labels.letterDate = Schema.Contract_Letter__c.fields.Letter_Date__c.getDescribe().getLabel();
        labels.letterSentDate = Schema.Contract_Letter__c.fields.Letter_Sent_Date__c.getDescribe().getLabel();
        labels.letterType = Schema.Contract_Letter__c.fields.Letter_Type__c.getDescribe().getLabel();
        labels.mailReason = Schema.Contract_Letter__c.fields.Mail_Reason__c.getDescribe().getLabel();
        labels.monthtostartpayments = Schema.Contract_Letter__c.fields.Month_to_start_payments__c.getDescribe().getLabel();
        labels.monthlyInterestRate = Schema.Contract_Letter__c.fields.Monthly_Interest_Rate__c.getDescribe().getLabel();
        labels.monthlyPaymentAmount = Schema.Contract_Letter__c.fields.Monthly_Payment_Amount__c.getDescribe().getLabel();
        labels.mxEmail = Schema.Contract_Letter__c.fields.Mx_Email__c.getDescribe().getLabel();
        labels.mxTollFree = Schema.Contract_Letter__c.fields.Mx_TollFree__c.getDescribe().getLabel();
        labels.name = Schema.Contract_Letter__c.fields.Name.getDescribe().getLabel();
        labels.neighborhood = Schema.Contract_Letter__c.fields.Neighborhood__c.getDescribe().getLabel();
        labels.numberofAssets = Schema.Contract_Letter__c.fields.Number_of_Assets__c.getDescribe().getLabel();
        labels.numberOfMonthsPastDue = Schema.Contract_Letter__c.fields.Number_Of_Months_Past_Due__c.getDescribe().getLabel();
        labels.oldestMonthofPastDue = Schema.Contract_Letter__c.fields.Oldest_Month_of_Past_Due__c.getDescribe().getLabel();
        labels.omanPastDue = Schema.Contract_Letter__c.fields.Oman_Past_Due__c.getDescribe().getLabel();
        labels.outstandingAmount = Schema.Contract_Letter__c.fields.Outstanding_Amount__c.getDescribe().getLabel();
        labels.pastDueChargeAmount = Schema.Contract_Letter__c.fields.Past_Due_Charge_Amount__c.getDescribe().getLabel();
        labels.phone = Schema.Contract_Letter__c.fields.Phone__c.getDescribe().getLabel();
        labels.rebateAmountcalculatedonSettlement = Schema.Contract_Letter__c.fields.Rebate_Amount_calculated_on_Settlement__c.getDescribe().getLabel();
        labels.repoAgency = Schema.Contract_Letter__c.fields.Repo_Agency__c.getDescribe().getLabel();
        labels.repoAgencyAddressLine = Schema.Contract_Letter__c.fields.Repo_Agency_Address_Line__c.getDescribe().getLabel();
        labels.repoAgencyCounty = Schema.Contract_Letter__c.fields.Repo_Agency_County__c.getDescribe().getLabel();
        labels.repoAgencyPostcode = Schema.Contract_Letter__c.fields.Repo_Agency_Postcode__c.getDescribe().getLabel();
        labels.repoAgencyVillage1 = Schema.Contract_Letter__c.fields.Repo_Agency_Village1__c.getDescribe().getLabel();
        labels.repoAgencyVillage2 = Schema.Contract_Letter__c.fields.Repo_Agency_Village2__c.getDescribe().getLabel();
        labels.repoAgent = Schema.Contract_Letter__c.fields.Repo_Agent__c.getDescribe().getLabel();
        labels.repoAgentName = Schema.Contract_Letter__c.fields.Repo_Agent_Name__c.getDescribe().getLabel();
        labels.settleByDate = Schema.Contract_Letter__c.fields.Settle_By_Date__c.getDescribe().getLabel();
        labels.settlementDate = Schema.Contract_Letter__c.fields.Settlement_Date__c.getDescribe().getLabel();
        labels.state = Schema.Contract_Letter__c.fields.State__c.getDescribe().getLabel();
        labels.street = Schema.Contract_Letter__c.fields.Street__c.getDescribe().getLabel();
        labels.streetNumber = Schema.Contract_Letter__c.fields.Street_Number__c.getDescribe().getLabel();
        labels.systemModstamp = Schema.Contract_Letter__c.fields.SystemModstamp.getDescribe().getLabel();
        labels.telephonenumberoftheLawFirm = Schema.Contract_Letter__c.fields.Telephone_number_of_the_Law_Firm__c.getDescribe().getLabel();
        labels.term = Schema.Contract_Letter__c.fields.Term__c.getDescribe().getLabel();
        labels.terminationAmount = Schema.Contract_Letter__c.fields.Termination_Amount__c.getDescribe().getLabel();
        labels.terminationDate = Schema.Contract_Letter__c.fields.Termination_Date__c.getDescribe().getLabel();
        labels.terminationTax = Schema.Contract_Letter__c.fields.Termination_Tax__c.getDescribe().getLabel();
        labels.terminationTotal = Schema.Contract_Letter__c.fields.Termination_Total__c.getDescribe().getLabel();
        labels.termsofContract = Schema.Contract_Letter__c.fields.Terms_of_Contract__c.getDescribe().getLabel();
        labels.title = Schema.Contract_Letter__c.fields.Title__c.getDescribe().getLabel();
        labels.totalAmountWords = Schema.Contract_Letter__c.fields.Total_Amount_Words__c.getDescribe().getLabel();
        labels.totalArrearsonTermofRightRegulated = Schema.Contract_Letter__c.fields.Total_Arrears_on_Term_of_Right_Regulated__c.getDescribe().getLabel();
        labels.totalBalanceonTermofRightRegulated = Schema.Contract_Letter__c.fields.Total_Balance_on_Term_of_Right_Regulated__c.getDescribe().getLabel();
        labels.totalPastDue = Schema.Contract_Letter__c.fields.Total_Past_Due__c.getDescribe().getLabel();
        labels.totalPastDueUnpaid = Schema.Contract_Letter__c.fields.Total_Past_Due_Unpaid__c.getDescribe().getLabel();
        labels.yeartostartpayments = Schema.Contract_Letter__c.fields.Year_to_start_payments__c.getDescribe().getLabel();
        labels.principalPaymentAmount = Schema.Contract_Letter__c.fields.Principal_Payment_Amount__c.getDescribe().getLabel();
        labels.newPaymentAmount = Schema.Contract_Letter__c.fields.New_Payment_Amount__c.getDescribe().getLabel();
        labels.newTerminationDate = Schema.Contract_Letter__c.fields.New_Termination_Date__c.getDescribe().getLabel();
        labels.GrossSalesPrice = Schema.Contract_Letter__c.fields.Gross_Sales_Price__c.getDescribe().getLabel();//2957
        labels.AdditionalExtendedWarranty = Schema.Contract_Letter__c.fields.Additional_Extended_Warranty__c.getDescribe().getLabel();
        labels.LateCharges = Schema.Contract_Letter__c.fields.Late_Charges__c.getDescribe().getLabel();
        labels.SalesTax = Schema.Contract_Letter__c.fields.Sales_Tax__c.getDescribe().getLabel();
        labels.PersonalPropertyTaxPPT = Schema.Contract_Letter__c.fields.Personal_Property_Tax_PPT__c.getDescribe().getLabel();
        labels.RemainingRent = Schema.Contract_Letter__c.fields.Remaining_Rent__c.getDescribe().getLabel();
        labels.Other = Schema.Contract_Letter__c.fields.Other__c.getDescribe().getLabel();
        labels.Total = Schema.Contract_Letter__c.fields.Total__c.getDescribe().getLabel();
        labels.PO = Schema.Contract_Letter__c.fields.PO__c.getDescribe().getLabel();
        labels.DueDate1= Schema.Contract_Letter__c.fields.Due_Date_c__c.getDescribe().getLabel(); //2957       
        
        return labels;
    }

}