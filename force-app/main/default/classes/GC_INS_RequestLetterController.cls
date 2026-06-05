/**
* @description       : Generate PDF for Insurance from Request Object.
* The callout hits edocs system (thru middleware) and get the PDF content
* @author            : Udhay
* @last modified on  : 07-08-2025
* @history           : US 34010, US 68967
* Profile            : Internal USer, FPD Dealer & Customer Profile
**/

public with sharing class GC_INS_RequestLetterController extends GC_CA_DomainLayer {
    public static final String QUOTE_DOCS_ERROR_LABEL = System.Label.GC_INS_Generate_Quote_Docs_Error;
    @future(callout=true)
    public static void getRequestPDFGenerateIdinFuture(String reqId) {
        getPDFGenerateId(reqId,true,false);
    }
    
    public static Id getRequestPDFGenerateId(String reqId) {
        getPDFGenerateId(reqId,false,false);
        List<contentDocumentLink> cdl = [select id,ContentDocumentId  from contentDocumentLink where LinkedEntityId =:reqId WITH USER_MODE limit 1];
        return !cdl.isEmpty() ? cdl[0].ContentDocumentId : null;
    }
    //US: 68967 -- When the user clicks the Generate Quote Docs button, create a call out from SF to eDocs to generate the quote document.
    //Code Begins Here
    public static void getRequestPDFGenerateIdfromButton(String reqId, Boolean isFromButton) {
        try{
            getPDFGenerateId(reqId,false,isFromButton);
        }
        catch (CalloutException ex) {
            String customErrorMessage = QUOTE_DOCS_ERROR_LABEL;
            throw new CalloutException(ex.getMessage());
        }
    }
    //Code Ends Here
    
    private static void getPDFGenerateId(String reqId,Boolean isFuture, Boolean isFromButton) {
        String docId = '', contId;
        Id UserId = UserInfo.getUserId();
        User usrObj;
        Account accObj;
        Contact contObj;
        GC_INS_Setting__mdt insCustomMetadata;
        List<Asset__c> astObj;
        List<Loss__c> lossObj;
        Request__c requestObj;
        Letter_Reference_Table__mdt letterObj;
        String reqFld = 'Id,Signature__c,DealerName__c,Signed_Date__c, Account__c,Account__r.name,Acknowledgement__c,Amount_of_Losses__c,Annual_Rental_cost__c,gc_INS_AntiTheft_Devices__c,Backhoes__c,gc_INS_Borrowed_Equipment_Coverage__c,Compact_Construction__c,gc_INS_Current_CIC_Policy__c,gc_INS_Dealer_Maintenance_CSAs__c,Dealer_Name__r.name,Demo__c,Equipment_Experience_Years__c,Excavators__c,Forestry__c,Deductible__c,Per_Occurence_Limit__c,Per_Employee_Limit__c,Fire_Loss_Prevention__c,Future_Loss_Prevention__c,Jobsite_Radius__c,Jobsites__c,Loan_Equipment_to_Others__c,Logging__c,Machines_Rented_Annually__c,Maintained_By__c,gc_INS_Miscellaneous_Tools_Coverage__c,Mulch__c,Extinguishers__c,Automatic_Fire_Suppression_Devices__c,No_Fire_Suppression_Devices__c,Name,Nonconstruction_Operations__c,OffRoad_Truck__c,Operations_Description__c,gc_INS_Operator_Training__c,Other__c,Other_Maintained_By__c,Other_Rented_Equipment__c,Paving_Equipment__c,Policy_Number__c,Primary_Operations__c,Rented_Average_Value__c,Rented_Highest_Value__c,Requested_Term__c,gc_INS_Safety_Director_Foreman__c,Small_toolsgenerators__c,gc_INS_Sustained_Damage__c,Theft_Prevention_Description__c,Tools_Deductible_Requested__c,Tools_LimitDeductible__c,TrackType_Tractors__c,Year_of_Recent_loss__c,Business_Start_Year__c,Suppression_Device_Type__c,Not_Applicable__c,Business_Type__c,Doing_Business_As__c,Submitted_By__c,Contact_Name__c,Requested_Term_Effective_Date__c,Expiration_Date__c,Site_Foreman__c,Borrowed_Equip_Premium__c,Desired_Limit__c,Employee_Tools_Deductible__c,Employee_Tools_Premium__c,Insurance_Premium__c,Insurance_Premium_Amount_Total_Assets__c,Insured_Value_Total_Assets__c ';
        String accFld = 'Name, Account_AR_Address__c,Account_AR_City__c,Account_AR_Country__c,Account_AR_State__c,Account_AR_Zip__c,Account_Ship_To_Address1__c,Account_Ship_To_City__c,Account_Ship_To_Country__c,Account_Ship_To_State_Province__c,Account_Ship_To_Zip_Postal_Code__c ';
        String astFld = 'Insurance_Premium_Amount__c, Insurance_Deductible__c,Insurance_Equip_Description__c,Insured_Value__c,gc_INS_Logging__c,Loss_Payee_City__c,Loss_Payee_Country__c,Loss_Payee_Name__c,Loss_Payee_State__c,Loss_Payee_Street_Address__c,Loss_Payee_Zip__c,Make__c,Model__c,gc_INS_Outstanding_Loan__c,SerialNumber__c,State_Location__c,Year__c,Equipment_Experience_Years__c,gc_INS_AntiTheft_Devices__c,Theft_Prevention_Description__c,Automatic_Fire_Suppression_Devices__c,Extinguishers__c,No_Fire_Suppression_Devices__c,Fire_Loss_Prevention__c,Nonconstruction_Operations__c,gc_INS_Dealer_Maintenance_CSAs__c,Maintained_By__c,Other_Maintained_By__c,gc_INS_Operator_Training__c ';
        string lossFld = 'GC_INS_Amount_of_Loss__c, GC_INS_Cause_of_Loss__c, GC_INS_Date_of_Loss__c, GC_INS_Equipment_Involved__c, GC_INS_Future_Loss_Prevention__c, GC_INS_Information_on_losses__c, GC_INS_Sustained_Damage__c ';
        String usrFld = ' contactid  ';
        String letterFld = 'MasterLabel, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c,Letter_Description__c, Manual_Fields__c  ';

        String letterName = isFromButton ? 'InsuranceLetterButton' : 'InsuranceLetter';
        try {
            if (!String.isBlank(reqId)) {
                QueryEditor userReqQuery = new QueryEditor('Request__c','where Id=\'' + reqId + '\'','Select ',reqFld);
                requestObj = (Request__c) userReqQuery.ResultSet[0];
                QueryEditor userAccQuery = new QueryEditor('Account','where Id=\'' + requestObj.Account__c + '\'','Select ',accFld);
                accObj = (Account) userAccQuery.ResultSet[0];
                
                /*running contact soql in system mode because contact owner id is not same as contact created by */
                GC_INS_RequestLetterController.LetterUtil rec = new GC_INS_RequestLetterController.LetterUtil();
                contObj  = rec.getContact(requestObj.Contact_Name__c);
                
                QueryEditor userAstQuery = new QueryEditor('Asset__c','where Request_Name__c=\'' + reqId + '\'','Select ',          astFld        );
                astObj = (List<Asset__c>) userAstQuery.ResultSet;
                
                QueryEditor userLossQuery = new QueryEditor('Loss__c','where Request_Number__c=\'' + reqId + '\'','Select ',lossFld        );
                lossObj = (List<Loss__c>) userLossQuery.ResultSet;
                
                QueryEditor ltrQuery = new QueryEditor('Letter_Reference_Table__mdt','where MasterLabel=\'' + letterName + '\'','Select ',          letterFld);
                letterObj = (Letter_Reference_Table__mdt) ltrQuery.ResultSet[0]; 
                
                QueryEditor endptQuery = new QueryEditor('GC_INS_Setting__mdt','where label=\'' + 'InsuranceLetter_Endpoint' + '\'','Select ','Value__c ');
                insCustomMetadata = (GC_INS_Setting__mdt) endptQuery.ResultSet[0];
                
                GC_INS_RequestLetterModel reqLtrPayload = getPayload(requestObj,accObj,contObj,astObj,lossObj,letterObj);
                String reqLtrPayloadJSON = JSON.serialize(reqLtrPayload);
                system.debug('reqLtrPayloadJSON' + reqLtrPayloadJSON);
                
                // Callout to get response
                HttpRequest request = new HttpRequest();
                HttpResponse response = new HttpResponse();
                Http http = new Http();
                String namedCred = 'callout:GISDataPower_FPDMiddleware_DOCAPI_Letter';
                String addUri = insCustomMetadata.Value__c;
                String endpoint = namedCred + addUri;
                request.setEndpoint(endpoint);
                system.debug('endpoint' + endpoint);
                request.setmethod('POST');
                request.setTimeout(120000);
                request.setBody(reqLtrPayloadJSON);
                System.debug('Request@@@@@:' + request.getBody());
                GC_INS_RequestLetterModel.ReqLetterResponse responseWrap = new GC_INS_RequestLetterModel.ReqLetterResponse();  
                if (!Test.isRunningTest()) {
                    response = http.send(request);
                    System.debug('--Resp---' +response.getBody() +'**getStatusCode****' +response.getStatusCode());
                    responseWrap = parseResponse(string.valueof(response.getBody()));
                    if (response.getStatusCode() == 200 && responseWrap.status.severity == 'SUCCESS') {
                        saveAttachment(responseWrap.pdfRequest, requestObj.Id,isFuture,isFromButton);
                    } else {
                        System.debug(String.ValueOf(response));
                        String customErrorMessage = QUOTE_DOCS_ERROR_LABEL;
                        throw new CalloutException(customErrorMessage);
                    }
                }
                else{
                    saveAttachment('TEST', requestObj.Id,isFuture,isFromButton);
                }
            }
        } catch (exception ex) {
            system.debug('***exception**' + ex.getMessage());
            throw new CalloutException(ex.getMessage());
        }
    }
    
    public static GC_INS_RequestLetterModel getPayload(Request__c requestObj,Account accObj,Contact contObj,List<Asset__c> lstAstObj,List<Loss__c> lstLossObj,Letter_Reference_Table__mdt ltrQuery ) {
        /*system.debug('##Request####'+requestObj);
        system.debug('##Asset####'+lstAstObj);
        system.debug('##Account####'+accObj);
        system.debug(contObj+'##SB_Ref_Table__c####'+ltrQuery);*/
        GC_INS_RequestLetterModel reqLetter = new GC_INS_RequestLetterModel();
        GC_INS_RequestLetterModel.Request requestRec = new GC_INS_RequestLetterModel.Request();
        GC_INS_RequestLetterModel.Letter ltrRec = new GC_INS_RequestLetterModel.Letter();
        GC_INS_RequestLetterModel.Routing routingRec = new GC_INS_RequestLetterModel.Routing();
        List<GC_INS_RequestLetterModel.Assets> lstAssetRec = new List<GC_INS_RequestLetterModel.Assets>();
        GC_INS_RequestLetterModel.Account accountClass = new GC_INS_RequestLetterModel.Account();
        GC_INS_RequestLetterModel.ArAddress arAddr = new GC_INS_RequestLetterModel.ArAddress();
        GC_INS_RequestLetterModel.ShipAddress shAddr = new GC_INS_RequestLetterModel.ShipAddress();
        List<GC_INS_RequestLetterModel.LossHistory> lstLossRec = new List<GC_INS_RequestLetterModel.LossHistory>();
        reqLetter.transactionId = generateRandomNumber();
        routingRec.sfdcInstance = Userinfo.getOrganizationId();
        ltrRec.letterCode = ltrQuery.Letter_Code__c;
        ltrRec.letterDescription = ltrQuery.MasterLabel;
        ltrRec.countryCode = ltrQuery.Country_Code__c;
        ltrRec.companyCode = ltrQuery.Company_Code__c;
        ltrRec.userFirstName = contObj.FirstName;
        ltrRec.userLastName = contObj.LastName;
        ltrRec.userPhoneNumber = contObj.Phone;
        ltrRec.userEmail = contObj.email;
        shAddr.street = accObj.Account_Ship_To_Address1__c;
        shAddr.city = accObj.Account_Ship_To_City__c;
        shAddr.country = accObj.Account_Ship_To_Country__c;
        shAddr.state = accObj.Account_Ship_To_State_Province__c;
        shAddr.zip = accObj.Account_Ship_To_Zip_Postal_Code__c;
        arAddr.zip = accObj.Account_AR_Zip__c;
        arAddr.street = accObj.Account_AR_Address__c;
        arAddr.state = accObj.Account_AR_State__c;
        arAddr.country = accObj.Account_AR_Country__c;
        arAddr.city = accObj.Account_AR_City__c;
        accountClass.name=accObj.Name;
        accountClass.arAddress = arAddr;
        accountClass.shipAddress = shAddr;
        for (Asset__c astObj : lstAstObj) {
            GC_INS_RequestLetterModel.Assets assetRec = new GC_INS_RequestLetterModel.Assets();
            assetRec.insurancePremiumAmount = astObj.Insurance_Premium_Amount__c;
            assetRec.year = astObj.Year__c;
            assetRec.insuranceDeductible = astObj.Insurance_Deductible__c;
            assetRec.insuranceEquipDesc = astObj.Insurance_Equip_Description__c;
            assetRec.insuredValue = astObj.Insured_Value__c;
            assetRec.logging = astObj.gc_INS_Logging__c == 'Yes' ? true : false;
            assetRec.lossPayeeCity = astObj.Loss_Payee_City__c;
            assetRec.lossPayeeCountry = astObj.Loss_Payee_Country__c;
            assetRec.lossPayeeName = astObj.Loss_Payee_Name__c;
            assetRec.lossPayeeState = astObj.Loss_Payee_State__c;
            assetRec.lossPayeeStreetAddr = astObj.Loss_Payee_Street_Address__c;
            assetRec.lossPayeeZip = astObj.Loss_Payee_Zip__c;
            assetRec.make = astObj.Make__c;
            assetRec.model = astObj.Model__c;
            assetRec.outstandingLoan = astObj.gc_INS_Outstanding_Loan__c == 'Yes'? true: false;
            assetRec.serialNumber = astObj.SerialNumber__c;
            assetRec.stateLocation = astObj.State_Location__c;
            assetRec.equipmentExperienceYears=astObj.Equipment_Experience_Years__c;
            assetRec.antiTheftDevices=astObj.gc_INS_AntiTheft_Devices__c;
            assetRec.theftPreventionDescription=astObj.Theft_Prevention_Description__c;
            assetRec.automaticFireSuppressionDevice=(astObj.Automatic_Fire_Suppression_Devices__c || astObj.Extinguishers__c) ? true : false;
            assetRec.extinguisher=astObj.Extinguishers__c;
            assetRec.noFireSuppressionDevice=astObj.No_Fire_Suppression_Devices__c;
            assetRec.fireLossPrevention=astObj.Fire_Loss_Prevention__c;
            assetRec.nonconstructionOperations=astObj.Nonconstruction_Operations__c;
            assetRec.dealerMaintenanceCSAs=astObj.gc_INS_Dealer_Maintenance_CSAs__c;
            assetRec.maintainedBy=astObj.Maintained_By__c;
            assetRec.otherMaintainedBy=astObj.Other_Maintained_By__c;
            assetRec.operatorTraining=astObj.gc_INS_Operator_Training__c;
            lstAssetRec.add(assetRec);
        }
        
        for (Loss__c lossObj : lstLossObj) {
            GC_INS_RequestLetterModel.LossHistory lossRec = new GC_INS_RequestLetterModel.LossHistory();
            lossRec.dateofLoss = String.valueOf(lossObj.GC_INS_Date_of_Loss__c);
            lossRec.amountofLoss = lossObj.GC_INS_Amount_of_Loss__c;
            lossRec.equipmentInvolved = lossObj.GC_INS_Equipment_Involved__c;
            lossRec.causeofLoss = lossObj.GC_INS_Cause_of_Loss__c;
            lossRec.futureLossPrevention = lossObj.GC_INS_Future_Loss_Prevention__c;
            lossRec.informationonlosses = lossObj.GC_INS_Information_on_losses__c;
            lstLossRec.add(lossRec);
        }
        
        requestRec.amountofLosses = requestObj.Amount_of_Losses__c;
        requestRec.annualRentalCost = requestObj.Annual_Rental_Cost__c;
        requestRec.antiTheftDevices = requestObj.gc_INS_AntiTheft_Devices__c =='Yes'? true: false;
        requestRec.backhoes = requestObj.Backhoes__c;
        requestRec.borrowedEquipCoverage = requestObj.gc_INS_Borrowed_Equipment_Coverage__c =='Yes'? true: false;
        requestRec.compactConstruction = requestObj.Compact_Construction__c;
        requestRec.currentCICPolicy = requestObj.gc_INS_Current_CIC_Policy__c =='Yes'? true: false;
        system.debug(requestObj.Account__c+''+requestObj.Dealer_Name__c);
        if(requestObj.Account__c !=null)
        {
            String name = [select name from account where id =:requestObj.Account__c limit 1].name;
            requestRec.policyHolderName = name;
        }
        requestRec.dealerName = requestObj.DealerName__c;
        requestRec.dealerMaintenanceCSA = requestObj.gc_INS_Dealer_Maintenance_CSAs__c == 'Yes' ? true: false;
        requestRec.demo = requestObj.Demo__c;
        requestRec.equipmentExperienceYears = requestObj.Equipment_Experience_Years__c;
        requestRec.excavators = requestObj.Excavators__c;
        requestRec.forestry = requestObj.Forestry__c; //mapping forestry
        requestRec.fireLossPrevention = requestObj.Fire_Loss_Prevention__c;
        requestRec.futureLossPrevention = requestObj.Future_Loss_Prevention__c;
        requestRec.jobsiteRadius = requestObj.Jobsite_Radius__c;
        requestRec.jobsites = requestObj.Jobsites__c;
        requestRec.loanEquiptoOthers = requestObj.Loan_Equipment_to_Others__c == 'Yes' ? true : false;
        requestRec.logging = requestObj.Logging__c;
        requestRec.machinesRentedAnnually = requestObj.Machines_Rented_Annually__c;
        requestRec.changetoToolsClothCoverage = requestObj.gc_INS_Miscellaneous_Tools_Coverage__c =='Yes'? true: false;
        requestRec.doingBusinessAs=requestObj.Doing_Business_As__c;
        requestRec.mulchProcessing = requestObj.Mulch__c;
        requestRec.extinguisher = requestObj.Extinguishers__c;
        requestRec.automaticFireSupressionDevice = requestObj.Automatic_Fire_Suppression_Devices__c;
        requestRec.noFireSupressionDevice = requestObj.No_Fire_Suppression_Devices__c;
        requestRec.requestName = requestObj.Name;
        requestRec.nonconstructionOperations = requestObj.Nonconstruction_Operations__c;
        requestRec.offRoadtrucks = requestObj.OffRoad_Truck__c;
        requestRec.operationsDesc = requestObj.Operations_Description__c;
        requestRec.operatorTraining = requestObj.gc_INS_Operator_Training__c == 'Yes' ? true:false;
        requestRec.other = requestObj.Other__c;
        requestRec.otherMaintenancedBy = requestObj.Other_Maintained_By__c;
        requestRec.maintainedBy  = requestObj.Maintained_By__c;
        requestRec.otherRentedEquipment = requestObj.Other_Rented_Equipment__c;
        requestRec.pavingEquipment = requestObj.Paving_Equipment__c;
        requestRec.policyNumber = requestObj.Policy_Number__c;
        requestRec.primaryOperations = requestObj.Primary_Operations__c;
        requestRec.rentedAverageValue = requestObj.Rented_Average_Value__c;
        requestRec.rentedHighestValue = requestObj.Rented_Highest_Value__c;
        requestRec.desiredLimitValue = requestObj.Desired_Limit__c;
        requestRec.deductibleValue = requestObj.Deductible__c;
        requestRec.perOccurenceLimitValue = requestObj.Per_Occurence_Limit__c;
        requestRec.perEmployeeLimitValue = requestObj.Per_Employee_Limit__c;
        requestRec.perDeductLimitValue = requestObj.Employee_Tools_Deductible__c;
        requestRec.requestedTerm = requestObj.Requested_Term__c;
        requestRec.safetyDirectorForeman = requestObj.gc_INS_Safety_Director_Foreman__c == 'Yes' ? true : false;
        requestRec.sustainedDamage = requestObj.gc_INS_Sustained_Damage__c == 'Yes' ? true : false;
        requestRec.smalltoolsgenerators = requestObj.Small_toolsgenerators__c;
        requestRec.theftPreventionDesc = requestObj.Theft_Prevention_Description__c;
        requestRec.toolsDeductibleRequested = requestObj.Tools_Deductible_Requested__c;
        requestRec.toolsLimitDeductible = requestObj.Tools_LimitDeductible__c;
        requestRec.trackTypeTractors = requestObj.TrackType_Tractors__c;
        requestRec.yearofRecentloss = requestObj.Year_of_Recent_loss__c;
        requestRec.businessStartYear = requestObj.Business_Start_Year__c;
        requestRec.suppressionDeviceType = requestObj.Suppression_Device_Type__c;
        requestRec.noneListed = requestObj.Not_Applicable__c;
        requestRec.businessType = requestObj.Business_Type__c;
        requestRec.SubmittedBy = requestObj.Submitted_By__c;
        requestRec.signature = requestObj.Signature__c;
        
        requestRec.borrowedEquipmentDeductable= requestObj.Deductible__c;
        requestRec.borrowedEquipmentPremium= requestObj.Borrowed_Equip_Premium__c;
        requestRec.borrowedEquipmentDesiredLimit= requestObj.Desired_Limit__c;
        requestRec.employeeToolsDeductible= requestObj.Employee_Tools_Deductible__c;
        requestRec.perOccurrenceToolsLimit= requestObj.Per_Occurence_Limit__c;
        requestRec.employeeToolsPremium= requestObj.Employee_Tools_Premium__c;
        requestRec.perEmployeeToolsLimit= requestObj.Per_Employee_Limit__c;
        requestRec.insurancePremiumTotal= requestObj.Insurance_Premium__c;
        requestRec.insurancePremiumAmountTotalAssets= requestObj.Insurance_Premium_Amount_Total_Assets__c;
        requestRec.insuredValueTotalAssets= requestObj.Insured_Value_Total_Assets__c;
        
        if(requestObj.Signed_Date__c !=null ){
            DateTime dt = requestObj.Signed_Date__c;
            String dateStr = dt.format('dd-MMM-yyyy');
            requestRec.signedDate = dateStr;
        }
        requestRec.termscondition = '';
        requestRec.acknowledgement = requestObj.Acknowledgement__c;
        if (requestObj.Acknowledgement__c) {
            requestRec.termsCondition = system.Label.GC_INS_TermsCondition;
        }
        if(requestObj.Requested_Term_Effective_Date__c !=null){
            DateTime effDate = requestObj.Requested_Term_Effective_Date__c;
            String effDateStr = effDate.format('dd-MMM-yyyy');
            requestRec.policyEffectiveTermDate = effDateStr;
        }
        if(requestObj.Expiration_Date__c !=null){
            DateTime expDate = requestObj.Expiration_Date__c;
            String expDateStr = expDate.format('dd-MMM-yyyy');
            requestRec.policyExpirationDate = expDateStr;
        }
        requestRec.siteForeman = requestObj.Site_Foreman__c;
        reqLetter.letter = ltrRec;
        reqLetter.assets = lstAssetRec;
        reqLetter.losses = lstLossRec;
        accountClass.request = requestRec;
        reqLetter.routing = routingRec;
        accountClass.arAddress = arAddr;
        accountClass.shipAddress = shAddr;
        reqLetter.account = accountClass;
        system.debug('##reqLetter####'+reqLetter);
        return reqLetter;
    }
    
    public static GC_INS_RequestLetterModel.ReqLetterResponse parseResponse(String json) {
        system.debug('##parseResponse####'+json);
        return (GC_INS_RequestLetterModel.ReqLetterResponse) System.JSON.deserialize(json,GC_INS_RequestLetterModel.ReqLetterResponse.class);
    }
    
    // generate unique number for transaction
    private static String generateRandomNumber() {
        String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
        String randomNumber = '';
        for (Integer i = 0; i < 6; i++) {
            Integer index = Math.mod(Math.abs(Crypto.getRandomInteger()),chars.length());
            randomNumber += chars.substring(index, index + 1);
        }
        return randomNumber;
    }
    //US: 68967 -- Method to Delete the prior generated Quote Docs package if the user regenerates the Quote Docs package.
    //Code Begins Here
    public static void deleteExistingAttachment(String reqID, Boolean isFromButton) {
    LetterUtil helper = new LetterUtil();
    helper.performDelete(reqID);     
    }
    //Code Ends Here
    public static string saveAttachment(string doc, String reqID,Boolean isFuture, Boolean isFromButton) {
        system.debug('@#######' + doc);
        //US: 68967 -- Retrieve the Insurance Quote Letter and store it under the Files related list on the Direct CE Insurance Request page layout.
        //Code Begins Here
        String fileName = isFromButton ? 'PDQuotePackage' : 'InsuranceRequest';
        //Ends Here
        String linkToDoc;
        String pdfurl;
        if(isFromButton){
        deleteExistingAttachment(reqID,isFromButton);
        }
        Blob data = EncodingUtil.base64Decode(doc);
        ContentVersion conVer = new ContentVersion();
        conVer.ContentLocation = 'S'; // S specify this document is in SF, use E for external files
        conVer.PathOnClient = fileName + '.pdf'; // The files name, extension is very important here which will help the file in preview.
        conVer.Title = fileName;
        conVer.VersionData = EncodingUtil.base64Decode(doc); // converting your binary string to Blog
        if(isFuture)
        {
            String UserId =UserInfo.getUserId();
            //Fetch Network ID 
            NetworkMember membership = [SELECT NetworkID, MemberID FROM NetworkMember WHERE memberID = : UserId WITH USER_MODE limit 1];
            conVer.NetworkId = membership.NetworkID;
            /*String netId = network.getNetworkId();
            conVer.NetworkId = netId;*/
            conVer.IsMajorVersion = true;
        }
        Database.Insert(conVer, AccessLevel.USER_MODE);
        Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =: conVer.Id].ContentDocumentId;
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = conDoc;
        cdl.LinkedEntityId = reqID;
        Database.Insert(cdl, AccessLevel.USER_MODE);
        ContentDistribution cd = new ContentDistribution();
        cd.name = conVer.PathOnClient;
        cd.ContentVersionId = conVer.Id;
        cd.PreferencesAllowOriginalDownload = true;
        cd.PreferencesAllowPDFDownload = true;
        cd.PreferencesAllowViewInBrowser = true;
        cd.PreferencesNotifyOnVisit = false;
        Database.Insert(cd, AccessLevel.SYSTEM_MODE); //DML on ContentDistribution should be in SYSTEM Mode To fix "INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY, insufficient access rights on cross-reference id"
        return cd.ContentVersionId;
    }
    
    private without sharing class LetterUtil
    {
        private LetterUtil(){}
        private Contact getContact(Id contactid)
        {
            Contact con =[SELECT Email,FirstName,LastName,Phone from Contact where id=:contactid WITH SYSTEM_MODE limit 1];
            return con;
        }
        public void performDelete(String reqID){
        try{
            Set<Id> myIds = new Set<Id>();
        
        for(contentDocumentLink cd1 :  [select id,ContentDocumentId  from contentDocumentLink where LinkedEntityId = : reqID WITH USER_MODE]){
            myIds.add(cd1.ContentDocumentId);
        }
        if(!myIds.isEmpty()){
            String titlePattern = '%PDQuotePackage%';
            List<ContentDocument> docsToDelete = [select id from ContentDocument where Id IN :myIds AND Title Like :titlePattern WITH USER_MODE];
            if(!docsToDelete.isEmpty()){
                Database.Delete(docsToDelete, AccessLevel.SYSTEM_MODE); //DML on ContentDistribution should be in SYSTEM Mode To fix "INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY, insufficient access rights on cross-reference id"
            }
        }
        }
        catch(Exception ex){
            System.debug('Delete Failed:' + ex.getmessage());
        }
        }
    }
    
    
}