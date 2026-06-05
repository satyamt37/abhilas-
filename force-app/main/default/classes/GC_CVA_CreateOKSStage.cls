/*****************************************************************
* Created Date : 08/30/2023 
* Created By : Perficient
* Class Name : GC_CVA_CreateOKSStage.cls
* Version : v1.0
* Description : This class is used to handle the rest API Requests from
*               CapitalStream to create CVA EBS Staging records in SF 

******************************************************************/

@RestResource(UrlMapping='/createOKSStage/*')
global with sharing class GC_CVA_CreateOKSStage {
    public static String aftermarketProspectCleanupScheduleName = 'CVA Aftermarket Prospect Cleanup Batch';
    
    @HttpPost
    global static void run() {
        RestContext.response.headers.put('Content-Type', 'application/json');
        GC_CVA_CreateOKSStage_Models.Request request;
        try{
            request = (GC_CVA_CreateOKSStage_Models.Request)JSON.deserialize(
                RestContext.request.requestBody.toString(),
                GC_CVA_CreateOKSStage_Models.Request.class
            );
            if(request!=null && request.CVAContractStagingToSFDC!=null && request.CVAContractStagingToSFDC.CVAContractInfo!=null && !request.CVAContractStagingToSFDC.CVAContractInfo.isEmpty()){
                GC_CVA_CreateOKSStage_Models.Response response = processPost(request);
                RestContext.response.statusCode = 200;
                RestContext.response.responseBody = Blob.valueOf(JSON.serializePretty(response));
            } else {
                throw new GC_CVA_CreateOKSStageException('Bad data');
            }
        } catch(Exception e){
            RestContext.response.statusCode = 400;
            RestContext.response.responseBody = Blob.valueOf(JSON.serializePretty(generateExceptionResponse(request, e.getMessage())));
        }
    }
    
    private static GC_CVA_CreateOKSStage_Models.Response generateExceptionResponse(GC_CVA_CreateOKSStage_Models.Request request, String message){
        GC_CVA_CreateOKSStage_Models.Response response = new GC_CVA_CreateOKSStage_Models.Response();
        List<GC_CVA_CreateOKSStage_Models.StagingResponse> responseList = new List<GC_CVA_CreateOKSStage_Models.StagingResponse>();
        if(request!=null && request.CVAContractStagingToSFDC!=null && request.CVAContractStagingToSFDC.CVAContractInfo!=null && !request.CVAContractStagingToSFDC.CVAContractInfo.isEmpty()){
            for(GC_CVA_CreateOKSStage_Models.CVAContractInfoWrapper req : request.CVAContractStagingToSFDC.CVAContractInfo){
                GC_CVA_CreateOKSStage_Models.StagingResponse resp = new GC_CVA_CreateOKSStage_Models.StagingResponse();
                resp.sourceId = req.sourceId;
                resp.code = 400;
                resp.message = message;
                responseList.add(resp);
            }
        } else {
            GC_CVA_CreateOKSStage_Models.StagingResponse resp = new GC_CVA_CreateOKSStage_Models.StagingResponse();
            resp.sourceId = null;
            resp.code = 400;
            resp.message = message;
            responseList.add(resp);
        }
        response.response = new GC_CVA_CreateOKSStage_Models.ResponseWrapper();
        response.response.CVAContractStagingToSFDC = responseList;
        return response;
    }
    global static GC_CVA_CreateOKSStage_Models.Response processPost(GC_CVA_CreateOKSStage_Models.Request request){
        Boolean contactsAdded = false;
        String contactType = GC_CVA_Utilities.getSetting('Field', 'Contact_Type__c', null);
        String contactRole = contactType.startsWith('CVA') ? 'CAT_CVA' : 'Other';
        String startingIntervalNew = GC_CVA_Utilities.getSetting('Field', 'StartingIntervalNew', null);
        String startingIntervalUsed = GC_CVA_Utilities.getSetting('Field', 'StartingIntervalUsed', null);
        Map<String, GC_CVA_CS_Buydown_Map__mdt> buydownMap = GC_CVA_CS_Buydown_Map__mdt.getAll();
        GC_CVA_CreateOKSStage_Models.Response response = new GC_CVA_CreateOKSStage_Models.Response();
        response.response = new GC_CVA_CreateOKSStage_Models.ResponseWrapper();
        response.response.CVAContractStagingToSFDC = new List<GC_CVA_CreateOKSStage_Models.StagingResponse>();
        Map<String, GC_CVA_CreateOKSStage_Models.StagingResponse> responseMap = new Map<String, GC_CVA_CreateOKSStage_Models.StagingResponse>();
        Map<String, String> serialNumberMap = new Map<String, String>();
        Map<String, Opportunity> oppMap = new Map<String, Opportunity>();
        Map<String, String> csIdMap = new Map<String, String>();
        Map<String, String> oppToAccountIdMap = new Map<String, String>();
        Map<String, String> registryIdMap = new Map<String, String>();
        Map<String, List<Contact>> accountIdToContactListMap = new Map<String, List<Contact>>();
        Map<Id, Opportunity> oppsToUpdate = new Map<Id, Opportunity>();
        String csMachineStatus = GC_CVA_Utilities.getSetting('Field','CSMachineStatus', null);
        Map<String, Object> csMachineStatusMap = new Map<String, Object>();
        if(csMachineStatus!=null && csMachineStatus.startsWith('{') && csMachineStatus.endsWith('}')){
            csMachineStatusMap = (Map<String, Object>) JSON.deserializeUntyped(csMachineStatus);
        }
        List<Contact> contactsToAdd = new List<Contact>();
        List<String> sourceIdList = new List<String>();
        List<CVA_EBS_Staging__c> recordList = new List<CVA_EBS_Staging__c>();
        Set<String> usedSerials = new Set<String>();
        String BILL_TO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Bill', null);
        String SHIP_TO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Ship', null);
        String INSTALL_AT = GC_CVA_Utilities.getSetting('Field', 'Site Use - Install', null);
        String autoQuoteNew = GC_CVA_Utilities.getSetting('Field', 'AutoQuoteNew', null);
        String autoQuoteUsed = GC_CVA_Utilities.getSetting('Field', 'AutoQuoteUsed', null);
        // List<String> usedStatusCodes = new List<String>{'Used','Rental Conversion'};
        Map<String, Object> stagingReasonDefaults = GC_CVA_CreateStagingObjects.getStagingReasonDefaults();
        String billToCountry = GC_CVA_Utilities.getUserCountry(UserInfo.getUserId());
        String shipToCountry = billToCountry;
        String installAtCountry = billToCountry;
        for(GC_CVA_CreateOKSStage_Models.CVAContractInfoWrapper req : request.CVAContractStagingToSFDC.CVAContractInfo){
            responseMap.put(req.sourceId, null);
            serialNumberMap.put(req.sourceId, req.CVA.machineSerialNumber);
        }
        SaveUtility su = new SaveUtility();
        usedSerials.addAll(su.getUsedSerialList(serialNumberMap));
        for(GC_CVA_CreateOKSStage_Models.CVAContractInfoWrapper req : request.CVAContractStagingToSFDC.CVAContractInfo){
            if(!usedSerials.contains(req.CVA.machineSerialNumber)){
                oppMap.put(req.opportunityId, null);
                registryIdMap.put(req.opportunityId, req.CVA.registryId);
            }
        }
        oppMap = su.generateOppMap(oppMap);
        for(GC_CVA_CreateOKSStage_Models.CVAContractInfoWrapper req : request.CVAContractStagingToSFDC.CVAContractInfo){
            Opportunity opp = oppMap.get(req.opportunityId);
            if(opp!=null && opp.AccountId!=null){
                csIdMap.put(opp.AccountId, req.Party.csId);
            }
        }
        oppToAccountIdMap = su.generateOppToAccountIdMap(oppMap, csIdMap, registryIdMap);
        accountIdToContactListMap = su.getAccountIdToContactListMap(oppToAccountIdMap.values());
        for(GC_CVA_CreateOKSStage_Models.CVAContractInfoWrapper req : request.CVAContractStagingToSFDC.CVAContractInfo){
            if(usedSerials.contains(req.CVA.machineSerialNumber)){
                GC_CVA_CreateOKSStage_Models.StagingResponse resp = new GC_CVA_CreateOKSStage_Models.StagingResponse();
                resp.sourceId = req.sourceId;
                resp.code = 400;
                resp.message = System.Label.GC_CVA_Staging_Record_Already_Exists;
                responseMap.put(req.sourceId, resp);
            } else {
                Opportunity oppToUpdate = oppMap.get(req.opportunityId);
                String sourcedAcctId = oppToAccountIdMap.get(req.opportunityId);
                if(oppToUpdate==null){
                    GC_CVA_CreateOKSStage_Models.StagingResponse resp = new GC_CVA_CreateOKSStage_Models.StagingResponse();
                    resp.sourceId = req.sourceId;
                    resp.code = 400;
                    resp.message = System.Label.GC_CVA_No_Opportunity_Found;
                    responseMap.put(req.sourceId, resp);
                    continue;
                }
                Decimal cvaNetCost = (String.isBlank(req.CVA.cvaNetCost)) ? 0 : Decimal.valueOf(req.CVA.cvaNetCost);
                Decimal cvaTax = (String.isBlank(req.CVA.cvaTax)) ? 0 : Decimal.valueOf(req.CVA.cvaTax);
                Decimal cvaUnitPrice = (String.isBlank(req.CVA.cvaUnitPrice)) ? 0 : Decimal.valueOf(req.CVA.cvaUnitPrice);
                Decimal cvaStateSalesTax = (String.isBlank(req.CVA.cvaStateSalesTax)) ? 0 : Decimal.valueOf(req.CVA.cvaStateSalesTax);
                Decimal cvaCountySalesTax = (String.isBlank(req.CVA.cvaCountySalesTax)) ? 0 : Decimal.valueOf(req.CVA.cvaCountySalesTax);
                Decimal cvaCitySalesTax = (String.isBlank(req.CVA.cvaCitySalesTax)) ? 0 : Decimal.valueOf(req.CVA.cvaCitySalesTax);
                Decimal cvaDistrictSalesTax = (String.isBlank(req.CVA.cvaDistrictSalesTax)) ? 0 : Decimal.valueOf(req.CVA.cvaDistrictSalesTax);
                String cvaHours = req.CVA.cvaHours;
                String machineStatus = (String) csMachineStatusMap.get(req.CVA.cvaMachineStatusCode);
                if(machineStatus==null){
                    machineStatus = req.CVA.cvaMachineStatusCode;
                }
                if(String.isNotBlank(cvaHours) && cvaHours.length()>10){
                    cvaHours = cvaHours.substring(0, 10);
                }
                CVA_EBS_Staging__c record = new CVA_EBS_Staging__c(
                    Opportunity_ID__c = req.opportunityId,
                    Opportunity_Name__c = req.opportunityId,
                    // can't set this because it's a lookup on the SF Quote object ->> Quote_Name__c = req.CVA.machineModelNumber + ' - ' + req.CVA.cvaMachineStatusCode + ' - ' + req.CVA.machineSerialNumber,
                    Dealer_Name__c = oppToUpdate.Dealer__c,
                    Dealer_Code__c = oppToUpdate.Dealer_Code__c,
                    Dealer_Supplier_Number__c = oppToUpdate.Dealer__r.Supplier_Number__c,
                    Machine_Status__c = machineStatus,
                    Contract_Type__c = (machineStatus=='New') ? autoQuoteNew : autoQuoteUsed,
                    Effective_Date__c = Date.valueOf(req.startDate),
                    Start_Date__c = Date.valueOf(req.startDate),
                    Serial_Number__c = req.CVA.machineSerialNumber,
                    Model__c = req.CVA.machineModelNumber,
                    CVA_Price_ID__c = req.CVA.cvaProductId,
                    Term__c = Integer.valueOf(req.CVA.cvaTermValue.replaceAll('[^0-9]', '')),
                    Registry_ID__c = req.CVA.registryId,
                    Filter_Discount_Code__c = normalizeFilterDiscountCode(req.CVA.cvaFilterDiscountCode),
                    Customer_Cost__c = cvaNetCost + cvaTax,
                    CVA_Price__c = cvaUnitPrice,
                    Price_ID_Description__c = req.CVA.cvaDescription,
                    CVA_Hours__c = cvaHours,
                    PM_Description__c = req.CVA.cvaPM,
                    Digital_Service__c = req.CVA.cvaDigital,
                    CVA_City_Tax__c = cvaCitySalesTax,
                    CVA_County_Tax__c = cvaCountySalesTax,
                    CVA_District_Tax__c = cvaDistrictSalesTax,
                    CVA_State_Tax__c = cvaStateSalesTax,
                    Quote_Source__c = 'CS',
                    CVA_Source__c = 'OLFM',
                    Account_Name__c = sourcedAcctId, 
                    Product_Group__c = String.valueOf(req.CVA.cvaProductGroup)
                ); // 35550 change 
                if(GC_CVA_Utilities.isFeatureActive('ProductBuilderActive')){
                    record.Starting_Interval_Position__c = (machineStatus == 'New')  ? startingIntervalNew : startingIntervalUsed;
                    // Added this code for US 96265
                    String pIdDesc = req.CVA.cvaDescription;
                    if(pIdDesc !=null && pIdDesc.toLowerCase().trim().contains('labor')){
                        record.Labor_Rate_Code__c = oppToUpdate.Dealer_Code__c;
                    }else{
                        record.Labor_Rate_Code__c = System.Label.GC_CVA_Default_LaborRate;
                    }
                }
                System.debug('Productgroup 175 ' + record.Product_Group__c);
                Map<String, Object> prodGroupToEquipConfigDefaults = GC_CVA_CreateStagingObjects.getProdGroupToEquipConfigDefaults();
                for(String prodGroup : prodGroupToEquipConfigDefaults.keySet()){
                    if(record.Product_Group__c == prodGroup){
                        record.Equipment_Configuration__c =  (String) prodGroupToEquipConfigDefaults.get(prodGroup);
                        System.debug('Equipmentconfig 180: ' + record.Equipment_Configuration__c);
                        break;
                    }
                }
                Map<String, Decimal> discounts = new Map<String, Decimal>();
                Map<String, List<String>> codes = new Map<String, List<String>>();
                Boolean hasMerchandising = false;
                for(GC_CVA_CreateOKSStage_Models.CVABuydownProgram program : req.CVA.cvaBuydownPrograms.programs){
                    GC_CVA_CS_Buydown_Map__mdt buydown = buydownMap.get(program.businessUnit.toUpperCase());
                    if(buydown!=null){
                        Decimal amount = (String.isBlank(program.amount)) ? 0 : Decimal.valueOf(program.amount);
                        if( String.isNotBlank(req.CVA.cvaFilterDiscountAmount) && buydown.Amount__c == 'Merchandising__c'){ 
                            amount += Decimal.valueOf(req.CVA.cvaFilterDiscountAmount);// Add filter discount amount to program amount
                            hasMerchandising = true;
                        }
                        if(buydown.Code__c!=null && buydown.Code__c!='none'){
                            List<String> pcodes = codes.get(buydown.Code__c);
                            if(pcodes==null){
                                pcodes = new List<String>();
                            } 
                            if(!pcodes.contains(program.code)){
                                pcodes.add(program.code);
                            }
                            codes.put(buydown.Code__c, pcodes);
                        }
                        if(buydown.Amount__c!=null && buydown.Amount__c!='none'){
                            Decimal base = discounts.get(buydown.Amount__c);
                            if(base==null){
                                base = 0;
                            }
                            discounts.put(buydown.Amount__c, base + amount);
                        }
                    }
                }
                if(String.isNotBlank(req.CVA.cvaFilterDiscountAmount) && !hasMerchandising){
                    discounts.put('Merchandising__c', Decimal.valueOf(req.CVA.cvaFilterDiscountAmount));
                }
                if(!discounts.isEmpty()){
                    for(String field : discounts.keySet()){
                        record.put(field, discounts.get(field));
                    }
                }
                if(!codes.isEmpty()){
                    for(String field : codes.keySet()){
                        record.put(field, String.join(codes.get(field),'|'));
                    }
                }
                record.Internal_Adjustment_Reason__c = (hasValue(record.Internal_Adjustment__c)) ? (String) stagingReasonDefaults.get('internalAdjustmentReason') : null;
                record.Revenue_Adjustment_Reason__c = (hasValue(record.Revenue_Adjustment__c)) ? (String) stagingReasonDefaults.get('revenueAdjustmentReason') : null;
                record.Sales_Tax_Adjustment_Reason__c = (hasValue(record.Sales_Tax_Adjustment__c)) ? (String) stagingReasonDefaults.get('salesTaxAdjustmentReason') : null;
                if(req.Party!=null){
                    record.CS_ID__c = req.Party.csId;
                    record.Legal_Name__c = req.Party.legalName;
                    if(req.Party.partyAddresses!=null && req.Party.partyAddresses.partyAddress!=null && !req.Party.partyAddresses.partyAddress.isEmpty()){
                        for(GC_CVA_CreateOKSStage_Models.PartyAddress addr : req.Party.partyAddresses.partyAddress){
                            if(String.isNotBlank(addr.siteUse)){
                                String siteUse = addr.siteUse.replaceAll(' ','_').toUpperCase();// 'Bill To' becomes 'BILL_TO', etc.
                                if(siteUse==BILL_TO){
                                    record.Bill_To_Address_Line_1__c = addr.addressLine1;
                                    record.Bill_To_Address_Line_2__c = addr.addressLine2;
                                    record.Bill_To_City__c = addr.city;
                                    record.Bill_To_State__c = addr.state;
                                    record.Bill_To_Zip_Postal_Code__c = addr.postalCode;
                                    record.Bill_To_County__c = addr.county;
                                    billToCountry = addr.country;
                                }
                                if(siteUse==INSTALL_AT){
                                    record.Install_At_Address_Line_1__c = addr.addressLine1;
                                    record.Install_At_Address_Line_2__c = addr.addressLine2;
                                    record.Install_At_City__c = addr.city;
                                    record.Install_At_State__c = addr.state;
                                    record.Install_At_Zip_Postal_Code__c = addr.postalCode;
                                    record.Install_At_County__c = addr.county;
                                    installAtCountry = addr.country;
                                    // shipping address is mapped off INSTALL_AT 
                                    record.Ship_To_Address_Line_1__c = addr.addressLine1;
                                    record.Ship_To_Address_Line_2__c = addr.addressLine2;
                                    record.Ship_To_City__c = addr.city;
                                    record.Ship_To_State__c = addr.state;
                                    record.Ship_To_Zip_Postal_Code__c = addr.postalCode;
                                    record.Ship_To_County__c = addr.county;
                                    shipToCountry = addr.country;
                                }
                            }
                        }
                    }
                    if(req.Party.contacts!=null && req.Party.contacts.contact!=null && !req.Party.contacts.contact.isEmpty()){
                        if(sourcedAcctId!=null){
                            if(!contactsAdded){ // only add contacts from one asset, as they all should be identical
                                contactsAdded = true;
                                List<Contact> existingContacts = accountIdToContactListMap.get(sourcedAcctId);
                                for(GC_CVA_CreateOKSStage_Models.PartyContact cont : req.Party.contacts.contact){
                                    if(!duplicateContactFound(cont, existingContacts)){
                                    //Added this code to update contact role based on contact type from CS - US66810
                                        contactsToAdd.add(
                                            new Contact(
                                                AccountId = sourcedAcctId,
                                                FirstName = cont.contactFirstName,
                                                LastName = cont.contactLastName,
                                                Contact_Type__c = contactType,
                                                Role__c = contactRole,
                                                Title = cont.contactTitle,
                                                Phone = cont.contactPhone,
                                                MobilePhone = cont.contactMobile,
                                                Email = cont.contactEmail,
                                                MailingStreet = cont.contactMailingStreet,
                                                MailingCity = cont.contactMailingCity,
                                                MailingState = cont.contactMailingState,
                                                MailingCountry = cont.contactMailingCountry,
                                                MailingPostalCode = cont.contactMailingZip
                                            )
                                        );
                                         
                                    }
                                }
                            }
                        } else {
                            GC_CVA_CreateOKSStage_Models.StagingResponse resp = new GC_CVA_CreateOKSStage_Models.StagingResponse();
                            resp.sourceId = req.sourceId;
                            resp.code = 400;
                            resp.message = System.Label.GC_CVA_No_Account_Found_for_Contact_Attachment;
                            responseMap.put(req.sourceId, resp);
                            continue;
                        }
                    }
                }
                sourceIdList.add(req.sourceId);
                recordList.add(record);
                Date contractSignedDate;
                if(req.contractSignedDate!=null){
                    contractSignedDate = Date.valueOf(req.contractSignedDate);
                }
                oppsToUpdate.put( 
                    req.opportunityId,
                    new Opportunity(
                        Id = req.opportunityId, 
                        Docusign_Customer_Signed_Date__c = contractSignedDate,
                        CVA_Bill_To_Address1__c = record.Bill_To_Address_Line_1__c,
                        CVA_Bill_To_Address2__c = record.Bill_To_Address_Line_2__c,
                        CVA_Bill_To_City__c = record.Bill_To_City__c,
                        CVA_Bill_to_Country__c = billToCountry,
                        CVA_Bill_To_State_Province__c = record.Bill_To_State__c,
                        CVA_Bill_To_Zip_Postal_Code__c = record.Bill_To_Zip_Postal_Code__c,
                        CVA_Ship_To_Address_1__c = record.Ship_To_Address_Line_1__c,
                        CVA_Ship_To_Address_2__c = record.Ship_To_Address_Line_2__c,
                        CVA_Ship_To_City__c = record.Ship_To_City__c,
                        CVA_Ship_To_Country__c = shipToCountry,
                        CVA_Ship_To_State_Province__c = record.Ship_To_State__c,
                        CVA_Ship_To_Postal_Code__c = record.Ship_To_Zip_Postal_Code__c,
                        CVA_Install_At_To_Address_1__c = record.Install_At_Address_Line_1__c,
                        CVA_Install_At_To_Address_2__c = record.Install_At_Address_Line_2__c,
                        CVA_Install_At_City__c = record.Install_At_City__c,
                        CVA_Install_At_Country__c = installAtCountry,
                        CVA_Install_At_State_Province__c = record.Install_At_State__c,
                        CVA_Install_At_Zip_Postal_Code__c = record.Install_At_Zip_Postal_Code__c
                    )
                );
            }
        }
        if(!oppsToUpdate.isEmpty()){
            List<Opportunity> opps = [SELECT Id FROM Opportunity WHERE Id IN :oppsToUpdate.keySet() WITH USER_MODE FOR UPDATE];
            su.updateOpportunities(oppsToUpdate.values());
        }
        if(!contactsToAdd.isEmpty()){
        
            Database.insert(contactsToAdd, System.AccessLevel.USER_MODE);
        }
        Integer i = 0;
        for(Database.SaveResult sr : Database.insert(recordList, false, System.AccessLevel.USER_MODE)){
            String sourceId = sourceIdList[i];
            GC_CVA_CreateOKSStage_Models.StagingResponse resp = new GC_CVA_CreateOKSStage_Models.StagingResponse();
            resp.sourceId = sourceId;
            if(sr.isSuccess()){
                resp.code = 200;
                resp.message = System.Label.GC_CVA_Created_Staging_Record + ' ' + sr.getId();
            } else {
                resp.code = 400;
                resp.message = String.join(sr.getErrors(), ';');
            }
            responseMap.put(sourceId, resp);
            i+=1;
        }
        response.response = new GC_CVA_CreateOKSStage_Models.ResponseWrapper();
        response.response.CVAContractStagingToSFDC = responseMap.values();
        return response;
    }
    public static Boolean duplicateContactFound(GC_CVA_CreateOKSStage_Models.PartyContact cont, List<Contact> existingContacts){
        Boolean duplicateFound = false;
        for(Contact c : existingContacts){
            if(cont.contactFirstName==c.FirstName && cont.contactLastName==c.LastName && cont.contactEmail==c.Email){
                Boolean phonesMatch = false;
                String cPhone = c.Phone;
                String cMobile = c.MobilePhone;
                String contPhone = cont.contactPhone;
                String contMobile = cont.contactMobile;
                String cPhoneNumbersOnly = (cPhone!=null) ? cPhone.replaceAll('[^0-9]','') : null;
                String cMobileNumbersOnly = (cMobile!=null) ? cMobile.replaceAll('[^0-9]','') : null;
                String contPhoneNumbersOnly = (contPhone!=null) ? contPhone.replaceAll('[^0-9]','') : null;
                String contMobileNumbersOnly = (contMobile!=null) ? contMobile.replaceAll('[^0-9]','') : null;
                if(cPhone==null && cMobile==null && contPhone==null && contMobile==null){
                    phonesMatch = true; // no phone data is present in either record
                } else {
                    if(contPhone!=null){
                        if(contPhone==cPhone || contPhone==cMobile){
                            phonesMatch = true; // the contactPhone from CS matches one of the phone fields on the contact
                        } else if(String.isNotBlank(contPhoneNumbersOnly)){
                            if(String.isNotBlank(cPhoneNumbersOnly) && (contPhoneNumbersOnly.endsWith(cPhoneNumbersOnly)||cPhoneNumbersOnly.endsWith(contPhoneNumbersOnly))){
                                phonesMatch = true;
                            } else if(String.isNotBlank(cMobileNumbersOnly) && (contPhoneNumbersOnly.endsWith(cMobileNumbersOnly)||cMobileNumbersOnly.endsWith(contPhoneNumbersOnly))){
                                phonesMatch = true;
                            }
                        }
                    }
                    if(contMobile!=null){
                        if(contMobile==cMobile || contMobile==cPhone){
                            phonesMatch = true; // the contactMobile from CS matches one of the phone fields on the contact
                        } else if(String.isNotBlank(contMobileNumbersOnly)){
                            if(String.isNotBlank(cPhoneNumbersOnly) && (contMobileNumbersOnly.endsWith(cPhoneNumbersOnly)||cPhoneNumbersOnly.endsWith(contMobileNumbersOnly))){
                                phonesMatch = true;
                            } else if(String.isNotBlank(cMobileNumbersOnly) && (contMobileNumbersOnly.endsWith(cMobileNumbersOnly)||cMobileNumbersOnly.endsWith(contMobileNumbersOnly))){
                                phonesMatch = true;
                            }
                        }
                    }
                }
                duplicateFound = phonesMatch;
            }
            if(duplicateFound){
                break;
            }
        }
        return duplicateFound;
    }
    private static String normalizeFilterDiscountCode(String filterDiscountCode){
        if(String.isNotBlank(filterDiscountCode)){
            Map<Decimal,String> filterDiscounts = new Map<Decimal,String>();
            Schema.DescribeFieldResult fieldResult = CVA_EBS_Staging__c.Filter_Discount_Code__c.getDescribe();
            List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
            for (Schema.PicklistEntry p : ple) {
                filterDiscounts.put(Decimal.valueOf(p.getValue()), p.getValue());
            }
            if(filterDiscounts.containsKey(Decimal.valueOf(filterDiscountCode))){
                filterDiscountCode = filterDiscounts.get(Decimal.valueOf(filterDiscountCode));
            }
        }
        return filterDiscountCode;
    }
    private static Boolean hasValue(Decimal fieldValue){
        return fieldValue!=null && fieldValue!=0;
    }
    private without sharing class saveUtility{
        private Map<String, Opportunity> generateOppMap(Map<String, Opportunity> oppMap){
            for(Opportunity opp : [
                SELECT Id, Name, Dealer__c, Dealer_Code__c, Dealer__r.Supplier_Number__c, AccountId, Account.CCAN__c, Account.SOURCE__c, 
                Account.Registry_Id__c, Account.CS_CustomerNo__c, Docusign_Customer_Signed_Date__c
                FROM Opportunity
                WHERE Id IN :oppMap.keySet() WITH SYSTEM_MODE
            ]){
                oppMap.put(opp.Id, opp);
            }
            return oppMap;
        }
        private List<String> getUsedSerialList(Map<String, String> serialNumberMap){
            List<String> usedSerials = new List<String>();
            for(CVA_EBS_Staging__c record : [
                SELECT Id, Serial_Number__c
                FROM CVA_EBS_Staging__c
                WHERE Serial_Number__c IN :serialNumberMap.values() WITH SYSTEM_MODE
            ]){
                usedSerials.add(record.Serial_Number__c);
            }
            return usedSerials;
        }
        //change
        private Map<String, String> generateOppToAccountIdMap(Map<String, Opportunity> oppMap, Map<String, String> cIdMap, Map<String, String> registryIdMap ){
            Map<String, String> oppToAccountIdMap = new Map<String, String>();
            Map<String, String> acctIdToCCANMap = new Map<String, String>();
            Map<String, String> acctIdToRegistryIdMap = new Map<String, String>();
            Map<String, Set<String>> ccanToAcctIdsMap = new Map<String, Set<String>>();
            Map<String, String> acctIdToCSCustNoMap = new Map<String, String>();
            Map<String, String> csCustNoToAcctIdsMap = new Map<String, String>();
            Map<String, String> acctIdToSourcedAcctId = new Map<String, String>();
            Map<String, String> cloneMap = new Map<String, String>();
            List<String> sourceDbs = GC_CVA_Utilities.getSettingList('Source Database', 'Aftermarket_Contract_Record_Type', null);
            //35550 release start
            Id aftermarketRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().
                get('Aftermarket_Prospect_Account_Type').getRecordTypeId();
            Boolean hasAftermarketProspects = false;
            
            for(String oppId : oppMap.keySet()){
                Opportunity opp = oppMap.get(oppId);
                if(opp!=null){
                    if(opp.Account.CCAN__c!=null){
                        Set<String> acctIds = ccanToAcctIdsMap.get(opp.Account.CCAN__c);
                        if(acctIds==null){
                            acctIds = new Set<String>();
                        }
                        acctIds.add(opp.AccountId);
                        ccanToAcctIdsMap.put(opp.Account.CCAN__c, acctIds);
                        acctIdToCCANMap.put(opp.AccountId, opp.Account.CCAN__c);
                    }
                    if(opp.Account.CS_CustomerNo__c!=null){
                        csCustNoToAcctIdsMap.put(opp.Account.CS_CustomerNo__c, opp.AccountId);
                        acctIdToCSCustNoMap.put(opp.AccountId, opp.Account.CS_CustomerNo__c);
                    }
                    if(opp.Account.Registry_ID__c!=null){
                        acctIdToRegistryIdMap.put(opp.AccountId, opp.Account.Registry_ID__c);
                    } else if(registryIdMap.get(opp.Id)!=null){
                        acctIdToRegistryIdMap.put(opp.AccountId, registryIdMap.get(opp.Id));
                    }
                    cloneMap.put(opp.AccountId, null);
                }
            }
            List<String> conditions = new List<String>();
            Set<String> ccanList = ccanToAcctIdsMap.keySet();
            Set<String> csCustNoList = csCustNoToAcctIdsMap.keySet();
            List<String> registryIdList = acctIdToRegistryIdMap.values();
            
            /*if(!ccanList.isEmpty()){
                conditions.add('CCAN__c IN :ccanList');
            }
            if(!csCustNoList.isEmpty()){
                conditions.add('CS_CustomerNo__c IN :csCustNoList');
            }
            if(!registryIdList.isEmpty()){
                conditions.add('Registry_ID__c IN :registryIdList');
            }*/
           // if(!conditions.isEmpty()){
                
               
           String query = 'SELECT  Id, CCAN__c, CS_CustomerNo__c, Registry_ID__c, SOURCE__c, RecordTypeId FROM Account WHERE SOURCE__c IN :sourceDBs';

           if(!ccanList.isEmpty() || !csCustNoList.isEmpty() || !registryIdList.isEmpty()){
                query += ' AND (';
                String COND = '';
                if (!ccanList.isEmpty()) {
                    query += 'CCAN__c IN :ccanList ';
                    COND = 'OR';
                }
                if (!csCustNoList.isEmpty()) {
                    query += COND + ' CS_CustomerNo__c IN :csCustNoList ';
                    COND = 'OR';
                }
                if (!registryIdList.isEmpty()) {
                    query += COND + ' Registry_ID__c IN :registryIdList ';
                }
                query += ')';
           }

                    
           /*String query = 'SELECT Id, CCAN__c, CS_CustomerNo__c, Registry_ID__c, SOURCE__c, RecordTypeId ' +
                    'FROM Account ' +
                    'WHERE SOURCE__c IN :sourceDBs AND (' +
                    String.escapeSingleQuotes(String.join(conditions, ' OR ')) + 
                    ')';*/
                query = String.escapeSingleQuotes(query);    
                for(Account acc : (List<Account>) Database.query(query)){
                    Boolean noMatchFound = true;
                    if(acc.CCAN__c!=null){
                        if(acctIdToCCANMap.get(acc.Id)==acc.CCAN__c){
                            acctIdToSourcedAcctId.put(acc.Id, acc.Id); // the oppt'y account has the right source DB
                            cloneMap.remove(acc.Id); // no need to clone it
                            noMatchFound = false;
                        } else {
                            Set<String> acctIds = ccanToAcctIdsMap.get(acc.CCAN__c);
                            if(acctIds!=null && !acctIds.isEmpty()){
                                for(String acctId : acctIds){
                                    acctIdToSourcedAcctId.put(acctId, acc.Id); // use the existing account with the right source DB
                                    cloneMap.remove(acctId); // no need to clone the oppty's account
                                    noMatchFound = false;
                                }
                            }
                        }
                    } 
                    if(acc.Registry_ID__c!=null && noMatchFound){
                        if(acctIdToRegistryIdMap.get(acc.Id)==acc.Registry_ID__c){
                            acctIdToSourcedAcctId.put(acc.Id, acc.Id); // the oppt'y account has the right source DB
                            cloneMap.remove(acc.Id); // no need to clone it
                            noMatchFound = false;
                        } else if(acctIdToRegistryIdMap.values().contains(acc.Registry_ID__c)){
                            for(String acctId : acctIdToRegistryIdMap.keySet()){
                                String regId = acctIdToRegistryIdMap.get(acctId);
                                if(regId==acc.Registry_ID__c){ // a CFAS account exists with the same RegistryId as CS sent
                                    acctIdToSourcedAcctId.put(acctId, acc.Id);
                                    cloneMap.remove(acctId); // no need to clone the oppty's account
                                    noMatchFound = false;
                                    break;
                                }
                            }
                        }
                    } 
                    if(acc.CS_CustomerNo__c!=null && acctIdToCSCustNoMap.get(acc.Id)==acc.CS_CustomerNo__c && noMatchFound){
                        acctIdToSourcedAcctId.put(acc.Id, acc.Id); // the oppt'y account has the right source DB
                        cloneMap.remove(acc.Id); // no need to clone it
                        noMatchFound = false;
                    }
                    //35550 change 
                    if(!noMatchFound && acc.RecordTypeId==aftermarketRecTypeId){
                        hasAftermarketProspects = true;
                    }
                }
           // }
            if(!cloneMap.isEmpty()){
                List<Account> accountsToAdd = new List<Account>();
                List<String> parentIds = new List<String>();
                Map<Id, Id> newAcctIds = new Map<Id, Id>();
                for(Account acc : [
                    SELECT Id, Name, BillingStreet, BillingCity, BillingState, BillingPostalCode, RecordTypeId, 
                    SOURCE__c, Account_Ship_To_Address1__c, Account_Ship_To_City__c, Account_Ship_To_Country__c, 
                    Account_Ship_To_County__c, Account_Ship_To_Region__c, Account_Ship_To_State_Province__c, 
                    Account_Ship_To_Zip_Postal_Code__c, CCAN__c, Registry_ID__c
                    FROM Account WHERE Id IN :cloneMap.keySet() WITH SYSTEM_MODE
                ]){
                    accountsToAdd.add(
                        new Account(
                            Name = acc.Name,
                            Account_Country__c = acc.Account_Ship_To_Country__c,
                            SOURCE__c = sourceDbs[0],
                            RecordTypeId = aftermarketRecTypeId,
                            BillingStreet = acc.Account_Ship_To_Address1__c,
                            BillingCity = acc.Account_Ship_To_City__c,
                            BillingState = acc.Account_Ship_To_State_Province__c,
                            BillingPostalCode = acc.Account_Ship_To_Zip_Postal_Code__c,
                            CCAN__c = acc.CCAN__c,
                            Registry_ID__c = acctIdToRegistryIdMap.get(acc.Id)
                        )
                    );
                    parentIds.add(acc.Id);
                }
                List<Database.SaveResult> results = Database.insert(accountsToAdd, false);
                Integer i = 0;
                for(Database.SaveResult sr : results){
                    if(sr.isSuccess()){
                        newAcctIds.put(sr.getId(), parentIds[i]);
                    }
                    i+=1;
                }
                if(!newAcctIds.isEmpty()){
                    for(Account acc : [
                        SELECT Id, CCAN__c, Registry_ID__c
                        FROM Account WHERE Id IN :newAcctIds.keySet() WITH SYSTEM_MODE
                    ]){
                        if(newAcctIds.get(acc.Id)!=null){
                            acctIdToSourcedAcctId.put(newAcctIds.get(acc.Id), acc.Id);
                            cloneMap.remove(newAcctIds.get(acc.Id));
                        }
                    }
                    hasAftermarketProspects = true;
                }
            }
            if(hasAftermarketProspects){
                this.scheduleCleanupBatch();
            }
            for(Opportunity opp : oppMap.values()){
                if(opp!=null){
                    String accId = opp.AccountId;
                    oppToAccountIdMap.put(opp.Id, acctIdToSourcedAcctId.get(accId));
                }
            }
            return oppToAccountIdMap;
        }
        private Map<String, List<Contact>> getAccountIdToContactListMap(List<String> acctIds){
            Map<String, List<Contact>> accountIdToContactListMap = new Map<String, List<Contact>>();
            for(String acctId : acctIds){
                accountIdToContactListMap.put(acctId, new List<Contact>());
            }
            for(Contact c : [
                SELECT Id, FirstName, LastName, Phone, MobilePhone, Email, AccountId
                FROM Contact 
                WHERE AccountId IN :acctIds WITH SYSTEM_MODE
            ]){
                List<Contact> cList = accountIdToContactListMap.get(c.AccountId);
                cList.add(c);
                accountIdToContactListMap.put(c.AccountId, cList);
            }
            return accountIdToContactListMap;
        }
        private void updateOpportunities(List<Opportunity> oppsToUpdate){
            Database.update(oppsToUpdate, System.AccessLevel.SYSTEM_MODE);
        }
        
        //35550 change start
        private void scheduleCleanupBatch(){
            List<String> statusList = new List<String>{'Holding','Queued','Preparing','Processing'};
                List<AsyncApexJob> alreadyScheduledJobs = [SELECT Id FROM AsyncApexJob
                                                           WHERE JobType='BatchApex'
                                                           AND ApexClass.Name = 'GC_CVA_AftermarketProspectCleanupBatch'
                                                           AND Status IN :statusList WITH SYSTEM_MODE];
            if(alreadyScheduledJobs.isEmpty()) {
                Integer jobCount = (Integer) [SELECT COUNT() FROM CronTrigger WHERE CronJobDetail.Name = :aftermarketProspectCleanupScheduleName];
                if (jobCount == 0) {
                    GC_CVA_AftermarketProspectCleanupBatch ipbObj = new GC_CVA_AftermarketProspectCleanupBatch();
                    if (Test.isRunningTest()) {
                        Database.executeBatch(ipbObj, ipbObj.maxBatchSize());
                    } else {
                        try{
                            System.scheduleBatch(ipbObj, aftermarketProspectCleanupScheduleName, 1, ipbObj.maxBatchSize());
                        }catch(Exception e){}
                    }
                }
            }
        }
    }
    //35550 change end
    global inherited sharing class GC_CVA_CreateOKSStageException extends Exception{}
}