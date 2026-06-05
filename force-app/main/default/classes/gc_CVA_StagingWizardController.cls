public with sharing class gc_CVA_StagingWizardController {
  public static String BILL_TO = GC_CVA_Utilities.getSetting(
    'Field',
    'Site Use - Bill',
    null
  );
  public static String SHIP_TO = GC_CVA_Utilities.getSetting(
    'Field',
    'Site Use - Ship',
    null
  );
  public static String INSTALL_AT = GC_CVA_Utilities.getSetting(
    'Field',
    'Site Use - Install',
    null
  );
  @AuraEnabled
  public static List<CVA_EBS_Staging__c> getCVAEBSStaging(String recordId) {
    List<CVA_EBS_Staging__c> staging = [
      SELECT
        Id,
        Account_Name__r.RecordType.Name,
        Account_Name__c,
        name,
        Ship_To_Address_Line_1__c,
        Ship_To_Address_Line_2__c,
        Ship_To_City__c,
        Ship_To_State__c,
        Ship_To_Zip_Postal_Code__c,
        Bill_To_Address_Line_1__c,
        Bill_To_Address_Line_2__c,
        Bill_To_City__c,
        Bill_To_Location_ID__c,
        Bill_To_State__c,
        Bill_To_Zip_Postal_Code__c,
        Install_At_Address_Line_1__c,
        Install_At_Address_Line_2__c,
        Install_At_City__c,
        Install_At_Location_ID__c,
        Install_At_State__c,
        Install_At_Zip_Postal_Code__c,
        Quote_Source__c,
        Serial_Number__c,
        Machine_Status__c,
        Starting_Interval_Position__c,
        Effective_Date__c,
        Model__c,
        Term__c,
        CVA_Hours__c,
        Digital_Service__c,
        Generation__c,
        PM_Description__c,
        CVA_Starting_Hours__c,
        Equipment_Configuration__c,
        Contract_Type__c,
        CVA_Price__c,
        Customer_Deposit__c,
        Current_Oracle_Price__c,
        Customer_Price_Adjustment__c,
        Customer_Price_Adjustment_Reason__c,
        Revenue_Adjustment__c,
        Revenue_Adjustment_Reason__c,
        Internal_Adjustment__c,
        Internal_Adjustment_Reason__c,
        Sales_Tax_Adjustment__c,
        Sales_Tax_Adjustment_Reason__c,
        CVA_City_Tax__c,
        CVA_County_Tax__c,
        CVA_District_Tax__c,
        CVA_State_Tax__c,
        CVA_Total_Taxes__c,
        CVA_Price_Validation__c,
        Billing_Party_Validation__c,
        Validation_Balance__c,
        FPD_Discount__c,
        Dealer_Discount__c,
        Merchandising__c,
        Customer_Cost__c,
        Billing_Party_Total__c,
        Quote_Name__r.Equipment_Status__c,
        Opportunity_Name__r.Transaction_Status__c,
        Sales_Channel__c,
        Ship_To_County__c,
        Bill_To_County__c,
        Install_At_County__c,
        CVA_Source__c,
        Dealer_Name__c,
        Dealer_Name__r.Name,
        Dealer_Name__r.Dealer_Code_Del__c,
        Dealer_Supplier_Number__c
      FROM CVA_EBS_Staging__c
      WHERE id = :recordId
      WITH USER_MODE
      LIMIT 1
    ];
    //System.debug(staging[0].Generation__c);
    return staging;
  }
  @AuraEnabled
  public static List<TA_Country__c> getCountryDetails(String recordId) {
      List<sobject> stagingRec = AccessControllUtil.AccessCheck(recordId);
      if (stagingRec.size() == 0){
          throw new AuraHandledException('Access denied');
      }
    List<TA_Country__c> county = new List<TA_Country__c>();
    List<CVA_EBS_Staging__c> staging = [
      SELECT Dealer_Name__r.Account_Country__c
      FROM CVA_EBS_Staging__c
      WHERE id = :recordId
      WITH USER_MODE
      LIMIT 1
    ];
    if (!staging.isEmpty()) {
      county = [
        SELECT id, Name, gc_cva_Serial_No_Reg__c
        FROM TA_Country__c
        WHERE NAME = :staging[0].Dealer_Name__r.Account_Country__c WITH USER_MODE
      ];
    }
    return county;
  }
  @AuraEnabled(cacheable=false)
  public static List<CVA_EBS_Staging__c> getGenerationField(String recordId) {
    List<CVA_EBS_Staging__c> returnList = [
      SELECT
        Id,
        Generation__c,
        CVA_Price__c,
        Customer_Deposit__c,
        Current_Oracle_Price__c,
        Customer_Price_Adjustment__c,
        Customer_Price_Adjustment_Reason__c,
        Revenue_Adjustment__c,
        Revenue_Adjustment_Reason__c,
        Internal_Adjustment__c,
        Internal_Adjustment_Reason__c,
        Sales_Tax_Adjustment__c,
        Sales_Tax_Adjustment_Reason__c,
        CVA_City_Tax__c,
        CVA_County_Tax__c,
        CVA_District_Tax__c,
        CVA_State_Tax__c,
        CVA_Total_Taxes__c,
        Quote_Source__c,
        CVA_Price_Validation__c,
        Billing_Party_Validation__c,
        Validation_Balance__c,
        FPD_Discount__c,
        Dealer_Discount__c,
        Merchandising__c,
        NACD_Program_Code__c,
        Customer_Cost__c,
        Billing_Party_Total__c,
        Quote_Name__r.CVA_Equipment_Total_Price__c,
        Machine_Connectivity__c,
        CFSC_Program_Code__c,
        Dealer_Program_Code__c,
        Effective_Date__c,
        Opportunity_Name__r.Document_Type__c,
        Machine_Status_TimeStamp__c,
        Machine_Status__c,
        Starting_Interval_Position__c,
        Dealer_Name__r.Name,
        Dealer_Code__c,CVA_Starting_Hours__c, Asset_Location__c 
        
      FROM CVA_EBS_Staging__c
      WHERE id = :recordId
      WITH USER_MODE
      LIMIT 1
    ];
    return returnList;
  }

  @AuraEnabled(cacheable=true)
  public static List<CVA_EBS_Address__c> getCVAEBSAddress(
    String siteUse,
    String accountId
  ) {
    List<CVA_EBS_Address__c> rec = [
      SELECT
        Id,
        name,
        Address_Line_1__c,
        Address_Line_2__c,
        County__c,
        City__c,
        State__c,
        Location_ID__c,
        Source_Database__c,
        Zip_Postal_Code__c
      FROM CVA_EBS_Address__c
      WHERE Site_Use__c = :siteUse AND Account__c = :accountId
      WITH USER_MODE
      LIMIT 100
    ];

    return rec;
  }
  @AuraEnabled
  public static Boolean saveEBSShipAddress(
    String stageId,
    String addressId,
    String county,
    Boolean applyToAll,
    String oppId
  ) {
    GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(); // perform dml operations in USER_MODE
    List<CVA_EBS_Staging__c> stagingRecordsToUpdate = new List<CVA_EBS_Staging__c>();
    String ebsAddressPrefix = CVA_EBS_Address__c.sObjectType.getDescribe()
      .getKeyPrefix();
    String oppPrefix = Opportunity.sObjectType.getDescribe().getKeyPrefix();
    String stagingPrefix = CVA_EBS_Staging__c.sObjectType.getDescribe().getKeyPrefix();
    String stagings = 'SELECT Id,name,Ship_To_Address_Line_1__c, Ship_To_Address_Line_2__c,Ship_To_City__c,Ship_To_State__c,Ship_To_Zip_Postal_Code__c, CVA_EBS_Ship_To_Address__c,';
    stagings += 'Quote_Source__c,Ship_To_County__c, Ship_To_Location_ID__c FROM CVA_EBS_Staging__c';
    Opportunity objOpp = [
      SELECT Id, Ship_To_Applied_To_All_Stagings__c
      FROM Opportunity
      WHERE Id = :oppId
      WITH USER_MODE
    ];

    if (addressId.startsWith(ebsAddressPrefix)) {
      CVA_EBS_Address__c rec = [
        SELECT
          Id,
          name,
          Address_Line_1__c,
          Address_Line_2__c,
          City__c,
          County__c,
          State__c,
          Location_ID__c,
          Source_Database__c,
          Zip_Postal_Code__c
        FROM CVA_EBS_Address__c
        WHERE id = :addressId
        WITH USER_MODE
        LIMIT 1
      ];
	  Map<String, Object> queryBinds = new Map<String, Object>();
      if (applyToAll) {
        stagings += ' WHERE Opportunity_Name__c = :oppId';
        objOpp.Ship_To_Applied_To_All_Stagings__c = true;
        queryBinds.put('oppId', oppId);
      } else {
        stagings += ' WHERE Id = :stageId';
        objOpp.Ship_To_Applied_To_All_Stagings__c = false;
        queryBinds.put('stageId', stageId);
      }
      for (CVA_EBS_Staging__c staging :  (List<CVA_EBS_Staging__c>)Database.queryWithBinds(stagings, queryBinds, AccessLevel.USER_MODE)) { //(String.escapeSingleQuotes(stagings)))
        staging.Ship_To_Address_Line_1__c = rec.Address_Line_1__c;
        staging.Ship_To_Address_Line_2__c = rec.Address_Line_2__c;
        staging.Ship_To_City__c = rec.City__c;
        staging.Ship_To_State__c = rec.State__c;
        staging.Ship_To_Zip_Postal_Code__c = rec.Zip_Postal_Code__c;
        staging.CVA_EBS_Ship_To_Address__c = addressId;
        staging.Ship_To_County__c = rec.County__c;
        staging.Ship_To_Location_ID__c = rec.Location_ID__c;
        stagingRecordsToUpdate.add(staging);
      }
      System.debug('line 249 :' + stagings);
	} else if (addressId.startsWith(stagingPrefix)){
        Map<String, Object> queryBinds = new Map<String, Object>();
		CVA_EBS_Staging__c rec = [
			SELECT
			Id,
			Opportunity_Name__c,
			Ship_To_Address_Line_1__c,
			Ship_To_Address_Line_2__c,
			Ship_To_City__c,
			Ship_To_State__c,
			Ship_To_Zip_Postal_Code__c,
			Quote_Source__c,
			CVA_EBS_Ship_To_Address__c
			FROM CVA_EBS_Staging__c
			WHERE Id = :stageId
			WITH USER_MODE
      ];
	  if (applyToAll) {
        stagings += ' WHERE Opportunity_Name__c = :oppId';
        objOpp.Ship_To_Applied_To_All_Stagings__c = true;
          queryBinds.put('oppId', oppId);
      } else {
        stagings += ' WHERE Id = :stageId';
        objOpp.Ship_To_Applied_To_All_Stagings__c = false;
        queryBinds.put('stageId', stageId);
      }

      for(CVA_EBS_Staging__c staging : (List<CVA_EBS_Staging__c>)Database.queryWithBinds(stagings, queryBinds, AccessLevel.USER_MODE)) {
        staging.Ship_To_Address_Line_1__c = rec.Ship_To_Address_Line_1__c;
        staging.Ship_To_Address_Line_2__c = rec.Ship_To_Address_Line_2__c;
        staging.Ship_To_City__c = rec.Ship_To_City__c;
        staging.Ship_To_State__c = rec.Ship_To_State__c;
        staging.Ship_To_Zip_Postal_Code__c = rec.Ship_To_Zip_Postal_Code__c;
        staging.CVA_EBS_Ship_To_Address__c = '';
        staging.Ship_To_County__c = county;
        staging.Ship_To_Location_ID__c = '';
        stagingRecordsToUpdate.add(staging);
      }

/*
    } else if (addressId.startsWith(oppPrefix)) {
      CVA_EBS_Staging__c rec = [
        SELECT
          Id,
          Opportunity_Name__c,
          Ship_To_Address_Line_1__c,
          Ship_To_Address_Line_2__c,
          Ship_To_City__c,
          Ship_To_State__c,
          Ship_To_Zip_Postal_Code__c,
          Opportunity_Name__r.CVA_Ship_To_Address_1__c,
          Opportunity_Name__r.CVA_Ship_To_Address_2__c,
          Opportunity_Name__r.CVA_Ship_To_City__c,
          Opportunity_Name__r.CVA_Ship_To_State_Province__c,
          Opportunity_Name__r.CVA_Ship_To_Postal_Code__c,
          Quote_Source__c,
          CVA_EBS_Ship_To_Address__c
        FROM CVA_EBS_Staging__c
        WHERE Id = :stageId
        WITH USER_MODE
      ];

      if (applyToAll) {
        stagings += ' WHERE Opportunity_Name__c = :oppId WITH USER_MODE';
        objOpp.Ship_To_Applied_To_All_Stagings__c = true;
      } else {
        stagings += ' WHERE Id = :stageId WITH USER_MODE';
        objOpp.Ship_To_Applied_To_All_Stagings__c = false;
      }

      for (CVA_EBS_Staging__c staging : Database.query(String.escapeSingleQuotes(stagings))) {
        staging.Ship_To_Address_Line_1__c = rec.Opportunity_Name__r.CVA_Ship_To_Address_1__c;
        staging.Ship_To_Address_Line_2__c = rec.Opportunity_Name__r.CVA_Ship_To_Address_2__c;
        staging.Ship_To_City__c = rec.Opportunity_Name__r.CVA_Ship_To_City__c;
        staging.Ship_To_State__c = rec.Opportunity_Name__r.CVA_Ship_To_State_Province__c;
        staging.Ship_To_Zip_Postal_Code__c = rec.Opportunity_Name__r.CVA_Ship_To_Postal_Code__c;
        staging.CVA_EBS_Ship_To_Address__c = '';
        staging.Ship_To_County__c = county;
        staging.Ship_To_Location_ID__c = '';
        stagingRecordsToUpdate.add(staging);
      }
      System.debug('line 291 :' + stagings);
	  */
    } else if (county != '') {
      CVA_EBS_Staging__c staging = new CVA_EBS_Staging__c();
      staging.Id = stageId;
      staging.Ship_To_County__c = county;
      stagingRecordsToUpdate.add(staging);
    }

    Boolean isSuccess = false;
    // System.debug(stagingRecordsToUpdate[0].Customer_Price_Adjustment_Reason__c);
    // System.debug(stagingRecordsToUpdate[0].Customer_Price_Adjustment__c);
    List<Database.SaveResult> updateResult = ssv.doUpdate(
      stagingRecordsToUpdate
    );

    List<Database.SaveResult> updateResultOpportunity = ssv.doUpdate(
      new List<Opportunity>{ objOpp }
    );
    return isSuccess;
  }

  @AuraEnabled
  public static Boolean saveEBSBillAddress(
    String stageId,
    String addressId,
    String county,
    Boolean applyToAll,
    String oppId
  ) {
    GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(); // perform dml operations in USER_MODE
    List<CVA_EBS_Staging__c> stagingRecordsToUpdate = new List<CVA_EBS_Staging__c>();
    Map<String, Object> queryBinds = new Map<String, Object>();
    String ebsAddressPrefix = CVA_EBS_Address__c.sObjectType.getDescribe()
      .getKeyPrefix();
    String oppPrefix = Opportunity.sObjectType.getDescribe().getKeyPrefix();
    String stagingPrefix = CVA_EBS_Staging__c.sObjectType.getDescribe().getKeyPrefix();
    Opportunity objOpp = [
      SELECT
        Id,
        Bill_To_Applied_To_All_Stagings__c,
        CVA_Bill_To_Address1__c,
        CVA_Bill_To_Address2__c,
        CVA_Bill_To_City__c,
        CVA_Bill_To_State_Province__c,
        CVA_Bill_To_Zip_Postal_Code__c
      FROM Opportunity
      WHERE Id = :oppId
      WITH USER_MODE
    ];
	String stagings = 'SELECT Id,name,Bill_To_Address_Line_1__c, Bill_To_Address_Line_2__c,Bill_To_City__c,Bill_To_State__c,Bill_To_Zip_Postal_Code__c,';
	stagings += ' Quote_Source__c,CVA_EBS_Bill_To_Address__c,Bill_To_County__c, Bill_To_Location_ID__c FROM CVA_EBS_Staging__c';
	
    if (addressId.startsWith(ebsAddressPrefix)) {
      CVA_EBS_Address__c rec = [
        SELECT
          Id,
          name,
          Address_Line_1__c,
          Address_Line_2__c,
          City__c,
          State__c,
          Location_ID__c,
          Source_Database__c,
          Zip_Postal_Code__c,
          County__c
        FROM CVA_EBS_Address__c
        WHERE id = :addressId
        WITH USER_MODE
        LIMIT 1
      ];
      if (applyToAll) {
        stagings += ' WHERE Opportunity_Name__c = :oppId';
        objOpp.Bill_To_Applied_To_All_Stagings__c = true;
          queryBinds.put('oppId', oppId);
      } else {
        stagings += ' WHERE Id = :stageId';
        objOpp.Bill_To_Applied_To_All_Stagings__c = false;
          queryBinds.put('stageId', stageId);
      }

      for (CVA_EBS_Staging__c staging : (List<CVA_EBS_Staging__c>)Database.queryWithBinds(stagings, queryBinds, AccessLevel.USER_MODE)) {
        staging.Bill_To_Address_Line_1__c = rec.Address_Line_1__c;
        staging.Bill_To_Address_Line_2__c = rec.Address_Line_2__c;
        staging.Bill_To_City__c = rec.City__c;
        staging.Bill_To_State__c = rec.State__c;
        staging.Bill_To_Zip_Postal_Code__c = rec.Zip_Postal_Code__c;
        staging.CVA_EBS_Bill_To_Address__c = addressId;
        staging.Bill_To_Location_ID__c = rec.Location_ID__c;
        staging.Bill_To_County__c = rec.County__c;
        stagingRecordsToUpdate.add(staging);
      }
      System.debug('line 379 :' + stagings);
	} else if (addressId.startsWith(stagingPrefix)){
		CVA_EBS_Staging__c rec = [
			SELECT
			Id,
			Opportunity_Name__c,
			Bill_To_Address_Line_1__c,
			Bill_To_Address_Line_2__c,
			Bill_To_City__c,
			Bill_To_State__c,
			Bill_To_Zip_Postal_Code__c,
			Quote_Source__c,
			CVA_EBS_Bill_To_Address__c
			FROM CVA_EBS_Staging__c
			WHERE Id = :stageId
			WITH USER_MODE
      ];
	  if (applyToAll) {
        stagings += ' WHERE Opportunity_Name__c = :oppId';
          queryBinds.put('oppId', oppId);
        objOpp.Bill_To_Applied_To_All_Stagings__c = true;
      } else {
        stagings += ' WHERE Id = :stageId';
        objOpp.Bill_To_Applied_To_All_Stagings__c = false;
          queryBinds.put('stageId', stageId);
      }

      for(CVA_EBS_Staging__c staging : (List<CVA_EBS_Staging__c>)Database.queryWithBinds(stagings, queryBinds, AccessLevel.USER_MODE)) {
        staging.Bill_To_Address_Line_1__c = rec.Bill_To_Address_Line_1__c;
        staging.Bill_To_Address_Line_2__c = rec.Bill_To_Address_Line_2__c;
        staging.Bill_To_City__c = rec.Bill_To_City__c;
        staging.Bill_To_State__c = rec.Bill_To_State__c;
        staging.Bill_To_Zip_Postal_Code__c = rec.Bill_To_Zip_Postal_Code__c;
        staging.CVA_EBS_Bill_To_Address__c = '';
        staging.Bill_To_County__c = county;
        staging.Bill_To_Location_ID__c = '';
        stagingRecordsToUpdate.add(staging);
      }
/*
    } else if (addressId.startsWith(oppPrefix)) {
      String stagings = 'SELECT Id,name,Bill_To_Address_Line_1__c, Bill_To_Address_Line_2__c,Bill_To_City__c,Bill_To_State__c,Bill_To_Zip_Postal_Code__c,';
      stagings += ' Quote_Source__c,CVA_EBS_Bill_To_Address__c,Bill_To_County__c, Bill_To_Location_ID__c FROM CVA_EBS_Staging__c';
      if (applyToAll) {
        stagings += ' WHERE Opportunity_Name__c = :oppId WITH USER_MODE';
        objOpp.Bill_To_Applied_To_All_Stagings__c = applyToAll;
      } else {
        stagings += ' WHERE Id = :stageId WITH USER_MODE';
        objOpp.Bill_To_Applied_To_All_Stagings__c = applyToAll;
      }

      for (CVA_EBS_Staging__c staging : Database.query(String.escapeSingleQuotes(stagings))) {
        staging.Bill_To_Address_Line_1__c = objOpp.CVA_Bill_To_Address1__c;
        staging.Bill_To_Address_Line_2__c = objOpp.CVA_Bill_To_Address2__c;
        staging.Bill_To_City__c = objOpp.CVA_Bill_To_City__c;
        staging.Bill_To_State__c = objOpp.CVA_Bill_To_State_Province__c;
        staging.Bill_To_Zip_Postal_Code__c = objOpp.CVA_Bill_To_Zip_Postal_Code__c;
        staging.Bill_To_County__c = county;
        staging.CVA_EBS_Bill_To_Address__c = '';
        staging.Bill_To_Location_ID__c = '';
        stagingRecordsToUpdate.add(staging);
      }
      System.debug('line 402 :' + stagings);
*/
    } else if (county != '') {
      CVA_EBS_Staging__c staging = new CVA_EBS_Staging__c();
      staging.Id = stageId;
      staging.Bill_To_County__c = county;
      stagingRecordsToUpdate.add(staging);
    }

    Boolean isSuccess = false;
    List<Database.SaveResult> updateResult = ssv.doUpdate(
      stagingRecordsToUpdate
    );

    List<Database.SaveResult> updateResultOpportunity = ssv.doUpdate(
      new List<Opportunity>{ objOpp }
    );
    return isSuccess;
  }

  @AuraEnabled
  public static Boolean saveEBSInstallAtAddress(
    String stageId,
    String addressId,
    String county,
    Boolean applyToAll,
    String oppId
  ) {
      Map<String, Object> queryBinds = new Map<String, Object>();
    GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(); // perform dml operations in USER_MODE
    List<CVA_EBS_Staging__c> stagingRecordsToUpdate = new List<CVA_EBS_Staging__c>();
    String ebsAddressPrefix = CVA_EBS_Address__c.sObjectType.getDescribe()
      .getKeyPrefix();
    String oppPrefix = Opportunity.sObjectType.getDescribe().getKeyPrefix();
    String stagingPrefix = CVA_EBS_Staging__c.sObjectType.getDescribe().getKeyPrefix();
    Opportunity objOpp = [
      SELECT
        Id,
        Bill_To_Applied_To_All_Stagings__c,
        CVA_Install_At_To_Address_1__c,
        CVA_Install_At_To_Address_2__c,
        CVA_Install_At_City__c,
        CVA_Install_At_State_Province__c,
        CVA_Install_At_Zip_Postal_Code__c
      FROM Opportunity
      WHERE Id = :oppId
      WITH USER_MODE
    ];

    String stagings = 'SELECT Id, name,Install_At_Address_Line_1__c,Install_At_Address_Line_2__c,Install_At_City__c,Install_At_State__c,Install_At_Zip_Postal_Code__c,';
    stagings += 'Quote_Source__c, CVA_EBS_Install_At_Address__c, Install_At_County__c, Install_At_Location_ID__c FROM CVA_EBS_Staging__c';

    if (addressId.startsWith(ebsAddressPrefix)) {
      CVA_EBS_Address__c rec = [
        SELECT
          Id,
          name,
          Address_Line_1__c,
          Address_Line_2__c,
          City__c,
          State__c,
          Location_ID__c,
          Source_Database__c,
          Zip_Postal_Code__c,
          County__c
        FROM CVA_EBS_Address__c
        WHERE id = :addressId
        WITH USER_MODE
        LIMIT 1
      ];

      if (applyToAll) {
        stagings += ' WHERE Opportunity_Name__c = :oppId';
        objOpp.Install_At_Applied_To_All_Stagings__c = true;
          queryBinds.put('oppId', oppId);
      } else {
        stagings += ' WHERE Id = :stageId';
        objOpp.Install_At_Applied_To_All_Stagings__c = false;
          queryBinds.put('stageId', stageId);
      }

      for (CVA_EBS_Staging__c staging : (List<CVA_EBS_Staging__c>)Database.queryWithBinds(stagings, queryBinds, AccessLevel.USER_MODE)) {
        staging.Install_At_Address_Line_1__c = rec.Address_Line_1__c;
        staging.Install_At_Address_Line_2__c = rec.Address_Line_2__c;
        staging.Install_At_City__c = rec.City__c;
        staging.Install_At_State__c = rec.State__c;
        staging.Install_At_Zip_Postal_Code__c = rec.Zip_Postal_Code__c;
        staging.CVA_EBS_Install_At_Address__c = addressId;
        staging.Install_At_County__c = rec.County__c;
        staging.Install_At_Location_ID__c = rec.Location_ID__c;
        stagingRecordsToUpdate.add(staging);
      }
      System.debug('line 489 :' + stagings);
	} else if (addressId.startsWith(stagingPrefix)){
		CVA_EBS_Staging__c rec = [
			SELECT
			Id,
			Opportunity_Name__c,
			Install_At_Address_Line_1__c,
			Install_At_Address_Line_2__c,
			Install_At_City__c,
			Install_At_State__c,
			Install_At_Zip_Postal_Code__c,
			Quote_Source__c,
			CVA_EBS_Install_At_Address__c
			FROM CVA_EBS_Staging__c
			WHERE Id = :stageId
			WITH USER_MODE
      ];
	  if (applyToAll) {
        stagings += ' WHERE Opportunity_Name__c = :oppId';
        objOpp.Install_At_Applied_To_All_Stagings__c = true;
          queryBinds.put('oppId', oppId);
      } else {
        stagings += ' WHERE Id = :stageId ';
        objOpp.Install_At_Applied_To_All_Stagings__c = false;
          queryBinds.put('stageId', stageId);
      }

      for(CVA_EBS_Staging__c staging : (List<CVA_EBS_Staging__c>)Database.queryWithBinds(stagings, queryBinds, AccessLevel.USER_MODE)) {
        staging.Install_At_Address_Line_1__c = rec.Install_At_Address_Line_1__c;
        staging.Install_At_Address_Line_2__c = rec.Install_At_Address_Line_2__c;
        staging.Install_At_City__c = rec.Install_At_City__c;
        staging.Install_At_State__c = rec.Install_At_State__c;
        staging.Install_At_Zip_Postal_Code__c = rec.Install_At_Zip_Postal_Code__c;
        staging.CVA_EBS_Install_At_Address__c = '';
        staging.Install_At_County__c = county;
        staging.Install_At_Location_ID__c = '';
        stagingRecordsToUpdate.add(staging);
      }
/*
    } else if (addressId.startsWith(oppPrefix)) {
      //   Id oppId = [
      //     SELECT Id, Opportunity_Name__c
      //     FROM CVA_EBS_Staging__c
      //     WHERE Id = :stageId
      //     WITH USER_MODE
      //   ]

      if (applyToAll) {
        stagings += ' WHERE Opportunity_Name__c = :oppId WITH USER_MODE';
        objOpp.Install_At_Applied_To_All_Stagings__c = true;
      } else {
        stagings += ' WHERE Id = :stageId WITH USER_MODE';
        objOpp.Install_At_Applied_To_All_Stagings__c = false;
      }

      for (CVA_EBS_Staging__c staging : Database.query(String.escapeSingleQuotes(stagings))) {
        staging.Install_At_Address_Line_1__c = objOpp.CVA_Install_At_To_Address_1__c;
        staging.Install_At_Address_Line_2__c = objOpp.CVA_Install_At_To_Address_2__c;
        staging.Install_At_City__c = objOpp.CVA_Install_At_City__c;
        staging.Install_At_State__c = objOpp.CVA_Install_At_State_Province__c;
        staging.Install_At_Zip_Postal_Code__c = objOpp.CVA_Install_At_Zip_Postal_Code__c;
        staging.Install_At_County__c = county;
        staging.CVA_EBS_Install_At_Address__c = '';
        staging.Install_At_Location_ID__c = '';
        stagingRecordsToUpdate.add(staging);
      }
      System.debug('line 512 :' + stagings);
*/
    } else if (county != '') {
      CVA_EBS_Staging__c staging = new CVA_EBS_Staging__c();
      staging.Id = stageId;
      staging.Install_At_County__c = county;
      stagingRecordsToUpdate.add(staging);
    }

    Boolean isSuccess = false;
    List<Database.SaveResult> updateResult = ssv.doUpdate(
      stagingRecordsToUpdate
    );

    List<Database.SaveResult> updateResultOpportunity = ssv.doUpdate(
      new List<Opportunity>{ objOpp }
    );
    return isSuccess;
  }

  @AuraEnabled
  public static String savePriceDetails(String values, String recordId) {
    GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(); // perform dml operations in USER_MODE
    gc_CVA_StagingWizardController.StagingWrapper wrapperObject = (gc_CVA_StagingWizardController.StagingWrapper) System.JSON.deserialize(
      values,
      gc_CVA_StagingWizardController.StagingWrapper.class
    );

    CVA_EBS_Staging__c staging = [
      SELECT
        Id,
        name,
        Revenue_Adjustment__c,
        Revenue_Adjustment_Reason__c,
        Customer_Price_Adjustment__c,
        Customer_Price_Adjustment_Reason__c,
        Internal_Adjustment__c,
        Internal_Adjustment_Reason__c,
        Sales_Tax_Adjustment__c,
        Sales_Tax_Adjustment_Reason__c,
        CFSC_Program_Code__c,
        Dealer_Program_Code__c,
        NACD_Program_Code__c,
        Wizard_Complete__c
      FROM CVA_EBS_Staging__c
      WHERE Id = :recordId
      WITH USER_MODE
    ];
    String revenueAdjustmentReason,
      customerPriceAdjustmentReason,
      internalAdjustmentReason,
      salesTaxAdjustmentReason;
    Decimal revenueAdjustment,
      customerPriceAdjustment,
      internalAdjustment,
      salesTaxAdjustment;
    revenueAdjustment = decimalValueOf(wrapperObject.revenueAdjustment);
    customerPriceAdjustment = decimalValueOf(
      wrapperObject.customerPriceAdjustment
    );
    internalAdjustment = decimalValueOf(wrapperObject.internalAdjustment);
    salesTaxAdjustment = decimalValueOf(wrapperObject.salesTaxAdjustment);
    if (revenueAdjustment != null && revenueAdjustment <> 0) {
      revenueAdjustmentReason = wrapperObject.revenueAdjustmentReason;
    }
    if (customerPriceAdjustment != null && customerPriceAdjustment <> 0) {
      customerPriceAdjustmentReason = wrapperObject.customerPriceAdjustmentReason;
    }
    if (internalAdjustment != null && internalAdjustment <> 0) {
      internalAdjustmentReason = wrapperObject.internalAdjustmentReason;
    }
    if (salesTaxAdjustment != null && salesTaxAdjustment <> 0) {
      salesTaxAdjustmentReason = wrapperObject.salesTaxAdjustmentReason;
    }
    staging.Revenue_Adjustment__c = revenueAdjustment;
    staging.Revenue_Adjustment_Reason__c = revenueAdjustmentReason;
    staging.Customer_Price_Adjustment__c = customerPriceAdjustment;
    staging.Customer_Price_Adjustment_Reason__c = customerPriceAdjustmentReason;
    staging.Internal_Adjustment__c = internalAdjustment;
    staging.Internal_Adjustment_Reason__c = internalAdjustmentReason;
    staging.CVA_Price__c = decimalValueOf(wrapperObject.cvaPrice);
    staging.Customer_Deposit__c = decimalValueOf(wrapperObject.customerDeposit);
    staging.Current_Oracle_Price__c = decimalValueOf(
      wrapperObject.currentOraclePrice
    );
    staging.CVA_State_Tax__c = decimalValueOf(wrapperObject.cvaStateTax);
    staging.FPD_Discount__c = decimalValueOf(wrapperObject.fpdDiscount);
    staging.CVA_County_Tax__c = decimalValueOf(wrapperObject.cvaCountyTax);
    staging.Dealer_Discount__c = decimalValueOf(wrapperObject.dealerDiscount);
    staging.CVA_City_Tax__c = decimalValueOf(wrapperObject.cvaCityTax);
    staging.Merchandising__c = decimalValueOf(wrapperObject.nacdMerch);
    staging.CVA_District_Tax__c = decimalValueOf(wrapperObject.cvaDisttTax);
    staging.Customer_Cost__c = decimalValueOf(wrapperObject.customerBillable);
    staging.Sales_Tax_Adjustment_Reason__c = salesTaxAdjustmentReason;
    staging.Sales_Tax_Adjustment__c = salesTaxAdjustment;
    staging.CFSC_Program_Code__c = wrapperObject.CFSCProgramCode;
    staging.NACD_Program_Code__c = wrapperObject.NACDProgramCode;
    staging.Dealer_Program_Code__c = wrapperObject.DealerProgramCode;
    staging.Wizard_Complete__c = true;

    try {
      if (staging != null) {
        ssv.doUpdate(staging);
      }
      return 'Success';
    } catch (exception e) {
      return 'error';
    }
  }

  @AuraEnabled
  public static List<StagingAddressWrapper> getAddresses(
    String stageId,
    String siteUse,
    String accId
  ) {
    List<StagingAddressWrapper> addresses = new List<StagingAddressWrapper>();
    List<CVA_EBS_Address__c> ebsAddresses = [
      SELECT
        Id,
        Name,
        Address_Line_1__c,
        Address_Line_2__c,
        City__c,
        State__c,
        Location_ID__c,
        Source_Database__c,
        Zip_Postal_Code__c,
        County__c
      FROM CVA_EBS_Address__c
      WHERE Site_Use__c = :siteUse AND Account__c = :accId
      WITH USER_MODE
      LIMIT 100
    ];
    CVA_EBS_Staging__c staging = [
      SELECT
        Id,
        Ship_To_Address_Line_1__c,
        Ship_To_Address_Line_2__c,
        Ship_To_City__c,
        Ship_To_County__c,
        Ship_To_State__c,
        Ship_To_Zip_Postal_Code__c,
        Bill_To_Address_Line_1__c,
        Bill_To_Address_Line_2__c,
        Bill_To_City__c,
        Bill_To_Location_ID__c,
        Bill_To_State__c,
        Bill_To_County__c,
        Install_At_Address_Line_1__c,
        Install_At_Address_Line_2__c,
        Install_At_City__c,
        Install_At_County__c,
        Install_At_State__c,
        Install_At_Zip_Postal_Code__c,
        Bill_To_Zip_Postal_Code__c,
        Opportunity_Name__r.CVA_Bill_To_Address1__c,
        Opportunity_Name__r.CVA_Bill_To_Address2__c,
        Opportunity_Name__r.CVA_Bill_To_City__c,
        Opportunity_Name__r.CVA_Bill_To_State_Province__c,
        Opportunity_Name__r.CVA_Bill_To_Zip_Postal_Code__c,
        Opportunity_Name__r.CVA_Bill_to_Country__c,
        CVA_EBS_Bill_To_Address__c,
        Quote_Source__c,
        CVA_EBS_Install_At_Address__c,
        CVA_EBS_Ship_To_Address__c,
        Opportunity_Name__r.CVA_Ship_To_Address_1__c,
        Opportunity_Name__r.CVA_Ship_To_Address_2__c,
        Opportunity_Name__r.CVA_Ship_To_City__c,
        Opportunity_Name__r.CVA_Ship_To_State_Province__c,
        Opportunity_Name__r.CVA_Ship_To_Postal_Code__c,
        Opportunity_Name__r.CVA_Install_At_To_Address_1__c,
        Opportunity_Name__r.CVA_Install_At_To_Address_2__c,
        Opportunity_Name__r.CVA_Install_At_City__c,
        Opportunity_Name__r.CVA_Install_At_State_Province__c,
        Opportunity_Name__r.CVA_Install_At_Zip_Postal_Code__c
      FROM CVA_EBS_Staging__c
      WHERE Id = :stageId
      WITH USER_MODE
      LIMIT 1
    ];

    if (
      siteUse == INSTALL_AT &&
      String.isNotBlank(staging.CVA_EBS_Install_At_Address__c) ||
      siteUse == BILL_TO &&
      String.isNotBlank(staging.CVA_EBS_Bill_To_Address__c) ||
      siteUse == SHIP_TO &&
      String.isNotBlank(staging.CVA_EBS_Ship_To_Address__c)
    ) {
      addresses.add(getEnteredAddress(staging, false, siteUse, accId));
    } else {
      addresses.add(getEnteredAddress(staging, true, siteUse, accId));
    }
    for (CVA_EBS_Address__c obj : ebsAddresses) {
      StagingAddressWrapper wrapper = new StagingAddressWrapper();
      wrapper.id = obj.Id;
      wrapper.type = 'EBS';
      wrapper.isEditable = false;
      wrapper.addressLine1 = obj.Address_Line_1__c;
      wrapper.addressLine2 = obj.Address_Line_2__c;
      wrapper.city = obj.City__c;
      wrapper.county = obj.County__c;
      wrapper.state = obj.State__c;
      wrapper.zipPostalCode = obj.Zip_Postal_Code__c;
      wrapper.quoteSource = obj.Source_Database__c;
      if (siteUse == BILL_TO) {
        wrapper.selected = staging.CVA_EBS_Bill_To_Address__c == obj.Id
          ? true
          : false;
      } else if (siteUse == SHIP_TO) {
        wrapper.selected = staging.CVA_EBS_Ship_To_Address__c == obj.Id
          ? true
          : false;
      } else if (siteUse == INSTALL_AT) {
        wrapper.selected = staging.CVA_EBS_Install_At_Address__c == obj.Id
          ? true
          : false;
      }
      addresses.add(wrapper);
    }
    System.debug('addresses ' + addresses);
    return addresses;
  }

  public static StagingAddressWrapper getEnteredAddress(
    CVA_EBS_Staging__c staging,
    Boolean selected,
    String siteUse,
    String accId
  ) {
    if (siteUse == BILL_TO) {
      if (staging.Quote_Source__c == 'CS' || staging.CVA_EBS_Bill_To_Address__c==null) {
        StagingAddressWrapper wrapper = new StagingAddressWrapper();
        wrapper.id = staging.Id;
        wrapper.type = 'Entered';
        wrapper.addressLine1 = staging.Bill_To_Address_Line_1__c;
        wrapper.addressLine2 = staging.Bill_To_Address_Line_2__c;
        wrapper.city = staging.Bill_To_City__c;
        wrapper.state = staging.Bill_To_State__c;
        wrapper.zipPostalCode = staging.Bill_To_Zip_Postal_Code__c;
        wrapper.quoteSource = staging.Quote_Source__c;
        wrapper.county = staging.Bill_To_County__c;
        wrapper.selected = selected;
        wrapper.isEditable = true;
        return wrapper;
      } else {
        StagingAddressWrapper wrapper = new StagingAddressWrapper();
        // wrapper.id = staging.Opportunity_Name__c;
        wrapper.id = staging.Id;
		wrapper.type = 'Entered';
        wrapper.isEditable = true;
        wrapper.addressLine1 = staging.Opportunity_Name__r.CVA_Bill_To_Address1__c;
        wrapper.addressLine2 = staging.Opportunity_Name__r.CVA_Bill_To_Address2__c;
        wrapper.city = staging.Opportunity_Name__r.CVA_Bill_To_City__c;
        wrapper.state = staging.Opportunity_Name__r.CVA_Bill_To_State_Province__c;
        wrapper.zipPostalCode = staging.Opportunity_Name__r.CVA_Bill_To_Zip_Postal_Code__c;
        wrapper.county = staging.Bill_To_County__c;
        wrapper.quoteSource = staging.Quote_Source__c;
        wrapper.selected = selected;
        return wrapper;
      }
    } else if (siteUse == INSTALL_AT) {
      if (staging.Quote_Source__c == 'CS' || staging.CVA_EBS_Install_At_Address__c==null) {
        StagingAddressWrapper wrapper = new StagingAddressWrapper();
        wrapper.id = staging.Id;
        wrapper.type = 'Entered';
        wrapper.isEditable = true;
        wrapper.addressLine1 = staging.Install_At_Address_Line_1__c;
        wrapper.addressLine2 = staging.Install_At_Address_Line_2__c;
        wrapper.city = staging.Install_At_City__c;
        wrapper.state = staging.Install_At_State__c;
        wrapper.zipPostalCode = staging.Install_At_Zip_Postal_Code__c;
        wrapper.quoteSource = staging.Quote_Source__c;
        wrapper.county = staging.Install_At_County__c;
        wrapper.selected = selected;
        wrapper.county = staging.Install_At_County__c;
        return wrapper;
      } else {
        StagingAddressWrapper wrapper = new StagingAddressWrapper();
        // wrapper.id = staging.Opportunity_Name__c;
        wrapper.id = staging.Id;
		wrapper.type = 'Entered';
        wrapper.isEditable = true;
        wrapper.addressLine1 = staging.Opportunity_Name__r.CVA_Install_At_To_Address_1__c;
        wrapper.addressLine2 = staging.Opportunity_Name__r.CVA_Install_At_To_Address_2__c;
        wrapper.city = staging.Opportunity_Name__r.CVA_Install_At_City__c;
        wrapper.state = staging.Opportunity_Name__r.CVA_Install_At_State_Province__c;
        wrapper.zipPostalCode = staging.Opportunity_Name__r.CVA_Install_At_Zip_Postal_Code__c;
        wrapper.county = staging.Install_At_County__c;
        wrapper.quoteSource = staging.Quote_Source__c;
        wrapper.selected = selected;
        return wrapper;
      }
    } else {
      return getShipToAddress(staging, selected);
    }
  }

  @AuraEnabled
  public static String updateEnteredAddress(
    String newAddress,
    String siteType
  ) {
    StagingAddressWrapper updatedAddress = (StagingAddressWrapper) System.JSON.deserialize(
      newAddress,
      StagingAddressWrapper.class
    );
    try {
		GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave();
      /* Opportunity oppToUpdate = new Opportunity();
      if (updatedAddress.quoteSource != 'CS') {
        oppToUpdate.Id = updatedAddress.Id;
      } else {
        CVA_EBS_Staging__c stagingObj = [
          SELECT Id, Opportunity_Name__c
          FROM CVA_EBS_Staging__c
          WHERE Id = :updatedAddress.Id
        ];
        oppToUpdate.Id = stagingObj.Opportunity_Name__c;
      }*/
      List<CVA_EBS_Staging__c> stagingsToUpdate = [
        SELECT Id, Opportunity_Name__c
        FROM CVA_EBS_Staging__c
        // WHERE Opportunity_Name__c = :oppToUpdate.Id
		WHERE Id = :updatedAddress.Id
        WITH USER_MODE
      ];
      List<sObject> objsToUpdate = new List<sObject>();
      if (siteType == 'SHIP_TO') {
        /* oppToUpdate.CVA_Ship_To_Address_1__c = updatedAddress.addressLine1;
        oppToUpdate.CVA_Ship_To_Address_2__c = updatedAddress.addressLine2;
        oppToUpdate.CVA_Ship_To_City__c = updatedAddress.city;
        oppToUpdate.CVA_Ship_To_State_Province__c = updatedAddress.state;
        oppToUpdate.CVA_Ship_To_Postal_Code__c = updatedAddress.zipPostalCode;
        objsToUpdate.add(oppToUpdate);*/
        for (CVA_EBS_Staging__c staging : stagingsToUpdate) {
          staging.Ship_To_Address_Line_1__c = updatedAddress.addressLine1;
          staging.Ship_To_Address_Line_2__c = updatedAddress.addressLine2;
          staging.Ship_To_City__c = updatedAddress.city;
          staging.Ship_To_County__c = updatedAddress.county;
          staging.Ship_To_State__c = updatedAddress.state;
          staging.Ship_To_Zip_Postal_Code__c = updatedAddress.zipPostalCode;
		  staging.CVA_EBS_Ship_To_Address__c = null;
          objsToUpdate.add(staging);
        }
      } else if (siteType == 'BILL_TO') {
        /* oppToUpdate.CVA_Bill_To_Address1__c = updatedAddress.addressLine1;
        oppToUpdate.CVA_Bill_To_Address2__c = updatedAddress.addressLine2;
        oppToUpdate.CVA_Bill_To_City__c = updatedAddress.city;
        oppToUpdate.CVA_Bill_To_State_Province__c = updatedAddress.state;
        oppToUpdate.CVA_Bill_To_Zip_Postal_Code__c = updatedAddress.zipPostalCode;
        objsToUpdate.add(oppToUpdate);*/
        for (CVA_EBS_Staging__c staging : stagingsToUpdate) {
          staging.Bill_To_Address_Line_1__c = updatedAddress.addressLine1;
          staging.Bill_To_Address_Line_2__c = updatedAddress.addressLine2;
          staging.Bill_To_City__c = updatedAddress.city;
          staging.Bill_To_County__c = updatedAddress.county;
          staging.Bill_To_State__c = updatedAddress.state;
          staging.Bill_To_Zip_Postal_Code__c = updatedAddress.zipPostalCode;
		  staging.CVA_EBS_Bill_To_Address__c = null;
          objsToUpdate.add(staging);
        }
      } else if (siteType == 'INSTALL_AT') {
        /* oppToUpdate.CVA_Install_At_To_Address_1__c = updatedAddress.addressLine1;
        oppToUpdate.CVA_Install_At_To_Address_2__c = updatedAddress.addressLine2;
        oppToUpdate.CVA_Install_At_City__c = updatedAddress.city;
        oppToUpdate.CVA_Install_At_State_Province__c = updatedAddress.state;
        oppToUpdate.CVA_Install_At_Zip_Postal_Code__c = updatedAddress.zipPostalCode;
        objsToUpdate.add(oppToUpdate);*/
        for (CVA_EBS_Staging__c staging : stagingsToUpdate) {
          staging.Install_At_Address_Line_1__c = updatedAddress.addressLine1;
          staging.Install_At_Address_Line_2__c = updatedAddress.addressLine2;
          staging.Install_At_City__c = updatedAddress.city;
          staging.Install_At_County__c = updatedAddress.county;
          staging.Install_At_State__c = updatedAddress.state;
          staging.Install_At_Zip_Postal_Code__c = updatedAddress.zipPostalCode;
		  staging.CVA_EBS_Install_At_Address__c = null;
          objsToUpdate.add(staging);
        }
      }
      ssv.doUpdate(objsToUpdate);
      return 'success';
    } catch (Exception e) {
      System.debug(e.getLineNumber());
      System.debug(e.getMessage());
      throw new AuraHandledException(e.getMessage());
    }
  }

  public static StagingAddressWrapper getShipToAddress(
    CVA_EBS_Staging__c staging,
    Boolean selected
  ) {
    if (staging.Quote_Source__c == 'CS' || staging.CVA_EBS_Ship_To_Address__c==null) {
      StagingAddressWrapper wrapper = new StagingAddressWrapper();
      wrapper.id = staging.Id;
      wrapper.type = 'Entered';
      wrapper.isEditable = true;
      wrapper.addressLine1 = staging.Ship_To_Address_Line_1__c;
      wrapper.addressLine2 = staging.Ship_To_Address_Line_2__c;
      wrapper.city = staging.Ship_To_City__c;
      wrapper.state = staging.Ship_To_State__c;
      wrapper.zipPostalCode = staging.Ship_To_Zip_Postal_Code__c;
      wrapper.quoteSource = staging.Quote_Source__c;
      wrapper.selected = selected;
      wrapper.county = staging.Ship_To_County__c;
      return wrapper;
    } else {
      StagingAddressWrapper wrapper = new StagingAddressWrapper();
      // wrapper.id = staging.Opportunity_Name__c;
	  wrapper.id = staging.Id;
      wrapper.type = 'Entered';
      wrapper.isEditable = true;
      wrapper.addressLine1 = staging.Opportunity_Name__r.CVA_Ship_To_Address_1__c;
      wrapper.addressLine2 = staging.Opportunity_Name__r.CVA_Ship_To_Address_2__c;
      wrapper.city = staging.Opportunity_Name__r.CVA_Ship_To_City__c;
      wrapper.state = staging.Opportunity_Name__r.CVA_Ship_To_State_Province__c;
      wrapper.zipPostalCode = staging.Opportunity_Name__r.CVA_Ship_To_Postal_Code__c;
      wrapper.county = staging.Ship_To_County__c;
      wrapper.quoteSource = staging.Quote_Source__c;
      wrapper.selected = selected;
      return wrapper;
    }
  }

  private static Decimal decimalValueOf(String decimalString) {
    return (String.isNotBlank(decimalString) &&
      Decimal.valueOf(decimalString) != 0)
      ? Decimal.valueOf(decimalString)
      : null;
  }

  @AuraEnabled
  public static List<DealerSearch> fetchAccounts(String accName) {
    try {
      accName = String.escapeSingleQuotes(accName);
      List<DealerSearch> dealers = new List<DealerSearch>();
      for (Account obj : [
        SELECT Id, Name, Source__c, Dealer_Code_del__c, Supplier_Number__c
        FROM Account
        WHERE
          Name LIKE :'%' + accName + '%'
          AND SOURCE__c = 'US_CFSC_OU'
          AND recordtype.name = 'Unison Dealer Account Type'
          WITH USER_MODE
      ]) {
        DealerSearch ds = new DealerSearch();
        List<String> accountDetails = new List<String>();
        ds.acc = obj;
        accountDetails.add(obj.Source__c);
        accountDetails.add(obj.Dealer_Code_del__c);
        ds.accDetails = accountDetails;
        dealers.add(ds);
      }
      return dealers;
    } catch (Exception e) {
      System.debug(e.getLineNumber());
      System.debug(e.getMessage());
      throw new AuraHandledException(e.getMessage());
    }
  }

 // @AuraEnabled
 /* public static Boolean getHeliosAccessToken(
    String serialNumber,
    String stagingId
  ) {
      try {
          List<sobject> stagingRec = AccessControllUtil.AccessCheck(stagingId);
          if (stagingRec.size() == 0){
              throw new AuraHandledException('Access denied');
          }
          PL_AssetHandler obj = new PL_AssetHandler();
          String token = obj.getAuthToken();
          Boolean result = makeHeliosCallout(token, serialNumber, stagingId);
      if (result) {
        return true;
      } else {
        return false;
      }
    } catch (Exception e) {
      System.debug(e.getLineNumber());
      throw new AuraHandledException(e.getMessage());
    }
  }*/

  @AuraEnabled
  public static Boolean makeHeliosCallout(
   // String access_token,
    String serialNumber,
    String stagingId
  ) {
   // if (String.isBlank(access_token)) {
     // return false;
   // } else {
      List<PL_MMT_Setting__mdt> setList = [
        SELECT
          PL_TelematicAsstURL__c,
          PL_TelematicAsstContent__c,
          PL_TelematicAsstAccept__c,
          PL_CCDSConfigURL__c,
          PL_CCDSConfigContent__c,
          PL_CCDSConfigAccept__c,
          PL_CCDSAcceptType__c,
          PL_CCDSSubscriptionKey__c
        FROM PL_MMT_Setting__mdt
        WHERE DeveloperName = 'Default_MMT_Setting'
        WITH SYSTEM_MODE
        LIMIT 1
      ];
      PL_MMT_Setting__mdt cmdtSettings = setList[0];

      String namedCred = 'callout:GISTelematic_FPDMMT_CCDSOAuth';
      String urlToCall = cmdtSettings.PL_TelematicAsstURL__c;
      String contentType = cmdtSettings.PL_TelematicAsstContent__c; 
      String acceptType = cmdtSettings.PL_CCDSConfigAccept__c;
      String endpoint = namedCred + urlToCall + '?serialNumber=' + serialNumber.substring(0,8);

      HttpRequest req1 = new HttpRequest();
      req1.setEndpoint(endpoint);
      req1.setMethod('GET');
      req1.setTimeout(120000);
      req1.setHeader('Content-Type', contentType);
      req1.setHeader('Accept', acceptType);
      //req1.setHeader('Authorization', authorizationHeader);
      //req1.setHeader('Ocp-Apim-Subscription-Key', SubscriptionKey);
      String endpointUrl = req1.getEndpoint();

      // Display or use the endpoint URL as needed
      System.debug('Endpoint URL: ' + endpointUrl);

      Http http1 = new Http();
      HTTPResponse res1;

      try {
        System.debug('REQ=' + req1);
        res1 = http1.send(req1);
        System.debug('++HTTP res1:' + res1);
        if (res1 != null && res1.getStatusCode() == 200) {
          PL_Utility.AssetTelematicsDataWrapper wrapperObject = (PL_Utility.AssetTelematicsDataWrapper) System.JSON.deserialize(
            res1.getBody(),
            PL_Utility.AssetTelematicsDataWrapper.class
          );
          CVA_EBS_Staging__c staging = new CVA_EBS_Staging__c();
          staging.Id = stagingId;
          staging.Asset_Location__c = wrapperObject.assets[0].address;
          staging.Machine_Status_TimeStamp__c = Date.valueOf(
            wrapperObject.assets[0].lastReportedTime
          );
         if(!String.isBlank(wrapperObject.assets[0].serviceMeterReading)){
                Decimal numberSMR =Decimal.valueOf(wrapperObject.assets[0].serviceMeterReading);
                Integer result = numberSMR.intValue();
                staging.CVA_Starting_Hours__c =result;
          }
 			system.debug(staging);
          Database.Update(staging, AccessLevel.USER_MODE);
          return true;
        } else {
          return false;
        }
      } catch (System.CalloutException e) {
        System.debug('Callout error: ' + e);
        return false;
        //System.debug(res1.toString());
      }
    //}
  }

  @AuraEnabled
  public static Boolean verifyAddresses(Id oppId, String siteUse) {
    Opportunity objOpp = [
      SELECT
        Id,
        Bill_To_Applied_To_All_Stagings__c,
        Ship_To_Applied_To_All_Stagings__c,
        Install_At_Applied_To_All_Stagings__c
      FROM Opportunity
      WHERE Id = :oppId
      WITH USER_MODE
    ];
    if (siteUse == ConstantsHandler.BILL_TO) {
      return objOpp.Bill_To_Applied_To_All_Stagings__c ? true : false;
    } else if (siteUse == ConstantsHandler.SHIP_TO) {
      return objOpp.Ship_To_Applied_To_All_Stagings__c ? true : false;
    } else if (siteUse == ConstantsHandler.INSTALL_AT) {
      return objOpp.Install_At_Applied_To_All_Stagings__c ? true : false;
    } else {
      return false;
    }
  }

  public class StagingWrapper {
    public String revenueAdjustment;
    public String revenueAdjustmentReason;
    public String customerPriceAdjustment;
    public String customerPriceAdjustmentReason;
    public String internalAdjustment;
    public String internalAdjustmentReason;
    public String salesTaxAdjustment;
    public String salesTaxAdjustmentReason;
    public String cvaPrice;
    public String customerDeposit;
    public String currentOraclePrice;
    public String cvaStateTax;
    public String fpdDiscount;
    public String cvaCountyTax;
    public String dealerDiscount;
    public String cvaCityTax;
    public String nacdMerch;
    public String cvaDisttTax;
    public String customerBillable;
    public String NACDProgramCode;
    public String DealerProgramCode;
    public String CFSCProgramCode;
  }

  public class StagingAddressWrapper {
    @AuraEnabled
    public String id;
    @AuraEnabled
    public String type;
    @AuraEnabled
    public String addressLine1;
    @AuraEnabled
    public String addressLine2;
    @AuraEnabled
    public String city;
    @AuraEnabled
    public String state;
    @AuraEnabled
    public String zipPostalCode;
    @AuraEnabled
    public String quoteSource;
    @AuraEnabled
    public Boolean selected;
    @AuraEnabled
    public Boolean isEditable;
    @AuraEnabled
    public String county;
  }

  public class DealerSearch {
    @AuraEnabled
    public Account acc;
    @AuraEnabled
    public List<String> accDetails;
  }
  
}