public with sharing class GC_INS_EquipmentController {
  
  public static GC_INS_RequestModels.INSRequest getEquipments(Id requestId) {
    try {
      Request__c request = [
        SELECT Id, Requested_Term__c, Policy_Number__c, gc_INS_Current_CIC_Policy__c
        FROM Request__c
        WHERE Id = :String.escapeSingleQuotes(requestId)  WITH USER_MODE 
      ];
      GC_INS_RequestModels.INSRequest request1 = new GC_INS_RequestModels.INSRequest();
      GC_INS_RequestModels.INSPolicyDetails policyDetail = new GC_INS_RequestModels.INSPolicyDetails();
      policyDetail.hasInsurance = request.gc_INS_Current_CIC_Policy__c;
      policyDetail.policyTerm = request.Requested_Term__c;
      policyDetail.policyNumber = request.Policy_Number__c;
      request1.policyDetails = policyDetail;
      Integer count = 1;
      List<Asset__c> equipments = new List<Asset__c>([
        SELECT Id, Make__c, Model__c, Year__c, Insurance_Equip_Description__c, SerialNumber__c, Insured_Value__c,
            Insurance_Deductible__c, Loss_Payee_Name__c, Loss_Payee_City__c, Loss_Payee_Country__c, Loss_Payee_State__c, 
            Loss_Payee_Street_Address__c, Loss_Payee_Zip__c, gc_INS_Logging__c, gc_INS_Outstanding_Loan__c, State_Location__c,
            gc_INS_AntiTheft_Devices__c, Theft_Prevention_Description__c, Automatic_Fire_Suppression_Devices__c, No_Fire_Suppression_Devices__c,
            Extinguishers__c, Fire_Loss_Prevention__c, Maintained_By__c, Other_Maintained_By__c, gc_INS_Operator_Training__c,
            Nonconstruction_Operations__c, gc_INS_Dealer_Maintenance_CSAs__c, Equipment_Experience_Years__c
          FROM Asset__c
          WHERE Request_Name__c = :request.Id
          WITH USER_MODE
        ]
      );

      if (!equipments.isEmpty()) {
        for (Asset__c ass : equipments) {
          GC_INS_RequestModels.INSEquipment equipmentRecord = new GC_INS_RequestModels.INSEquipment();
          equipmentRecord.sRecordId = ass.id;
          equipmentRecord.make = ass.Make__c;
          equipmentRecord.year = ass.Year__c;
          equipmentRecord.model = ass.Model__c;
          equipmentRecord.description = ass.Insurance_Equip_Description__c;
          equipmentRecord.serialNo = ass.SerialNumber__c;
          equipmentRecord.lossPayeeName = ass.State_Location__c;
          equipmentRecord.insuredValue = String.valueOf(ass.Insured_Value__c);
          equipmentRecord.deductible = ass.Insurance_Deductible__c;
          equipmentRecord.lossPayeeName2 = ass.Loss_Payee_Name__c;
          equipmentRecord.citySelected = ass.Loss_Payee_City__c;
          equipmentRecord.selectedState = ass.Loss_Payee_State__c;
          equipmentRecord.selectedCountry = ass.Loss_Payee_Country__c;
          equipmentRecord.zipCode = ass.Loss_Payee_Zip__c;
          equipmentRecord.streetAddress = ass.Loss_Payee_Street_Address__c;
          equipmentRecord.antitheft = ass.gc_INS_AntiTheft_Devices__c;
          equipmentRecord.equipmentTheft = ass.Theft_Prevention_Description__c;
          List<String> fireSuppressionList = new List<String>();
          if(ass.Automatic_Fire_Suppression_Devices__c){
              fireSuppressionList.add('Yes - Automatic Fire Suppression Devices');
          }
          if(ass.No_Fire_Suppression_Devices__c){
              fireSuppressionList.add('No');
          }
          if(ass.Extinguishers__c){
              fireSuppressionList.add('Yes - Extinguishers');
          }
          equipmentRecord.fireSuppression = fireSuppressionList;
          equipmentRecord.riskOfFire = ass.Fire_Loss_Prevention__c;
          equipmentRecord.whoMaintains = ass.Maintained_By__c;
          equipmentRecord.maintennaceMethod = ass.Other_Maintained_By__c;
          equipmentRecord.operatorTraining = ass.gc_INS_Operator_Training__c;
          equipmentRecord.constructionOPerations = ass.Nonconstruction_Operations__c;
          equipmentRecord.maintenanceOfEquipment = ass.gc_INS_Dealer_Maintenance_CSAs__c;
          equipmentRecord.yearExperience = ass.Equipment_Experience_Years__c;
          equipmentRecord.loggingMachineYes = ass.gc_INS_Logging__c == 'Yes'
            ? true
            : false;
          equipmentRecord.loggingMachineNo = ass.gc_INS_Logging__c == 'No'
            ? true
            : false;
          equipmentRecord.loggingMachine = ass.gc_INS_Logging__c;
          equipmentRecord.cardId = String.valueOf(count);
          equipmentRecord.outstandingLoan = ass.gc_INS_Outstanding_Loan__c;
          equipmentRecord.showLossPayeeSec = ass.gc_INS_Outstanding_Loan__c ==
            'Yes'
            ? true
            : false;
          equipmentRecord.showLossPayeeSecYes = ass.gc_INS_Outstanding_Loan__c ==
            'Yes'
            ? true
            : false;
          equipmentRecord.showLossPayeeSecNo = ass.gc_INS_Outstanding_Loan__c ==
            'No'
            ? true
            : false;
          Map<String, GC_INS_RequestModels.INSEquipment> mapOfEquipment = new Map<String, GC_INS_RequestModels.INSEquipment>();
          mapOfEquipment.put('equipData', equipmentRecord);
          request1.equipment.add(mapOfEquipment);
          count++;
        }
      } else {
        GC_INS_RequestModels.INSEquipment equipmentRecord = new GC_INS_RequestModels.INSEquipment();
        Map<String, GC_INS_RequestModels.INSEquipment> mapOfEquipment = new Map<String, GC_INS_RequestModels.INSEquipment>();
        equipmentRecord.cardId = String.valueOf(count);
        mapOfEquipment.put('equipData', equipmentRecord);
        request1.equipment.add(mapOfEquipment);
      }

      return request1;
    } catch (Exception e) {
      System.debug('Exception thrown :::: ' + e.getMessage());
      System.debug('Exception line :::: ' + e.getLineNumber());
      throw new AuraHandledException(e.getMessage());
    }
  }
    
  @AuraEnabled
  public static string saveEquipments(String request, Boolean isSubmit) {
    String status ='';
    try{
        GC_INS_RequestModels.EquipmentWrapper objRequest = (GC_INS_RequestModels.EquipmentWrapper) JSON.deserialize(
          request,
          GC_INS_RequestModels.EquipmentWrapper.class
        );
        List<Request__c> req = [SELECT Id, Account__c, Dealer_Name__c, Dealer_Code__c FROM Request__c WHERE Id = :String.escapeSingleQuotes(objRequest.id) WITH USER_MODE];
        if(req.isEmpty()){
            throw new GC_INS_Utility.GC_INS_Exception();
        }
        GC_INS_EquipmentController.HandleSave obj = new GC_INS_EquipmentController.HandleSave();
        status = obj.saveEquipmentData(objRequest, req[0], isSubmit);
        //generate PDF
        if (status == 'success' && isSubmit) {
          GC_INS_RequestLetterController.getRequestPDFGenerateIdinFuture(req[0].id);
        }
     } catch (Exception ex) {
      System.debug('Exception thrown :::: ' + ex.getMessage());
      System.debug('Exception line :::: ' + ex.getLineNumber());
      throw new AuraHandledException(ex.getMessage());
    }
    return status;
  }

  @AuraEnabled(cacheable=true)
  public static List<GC_INS_RequestModels.SelectOption> getDeductibleList() {
    List<GC_INS_RequestModels.SelectOption> options = new List<GC_INS_RequestModels.SelectOption>();
      try{
    Schema.DescribeFieldResult fieldResult = Asset__c.Insurance_Deductible__c.getDescribe();
    List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
    for (Schema.PicklistEntry p : ple) {
      options.add(new GC_INS_RequestModels.SelectOption(p.getValue(), p.getLabel()));
    }
     } catch (Exception ex) {
      System.debug('Exception thrown :::: ' + ex.getMessage());
      System.debug('Exception line :::: ' + ex.getLineNumber());
      throw new AuraHandledException(ex.getMessage());
    }
    return options;
  }

  @Testvisible
  private without sharing class HandleSave { //using without sharing so we don't have to grant edit on assets
    public String saveEquipmentData(GC_INS_RequestModels.EquipmentWrapper objRequest, Request__c reqDetails, Boolean isSubmit) {
      try{
        List<Asset__c> equipments = new List<Asset__c>();
        GC_INS_Utility.validateIds validIds = new GC_INS_Utility.validateIds(reqDetails.Id, null, null, null);
        Request__c requestRec = new Request__c();
        requestRec.Id = validIds.reqId;
        requestRec.gc_INS_Current_CIC_Policy__c = objRequest.hasCurrentPolicy;
        requestRec.Requested_Term__c = objRequest.policyTerm;
        requestRec.Policy_Number__c = objRequest.policyNumber;
        requestRec.Partial_Data_Saved__c = true;
        requestRec.Request_Status__c = isSubmit
          ? ConstantsHandler.PENDING_UNDERWRITING
          : ConstantsHandler.REQUEST_PROGRESS;
          GC_INS_Utility.SecureSave ssv = new GC_INS_Utility.SecureSave(AccessLevel.USER_MODE);
          try{
              ssv.doUpdate(requestRec);    
          } catch(Exception e1){
              throw new AuraHandledException(e1.getMessage());
          }
        //update requestRec;
        for (GC_INS_RequestModels.EquipmentItem obj : objRequest.equipment) {
          Asset__c equipment = new Asset__c();
          system.debug('########'+obj);
          equipment.Id = obj.sRecordId != null ? obj.sRecordId : null;
          //Saving account and dealer from request object 
          equipment.Account__c = reqDetails.Account__c;
          if(reqDetails.Dealer_Name__c!=null) {
            equipment.Dealer_Name__c = reqDetails.Dealer_Name__c;
          }
          equipment.RecordTypeId = GC_INS_Utility.insuranceEquipRTId;
          equipment.Make__c = obj.make;
          equipment.Insurance_Equip_Description__c = obj.description;
          equipment.Year__c = obj.year;
          equipment.SerialNumber__c = obj.serialNo;
          equipment.Model__c = obj.model;
          equipment.State_Location__c = obj.lossPayeeName;
          equipment.Insured_Value__c = String.isNotBlank(obj.insuredValue) ? Decimal.valueOf(obj.insuredValue) : null;
          equipment.Insurance_Deductible__c = obj.deductible;
          equipment.Request_Name__c = objRequest.id;
          equipment.gc_INS_Logging__c = obj.loggingMachine;
          equipment.gc_INS_Outstanding_Loan__c = obj.outstandingLoan;
          if (obj.showLossPayeeSection != null && obj.showLossPayeeSection) {
            equipment.Loss_Payee_Name__c = obj.lossPayeeName2;
            equipment.Loss_Payee_City__c = obj.citySelected;
            equipment.Loss_Payee_State__c = obj.selectedState;
            if(String.isNotBlank(obj.selectedCountry)) {
                equipment.Loss_Payee_Country__c = obj.selectedCountry;
            }
            equipment.Loss_Payee_Street_Address__c = obj.streetAddress;
            equipment.Loss_Payee_Zip__c = obj.zipCode;
          }
          equipment.gc_INS_AntiTheft_Devices__c = obj.antitheft;
          equipment.Theft_Prevention_Description__c = obj.equipmentTheft;
          if (obj.antitheft == 'Yes') {
            equipment.Theft_Prevention_Description__c = '';
          }
          string fireSuppressionStr = obj.fireSuppression != null ? String.Join(obj.fireSuppression,',') : '';
          equipment.Extinguishers__c = false;
          equipment.Automatic_Fire_Suppression_Devices__c = false;
          equipment.No_Fire_Suppression_Devices__c = false;
          if (fireSuppressionStr.contains('Yes - Extinguishers')) {
            equipment.Suppression_Device_Type__c = 'Yes - Extinguishers';
            equipment.Extinguishers__c = true;
          }  
          if (fireSuppressionStr.contains('Yes - Automatic Fire Suppression Devices')) {
          equipment.Suppression_Device_Type__c = 'Yes - Automatic Fire Suppression Devices';
          equipment.Automatic_Fire_Suppression_Devices__c = true;
          }
          if (fireSuppressionStr.contains('No')) {
            equipment.Suppression_Device_Type__c = 'No';
            equipment.No_Fire_Suppression_Devices__c = true; 
          }
          equipment.Fire_Loss_Prevention__c = obj.riskOfFire;
          if (equipment.Suppression_Device_Type__c != 'No') {
            equipment.Fire_Loss_Prevention__c = '';
          }
          equipment.gc_INS_Dealer_Maintenance_CSAs__c = obj.maintenanceOfEquipment;
          if (equipment.gc_INS_Dealer_Maintenance_CSAs__c == 'Yes') {
            equipment.Maintained_By__c = '';
          }
          equipment.Other_Maintained_By__c = obj.maintennaceMethod;

          equipment.Maintained_By__c = obj.whoMaintains;
          if (obj.whoMaintains == 'Self' || obj.whoMaintains == 'Employees' || obj.whoMaintains == 'Repair Shop') {
            equipment.Other_Maintained_By__c = '';
          }
          equipment.gc_INS_Operator_Training__c = obj.operatorTraining;
          equipment.Nonconstruction_Operations__c = obj.constructionOPerations;
          equipment.Equipment_Experience_Years__c = obj.yearExperience;
          equipments.add(equipment);
        }

        if (objRequest.equipmentToDelete != null) {
          Set<Id> equipmentsIdToDelete = new Set<Id>(
            objRequest.equipmentToDelete
          );
          GC_INS_EquipmentController.HandleSave obj = new GC_INS_EquipmentController.HandleSave();
          obj.deleteEquipments(equipmentsIdToDelete);
        }

        if (!equipments.isEmpty()){
          // doing upsert in system mode to avoid having to grant insert/edit access to the Asset__c object
          Database.upsert(equipments,System.AccessLevel.SYSTEM_MODE);
        }
        return 'success';
      } catch (Exception e) {
        System.debug('gmessage===> ' + e.getMessage());
        System.debug('line Number===> ' + e.getLineNumber());
        throw new AuraHandledException(e.getMessage());
      }
    }

    public void deleteEquipments(Set<Id> equipmentToDelete) {
      try {
      List<Asset__c> equipmentsToDelete = [
          SELECT Id
          FROM Asset__c
          WHERE Id IN :equipmentToDelete AND RecordTypeId = :GC_INS_Utility.insuranceEquipRTId WITH USER_MODE
      ];
      if (!equipmentsToDelete.isEmpty()) {
          // doing delete in system mode to avoid having to grant delete access to the Asset__c object
          Database.DeleteResult[] drList = Database.delete(
              equipmentsToDelete,
              false, System.AccessLevel.SYSTEM_MODE
          );
      }
      } catch (Exception e) {
      System.debug('e.getMessage() ' + e.getMessage());
      System.debug('e.getLineNumber() ' + e.getLineNumber());
      throw new AuraHandledException(e.getMessage());
      }
    }
  }
}