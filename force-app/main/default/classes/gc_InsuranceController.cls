/**
* @description       : This class is handle insurance functionality 
* @author            : 
* @group             : 
* @last modified on  : 03-19-2024
* @last modified by  : 
**/
public with sharing class gc_InsuranceController  {
    //Make the assigment a future method to force the process to run after validation rule. US: 42366 (method is also called after bridger callout in the component)
    @AuraEnabled
    @Future
    public static void AssignRequestToQueue(Id requestId) {
        try{
            gc_InsuranceController.QueueAssignment obj = new gc_InsuranceController.QueueAssignment();
            obj.assignToQueue(requestId);
        } catch (Exception ex) {
            System.debug('ex LineNUmber '+ex.getLineNumber());
            System.debug('ex getMessage '+ex.getMessage());
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    @AuraEnabled
    public static GC_INS_RequestModels.INSRequest saveRequest(GC_INS_RequestModels.INSRequest requestData) {
        try{
            GC_INS_CreateProspects.InsUserInfo currUser = GC_INS_CreateProspects.getUserInfo();
            Boolean isCustomer = currUser.isCustomer;
            GC_INS_Utility.SecureSave ssv = new GC_INS_Utility.SecureSave();
            // Map<String, Object> addressMap = (Map<String, Object>)JSON.deserializeUntyped(addressDetails);
            GC_INS_Utility.validateIds validIds = new GC_INS_Utility.validateIds(requestData.id, requestData.requestDetail.dealerId, requestData.requestDetail.accountInfo.accountId, requestData.requestDetail.contactDetails.contactId);
            
            
            Request__c updateRequest = new Request__c();
            Account updateAccount = new Account();
            updateRequest.Id = validIds.reqId;
            updateRequest.RecordTypeId = GC_INS_Utility.insReqRecTypeId;
            updateRequest.Dealer_Name__c = validIds.dealerId;
            updateRequest.Primary_Operations__c = requestData.requestDetail.primaryOperations;
            updateRequest.Operations_Description__c = requestData.requestDetail.industryDescription;
            updateRequest.Business_Start_Year__c = String.valueOf(requestData.requestDetail.businessStartYr);
            updateRequest.Business_Type__c = requestData.requestDetail.accountInfo.policyholderType;
            updateRequest.Account__c = validIds.accId;
            updateRequest.Submitted_By__c = requestData.requestDetail.requestSubmittedBy;  // Handle the request from customer, dealer, internal        
            updateRequest.Jobsites__c = requestData.requestDetail.jobSites;
            updateRequest.Jobsite_Radius__c = requestData.requestDetail.jobSiteRadius;
            updateRequest.Demo__c = requestData.requestDetail.demo;
            updateRequest.Mulch__c = requestData.requestDetail.mulch;
            updateRequest.Logging__c = requestData.requestDetail.forestry;
            updateRequest.Not_Applicable__c = requestData.requestDetail.noneListed;
            //US 73279 
            if (requestData.requestDetail.lossHistoryDetails != null) {
                Map<String, Object> resultMap = (Map<String, Object>) JSON.deserializeUntyped(requestData.requestDetail.lossHistoryDetails);
                updateRequest.gc_INS_Sustained_Damage__c = (resultMap != null && resultMap.get('hasLoss') != null && (Boolean) resultMap.get('hasLoss')) ? 'Yes' : 'No';
            }
            updateRequest.gc_INS_Safety_Director_Foreman__c = requestData.requestDetail.safetyDirectorForeman;
            updateRequest.Loan_Equipment_to_Others__c = requestData.requestDetail.lendequipment;
            updateRequest.gc_INS_Safety_Director_Foreman__c = requestData.requestDetail.safetyDirectorForeman;
            updateRequest.Site_Foreman__c = requestData.requestDetail.siteForeman;
            updateRequest.Request_Status__c = requestData.isSubmitRequest ? ConstantsHandler.PENDING_UNDERWRITING : ConstantsHandler.REQUEST_PROGRESS;
            updateRequest.Contact_Name__c = validIds.contactId;
            
            if (currUser.isDealer && requestData.requestDetail.dealerId == null && currUser.currUserInfo.AccountId != null) {
                updateRequest.Dealer_Name__c = currUser.currUserInfo.AccountId;
            }
            if (isCustomer) {
                gc_InsuranceController.CustomerSave cusv = new gc_InsuranceController.CustomerSave();
                Id requestId =  cusv.saveRequest(updateAccount, updateRequest);
                GC_INS_LossHistoryController.createLossHistory(requestData.requestDetail, validIds.accId, requestId );
                return getRequestDetails(requestId);
            } else {
                List<SObject> objsToUpdate = new List<SObject>();
                objsToUpdate.add(updateRequest);
                
                try {
                    List<Database.UpsertResult> results = ssv.doUpsert(objsToUpdate);
                    Id requestId =  results[0].getId();
                    GC_INS_LossHistoryController.createLossHistory(requestData.requestDetail, validIds.accId, requestId );
                    return getRequestDetails(requestId);
                } catch (Exception e) {
                    System.debug('getMessage--- ' + e.getMessage());
                    System.debug('getLineNumber--- ' + e.getLineNumber());
                    throw new AuraHandledException(e.getMessage());
                }
            }
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    @AuraEnabled
    public static void saveAdditionalCoverageRequest(String requestData) {
    
        GC_INS_RequestModels.InsuranceDetails req = new GC_INS_RequestModels.InsuranceDetails();
        req = (GC_INS_RequestModels.InsuranceDetails) JSON.deserializeStrict(requestData,GC_INS_RequestModels.InsuranceDetails.class);
        try {
            GC_INS_Utility.validateIds validIds = new GC_INS_Utility.validateIds(req.id, null, null, null);
            
            Request__c updateRequest = new Request__c();
            updateRequest.Id = validIds.reqId;
            updateRequest.Machines_Rented_Annually__c = req.machRentAnnually;
            updateRequest.Deductible__c = req.rentedDeductible1;
            
            Boolean smlTools = false;
            Boolean compact = false;
            Boolean backhoe = false;
            Boolean excavate = false;
            Boolean bforestry = false;
            Boolean tracks = false;
            Boolean offRoad = false;
            Boolean paving = false;
            Boolean other = false;
            
            if (req.rentedEquipTypes != null) {
                for (String equipType : req.rentedEquipTypes) {
                    if (equipType == 'small tools') {
                        smlTools = true;
                    } else if (equipType == 'compact') {
                        compact = true;
                    } else if (equipType == 'backhoes') {
                        backhoe = true;
                    } else if (equipType == 'excavators') {
                        excavate = true;
                    } else if (equipType == 'bforestry') {
                        bforestry = true;
                    }else if (equipType == 'track type') {
                        tracks = true;
                    } else if (equipType == 'off road') {
                        offRoad = true;
                    } else if (equipType == 'paving') {
                        paving = true;
                    } else if (equipType == 'other') {
                        other = true;
                        updateRequest.Other_Rented_Equipment__c = req.otherRentedEquip;
                    }
                }
            }
             // added Mapping for Employee Tools Deductible field on Request Object
            //updateRequest.Employee_Tools_Deductible__c = Decimal.valueof(req.rentedDeductiblelimit);
            updateRequest.Small_toolsgenerators__c = smlTools;
            updateRequest.gc_INS_Borrowed_Equipment_Coverage__c = req.borrowedEquipmentCoverage;
            
            updateRequest.Compact_Construction__c = compact;
            updateRequest.Backhoes__c = backhoe;
            updateRequest.Excavators__c = excavate;
            updateRequest.Forestry__c = bforestry;
            updateRequest.TrackType_Tractors__c = tracks;
            updateRequest.OffRoad_Truck__c = offRoad;
            updateRequest.Paving_Equipment__c = paving;
            updateRequest.Other__c = other;
            if (!updateRequest.Other__c) {
                updateRequest.Other_Rented_Equipment__c = '';
            }
            updateRequest.Rented_Average_Value__c = req.rentedAvgVal != null
                ? Decimal.valueOf(req.rentedAvgVal)
                : null;
            updateRequest.Rented_Highest_Value__c = req.rentedHighVal != null
                ? Decimal.valueOf(req.rentedHighVal)
                : null;
            updateRequest.Desired_Limit__c = req.rentedDesiredVal != null
                ? Decimal.valueOf(req.rentedDesiredVal)
                : null;
            updateRequest.Per_Occurence_Limit__c = req.rentedPerOccurence != null
                ? Decimal.valueOf(req.rentedPerOccurence)
                : null;
            updateRequest.Per_Employee_Limit__c = req.rentedPerEmployee != null
                ? Decimal.valueOf(req.rentedPerEmployee)
                : null;
            /*updateRequest.Deductible2__c = req.rentedDeductiblelimit != null
                ? Decimal.valueOf(req.rentedDeductiblelimit)
                : null;*/
            //Added Mapping for Employee Tools Deductible on Request Object
            updateRequest.Employee_Tools_Deductible__c = req.rentedDeductiblelimit != null
                ? Decimal.valueOf(req.rentedDeductiblelimit)
                : null;
            updateRequest.Annual_Rental_Cost__c = req.annualRentCost != null
                ? Decimal.valueOf(req.annualRentCost)
                : null;
            updateRequest.gc_INS_Miscellaneous_Tools_Coverage__c = req.miscToolsCoverage;
            updateRequest.Tools_Deductible_Requested__c = req.requestedDeduct;
            
            if (req.toolsLimitDeduct == '10-1-5') {
                updateRequest.Tools_LimitDeductible__c = '$10,000 Maximum'; //
                updateRequest.Tools_Deductible_Requested__c = '';
            } else if (req.toolsLimitDeduct == '20-2-1') {
                updateRequest.Tools_LimitDeductible__c = '$20,000 Maximum';
                updateRequest.Tools_Deductible_Requested__c = '';
            } else if (req.toolsLimitDeduct == 'greater') {
                updateRequest.Tools_LimitDeductible__c = 'Other';
            }
            
            if (updateRequest.gc_INS_Borrowed_Equipment_Coverage__c == 'No') {
                updateRequest.Annual_Rental_Cost__c = null;
                updateRequest.Rented_Average_Value__c = null;
                updateRequest.Rented_Highest_Value__c = null;
                updateRequest.Machines_Rented_Annually__c = '';
            }
            updateRequest.Requested_Term_Effective_Date__c = req.requestedPolicyDate;
            GC_INS_Utility.SecureSave ssv = new GC_INS_Utility.SecureSave(System.AccessLevel.USER_MODE);
            try{
                ssv.doUpdate(updateRequest);
            } catch(Exception e1){
                throw new AuraHandledException(e1.getMessage());
            }
            //update updateRequest;
        } catch (Exception e) {
            System.debug('getMessage ' + e.getMessage());
            System.debug('getLineNumber ' + e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void saveApplicationNotice(String appNotice) {
        try {
            GC_INS_RequestModels.RequestWrapper requestDetails = new GC_INS_RequestModels.RequestWrapper();
            requestDetails = (GC_INS_RequestModels.RequestWrapper) JSON.deserialize(
                appNotice,
                GC_INS_RequestModels.RequestWrapper.class
            );
            GC_INS_Utility.validateIds validIds = new GC_INS_Utility.validateIds(requestDetails.id, null, null, null);
            Request__c request = new Request__c();
            request.Id = validIds.reqId;
            request.Signature__c = requestDetails.sign != null
                ? requestDetails.sign
                : null;
            request.Signed_Date__c = requestDetails.signedDate != null
                ? Date.valueOf(requestDetails.signedDate)
                : null;
            request.Acknowledgement__c = requestDetails.acknowledge != null
                ? Boolean.valueOf(requestDetails.acknowledge)
                : null;
            GC_INS_Utility.SecureSave ssv = new GC_INS_Utility.SecureSave(AccessLevel.USER_MODE);
            try{
                ssv.doUpdate(request);    
            } catch(Exception e1){
                throw new AuraHandledException(e1.getMessage());
            }
        } catch (Exception e) {
            System.debug('e.getMessage() ' + e.getMessage());
            System.debug('e.getLineNumber() ' + e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    /**
* This method is to get the ContentDocumentLink id for the insurance request id parameter
*/
    @AuraEnabled
    public static Id getRequestLetter(Id reqId) {
        try{
            GC_INS_Utility.validateIds validIds = new GC_INS_Utility.validateIds(reqId, null, null, null);
            List<ContentDocumentLink> cdl = [
                SELECT Id,ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =:validIds.reqId 
                WITH USER_MODE LIMIT 1 
            ];
            if(cdl.size()>0)
            {
                List<ContentDocument> docsToDisp = [select id from ContentDocument where Id =: cdl[0].ContentDocumentId AND Title ='InsuranceRequest' WITH USER_MODE];
                if(!docsToDisp.isEmpty()){
                    return cdl[0].ContentDocumentId;
                }
        	}
            else
            {
                return GC_INS_RequestLetterController.getRequestPDFGenerateId(reqId); //generate PDF if PDF not available. 
            }
        } catch(Exception e){
            System.debug('e.getMessage() ' + e.getMessage());
            System.debug('e.getLineNumber() ' + e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
        return null;
    }
    
    @AuraEnabled(cacheable=false)
    public static GC_INS_RequestModels.RequestHistoryWrapper getRecentRequest(Datetime dt) {
        GC_INS_RequestModels.RequestHistoryWrapper reqhis = new GC_INS_RequestModels.RequestHistoryWrapper();
        List<request__c> req = new List<request__c>();
        try {
            if(GC_Utility.isInternalPortalUser()){
                req = [
                    SELECT id, Name, Account__r.Name, CreatedDate, Request_Status__c
                    FROM request__c
                    WITH USER_MODE 
                    ORDER BY CreatedDate DESC
                    LIMIT 1
                ];
            } else {
                req = [
                    SELECT id, Name, Account__r.Name, CreatedDate, Request_Status__c
                    FROM request__c
                    WHERE CreatedById = :Userinfo.getUserId()  WITH USER_MODE 
                    ORDER BY CreatedDate DESC
                    LIMIT 1
                ];
            }
            
            if (req.size() == 1) {
                reqhis.Id = req[0].Id;
                reqhis.name = req[0].name;
                reqhis.policyHolderName = req[0].Account__r.Name;
                Datetime d = req[0].CreatedDate;
                String dt1 = DateTime.newInstance(d.year(), d.month(), d.day()).format('dd-MMM-YYYY');
                reqhis.createdDate = dt1.toUppercase();
                if (! GC_INS_Utility.isFeatureActive('Direct_CE_Phase2_Active') && req[0].Request_Status__c != ConstantsHandler.REQUEST_PROGRESS){
                    reqhis.requestStatus = ConstantsHandler.REQUEST_RECEIVED;
                } else {
                    reqhis.requestStatus = req[0].Request_Status__c;
                }
                return reqhis;
            }
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
        return null;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<GC_INS_RequestModels.RequestHistoryWrapper> getRequestHistory(Datetime dt1) {
        List<Request__c> req = new List<Request__c>();
        List<GC_INS_RequestModels.RequestHistoryWrapper> reqHist = new List<GC_INS_RequestModels.RequestHistoryWrapper>();
        Map<String, Decimal> reqAstAmt = new Map<String, Decimal>();
        Set<Id> reqID = new Set<Id>();
        try {
            if(GC_Utility.isInternalPortalUser()){
                Id requestId  = [SELECT id FROM request__c WITH USER_MODE ORDER BY CreatedDate DESC LIMIT 1]?.Id; // get latest request id & skip that request in history query 
                req = [SELECT Id, Name, CreatedDate, Account__r.Name, Request_Status__c
                       FROM request__c where Id != :String.escapeSingleQuotes(requestId) WITH USER_MODE  ORDER BY CreatedDate DESC LIMIT 10000];
            }else{
                req = [
                    SELECT Id, Name, CreatedDate, Account__r.Name, Request_Status__c
                    FROM request__c 
                    WHERE CreatedById = :Userinfo.getUserId()  WITH USER_MODE 
                    ORDER BY CreatedDate DESC
                    LIMIT 10000
                    OFFSET 1
                ];
            }
            for (Request__c r : req) {
                reqID.add(r.Id);
            }
            List<AggregateResult> aggrList = [
                SELECT Request_Name__c, sum(Insured_Value__c) amt
                FROM Asset__c
                WHERE Request_Name__c IN :reqID  WITH USER_MODE 
                GROUP BY Request_Name__c
            ];
            if (aggrList != null && aggrList.size() > 0) {
                for (AggregateResult aggr : aggrList) {
                    String rID = (String) aggr.get('Request_Name__c');
                    Decimal insamount = (decimal) aggr.get('amt');
                    reqAstAmt.put(rID, insamount);
                }
            }
            for (Request__c r : req) {
                GC_INS_RequestModels.RequestHistoryWrapper reqhis = new GC_INS_RequestModels.RequestHistoryWrapper();
                reqhis.Id = r.Id;
                reqhis.name = r.name;
                reqhis.policyHolderName = r.Account__r.Name;
                Datetime d = r.CreatedDate;
                String dt = DateTime.newInstance(d.year(), d.month(), d.day())
                    .format('dd-MMM-YYYY');
                reqhis.createdDate = dt.toUppercase();
                if (reqAstAmt.get(r.Id) != null)
                    reqhis.astAmt = reqAstAmt.get(r.Id);
                else
                    reqhis.astAmt = 0;
                if (! GC_INS_Utility.isFeatureActive('Direct_CE_Phase2_Active') && r.Request_Status__c != ConstantsHandler.REQUEST_PROGRESS){
                    reqhis.requestStatus = ConstantsHandler.REQUEST_RECEIVED;
                } else {
                    reqhis.requestStatus = r.Request_Status__c;
                }
                reqHist.add(reqhis);
            }
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
        return reqHist;
    }
    
    // Get Entire Request Data
    @AuraEnabled
    public static GC_INS_RequestModels.INSRequest getRequestDetails(Id requestId) {
        Id UserId = UserInfo.getUserId();
        GC_INS_RequestModels.INSRequest insReq = new GC_INS_RequestModels.INSRequest();
        GC_INS_RequestModels.INSRequestDetail insReqDtls = new GC_INS_RequestModels.INSRequestDetail();
        GC_INS_RequestModels.INSPolicyDetails policyDetail = new GC_INS_RequestModels.INSPolicyDetails();
        List<Map<String, GC_INS_RequestModels.INSEquipment>> insEquip = new List<Map<String, GC_INS_RequestModels.INSEquipment>>();
        GC_INS_RequestModels.INSAdditionalCoverage addCoverage = new GC_INS_RequestModels.INSAdditionalCoverage();
        gc_InsuranceController.searchUtility su = new gc_InsuranceController.searchUtility();
        
        try {
            GC_INS_Utility.validateIds validIds = new GC_INS_Utility.validateIds(requestId, null, null, null);
            insReq.Id = validIds.reqId;
            Request__c request = [
                SELECT Id, Contact_Name__c, Requested_Term__c, Policy_Number__c, gc_INS_Current_CIC_Policy__c, Machines_Rented_Annually__c,
                Small_toolsgenerators__c, Compact_Construction__c, Backhoes__c, Forestry__c, Excavators__c, TrackType_Tractors__c, Signature__c, 
                OffRoad_Truck__c, Paving_Equipment__c, Request_Status__c, Other__c, Other_Rented_Equipment__c, Submitted_By__c, Acknowledgement__c,
                Rented_Average_Value__c, Rented_Highest_Value__c, Signed_Date__c, Annual_Rental_Cost__c, gc_INS_Miscellaneous_Tools_Coverage__c,
                Tools_LimitDeductible__c, Tools_Deductible_Requested__c, Employee_Tools_Deductible__c, Year_of_Recent_loss__c, Amount_of_Losses__c, Future_Loss_Prevention__c,
                Primary_Operations__c, Operations_Description__c, Yrs_in_Business__c, Business_Start_Year__c, Account__c, Dealer_Name__c,
                Jobsites__c, Jobsite_Radius__c, Demo__c, Mulch__c, Logging__c, Not_Applicable__c, gc_INS_Sustained_Damage__c,    
                gc_INS_Safety_Director_Foreman__c, Site_Foreman__c, Desired_Limit__c, Per_Occurence_Limit__c, Per_Employee_Limit__c,
                Deductible2__c, Deductible__c, gc_INS_Borrowed_Equipment_Coverage__c, Business_Type__c, Doing_Business_As__c,
                Loan_Equipment_to_Others__c, Requested_Term_Effective_Date__c, Partial_Data_Saved__c
                FROM Request__c
                WHERE Id = :validIds.reqId
                WITH USER_MODE
            ];
            
            Account acc = [
                SELECT Id, Name, Business_Type__c, Cust_DBA__c, Account_Ship_To_Address1__c,
                Account_Ship_To_City__c, Account_Ship_To_State_Province__c, Account_Ship_To_Zip_Postal_Code__c,
                Account_Ship_To_Country__c, Account_AR_Address__c, Account_AR_City__c, Account_AR_State__c,
                Account_AR_Zip__c, Account_AR_Country__c,
                (SELECT Id, FirstName, LastName, Phone, Email FROM Contacts)
                FROM Account
                WHERE Id = :request.Account__c
                WITH USER_MODE
                LIMIT 1
            ];
            
            GC_INS_RequestModels.INSLossHistoryDetails lossHistoryDetails = GC_INS_LossHistoryController.getLossHistoryDetails(validIds.reqId);
            
            insReqDtls.lossHistoryDetails = JSON.serialize(lossHistoryDetails);
            
            GC_INS_RequestModels.INSRequestAccount insAcc = new GC_INS_RequestModels.INSRequestAccount();
            insAcc.accountId = acc.Id;
            insAcc.accountName = acc.Name;
            insAcc.policyholderType = request.Business_Type__c;
            insAcc.doingBusAs = request.Doing_Business_As__c;
            GC_INS_RequestModels.INSRequestAddress insShipAddr = new GC_INS_RequestModels.INSRequestAddress();
            insShipAddr.street = acc.Account_Ship_To_Address1__c;
            insShipAddr.city = acc.Account_Ship_To_City__c;
            insShipAddr.state = acc.Account_Ship_To_State_Province__c;
            insShipAddr.postalCode = acc.Account_Ship_To_Zip_Postal_Code__c;
            insShipAddr.country = acc.Account_Ship_To_Country__c;
            insAcc.shipToAddress = insShipAddr;
            GC_INS_RequestModels.INSRequestAddress insbillAddr = new GC_INS_RequestModels.INSRequestAddress();
            insbillAddr.street = acc.Account_AR_Address__c;
            insbillAddr.city = acc.Account_AR_City__c;
            insbillAddr.state = acc.Account_AR_State__c;
            insbillAddr.postalCode = acc.Account_AR_Zip__c;
            insbillAddr.country = acc.Account_AR_Country__c;
            insAcc.billingAddress = insbillAddr;
            insReqDtls.accountInfo = insAcc;
            
            // grab the contact related to the request object
            Contact reqCont = su.getContact(request.Contact_Name__c, acc.Id);
            GC_INS_RequestModels.INSRequestContact inscust = new GC_INS_RequestModels.INSRequestContact();
            inscust.contactId = reqCont.Id;
            inscust.email = reqCont.Email;
            inscust.firstName = reqCont.FirstName;
            inscust.lastName = reqCont.LastName;
            inscust.phone = reqCont.Phone;
            insReqDtls.contactDetails = inscust;
            
            insReq.customerRequest = request.Submitted_By__c == 'Customer' ? true : false;
            Account reqDealer = new Account();
            if(request.Dealer_Name__c != null){
                reqDealer = su.getDealer(request.Dealer_Name__c);
            }
            insReqDtls.dealerId = request.Dealer_Name__c;
            insReqDtls.dealerName = reqDealer.Name;
            
            if (request.Request_Status__c == ConstantsHandler.REQUEST_PROGRESS || request.Request_Status__c == '') {
                insReq.isSubmitRequest = false;
            }
            else {
                insReq.isSubmitRequest = true;
            }
            
            insReqDtls.primaryOperations = request.Primary_Operations__c;
            insReqDtls.industryDescription = request.Operations_Description__c;
            insReqDtls.yearsInBusiness = request.Yrs_in_Business__c != null ? Integer.valueOf(request.Yrs_in_Business__c) : null;
            insReqDtls.businessStartYr = request.Business_Start_Year__c;
            insReqDtls.requestSubmittedBy = request.Submitted_By__c;
            insReqDtls.otherRentedEquip = request.Other_Rented_Equipment__c;
            insReqDtls.rentedAvgVal = request.Rented_Average_Value__c;
            insReqDtls.rentedHighVal = request.Rented_Highest_Value__c;
            insReqDtls.rentedDesiredVal = request.Desired_Limit__c;
            insReqDtls.rentedPerOccurence = request.Per_Occurence_Limit__c;
            insReqDtls.rentedPerEmployee = request.Per_Employee_Limit__c;
            insReqDtls.rentedDeductiblelimit = request.Employee_Tools_Deductible__c;
            insReqDtls.annualRentCost = request.Annual_Rental_Cost__c;
            insReqDtls.miscToolsCoverage = request.gc_INS_Miscellaneous_Tools_Coverage__c;
            insReqDtls.toolsLimitDeduct = request.Tools_LimitDeductible__c;
            insReqDtls.requestedDeduct = request.Tools_Deductible_Requested__c;
            insReqDtls.lossYear = request.Year_of_Recent_loss__c;
            insReqDtls.lossAmount = request.Amount_of_Losses__c;
            insReqDtls.lossPrevention = request.Future_Loss_Prevention__c;
            insReqDtls.jobSites = request.Jobsites__c;
            insReqDtls.jobSiteRadius = request.Jobsite_Radius__c;
            insReqDtls.demo = request.Demo__c;
            insReqDtls.mulch = request.Mulch__c;
            insReqDtls.forestry = request.Logging__c;
            insReqDtls.noneListed = request.Not_Applicable__c;
            insReqDtls.sustainedDamage = request.gc_INS_Sustained_Damage__c;
            insReqDtls.lendequipment = request.Loan_Equipment_to_Others__c;
            insReqDtls.safetyDirectorForeman = request.gc_INS_Safety_Director_Foreman__c;
            insReqDtls.siteForeman = request.Site_Foreman__c;
            insReqDtls.borrowedEquipmentCoverage = request.gc_INS_Borrowed_Equipment_Coverage__c;
            insReqDtls.machRentAnnually = request.Machines_Rented_Annually__c;
            insReqDtls.rentedDeductible1 = request.Deductible__c;
            
            // Remove if it not been used
            gc_InsuranceController.AgreementWrapper agreementWrapper = new gc_InsuranceController.AgreementWrapper();
            String agreementBody = agreementWrapper.getAgreementBody();
            insReqDtls.agreementSignature = request.Signature__c;
            insReqDtls.signatureDate = String.valueOf(request.Signed_Date__c);
            insReqDtls.agreementAcceptance = request.Acknowledgement__c;
            insReqDtls.partialDataSaved = request.Partial_Data_Saved__c;
            insReqDtls.agreementBody = String.isNotEmpty(agreementBody) ? agreementBody : '';
            insReq.requestDetail = insReqDtls;
            List<String> equipmentstype = new List<String>();
            addCoverage.borrowedEquipCoverage = request.gc_INS_Borrowed_Equipment_Coverage__c;
            if (request.Small_toolsgenerators__c) {
                equipmentstype.add('small tools');
            }
            if (request.Compact_Construction__c) {
                equipmentstype.add('compact');
            }
            if (request.Backhoes__c) {
                equipmentstype.add('backhoes');
            }
            if (request.Excavators__c) {
                equipmentstype.add('excavators');
            }
            if (request.Forestry__c) {
                equipmentstype.add('bforestry');
            }
            if (request.TrackType_Tractors__c) {
                equipmentstype.add('track type');
            }
            if (request.OffRoad_Truck__c) {
                equipmentstype.add('off road');
            }
            if (request.Paving_Equipment__c) {
                equipmentstype.add('paving');
            }
            if (request.Other__c) {
                equipmentstype.add('Other');
            }
            addCoverage.equipmentTypes = equipmentstype;
            addCoverage.otherEquipDescription = request.Other_Rented_Equipment__c;
            addCoverage.annualRentals = request.Machines_Rented_Annually__c;
            addCoverage.totalCost = request.Annual_Rental_Cost__c;
            addCoverage.averageValue = request.Rented_Average_Value__c;
            addCoverage.highestValue = request.Rented_Highest_Value__c;
            addCoverage.desiredLimit = request.Desired_Limit__c;
            addCoverage.perOccurenceLimit = request.Per_Occurence_Limit__c;
            addCoverage.perEmployeeLimit = request.Per_Employee_Limit__c;
            addCoverage.deductibleLimit = request.Employee_Tools_Deductible__c;
            addCoverage.deductible1 = request.Deductible__c;
            addCoverage.miscToolsCoverage = request.gc_INS_Miscellaneous_Tools_Coverage__c;
            if (request.Tools_LimitDeductible__c == '$10,000 Maximum') {
                addCoverage.limitAndDeductible = '10-1-5';
            } else if (request.Tools_LimitDeductible__c == '$20,000 Maximum') {
                addCoverage.limitAndDeductible = '20-2-1';
            } else if (request.Tools_LimitDeductible__c == 'Other') {
                addCoverage.limitAndDeductible = 'greater';
            }
            addCoverage.maxLimit = request.Tools_Deductible_Requested__c;
            addCoverage.requestedPolicyDate = request.Requested_Term_Effective_Date__c;
            insReq.additionalCoverage = addCoverage;
            policyDetail.hasInsurance = request.gc_INS_Current_CIC_Policy__c;
            policyDetail.policyTerm = request.Requested_Term__c;
            policyDetail.policyNumber = request.Policy_Number__c;
            insReq.policyDetails = policyDetail;
            
            //retrieve equipment data related to the Request
            GC_INS_RequestModels.INSRequest equipReq = GC_INS_EquipmentController.getEquipments(requestId);
            insReq.equipment = equipReq.equipment;
            
            insReq.showOptionalCoverage = GC_INS_Utility.isFeatureActive('GC_INS_OptionalCoverage');
            return insReq;
        } catch (Exception e) {
            System.debug(e.getLineNumber());
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Boolean hasInsuranceEquipmentRequests() {
        Boolean hasRequests = false;
        GC_INS_CreateProspects.InsUserInfo currUser = GC_INS_CreateProspects.getUserInfo();
        try {
            Request__c req = [
                SELECT Id
                FROM Request__c
                WHERE RecordTypeId = :GC_INS_Utility.insReqRecTypeId
                WITH USER_MODE
                LIMIT 1
            ];
            hasRequests = req != null;
        } catch (Exception e) {
            hasRequests = false;
        }
        return hasRequests;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<GC_INS_RequestModels.SelectOption> getBusinessInvolved() {
        List<GC_INS_RequestModels.SelectOption> options = new List<GC_INS_RequestModels.SelectOption>();
        try {
            String demoLabel = Request__c.demo__c.getDescribe().getLabel();
            String mulchLabel = Request__c.Mulch__c.getDescribe().getLabel();
            String loggingLabel = Request__c.Logging__c.getDescribe().getLabel();
            String naLabel = Request__c.Not_Applicable__c.getDescribe().getLabel();
            options.add(new GC_INS_RequestModels.SelectOption(demoLabel.deleteWhitespace(), demoLabel));
            options.add(new GC_INS_RequestModels.SelectOption(mulchLabel.deleteWhitespace(), mulchLabel));
            options.add(
                new GC_INS_RequestModels.SelectOption(loggingLabel.deleteWhitespace(), loggingLabel)
            );
            options.add(new GC_INS_RequestModels.SelectOption(naLabel.deleteWhitespace(), naLabel));
        } catch (Exception ex) {
            throw new AuraHandledException(ex.getMessage());
        }
        return options;
    }
    
    @TestVisible 
    private without sharing class CustomerSave { // using without sharing because Contact is not shared
        @TestVisible 
        private Id saveRequest(Account updateAccount, Request__c updateRequest) {
            System.AccessLevel level = System.AccessLevel.SYSTEM_MODE; //using system mode for the same reason
            //System.AccessLevel level = System.AccessLevel.USER_MODE;
            GC_INS_Utility.SecureSave ssv = new GC_INS_Utility.SecureSave(level);
            List<SObject> objsToUpdate = new List<SObject>();
            // objsToUpdate.add(updateAccount);
            objsToUpdate.add(updateRequest);
            
            try {
                List<Database.UpsertResult> results = ssv.doUpsert(objsToUpdate);
                return results[0].getId();
            } catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }
    }
    
    private without sharing class AgreementWrapper {
        private String getAgreementBody() {
            String agreementBody;
            if(GC_INS_Utility.isFeatureActive('GC_INS_OptionalCoverage')){
                agreementBody = [
                    SELECT Id, Agreement_Body__c,is_active__c
                    FROM Terms_and_Agreement__c
                    WHERE RecordTypeId = :GC_INS_Utility.custAgreementRT
                    AND is_active__c = true
                    WITH SYSTEM_MODE //adding system mode instead of user_mode as its private for external users in sharingmodel.
                    LIMIT 1].Agreement_Body__c;
            } else {
                agreementBody = [
                    SELECT Id, Agreement_Body__c,is_active__c
                    FROM Terms_and_Agreement__c
                    WHERE RecordTypeId = :GC_INS_Utility.custAgreementRT
                    AND is_active__c = false
                    WITH SYSTEM_MODE //adding system mode instead of user_mode as its private for external users in sharingmodel.
                    LIMIT 1].Agreement_Body__c;
            }
            return agreementBody;
        }
    }
    
    private with sharing class QueueAssignment {
        public Boolean assignToQueue(Id requestId) {
            try {
                String underAsstQueue = GC_INS_Utility.getSetting('Setting', 'Underwriter Assistant Queue');
                String underQueue = GC_INS_Utility.getSetting('Setting', 'Underwriter Queue');
                Id underAsstQueueId = [
                    SELECT Id
                    FROM Group
                    WHERE DeveloperName = :String.escapeSingleQuotes(underAsstQueue)
                ].Id;
                Id underwriterQueueId = [
                    SELECT Id
                    FROM Group
                    WHERE DeveloperName = :String.escapeSingleQuotes(underQueue)
                ].Id;
                Request__c request = [
                    SELECT
                    Id,
                    Primary_Operations__c,
                    Demo__c,
                    Mulch__c,
                    Loan_Equipment_to_Others__c,
                    gc_INS_Sustained_Damage__c,
                    gc_INS_Borrowed_Equipment_Coverage__c,
                    gc_INS_Miscellaneous_Tools_Coverage__c,
                    OFAC_Failed__c,
                    OwnerId,
                    logging__c
                    FROM Request__c
                    WHERE Id = :String.escapeSingleQuotes(requestId) WITH USER_MODE
                ];
                
                Boolean ageIsOver15 = false;
                for(Asset__c a : [SELECT Machine_Age__c FROM Asset__c WHERE Request_Name__c = :String.escapeSingleQuotes(requestId) WITH USER_MODE]) {
                    if(ageIsOver15) {
                        break;
                    }
                    ageIsOver15 = a.Machine_Age__c >= 15 ? true : false;
                }
                
                if (
                    (request.Primary_Operations__c == 'Farming (1 Location)' ||
                     request.Primary_Operations__c == '3rd Party Equipment Rental' ||
                     request.Primary_Operations__c ==
                     'Dredging or other Waterborne Operations' ||
                     request.Primary_Operations__c == 'Underground Mining or Tunneling' ||
                     request.Primary_Operations__c == 'Other'
                    ) ||
                    request.Demo__c ||
                    request.Mulch__c ||
                    request.Loan_Equipment_to_Others__c == 'Yes' ||
                    request.gc_INS_Sustained_Damage__c == 'Yes' ||
                    request.gc_INS_Borrowed_Equipment_Coverage__c == 'Yes' ||
                    request.gc_INS_Miscellaneous_Tools_Coverage__c == 'Yes' ||
                    request.Logging__c ||
                    request.OFAC_Failed__c ||
                    ageIsOver15
                ) {
                    request.OwnerId = underwriterQueueId;
                } else {
                    request.OwnerId = underAsstQueueId;
                }
                GC_INS_Utility.SecureSave ssv = new GC_INS_Utility.SecureSave(AccessLevel.USER_MODE);
                try{
                    ssv.doUpdate(request);    
                } catch(Exception e1){
                    throw new AuraHandledException(e1.getMessage());
                }
                return true;
            } catch (Exception e) {
                System.debug('getMessage ' + e.getMessage());
                System.debug('getLineNumber ' + e.getLineNumber());
                throw new AuraHandledException(e.getMessage());
            }
        }
    }
    
    /********************************************************
*   search utility to retrieve dealer accounts and contacts that are not shared with customer users
*/
    private without sharing class searchUtility {
        private Account getDealer(Id dealerId) {
            Account result;
            try {
                result = [
                    SELECT Id, Name FROM Account 
                    WHERE Id = :String.escapeSingleQuotes(dealerId) AND RecordTypeId = :GC_INS_Utility.unisonDealerRecordTypeId 
                    AND SOURCE__c = :GC_INS_Utility.dealerSearchSourceDB
                    WITH SECURITY_ENFORCED LIMIT 1
                ]; 
            } catch(Exception e){
                System.debug(e.getMessage());
            }
            return result;
        }
        
        private Contact getContact(Id contId, Id accId) {
            Contact cont = new Contact();
            try {
                cont = [
                    SELECT Id, FirstName, LastName, Phone, Email, AccountId
                    FROM Contact
                    WHERE Id = :String.escapeSingleQuotes(contId) 
                    AND AccountId = :String.escapeSingleQuotes(accId) AND Account.RecordTypeID = :GC_INS_Utility.insProspectRecTypeId
                    WITH SECURITY_ENFORCED 
                    LIMIT 1
                ];
            } catch(Exception e){
                System.debug(e.getMessage());
            }
            return cont;
        }
    }
}