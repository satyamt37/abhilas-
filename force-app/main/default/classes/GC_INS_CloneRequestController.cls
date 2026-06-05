/**
 * @description       : Added Clone functionaltiy on the RequestObject.
 * @author            : Udhay
 * @last modified on  : 04-18-2025
 * @history           : US 64937
 * Profile            : Internal User
 **/

public with sharing class GC_INS_CloneRequestController {
  @AuraEnabled
  public static Id cloneRequestwithRelatedList(Id reqID) {
    Id sanitizedReqId = String.escapeSingleQuotes(reqID);
    Request__c cloned;
    Id clonedReqId = null;
    try {
      //Clone - Request Object Record
      List <Request__c> reqAdd = new List <Request__c> ();
      String getRequestFlds = getAllFieldsForObject('Request__c');
      String query = 'SELECT ' + getRequestFlds + ' FROM Request__c WHERE Id = :reqId LIMIT 1';
      Map<String, Object> bindVars = new Map<String, Object>{
          'reqId' => sanitizedReqId
      };
      Request__c original = (Request__c) Database.queryWithBinds(query, bindVars, AccessLevel.USER_MODE);
      cloned = original.clone(false, true, false, false); // copy the record 
      cloned.Submitted_Date__c = Datetime.now();
      cloned.Payment_Method__c = null;
      cloned.Borrowed_Equip_Premium__c = null;
      cloned.Customer_Signed__c = null;
      cloned.Quote_Delivered__c = null;
      cloned.Customer_Declined__c = null;
      cloned.Employee_Tools_Premium__c = null;
      cloned.More_Information_Needed__c = null;
      cloned.Insurance_Premium__c = null;

      reqAdd.add(cloned);
      
      if (Schema.sObjectType.Request__c.isCreateable()) {
          SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, reqAdd);
          List<Request__c> lstreqId = securityDecision.getRecords();
          if (!lstreqId.isEmpty()) {
              try {
                  insert lstreqId;
                  clonedReqId = lstreqId[0].Id;  
              } catch (System.DmlException dmlEx) {
                  System.debug('DML Exception occurred: ' + dmlEx);
                  throw new AuraHandledException('Access Denied: You do not have permission to clone these records: ' + dmlEx.getMessage());
              }
          }
      } else {
            throw new AuraHandledException('Access Denied: User does not have Create permission for Request__c.');
      }

      //Clone - Asset Object Records
      //String getAstFlds = getAllFieldsForObject('Asset__c');
      //String astQuery = 'SELECT ' + getAstFlds + ' FROM Asset__c WHERE Request_Name__c = :sanitizedReqId with USER_MODE';
      //List<Asset__c> relatedAst = (List<Asset__c>) Database.query(astQuery);
      List < Asset__c > relatedAst = [select Account__c, Dealer_Name__c, RecordTypeId, Make__c, Insurance_Equip_Description__c, Year__c, SerialNumber__c, Model__c, State_Location__c, Insured_Value__c, Insurance_Deductible__c, Request_Name__c, gc_INS_Logging__c, gc_INS_Outstanding_Loan__c, Loss_Payee_Name__c, Loss_Payee_City__c, Loss_Payee_State__c, Loss_Payee_Country__c, Loss_Payee_Street_Address__c, Loss_Payee_Zip__c, gc_INS_AntiTheft_Devices__c, Theft_Prevention_Description__c, Extinguishers__c, Automatic_Fire_Suppression_Devices__c, No_Fire_Suppression_Devices__c, Suppression_Device_Type__c, Fire_Loss_Prevention__c, gc_INS_Dealer_Maintenance_CSAs__c, Maintained_By__c, Other_Maintained_By__c, gc_INS_Operator_Training__c, Nonconstruction_Operations__c, Equipment_Experience_Years__c from Asset__c where Request_Name__c =: sanitizedReqId with USER_MODE];
      if (relatedAst.size() > 0) {
        List <Asset__c> clonedAssets = new List < Asset__c > ();
        for (Asset__c con: relatedAst) {
          Asset__c clonedCon = con.clone(false, true, false, false);
          clonedCon.Request_Name__c = clonedReqId;
          clonedCon.Insurance_Premium_Amount__c = null;
          clonedAssets.add(clonedCon);
        }
        if (!clonedAssets.isEmpty()) {
          SObjectAccessDecision securityDecisionAst = Security.stripInaccessible(AccessType.CREATABLE, clonedAssets);
          try {
            insert securityDecisionAst.getRecords();
          } catch (System.DmlException dmlEx) {
            System.debug('DML Exception occurred: ' + dmlEx);
            throw new AuraHandledException('Access Denied: You do not have permission to clone these records:' + dmlEx.getMessage());
          }
        }
      }

      //Clone - Loss Object Records
      List<Loss__c> relatedLoss = [SELECT Account__c,GC_INS_Amount_of_Loss__c,Amount_of_Loss__c,GC_INS_Cause_of_Loss__c,Cause_of_Loss__c,GC_INS_Date_of_Loss__c,Date_of_Loss__c,GC_INS_Equipment_Involved__c,Equipment_Involved__c,GC_INS_Future_Loss_Prevention__c,Future_Loss_Prevention__c,GC_INS_Information_on_losses__c,Information_on_losses__c, Name,RecordTypeId,Request_Number__c,GC_INS_Sustained_Damage__c,Sustained_Damage__c FROM Loss__c WHERE Request_Number__c = :sanitizedReqId with USER_MODE];
      if (relatedLoss.size() > 0) {
        List <Loss__c> clonedLoss = new List <Loss__c> ();
        for (Loss__c con: relatedLoss) {
          Loss__c clonedCon = con.clone(false, true, false, false);
          clonedCon.Request_Number__c = clonedReqId;
          clonedLoss.add(clonedCon);
        }
        if (!clonedLoss.isEmpty()) {
          SObjectAccessDecision securityDecisionloss = Security.stripInaccessible(AccessType.CREATABLE, clonedLoss);
          try {
            insert securityDecisionloss.getRecords();
          } catch (System.DmlException dmlEx) {
            System.debug('DML Exception occurred: ' + dmlEx);
            throw new AuraHandledException('Access Denied: You do not have permission to clone these records:' + dmlEx.getMessage());
          }
        }
      }
      //Clone - Sanction Object Record
      List <OFAC_Result__c> ofacAdd = new List < OFAC_Result__c > ();
      //String getOFACFlds = getAllFieldsForObject('OFAC_Result__c');
      //String ofacQuery = 'SELECT ' + getOFACFlds + ' FROM OFAC_Result__c WHERE Request__c = :sanitizedReqId with USER_MODE';
      //List<OFAC_Result__c> relatedofac = (List<OFAC_Result__c>) Database.query(ofacQuery);
      List <OFAC_Result__c> relatedofac = [select Address__c, Business_Individual__c, Date__c, Date_Resolved__c, Message__c, Name__c, OFAC_Fail__c, Name, Request__c, Resolution_Comments__c, Resolved__c, Resolved_By__c, Status__c from OFAC_Result__c WHERE Request__c =: sanitizedReqId with USER_MODE];
      if (relatedofac.size() > 0) {
        OFAC_Result__c clonedofac = relatedofac[0].clone(false, false, false, false);
        clonedofac.Request__c = clonedReqId;
        ofacAdd.add(clonedofac);
        SObjectAccessDecision securityDecisionofac = Security.stripInaccessible(AccessType.CREATABLE, ofacAdd);
        try {
          insert securityDecisionofac.getRecords();
        } catch (System.DmlException dmlEx) {
          System.debug('DML Exception occurred: ' + dmlEx);
          throw new AuraHandledException('Access Denied: You do not have permission to clone these records:' + dmlEx.getMessage());
       }
      }

      //Clone - Files 
      Set <Id> contentDocumentIds = new Set <Id> ();
      List < ContentVersion > newVersions = new List < ContentVersion > ();
      Map < Id, ContentVersion > latestVersionsMap = new Map < Id, ContentVersion > ();
      List < ContentDocumentLink > originalLinks = [SELECT ContentDocumentId, LinkedEntityId, ShareType, Visibility FROM ContentDocumentLink WHERE LinkedEntityId =: sanitizedReqId with USER_MODE];
      for (ContentDocumentLink link: originalLinks) {
        contentDocumentIds.add(link.ContentDocumentId);
      }
      if (contentDocumentIds.size() > 0) {
        for (ContentVersion cv: [SELECT Id, ContentDocumentId, Title, PathOnClient, VersionData FROM ContentVersion WHERE ContentDocumentId IN: contentDocumentIds AND IsLatest = true with USER_MODE]) {
          latestVersionsMap.put(cv.ContentDocumentId, cv);
        }
        for (ContentDocumentLink link: originalLinks) {
          if (latestVersionsMap.containsKey(link.ContentDocumentId)) {
            ContentVersion cv = latestVersionsMap.get(link.ContentDocumentId);
            ContentVersion newCV = new ContentVersion();
            newCV.ContentDocumentId = cv.ContentDocumentId;
            newCV.Title = cv.Title;
            newCV.PathOnClient = cv.PathOnClient;
            newCV.VersionData = cv.VersionData;
            newVersions.add(newCV);
          }
        }
        //insert files thru the inner class  
        GC_INS_CloneRequestController.cloneInsertWithoutShare qr = new GC_INS_CloneRequestController.cloneInsertWithoutShare();
        qr.insertFiles(clonedReqId,  newVersions);
      }
      return clonedReqId;

    } catch (Exception e) {
      System.debug('Exception occurred: ' + e); // Logs the exception message
      throw new AuraHandledException('Clone Error' + e.getMessage());
    }

  }

  public static String getAllFieldsForObject(String objectName) {
    Map <String, Schema.SObjectField > fieldsMap = Schema.getGlobalDescribe().get(objectName).getDescribe().fields.getMap();
    List <String> accessibleFields = new List <String> ();
    for (String fieldName: fieldsMap.keySet()) {
      if (fieldsMap.get(fieldName).getDescribe().isAccessible() && fieldsMap.get(fieldName).getDescribe().isCreateable()) {
        accessibleFields.add(fieldName);
      }
    }
    return String.join(accessibleFields, ',');
  }
 
  private without sharing class cloneInsertWithoutShare {
      private cloneInsertWithoutShare(){}
      private  void insertFiles( Id clonedReqId, List <ContentVersion> newVersions){
          SObjectAccessDecision securityDecisionversions = Security.stripInaccessible(AccessType.CREATABLE, newVersions);
          System.debug(securityDecisionversions.getRemovedFields());
          try {
              insert securityDecisionversions.getRecords();
          } catch (System.DmlException dmlEx) {
              System.debug('DML Exception occurred: ' + dmlEx);
              throw new AuraHandledException('Access Denied: You do not have permission to clone these records:' + dmlEx.getMessage());
          }
         
          List < ContentDocumentLink > newLinks = new List < ContentDocumentLink > ();
          for (ContentVersion newCV: newVersions) {
              newLinks.add(new ContentDocumentLink(ContentDocumentId = newCV.ContentDocumentId, LinkedEntityId = clonedReqId, ShareType = 'V', Visibility = 'AllUsers'));
          }
          SObjectAccessDecision securityDecisionlinks = Security.stripInaccessible(AccessType.CREATABLE, newLinks);
          try {
              insert securityDecisionlinks.getRecords();
          } catch (System.DmlException dmlEx) {
              System.debug('DML Exception occurred: ' + dmlEx);
              throw new AuraHandledException('Access Denied: You do not have permission to clone these records:' + dmlEx.getMessage());
          }
      }
  }
}