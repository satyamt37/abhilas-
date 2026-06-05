public with sharing class CVA_RegisterCVAController implements Database.AllowsCallouts{
    
    /*
* handleRegisterCVA()
*     Handle the callout to register.
*     Get a token, make the call, return the response, and queue the update to the record with the new CVA Reg ID if applicable. 
* 
*@param: asstID - The Id of the CVA asset record to register.
*@returns: resultMap - The result of the callout in three parts: Status, Title, and Message so we can show a pretty toast. 
*/
    @AuraEnabled
    public static Map<String, String> handleRegisterCVA(Id asstID){
        Map<String, String> resultMap = new Map<String, String>();
        List<sObject> assts;
        try{
            if(asstID==null){
                throw new CVA_RegisterCVAControllerException('asstID was not provided');
            }
            assts = AccessControllUtil.AccessCheck(asstID);
            if(assts.isEmpty()){
                throw new CVA_RegisterCVAControllerException('please provide a valid asstID');
            }
            return makeCVARegistrationCall(new List<Id>{assts[0].Id});
        } catch(Exception e){
            return mapFailure(e.getMessage());
        }
    }
    
    public static Map<String, String> makeCVARegistrationCall(List<Id> asstIds){
        Map<String, String> resultMap = new Map<String, String>();
        String result;
        String parsedMsg;
        List<Asset__c> assts = new List<Asset__c>();
        List<Asset__c> lstUpdateAsset = new List<Asset__c>();
        Map<Id, GC_Utility.DetailedResponse> responseMap = new Map<Id, GC_Utility.DetailedResponse>();
        try{
            for(Asset__c asst : [
                SELECT Id, Name, CVA_Application__c, CVA_Branch__c, CVA_Component_Group__c, CVA_Customer_Equipment_Name__c, 
                        CVA_Customer_Equipment_Number__c, CVA_Registration_Date__c, CVA_Registration_ID__c, CVA_Serial_Number__c, 
                        CVA_Include_Alert_Mgmt_Advice__c, CVA_Include_Cat_Oil__c, CVA_Include_CMA_Recommendation__c, 
                        CVA_Include_Complete_Mech_Install__c, CVA_Include_Dealer_Labor__c, CVA_Include_Electrical_Install__c, 
                        CVA_Include_Preventative_Maintenance__c, CVA_Include_Repair__c, CVA_Inspection__c, CVA_Inspection_Type__c, 
                        CVA_Oil_Sampling__c, CVA_Is_Global_Customer__c, Contract_Number__r.Dealer_Code__c, Equipment_Classification__c, Product_Group__c,Make__c,
                        Machine_Serial_Number__c,SerialNumber__c, Model__c, Expected_Termination_Date__c, CVA_Connectivity_Device_Formula__c, 
                        Work_Industry__c, ASSETDETAILDESCR__c, Effective_Date__c, Additional_Asset_Description__c, 
                        CVA_CFAS_Contract_Number__c, CVA_Product_Type__c, CVA_Include_Maintenance_Parts__c, CVA_Starting_Hours__c, CVA_Hours__c
                FROM Asset__c 
                WHERE Id IN :asstIds WITH USER_MODE
            ]){
                GC_Utility.DetailedResponse fieldValidation = doFieldValidation(asst);
                if(! fieldValidation.isSuccess){
                    if(System.isBatch() && ! Test.isRunningTest()){
                        lstUpdateAsset.add(updateErrorAsst(asst, fieldValidation.message));
                        continue;
                    } else {
                        throw new CVA_RegisterCVAControllerException(fieldValidation.message);
                    }
                } else {
                    assts.add(asst);
                }
            }
            if(assts.isEmpty()){
                throw new CVA_RegisterCVAControllerException('please provide a valid asstID');
            }
            List<PL_MMT_Setting__mdt> setList = [
                SELECT PL_TelematicAsstURL__c, PL_TelematicAsstContent__c
                FROM PL_MMT_Setting__mdt 
                WHERE DeveloperName = 'Default_CVA_Setting' WITH USER_MODE 
                LIMIT 1
            ];
            if(setList.isEmpty()){
                throw new CVA_RegisterCVAControllerException(Label.CVA_Registration_Failed);
            }
            for(Asset__c asst : assts){
                responseMap.put(asst.Id, issueCreateCall(asst, setList[0]));
            }
            for(Asset__c asst : assts){
                GC_Utility.DetailedResponse resp = responseMap.get(asst.Id);
                parsedMsg = parseRespJSON(resp.message);
                if(resp.isSuccess){
                    lstUpdateAsset.add(updateAsst(asst, parsedMsg));
                    if(! System.isBatch() || Test.isRunningTest()){
                        resultMap = mapSuccess('' + parsedMsg);
                    }
                } else {
                    lstUpdateAsset.add(updateErrorAsst(asst, parsedMsg));
                    if(! System.isBatch() || Test.isRunningTest()){
                        resultMap = mapFailure('' + parsedMsg);
                    }
                }
            }
            if(!lstUpdateAsset.isEmpty()){
                // running update in system mode so we don't have to grant edit access
                List<Database.SaveResult> resultsAsst =  Database.update(lstUpdateAsset, false, System.AccessLevel.SYSTEM_MODE);
                list<Asset__c> erroredAsset = new list<Asset__c>();
                for (Database.SaveResult asstUpdate : resultsAsst) {
                    if (!asstUpdate.isSuccess() || (Test.isRunningTest() && CVA_RegisterCVAControllerTest.testUpdateFail == true)){
                        Asset__c astErr = new Asset__c();
                        astErr.Id = asstUpdate.getId();
                        for (Database.Error err : asstUpdate.getErrors()){
                            System.debug('Error: '+ err.getStatusCode() + '*****' + err.getMessage());
                            astErr.CVA_Register_Message__c = err.getMessage();
                        }
                        erroredAsset.add(astErr);
                    }
                }
                if(!erroredAsset.isEmpty()){
                     Database.update(erroredAsset, false, System.AccessLevel.SYSTEM_MODE);
                }
            }
        } catch(Exception e){
            resultMap = mapFailure(e.getMessage());
        }
        return resultMap;
    }
    
    private static Map<String, String> mapResult(String title, String status, String msg){
        Map<String, String> resultMap = new Map<String, String>();
        resultMap.put('resultTitle', title);
        resultMap.put('resultStatus', status);
        if(string.isNotEmpty(msg)){
            resultMap.put('resultMsg', msg);
        }
        return resultMap;
    }

    private static Map<String, String> mapFailure(String msg){
        return mapResult(Label.CVA_Registration_Failed, 'failure', msg);
    }

    private static Map<String, String> mapSuccess(String msg){
        return mapResult(Label.CVA_Registration_Success, 'success', msg);
    }

    private static Asset__c updateErrorAsst(Asset__c asst, String errorMsg){
        Asset__c asstToUpdate = new Asset__c();
		asstToUpdate.Id = asst.Id;
		asstToUpdate.CVA_Register_Message__c = errorMsg; 
        return asstToUpdate;
    }
    
    private static Asset__c updateAsst(Asset__c asst, String parsedMsg){
        Asset__c asstToUpdate = new Asset__c(
            Id = asst.Id,
            Model__c = asst.Model__c,
            CVA_Registration_ID__c = asst.CVA_Registration_ID__c,
            CVA_Registration_Date__c = asst.CVA_Registration_Date__c
        );
        
        String[] parsedMsgArr = parsedMsg.split('\\n');
        for(String str : parsedMsgArr){
            if(str.contains('CVA ID will be set')){
                String idToUpdate = str.mid(str.lastIndexOf(' '), str.length());
                asstToUpdate.CVA_Registration_ID__c = idToUpdate;
                asstToUpdate.CVA_Registration_Date__c = Date.TODAY();
            }
            if(str.contains('(Model has been updated')){
                String modelToUpdate = str.replace('(Model has been updated to ', '');
                modelToUpdate = modelToUpdate.replace('.)', '');
                asstToUpdate.model__c = modelToUpdate;
            }
        }
        return asstToUpdate;
        // Database.update(asstToUpdate, AccessLevel.SYSTEM_MODE); // updating in system mode as assets are read-only for most users
    }
    
    private static String parseRespJSON(String msg){
        String result = '';
        
        try{
            //List<Object> resArr = (List<Object>) JSON.deserialize(msg, cvaRegResponse.class);
            // msg = msg.substring(1, msg.length() -1); //TODO: how to better handle the "array" and strip [] from around the JSON str?
            // System.debug('msg: ' + '\n' + msg);
            
            CvaRegResponseWrapper wrapper =
                (CvaRegResponseWrapper)JSON.deserialize(msg, CvaRegResponseWrapper.class);
            
            result += wrapper.message + '\n';
            result = result.replace('Failed to upsert agreement. ', '');
            
            if(wrapper.messageType != 'Error'){
                result += 'CVA ID will be set to ' + wrapper.agreement.id + '\n'; // this is the new cva's ID
                if(wrapper.agreement.warnings != null && ! wrapper.agreement.warnings.isEmpty()){
                    WarningArrType wrn = wrapper.agreement.warnings[0];
                    List<String> wrnings = new List<String>();
                    if(wrn.id != null){wrnings.addAll(wrn.id);}
                    if(wrn.dealerCode != null){wrnings.addAll(wrn.dealerCode);}
                    if(wrn.equipmentType != null){wrnings.addAll(wrn.equipmentType);}
                    if(wrn.applicationCode != null){wrnings.addAll(wrn.applicationCode);}
                    if(wrn.make != null){wrnings.addAll(wrn.make);}
                    if(wrn.serialNumber != null){wrnings.addAll(wrn.serialNumber);}
                    if(wrn.model != null){wrnings.addAll(wrn.model);}
                    if(wrn.expirationScenarioCode != null){wrnings.addAll(wrn.expirationScenarioCode);}
                    if(wrn.startDate != null){wrnings.addAll(wrn.startDate);}
                    if(wrn.endDate != null){wrnings.addAll(wrn.endDate);}
                    if(wrn.expirationDate != null){wrnings.addAll(wrn.expirationDate);}
                    if(wrn.connectivityDeviceCode != null){wrnings.addAll(wrn.connectivityDeviceCode);}
                    if(wrn.primeProductTypeCode != null){wrnings.addAll(wrn.primeProductTypeCode);}
                    if(wrn.inspectionCode != null){wrnings.addAll(wrn.inspectionCode);}
                    if(wrn.inspectionTypeCode != null){wrnings.addAll(wrn.inspectionTypeCode);}
                    if(wrn.oilSamplingCode != null){wrnings.addAll(wrn.oilSamplingCode);}
                    if(wrn.includeMaintenanceParts != null){wrnings.addAll(wrn.includeMaintenanceParts);}
                    if(wrn.includeDealerLabor != null){wrnings.addAll(wrn.includeDealerLabor);}
                    if(wrn.includeRepairParts != null){wrnings.addAll(wrn.includeRepairParts);}
                    if(wrn.agreementTypeCode != null){wrnings.addAll(wrn.agreementTypeCode);}
                    if(wrn.dealerAgreementNumber != null){wrnings.addAll(wrn.dealerAgreementNumber);}
                    if(wrn.branch != null){wrnings.addAll(wrn.branch);}
                    if(wrn.customerEquipmentName != null){wrnings.addAll(wrn.customerEquipmentName);}
                    if(wrn.customerEquipmentNumber != null){wrnings.addAll(wrn.customerEquipmentNumber);}
                    if(wrn.dealerCustomerNumber != null){wrnings.addAll(wrn.dealerCustomerNumber);}
                    if(wrn.startingSMU != null){wrnings.addAll(wrn.startingSMU);}
                    if(wrn.duration != null){wrnings.addAll(wrn.duration);}
                    if(wrn.includeCatOil != null){wrnings.addAll(wrn.includeCatOil);}
                    if(wrn.includeCMARecommendations != null){wrnings.addAll(wrn.includeCMARecommendations);}
                    if(wrn.includeCustomerAlertManagementAndAdvise != null){wrnings.addAll(wrn.includeCustomerAlertManagementAndAdvise);}
                    if(wrn.isGlobalCustomer != null){wrnings.addAll(wrn.isGlobalCustomer);}
                    if(wrn.includeCompleteMechanicalInstallationMaintenance != null){wrnings.addAll(wrn.includeCompleteMechanicalInstallationMaintenance);}
                    if(wrn.includeElectricalInstallationMaintenance != null){wrnings.addAll(wrn.includeElectricalInstallationMaintenance);}
                    if(wrn.comments != null){wrnings.addAll(wrn.comments);}
                    if(wrn.statusCode != null){wrnings.addAll(wrn.statusCode);}
                    if(wrn.isGrandFatheredAgreement != null){wrnings.addAll(wrn.isGrandFatheredAgreement);}
                    if(wrn.isLegacyAgreement != null){wrnings.addAll(wrn.isLegacyAgreement);}
                    if(wrn.isRenewable != null){wrnings.addAll(wrn.isRenewable);}
                    // if(wrn.isCatQualified != null){wrnings.addAll(wrn.isCatQualified);} // business wasn't interested in this message
                    // if(wrn.componentGroupCode != null){wrnings.addAll(wrn.componentGroupCode);} // business wasn't interested in this message
                    if(! wrnings.isEmpty()){ result += '\n' + String.join(wrnings, '\n'); }
                }
            } else {
                if(wrapper.errors != null && ! wrapper.errors.isEmpty()){
                    ErrorArrType err = wrapper.errors[0];
                    List<String> errors = new List<String>();
                    if(err.id != null){errors.addAll(err.id);}
                    if(err.dealerCode != null){errors.addAll(err.dealerCode);}
                    if(err.equipmentType != null){errors.addAll(err.equipmentType);}
                    if(err.applicationCode != null){errors.addAll(err.applicationCode);}
                    if(err.make != null){errors.addAll(err.make);}
                    if(err.serialNumber != null){errors.addAll(err.serialNumber);}
                    if(err.model != null){errors.addAll(err.model);}
                    if(err.expirationScenarioCode != null){errors.addAll(err.expirationScenarioCode);}
                    if(err.startDate != null){errors.addAll(err.startDate);}
                    if(err.endDate != null){errors.addAll(err.endDate);}
                    if(err.expirationDate != null){errors.addAll(err.expirationDate);}
                    if(err.connectivityDeviceCode != null){errors.addAll(err.connectivityDeviceCode);}
                    if(err.primeProductTypeCode != null){errors.addAll(err.primeProductTypeCode);}
                    if(err.inspectionCode != null){errors.addAll(err.inspectionCode);}
                    if(err.inspectionTypeCode != null){errors.addAll(err.inspectionTypeCode);}
                    if(err.oilSamplingCode != null){errors.addAll(err.oilSamplingCode);}
                    if(err.includeMaintenanceParts != null){errors.addAll(err.includeMaintenanceParts);}
                    if(err.includeDealerLabor != null){errors.addAll(err.includeDealerLabor);}
                    if(err.includeRepairParts != null){errors.addAll(err.includeRepairParts);}
                    if(err.agreementTypeCode != null){errors.addAll(err.agreementTypeCode);}
                    if(err.dealerAgreementNumber != null){errors.addAll(err.dealerAgreementNumber);}
                    if(err.branch != null){errors.addAll(err.branch);}
                    if(err.customerEquipmentName != null){errors.addAll(err.customerEquipmentName);}
                    if(err.customerEquipmentNumber != null){errors.addAll(err.customerEquipmentNumber);}
                    if(err.dealerCustomerNumber != null){errors.addAll(err.dealerCustomerNumber);}
                    if(err.startingSMU != null){errors.addAll(err.startingSMU);}
                    if(err.duration != null){errors.addAll(err.duration);}
                    if(err.includeCatOil != null){errors.addAll(err.includeCatOil);}
                    if(err.includeCMARecommendations != null){errors.addAll(err.includeCMARecommendations);}
                    if(err.includeCustomerAlertManagementAndAdvise != null){errors.addAll(err.includeCustomerAlertManagementAndAdvise);}
                    if(err.isGlobalCustomer != null){errors.addAll(err.isGlobalCustomer);}
                    if(err.includeCompleteMechanicalInstallationMaintenance != null){errors.addAll(err.includeCompleteMechanicalInstallationMaintenance);}
                    if(err.includeElectricalInstallationMaintenance != null){errors.addAll(err.includeElectricalInstallationMaintenance);}
                    if(err.comments != null){errors.addAll(err.comments);}
                    if(err.statusCode != null ){errors.addAll(err.statusCode);}
                    if(err.isGrandFatheredAgreement != null){errors.addAll(err.isGrandFatheredAgreement);}
                    if(err.isLegacyAgreement != null){errors.addAll(err.isLegacyAgreement);}
                    if(err.isRenewable != null){errors.addAll(err.isRenewable);}
                    if(err.Agreements != null){errors.addAll(err.Agreements);}
                    if(err.agreement != null){errors.addAll(err.agreement);}
                    if(! errors.isEmpty()){ result += '\n' + String.join(errors, '\n'); }
                }
            }
            
        } catch(Exception e){
            System.debug('exception: ' + e.getMessage());
            System.debug('error line #' + e.getLineNumber());
            result += 'exception: ' + e.getMessage();
        }
        System.debug('parse result: ' + result);
        return result;
    }
    
    private static GC_Utility.DetailedResponse issueCreateCall(Asset__c asst, PL_MMT_Setting__mdt cmdtSettings){
        GC_Utility.DetailedResponse result = new GC_Utility.DetailedResponse();
        String namedCred  = 'callout:GISTelematic_Aftermarket_CVA_With_oAuth2';
        String addUri = cmdtSettings.PL_TelematicAsstURL__c;
        String endpoint = namedCred + addUri;
        HttpRequest req = new HttpRequest();            
        Http http1 = new http();
        HttpResponse res = new HttpResponse();
        
        try {
            req.setMethod('PUT');
            req.setEndpoint(endpoint);
            req.setTimeout(120000);
           // req.setHeader('Authorization', 'Bearer ' + authToken); 
            req.setHeader('Content-Type', cmdtSettings.PL_TelematicAsstContent__c);
            String reqBody = buildCVARegReq(asst);
            // if(GC_Utility.isSandbox) reqBody = '{}';
            req.setBody(reqBody);
            
            res = http1.send(req);
            System.debug('++ cva register call response ' + res.getBody());        
            
            if (res.getStatusCode() == 200) {
                result.isSuccess = true;
            } else {
                result.isSuccess = false;
            }
            result.message = '' + res.getBody();
            
        } catch (System.CalloutException e) {
            System.debug('Callout error: ' + e);
            System.debug(res.toString());
            result.isSuccess = false;
            result.message = res.getStatus();
            
        } catch (Exception e) {
            System.debug('other Exception: ' + e);
            result.isSuccess = false;
            result.message = Label.CVA_Registration_Failed;
        }
        
        return result;
    }
    
    private static GC_Utility.DetailedResponse doFieldValidation(Asset__c asst){
        GC_Utility.DetailedResponse result = new GC_Utility.DetailedResponse();
        result.isSuccess = true;
        result.message = '';
        if(asst.Expected_Termination_Date__c == null){
            result.isSuccess = false;
            result.message += 'End Date (Expected Termination Date) is Required\n';
        }
        if(asst.CVA_Connectivity_Device_Formula__c == null){
            result.isSuccess = false;
            result.message += 'CVA Connectivity Device is Required\n';
        }
        if(asst.CVA_Starting_Hours__c == null){
            result.isSuccess = false;
            result.message += 'Start SMU (CVA Starting Hours) is Required\n';
        }
        return result;
    }
    
    
    private static String buildCVARegReq(Asset__c asst){
        String formatStartDate = '';
        String formatEndDate = '';
        list<CVARegistration__mdt> equipmentType = [select Id,value__c from CVARegistration__mdt WHERE Label = 'equipmentType' WITH USER_MODE];
        if(asst.Effective_Date__c != null){
            formatStartDate = DateTime.newInstance(asst.Effective_Date__c.year(), asst.Effective_Date__c.month(), 
                                                   asst.Effective_Date__c.day()).format('yyyy-MM-dd');
        }
        
        if(asst.Expected_Termination_Date__c != null){
            formatEndDate = DateTime.newInstance(asst.Expected_Termination_Date__c.year(), asst.Expected_Termination_Date__c.month(), 
                                                 asst.Expected_Termination_Date__c.day()).format('yyyy-MM-dd');
        }
        
        JSONGenerator gen = JSON.createGenerator(true);
        // gen.writeStartArray();
        gen.writeStartObject();
        
        if(asst.Contract_Number__r.Dealer_Code__c != null && asst.Contract_Number__r.Dealer_Code__c != ''){
            if(GC_Utility.isSandbox) gen.writeStringField('dealerCode', 'TD00');
            else gen.writeStringField('dealerCode', asst.Contract_Number__r.Dealer_Code__c);
        }
        
        // updated the condition from Equipment_Classification__c to Product_Group__c as per INC3972865
        if(asst.Product_Group__c != null && asst.Product_Group__c != ''){
            gen.writeStringField('equipmentType', equipmentType[0].value__c);
            //gen.writeStringField('equipmentType', asst.Equipment_Classification__c);
        }
        if(asst.CVA_Application__c != null && asst.CVA_Application__c != ''){
            gen.writeStringField('applicationCode', normalize(asst.CVA_Application__c));
        }
        if(asst.Make__c != null && asst.Make__c != ''){
            gen.writeStringField('make', asst.Make__c);
        }
        // updated from Machine_Serial_Number__c to SerialNumber__c for as per INC3972865
        if(asst.SerialNumber__c != null && asst.SerialNumber__c != ''){
            gen.writeStringField('serialNumber', asst.SerialNumber__c);
            //gen.writeStringField('serialNumber', asst.Machine_Serial_Number__c);
        }
        if(asst.Model__c != null && asst.Model__c != ''){
            gen.writeStringField('model', normalize(asst.Model__c));
        }
        if(true){
            gen.writeStringField('expirationScenarioCode', 'FIRST_TO_OCCUR'); // no corresponding field
        }
        if(formatStartDate != ''){
            gen.writeStringField('startDate', formatStartDate);
        }
        if(formatEndDate != ''){
            gen.writeStringField('endDate', formatEndDate);
            gen.writeStringField('expirationDate', formatEndDate);
        }
        if(asst.CVA_Connectivity_Device_Formula__c != null && asst.CVA_Connectivity_Device_Formula__c != ''){
            gen.writeStringField('connectivityDeviceCode', normalize(asst.CVA_Connectivity_Device_Formula__c));
        }
        if(asst.CVA_Product_Type__c != null && asst.CVA_Product_Type__c != ''){
            gen.writeStringField('primeProductTypeCode', normalize(asst.CVA_Product_Type__c));
        }
        if(asst.CVA_Inspection__c != null && asst.CVA_Inspection__c != ''){
            gen.writeStringField('inspectionCode', normalize(asst.CVA_Inspection__c));
        }
        if(asst.CVA_Inspection_Type__c != null && asst.CVA_Inspection_Type__c != ''){
            gen.writeStringField('inspectionTypeCode', normalize(asst.CVA_Inspection_Type__c));
        }
        if(asst.CVA_Oil_Sampling__c != null && asst.CVA_Oil_Sampling__c != ''){
            gen.writeStringField('oilSamplingCode', normalize(asst.CVA_Oil_Sampling__c));
        }
        if(asst.CVA_Include_Maintenance_Parts__c != null){
            gen.writeBooleanField('includeMaintenanceParts', asst.CVA_Include_Maintenance_Parts__c);
        }
        if(asst.CVA_Include_Dealer_Labor__c != null){
            gen.writeBooleanField('includeDealerLabor', asst.CVA_Include_Dealer_Labor__c);
        }
        if(asst.CVA_Include_Repair__c != null){
            gen.writeBooleanField('includeRepairParts', asst.CVA_Include_Repair__c);
        }
        if(asst.CVA_CFAS_Contract_Number__c != null && asst.CVA_CFAS_Contract_Number__c != ''){
            gen.writeStringField('dealerAgreementNumber', asst.CVA_CFAS_Contract_Number__c);
        }
        if(asst.CVA_Branch__c != null && asst.CVA_Branch__c != ''){
            gen.writeStringField('branch', asst.CVA_Branch__c);
        }
        if(asst.CVA_Customer_Equipment_Name__c != null && asst.CVA_Customer_Equipment_Name__c != ''){
            gen.writeStringField('customerEquipmentName', asst.CVA_Customer_Equipment_Name__c);
        }
        if(asst.CVA_Customer_Equipment_Number__c != null && asst.CVA_Customer_Equipment_Number__c != ''){
            gen.writeStringField('customerEquipmentNumber', asst.CVA_Customer_Equipment_Number__c);
        }
        if(asst.CVA_CFAS_Contract_Number__c != null && asst.CVA_CFAS_Contract_Number__c != ''){
            gen.writeStringField('dealerCustomerNumber', asst.CVA_CFAS_Contract_Number__c);
        }
        if(asst.CVA_Include_Cat_Oil__c != null){
            gen.writeBooleanField('includeCatOil', asst.CVA_Include_Cat_Oil__c);
        }
        if(asst.CVA_Include_CMA_Recommendation__c != null){
            gen.writeBooleanField('includeCMARecommendations', asst.CVA_Include_CMA_Recommendation__c);
        }
        if(asst.CVA_Include_Alert_Mgmt_Advice__c != null){
            gen.writeBooleanField('includeCustomerAlertManagementAndAdvise', asst.CVA_Include_Alert_Mgmt_Advice__c);
        }
        if(asst.CVA_Is_Global_Customer__c != null){
            gen.writeBooleanField('isGlobalCustomer', asst.CVA_Is_Global_Customer__c);
        }
        if(asst.CVA_Include_Complete_Mech_Install__c != null){
            gen.writeBooleanField('includeCompleteMechanicalInstallationMaintenance', asst.CVA_Include_Complete_Mech_Install__c);
        }
        if(asst.CVA_Include_Electrical_Install__c != null){
            gen.writeBooleanField('includeElectricalInstallationMaintenance', asst.CVA_Include_Electrical_Install__c);
        }
        if(asst.CVA_Starting_Hours__c != null){
            gen.writeNumberField('startingSMU', asst.CVA_Starting_Hours__c);
        }
        if(asst.CVA_Hours__c != null){
            gen.writeNumberField('duration', asst.CVA_Hours__c);
        }
        if(asst.Additional_Asset_Description__c != null && asst.Additional_Asset_Description__c != ''){
            gen.writeStringField('comments', asst.Additional_Asset_Description__c);
        }
        
        
        gen.writeEndObject();
        // gen.writeEndArray();
        
        System.debug(gen.getAsString());
        return gen.getAsString();
    }

    private static string normalize(String str){
        if(String.isNotBlank(str)){
            str = str.toUpperCase();
            str = str.replace(' ','_');
        }
        return str;
    }
    
    public with sharing class CvaRegReqWrapper { //You can name this whatever you want.
        public String dealerCode;
        public String equipmentType;
        public String applicationCode;
        public String make;
        public String serialNumber;
        public String model;
        public String expirationScenarioCode;
        public String startDate;
        public String endDate;
        public String expirationDate;
        public String connectivityDeviceCode;
        public String primeProductTypeCode;
        public String inspectionCode;
        public String inspectionTypeCode;
        public String oilSamplingCode;
        public Boolean includeMaintenanceParts;
        public Boolean includeDealerLabor;
        public Boolean includeRepairParts;
        public String dealerAgreementNumber;
        public String branch;
        public String customerEquipmentName;
        public String customerEquipmentNumber;
        public String dealerCustomerNumber;
        public String startingSMU;
        public String duration;
        public Boolean includeCatOil;
        public Boolean includeCMARecommendations;
        public Boolean includeCustomerAlertManagementAndAdvise;
        public Boolean isGlobalCustomer;
        public Boolean includeCompleteMechanicalInstallationMaintenance;
        public Boolean includeElectricalInstallationMaintenance;
        public String comments;
        public CvaRegReqWrapper(){}
    }
    
    public with sharing class CvaRegResponseWrapper { //You can name this whatever you want.
        public Integer index;
        public String message;
        public String messageType;
        public Agreement agreement;
        public List<ErrorArrType> errors; // this comes from the JSON
        public cvaRegResponseWrapper(){}
    }
    
    public with sharing class Agreement {
        public String id;
        public String dealerCode;
        public String equipmentType;
        public AgreementCode application;
        public String make;
        public String serialNumber;
        public String model;
        public AgreementCode expirationScenario;
        public String startDate;
        public String endDate;
        public String expirationDate;
        public AgreementCode connectivityDevice;
        public AgreementCode primeProductType;
        public AgreementCode inspection;
        public AgreementCode inspectionType;
        public AgreementCode oilSampling;
        public Boolean includeMaintenanceParts;
        public Boolean includeDealerLabor;
        public Boolean includeRepairParts;
        public AgreementCode agreementType;
        public String dealerAgreementNumber;
        public String branch;
        public String customerEquipmentName;
        public String customerEquipmentNumber;
        public String dealerCustomerNumber;
        public Double startingSMU;
        public Double duration;
        public Boolean includeCatOil;
        public Boolean includeCMARecommendations;
        public Boolean includeCustomerAlertManagementAndAdvise;
        public Boolean isGlobalCustomer;
        public Boolean includeCompleteMechanicalInstallationMaintenance;
        public Boolean includeElectricalInstallationMaintenance;
        public String comments;
        public AgreementCode status;
        public Boolean isGrandFatheredAgreement;
        public Boolean isLegacyAgreement;
        public Boolean isRenewable;
        public AuditDetails auditDetails;
        public ConnectivityDetails connectivityDetails;
        public CatQualificationStatus catQualificationStatus;
        public List<WarningArrType> warnings;
        public Agreement(){}
    }

    public with sharing class AgreementCode {
        public string label;
        public string code;
    }
    
    public with sharing class WarningArrType {
        public String[] id;
        public String[] dealerCode;
        public String[] equipmentType;
        public String[] applicationCode;
        public String[] make;
        public String[] serialNumber;
        public String[] model;
        public String[] expirationScenarioCode;
        public String[] startDate;
        public String[] endDate;
        public String[] expirationDate;
        public String[] connectivityDeviceCode;
        public String[] primeProductTypeCode;
        public String[] inspectionCode;
        public String[] inspectionTypeCode;
        public String[] oilSamplingCode;
        public String[] includeMaintenanceParts;
        public String[] includeDealerLabor;
        public String[] includeRepairParts;
        public String[] agreementTypeCode;
        public String[] dealerAgreementNumber;
        public String[] branch;
        public String[] customerEquipmentName;
        public String[] customerEquipmentNumber;
        public String[] dealerCustomerNumber;
        public String[] startingSMU;
        public String[] duration;
        public String[] includeCatOil;
        public String[] includeCMARecommendations;
        public String[] includeCustomerAlertManagementAndAdvise;
        public String[] isGlobalCustomer;
        public String[] includeCompleteMechanicalInstallationMaintenance;
        public String[] includeElectricalInstallationMaintenance;
        public String[] comments;
        public String[] statusCode;
        public String[] isGrandFatheredAgreement;
        public String[] isLegacyAgreement;
        public String[] isRenewable;
        public String[] isCatQualified;
        public String[] componentGroupCode;
        public WarningArrType(){}
    }
    
    public with sharing class AuditDetails {
        public String createdBy;
        public String createdTime;
        public String updatedBy;
        public String updatedTime;
        public AuditDetails(){}
    }
    
    public with sharing class ConnectivityDetails {
        public String lastSMUTime;
        public String lastSMU;
        public ConnectivityDetails(){}
    }
    
    public with sharing class CatQualificationStatus {
        public Boolean isCatQualified;
        public String qualificationDescription;
        public CatQualificationStatus(){}
    }
    
    public with sharing class ErrorArrType {
        public String[] id;
        public String[] dealerCode;
        public String[] equipmentType;
        public String[] applicationCode;
        public String[] make;
        public String[] serialNumber;
        public String[] model;
        public String[] expirationScenarioCode;
        public String[] startDate;
        public String[] endDate;
        public String[] expirationDate;
        public String[] connectivityDeviceCode;
        public String[] primeProductTypeCode;
        public String[] inspectionCode;
        public String[] inspectionTypeCode;
        public String[] oilSamplingCode;
        public String[] includeMaintenanceParts;
        public String[] includeDealerLabor;
        public String[] includeRepairParts;
        public String[] agreementTypeCode;
        public String[] dealerAgreementNumber;
        public String[] branch;
        public String[] customerEquipmentName;
        public String[] customerEquipmentNumber;
        public String[] dealerCustomerNumber;
        public String[] startingSMU;
        public String[] duration;
        public String[] includeCatOil;
        public String[] includeCMARecommendations;
        public String[] includeCustomerAlertManagementAndAdvise;
        public String[] isGlobalCustomer;
        public String[] includeCompleteMechanicalInstallationMaintenance;
        public String[] includeElectricalInstallationMaintenance;
        public String[] comments;
        public String[] statusCode;
        public String[] isGrandFatheredAgreement;
        public String[] isLegacyAgreement;
        public String[] isRenewable;
        public String[] Agreements;
        public String[] agreement;
        public ErrorArrType(){}
    }

    private class CVA_RegisterCVAControllerException extends Exception{}
    
}