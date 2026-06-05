global  without sharing class CS_CS2SF_Update {
    global class CSStatus {
        webservice string sourceSystem;
        webservice string opportunityId;
        webservice string transactionNo;
        webservice string assignedUserId;
        webservice string assignedUserName;
        //Added by Shravya Channamadhavuni - US_35835 to populate data for Purpose_of_Application__c
        webservice string purposeOfCreditApplication;
        //Added for Dealer funding project 
        webservice string dealerBranchCode;
        webservice string dealerSalesRep;
        webservice string dealerFinanceRep;
        webservice string financialProduct;
        webservice string creditDecisionFinanceType;
        webservice string contractNumber;
        webservice string transactionStatus;
        webservice string transactionStatusCode;
        webservice string mileStoneStatus;
        webservice string mileStoneStatusCode;
        webservice string decisionStatus;
        webservice string decisionStatusCode;
        webservice string isExternalDeal;
        webservice string transactionStatusEndDate;
        webservice string transactionStatusStartDate;
        webservice string transactionDecisionDate;
        webservice string transactionDecisionAmount;
        webservice string transactionDecisionType;
        webservice string transactionDecisionLevel;
        webservice string totalPotentialExposure;
        webservice string exposureCurrencyCode;
        webservice string documentGenerationTime;
        webservice string transactionCreatedDate;
        webservice string transactionDecisionStatus;
        webservice string registryId;
        webservice string operatingUnit;
        webservice string transactionDecisionEndDate;
        webservice String locTransactionId;
        webservice string isLOC;
        webservice String isTakeDown;
        webservice String locOpportunityId;
        webservice String termInMonths;
        webservice String riskMgmtQueue;
        webservice string profitCenter;
        webservice string dealerSupplierNumber;
        webservice string transactionCountryCode;
        webservice string decisionRoutedToUserName;
        webservice string decisionRoutedToUserFullName;
        webservice string creditDecisionAutoFlag;
        webservice string creditDecisionBy;
        webservice string industry;
        webservice string eSignFlag;
        webservice string completeSubmission;
        webservice string incompleteReason1;
        webservice string incompleteReason2;
        webservice string isVelocity;
        webservice string isCommitted;
        webservice string ownerId;
        webservice string stagingUser;
        webservice string contractSignedDate;
        webservice string fundedDate;
        webservice string creditDecisionRiskTier;
        webservice string dealerCode;
        webservice string isDirectLending;
        //Added by Asha.K as part of ALM - 3605
        webservice string decisionExpiryDate;
        //Added by shravya for ALM 3696
        webservice string renegotiationReason;
        
        webservice followUp followUp;
        webservice creditScroreInfo creditScroreInfo; 
        webservice relatedParties vRelatedParties;
        webservice CSOppProducts vCSOppProducts;
        webservice creditDecisionConditions creditDecisionConditions;
        //Added by Avinash for ALM 3760 for 04/23
        webservice string catCardAmount;
    }
    
    global class CSOppProducts{
        webservice list<CSOppProduct> vCSOppProduct;
    }
    // ALM 3532 start : shankar
    global class creditDecisionConditions{
        webservice list<creditDecisionCondition> creditDecisionCondition;
    }
    global class creditDecisionCondition{
        webservice String code;
        webservice String comments;
    }
    // ALM 3532 End : shankar
    
    global class CSOppProduct{
        webservice String serialNumber;
        webservice String vinNumber;
        webservice String csAssetId;
        webservice String modelId;
        webservice String catAssetId;
        webservice String AssetTypeCode;
        webservice String modelName;
        webservice String modelManufacturer;
        webservice String modelYear;
        webservice String productFamily;
        webservice Integer quantity; //TrxItemQuantity;
        webservice Double unitPrice; //ItemCost;
        webservice String usedStatusCode;
        webservice String AssetIdentifier;
        webservice String GCSSCode;
        webservice String ProgramCode;
        webservice String ProgramType;
        webservice Double UsedPct;
        webservice Double UsedAmt;
        webservice Double totalCashDown;
        webservice Double totalNetTrade;
        webservice Double totalRental;
        webservice string sfdcTempOpportunityID;
        webservice string invoiceNumber;
        webservice string assetId;
        webservice Double assetQuantity;
        webservice Double totalDownPayment;
    }
    
    global class relatedParties{
        webservice list<relatedParty> vRelatedParty;
    }
    
    global class followUp{
        webservice string followUpId;
        webservice string respParty;
        webservice string comments;
        webservice string pendingReason;
        webservice string reasonType;
        webservice string pendingStatus;
        webservice string requestDate;
        webservice string receiveDate;
        webservice string followupItemGroupName;
    }
    
    global class creditScroreInfo{
        webservice string creditScore ;
        webservice string creditScoreScource;
        webservice string creditScoreTimeStamp;
    }
    
    global class relatedParty{
        webservice string relatedPartyCSNum;
        webservice string relatedPartyOEBSID;
        webservice string relationshipTypeCode;
        webservice string ownershipPerc;
        webservice string isThisSignerrelatedParty;
        webservice string ebsOrgName;
        webservice string ebsAccountNumber;
    }
    
    global class Response_Status {
        webservice String Opp_ID;
        webservice String sourceId;
        webservice String status;
        webservice String Response_Code;
        webservice String Response_Message;
        webservice String Response_Severity;
        
    }
    
    
    webservice static Response_Status UpdateOpportunity (CSStatus newStatus) {
        Response_Status response = new Response_Status();
        Opportunity opp = [select Id, Transaction_Status__c, Credit_Decision_Notification_Date__c,Customer_Type__c, LOC_Indicator__c, Term_in_Months__c, Amount,
                           Transaction_Decision_Type__c, Approval_Level_Required__c, Total_Potential_Exposure__c, 
                           Decision_Amount__c, Transaction_Decision_Start_Date__c, documentGenerationTime__c,Transaction_Decision_End_Date__c, Dealer__c,
                           CS_Transaction_ID__c, AccountID, currencyIsoCode, Total_Net_Financed__c, Credit_Risk_Tier__c
                           from Opportunity where CS_Transaction_ID__c =: newStatus.transactionNo LIMIT 1 FOR UPDATE];
        list<string> creditCaseDecisionCodes = new list<string>();
        list<string> LOCMilestonesCodesfordates = new list<string>();
        list<string> cancelCaseCodes = new list<string>();
        list<string> closeRehashCaseCodes2 = new list<string>();
        list<string> closeCreditCaseCodes2 = new list<string>();
        list<string> EFDOCUMENTSGENERATEDCodes2 = new list<string>();
        list<string> EFCUSTACCPTNCCaseCodes2 = new list<string>();
        list<string> openCreditCaseCodes2 = new list<string>();
        list<string> openRehashCaseCodes2 = new list<string>();
         list<string> CS2SF_Milestone_codes2 = new list<string>();
        list<string> autoapprovals2 = new list<string>();

        decimal exchangerate = 1.0;
        boolean isCancelCase = false;
        
        Map<String, CS_Setting__mdt> csSettingsMap = new Map<String, CS_Setting__mdt>();
        for (CS_Setting__mdt setting : [SELECT DeveloperName, value__c, ForecastCategoryName__c, Reason_for_Loss__c, StageName__c, Competitive_Data_Available__c
                                        FROM CS_Setting__mdt
                                        WHERE DeveloperName IN ('LOC_VALUES','AutoApprovals', 'Credit_Case_Decision_Status_Codes', 'Cancel_Codes','Open_Rehash_Case_Status_Codes','Open_Credit_Case_Status_Codes','Close_Rehash_Case_Status_Codes','Close_Credit_Case_Status_Codes','EFCUSTACCPTNC_Codes','EFDOCUMENTSGENERATED_Codes','CS2SF_Milestone_code') WITH USER_MODE]) {
                                            csSettingsMap.put(setting.DeveloperName, setting);
                                        }
        CS_Setting__mdt CS2SF_Milestone_codes = csSettingsMap.get('CS2SF_Milestone_code');
        CS_Setting__mdt LOCCreditCasesfordates = csSettingsMap.get('LOC_VALUES');
        CS_Setting__mdt decisionCases = csSettingsMap.get('Credit_Case_Decision_Status_Codes');
        CS_Setting__mdt cancelCase = csSettingsMap.get('Cancel_Codes');
        CS_Setting__mdt openRehashCases2 = csSettingsMap.get('Open_Rehash_Case_Status_Codes');
        CS_Setting__mdt openCreditCases2 =  csSettingsMap.get('Open_Credit_Case_Status_Codes');
        CS_Setting__mdt closeRehashCases2 = csSettingsMap.get('Close_Rehash_Case_Status_Codes');
        CS_Setting__mdt closeCreditCases2 =  csSettingsMap.get('Close_Credit_Case_Status_Codes');
        CS_Setting__mdt EFCUSTACCPTNCCases2 =  csSettingsMap.get('EFCUSTACCPTNC_Codes');
        CS_Setting__mdt EFDOCUMENTSGENERATEDCases2 = csSettingsMap.get('EFDOCUMENTSGENERATED_Codes');
        CS_Setting__mdt autoapprovals = csSettingsMap.get('AutoApprovals');

        if (cancelCase != null){
            cancelCaseCodes = cancelCase.Value__c.split(';');
        }
        if (decisionCases != null){
            creditCaseDecisionCodes = decisionCases.Value__c.split(';'); 
        }
        if (closeRehashCaseCodes2 != null){
            closeRehashCaseCodes2 = closeRehashCases2.Value__c.split(';');
        }
        if (closeCreditCaseCodes2 != null){
            closeCreditCaseCodes2 = closeCreditCases2.Value__c.split(';'); 
        }
        if (EFDOCUMENTSGENERATEDCodes2 != null){
            EFDOCUMENTSGENERATEDCodes2 = EFDOCUMENTSGENERATEDCases2.Value__c.split(';');
        }
        if (EFCUSTACCPTNCCaseCodes2 != null){
            EFCUSTACCPTNCCaseCodes2 = EFCUSTACCPTNCCases2.Value__c.split(';'); 
        }
          if (openRehashCases2 != null){
             openRehashCaseCodes2 = openRehashCases2.Value__c.split(';'); 
         }
         if (openCreditCases2 != null){
               openCreditCaseCodes2 = openCreditCases2.Value__c.split(';'); 
           }
        if (cancelCaseCodes.contains(newStatus.mileStoneStatusCode)){
            isCancelCase = true;
        }
        if (LOCCreditCasesfordates != null){
            LOCMilestonesCodesfordates = LOCCreditCasesfordates.Value__c.split(';');
        }
        if (CS2SF_Milestone_codes != null){
            CS2SF_Milestone_codes2 = CS2SF_Milestone_codes.Value__c.split(';');
        } 
        
         if(autoapprovals != null) {
            autoapprovals2 = autoapprovals.Value__c.split(';');
        }
        try{
            system.debug('new status = ' + newStatus);
            system.debug('new status Code= ' + newStatus.transactionStatusCode);
            system.debug('incoming status = ' + newStatus.transactionStatus);
            
            if(opp!= null){
                // Set Account.account_ext_id__c to a value UK<ebs OU><ebs account number> for any related parties.
                Map<String, String[]> acctMap = new Map<String, String[]>();
                List<Account> acctList = new List<Account>();
                String[] rpvalues = new String[2];
                
                if(newStatus.vRelatedParties.vRelatedParty.size() > 0 ){ //do we still need this check?
                    for(relatedParty rp : newStatus.vRelatedParties.vRelatedParty){
                        if(rp.ebsOrgName == null || rp.ebsAccountNumber == null){
                            // do nothing
                        } else {
                            rpvalues[0] = rp.ebsOrgName;
                            rpvalues[1] = rp.ebsAccountNumber;
                            acctMap.put(rp.relatedPartyCSNum, rpvalues);
                        }    
                    }
                    acctList = [select Id, CS_CustomerNo__c, account_ext_id__c from Account where CS_CustomerNo__c IN :acctMap.keySet() and recordtype.Name like '%prospect%'];
                    for(Account acct : acctList){
                        if(acct.account_ext_id__c == null){
                            system.debug('Going to set account_ext_id__c for account: ' + acct);
                            rpvalues = acctMap.get(acct.CS_CustomerNo__C);
                            acct.account_ext_id__c = 'UN'+ rpvalues[0] + rpvalues[1];
                        }
                    }
                    update acctList;    
                }
                
                
                system.debug('decision amount = ' + newStatus.transactionDecisionAmount);
                
                opp.Transaction_Status__c = newStatus.transactionStatus;               
                system.debug('transaction status on opp = ' + opp.Transaction_Status__c);
                system.debug('transaction decision status type = ' + newStatus.transactionDecisionType);
                if (newStatus.milestoneStatus == 'Negotiation Start'){
                    opp.Transaction_Decision_Type__c = '';
                }
                else if (newStatus.transactionDecisionType != null && newStatus.transactionDecisionType !=''){
                    opp.Transaction_Decision_Type__c = newStatus.transactionDecisionType;
                }
                
                //ALM 2888
                string sourceDB = '';
                if (newstatus.operatingUnit != null){
                    sourceDB = newstatus.operatingUnit.replace('-','_');
                    sourceDB = sourceDB + '_OU';
                }
                system.debug ('Source DB = ' + sourceDB);
                list<Account> dealer = new list<Account>();
                if (newstatus.dealerSupplierNumber != '' && newstatus.dealerSupplierNumber != null && sourceDB != ''){
                    dealer = [select id from Account where SOURCE__c =: sourceDB and Supplier_Number__c =: newstatus.dealerSupplierNumber
                              and RecordType.DeveloperName = 'Unison_Dealer_Account_Type' limit 1];
                    if (dealer.size() == 0){
                        string acct_ext_id = 'UN' + sourceDB + '_DL' + newstatus.dealerCode;
                        dealer = [select id from Account where ACCOUNT_EXT_ID__c =: acct_ext_id limit 1];
                    }
                }
                
                if (dealer.size() > 0){
                    opp.Dealer__c = dealer[0].Id;                   
                }
                //system.debug('Queried Dealer is ' + dealer[0]);
                
                Schema.DescribeFieldResult OPfieldResult = Opportunity.Approval_Level_Required__c.getDescribe();
                list<Schema.PicklistEntry> OPple = OPfieldResult.getPicklistValues();
                list<string> OPvalidList = new list<string>();
                for( Schema.PicklistEntry f : OPple)
                {
                    OPvalidList.add(f.getValue());
                }       
                if (OPvalidList.contains(newStatus.transactionDecisionLevel)){
                    opp.Approval_Level_Required__c = newStatus.transactionDecisionLevel;
                }
                
                if (newStatus.totalPotentialExposure != null && newStatus.totalPotentialExposure != ''){
                    if (newStatus.exposureCurrencyCode != null && newStatus.exposureCurrencyCode != '' && opp.currencyISOCode != newStatus.exposureCurrencyCode){
                        CurrencyType incomingcurrency = [select ConversionRate from CurrencyType where IsoCode =: newStatus.exposureCurrencyCode];
                        currencyType outgoingcurrency = [select ConversionRate from CurrencyType where IsoCode =: opp.currencyISOCode];
                        exchangerate = (1/(incomingcurrency.ConversionRate))*outgoingcurrency.ConversionRate;
                    }
                    system.debug ('Exchange Rate = ' + exchangerate);
                    opp.Total_Potential_Exposure__c = Decimal.valueof(newStatus.totalPotentialExposure) * exchangerate;
                    
                    
                }
                if (newStatus.transactionDecisionAmount != null && newStatus.transactionDecisionAmount != ''){
                    opp.Decision_Amount__c = Decimal.valueof(newStatus.transactionDecisionAmount);
                }
              
               
              // ALM - 3915 start by Shravya Channamadhavuni 
                if (openRehashCaseCodes2.contains(newStatus.mileStoneStatusCode) || openCreditCaseCodes2.contains(newStatus.mileStoneStatusCode) ){
                    if (newStatus.transactionStatusStartDate != null && newStatus.transactionStatusStartDate != '' && opp.Transaction_Decision_Start_Date__c == null){
                        opp.Transaction_Decision_Start_Date__c =  Datetime.valueOf(newStatus.transactionStatusStartDate);
                    }                 
                }
                
                if (creditCaseDecisionCodes.contains(newStatus.mileStoneStatusCode) || closeRehashCaseCodes2.contains(newStatus.mileStoneStatusCode) || closeCreditCaseCodes2.contains(newStatus.mileStoneStatusCode)){
                    //Commented by Shravya Channamadhavuni for US_43428                      
                        opp.Transaction_Decision_End_Date__c = Datetime.valueOf(newStatus.transactionStatusEndDate);
                }
                
                if(EFDOCUMENTSGENERATEDCodes2.contains(newstatus.mileStoneStatusCode))
                {
                     //Commented by Shravya Channamadhavuni for US_43428
                        
                        opp.documentGenerationTime__c = Datetime.valueof(newstatus.transactionStatusEndDate); 
                }
                
                if(CS2SF_Milestone_codes2.contains(newstatus.mileStoneStatusCode)  || autoapprovals2.contains(newstatus.mileStoneStatusCode))
                {
                    if (newStatus.transactionStatusStartDate != null && newStatus.transactionStatusStartDate != '' && opp.Credit_Decision_Notification_Date__c == null){
                        
                        opp.Credit_Decision_Notification_Date__c = Datetime.valueof(newstatus.transactionStatusStartDate); 
                    }
                }
                
                 // ALM - 3915 end by Shravya Channamadhavuni 
                if(newStatus.isLOC == 'Yes' || newStatus.isTakedown == 'Yes'){
                    opp.LOC_Indicator__c = true;
                }else {
                    opp.LOC_Indicator__c = false;
                }
                if (newStatus.termInMonths != null && newStatus.termInMonths != ''){
                    opp.Term_in_Months__c = Decimal.valueOf(newStatus.termInMonths);
                }              
                
                //DOC SERV Changes
                opp.Industry_Type__c = newStatus.industry;
                opp.Velocity_Transaction__c = newStatus.isVelocity == '1'? true:false;
                opp.Committed_LOC__c = newStatus.isCommitted == '1' ? true: false;
                opp.Complete_Credit_Submission__c = newstatus.completeSubmission;    
                opp.Staging_User__c = newstatus.stagingUser;
                if (newstatus.fundedDate != null && newstatus.fundedDate !='' ){
                    opp.Funded_Date__c = datetime.valueof(newstatus.fundedDate);
                }
                if (newstatus.contractSignedDate!=null && newstatus.contractSignedDate != ''){
                    opp.Contract_Signed_Date__c = date.valueof(newstatus.contractSignedDate);
                }
               
                if (newstatus.vCSOppProducts != null && newstatus.vCSOppProducts.vCSOppProduct!= null && newstatus.vCSOppProducts.vCSOppProduct.size()>0){
                    opp.Invoice_Number__c = newstatus.vCSOppProducts.vCSOppProduct[0].invoiceNumber;
                }
                if (newstatus.ownerId != null && newstatus.ownerId != ''){
                    list<User> tm = [select id from User where CWS_ID__c =: newstatus.ownerId];
                    opp.OwnerId = tm.size() > 0 ? tm[0].Id: null;        
                }
                
                
                system.debug('####monitor#####'+newStatus.financialProduct +'#'+newStatus.eSignFlag);
                system.debug('####monitor#####'+newStatus.creditDecisionFinanceType);
                system.debug('####monitor#####'+newStatus.dealerBranchCode+'##'+newStatus.dealerSalesRep+'#'+newStatus.dealerFinanceRep);
                
                opp.Finance_Type__c = newStatus.financialProduct;
                if(newStatus.eSignFlag !=null && newStatus.eSignFlag  == '1')
                    opp.eSignature__c= 'YES';
                else
                    opp.eSignature__c= 'NO';
                opp.DealerSalesRep__c = newStatus.dealerSalesRep;
                opp.DealerFinanceRep__c = newStatus.dealerFinanceRep;
                opp.Dealer_Branch_Code__c = newStatus.dealerBranchCode;
                if(newStatus.isDirectLending  == '1')
                    opp.Direct_Lending__c= True;
                else
                    opp.Direct_Lending__c= False;  
                
                
                
                //alm 3048
                if( LOCMilestonesCodesfordates.contains(newStatus.mileStoneStatusCode)){
                    //Commented by Shravya Channamadhavuni for US_43428
                        Date transactiondateforopp = Date.valueOf(newStatus.transactionStatusEndDate);
                        opp.CloseDate = transactiondateforopp.addDays(30);
                }
                
                //alm 2888
                opp.Credit_Risk_Tier__c = newstatus.creditDecisionRiskTier;
                if (isCancelCase){
                    opp.ForecastCategoryName = cancelCase.ForecastCategoryName__c;
                    opp.Reason_for_Loss__c = cancelCase.Reason_for_Loss__c;
                    opp.StageName = cancelCase.StageName__c;
                    opp.Is_Competitive_Data_Available__c = cancelCase.Competitive_Data_Available__c;
                }
                
                update opp;              
            }
            //oca update
            list<Online_Credit_Application__c> ocaList = [select id, Status__c from Online_Credit_Application__c where Opportunity__c =: opp.Id];
            if(ocaList.size()>0){
                system.debug('entering oca update');
                list<OCA_Status_Mapping__mdt> statusMapping = [select id, OCA_Status__c from OCA_Status_Mapping__mdt where CS_Decision_Status__c =: newstatus.DecisionStatus or CS_Decision_Status__c =:newstatus.transactionStatus];
                if (statusMapping.size()>0){
                    ocaList[0].Status__c = statusMapping[0].OCA_Status__c;
                    ocaList[0].Retail_Status__c = statusMapping[0].OCA_Status__c;
                    
                }
                update ocaList;
            }                
            
            system.debug('Entering into the case update.....');
            
            list<string> openCreditCaseCodes = new list<string>(); 
            list<string> CFCARetailApprovalCaseCodes = new list<string>();
            list<string> closeCreditCaseCodes = new list<string>();
            list<string> openRehashCaseCodes = new list<string>();
            list<string> closeRehashCaseCodes = new list<string>();
            list<string> routedToUserMilestonesCodes = new list<string>();
            list<string> Docprepmilestonecodes = new List<String>();
            
            //Doc Serv Changes
            list<string> openFundingCaseCodes = new list<string>();
            list<string> openDACaseCodes = new list<string>();
            list<string> openAutoCaseCodes = new list<string>();
            list<string> LocMilestoneCloseCodes = new List<string>();
            list<string> LOCMilestonesCodes = new list<string>();
            boolean isCloseCase = false;
            
            Set<String> developerNames = new Set<String>{
                'Open_Credit_Case_Status_Codes', 
                    'Close_Credit_Case_Status_Codes',
                    'Open_Rehash_Case_Status_Codes', 
                    'Close_Rehash_Case_Status_Codes',
                    'Open_Auto_Case_Status_Codes',
                    'Routed_to_User_Milestones', 
                    'Open_Funding_Case_Status_Codes',
                    'Open_DA_Case_Status_Codes',
                    'CS2SF_CFCA_Retail_Approval',
                    'LOC_VALUES', 
                    'LOC_CLOSE_VALUES', 
                    'DocPrep'
                    };
                        
                        Map<String, String> settingMap = new Map<String, String>();
            for (CS_Setting__mdt setting : [
                SELECT DeveloperName, Value__c
                FROM CS_Setting__mdt
                WHERE DeveloperName IN :developerNames
            ]) {
                settingMap.put(setting.DeveloperName, setting.Value__c);
            }
            
            /*for (String key : settingMap.keySet()) {
String value = settingMap.get(key);
System.debug('Key: ' + key + ', Value: ' + value);
}*/
            
            String openCreditCases = settingMap.get('Open_Credit_Case_Status_Codes');
            String closeCreditCases = settingMap.get('Close_Credit_Case_Status_Codes');
            String openRehashCases = settingMap.get('Open_Rehash_Case_Status_Codes');
            String closeRehashCases = settingMap.get('Close_Rehash_Case_Status_Codes');
            String openAutoCases = settingMap.get('Open_Auto_Case_Status_Codes');
            String routedToUserMilestones = settingMap.get('Routed_to_User_Milestones');
            String openFundingCases = settingMap.get('Open_Funding_Case_Status_Codes');
            String openDACases = settingMap.get('Open_DA_Case_Status_Codes');
            String CFCARetailApprovalCases = settingMap.get('CS2SF_CFCA_Retail_Approval');
            String LOCCreditCases = settingMap.get('LOC_VALUES');
            String LOCCreditCloseCases = settingMap.get('LOC_CLOSE_VALUES');
            String docPrepCases = settingMap.get('DocPrep');
            
            /*system.debug('Open Credit Cases ....' + openCreditCases);
system.debug('Close Credit Cases ....' + closeCreditCases);
system.debug('Open Rehash Cases ....' + openRehashCases);
system.debug('Close Rehash Cases ....' + closeRehashCases);
system.debug('Open Auto Cases ....' + openAutoCases);
system.debug('Routed to User Milestones ....' + routedToUserMilestones);
system.debug('Open Funding Cases ....' + openFundingCases);
system.debug('Open Doc Audit Cases ....' + openDACases);
system.debug('CFCA Approval Cases ....' + CFCARetailApprovalCases);
system.debug('LOC Credit Cases ....' + LOCCreditCases);
system.debug('LOC Credit Close Cases ....' + LOCCreditCloseCases);
system.debug('Doc Prep Cases....' + docPrepCases);*/
            
            system.debug('incoming op id = ' + newStatus.opportunityId );
            //Opportunity TRXid = [select id, CS_Transaction_ID__c, AccountID, Dealer__c from Opportunity where Opportunity.id =: newStatus.opportunityId LIMIT 1];
            
            //system.debug('TRXid ....' + TRXid );
            system.debug('newStatus.transactionStatus....' + newStatus.transactionStatus);
            system.debug('Milestone status code = ' + newStatus.milestoneStatusCode);
            
            if(docPrepCases != null){
                Docprepmilestonecodes = docPrepCases.split(';');
            }
            if (openCreditCases != null){
                openCreditCaseCodes = openCreditCases.split(';'); 
            }
            if(CFCARetailApprovalCases != null){
                CFCARetailApprovalCaseCodes = CFCARetailApprovalCases.split(';');
            }
            if (closeCreditCases != null){
                closeCreditCaseCodes = closeCreditCases.split(';'); 
            }
            if (openRehashCases != null){
                openRehashCaseCodes = openRehashCases.split(';'); 
            }
            if (closeRehashCases != null){
                closeRehashCaseCodes = closeRehashCases.split(';'); 
            }
            if (routedToUserMilestones != null){
                routedToUserMilestonesCodes = routedToUserMilestones.split(';'); 
            }          
            if (openFundingCases != null){
                openFundingCaseCodes = openFundingCases.split(';'); 
            }
            if (openDACases != null){
                openDACaseCodes = openDACases.split(';'); 
            }
            if (openAutoCases != null){
                openAutoCaseCodes = openAutoCases.split(';'); 
            }      
            if (LOCCreditCases != null){
                LOCMilestonesCodes = LOCCreditCases.split(';');
            }
            if (LOCCreditCloseCases != null){
                LocMilestoneCloseCodes = LOCCreditCloseCases.split(';');
            }
            
            system.debug('routed to milestone codes = ' + routedToUserMilestonesCodes);       
            system.debug('All new status model ID vscproducts stage 1' +newstatus.vCSOppProducts.vCSOppProduct[0].assetId);
            set<string> tt = new set<string>();
            
            for(CSOppProduct cpp: newstatus.vCSOppProducts.vCSOppProduct)
            {
                tt.add(cpp.assetId);
            }
            
            system.debug('All Model ID' +tt);
            system.debug('All new status vscproducts' +newstatus.vCSOppProducts.vCSOppProduct);
            system.debug('All new status model ID vscproducts' +newstatus.vCSOppProducts.vCSOppProduct[0].assetId);
            map<string,OpportunityLineItem> mapModelToOLI = new map<string,OpportunityLineItem>();
            for(OpportunityLineItem oppLT : [select id,name,Model__c,Product2.Name,AssetId__c,unitPrice,Quantity,Cash_Down_Per_Product__c,Net_Trade_Per_Product__c,Rental_Per_Product__c,Opportunity_ID__c from OpportunityLineItem where OpportunityId=: newstatus.opportunityId AND AssetId__c in :tt])
            {
                mapModelToOLI.put(oppLT.AssetId__c,oppLT);
            }
            
            List<OpportunityLineItem> OLI = new  List<OpportunityLineItem>();
            
            
            for(CSOppProduct cp: newSTatus.vCSOppProducts.vCSOppProduct)
            {
                if(mapModelToOLI.get(cp.assetId) != null)
                {
                    OpportunityLineItem op = new OpportunityLineItem();
                    op = mapModelToOLI.get(cp.assetId);
                    if(cp.assetQuantity!=null)
                    {
                        op.Quantity =cp.assetQuantity;
                    }
                    if(cp.totalCashDown!=null)
                    {
                        op.Cash_Down_Per_Product__c =  cp.totalCashDown;
                    }
                    if(cp.totalNetTrade!=null)
                    {
                        op.Net_Trade_Per_Product__c =  cp.totalNetTrade;
                    }
                    if(cp.totalRental!=null)
                    {
                        op.Rental_Per_Product__c =  cp.totalRental;
                    }
                    if(cp.unitPrice!=null)
                    {
                        op.UnitPrice = cp.unitPrice;
                    }
                    if(cp.totalDownPayment!=null)
                    {
                        op.Cash_Down_Per_Product__c = cp.totalDownPayment; 
                    }
                    if(cp.serialNumber !=null && cp.serialNumber!='')
                        op.Description  = cp.serialNumber;
                    if(cp.vinNumber !=null && cp.vinNumber!='')
                        op.VIN_Number__c = cp.vinNumber;
                    if(cp.modelYear !=null && cp.modelYear!='')
                        op.Year__c = cp.modelYear;  
                    if(cp.modelManufacturer !=null && cp.modelManufacturer!='')
                        op.Manufacturer__c = cp.modelManufacturer;
                    if(cp.modelName !=null && cp.modelName!='')
                        op.Model__c = cp.modelName;
                    system.debug('pass from here===='+op);
                    OLI.Add(op);
                    
                }   
            }
            
            system.debug('OLI===='+OLI);
            update OLI;
            
            
            
            
            
            
            list<case> loccheck =new List <case>();
            
            loccheck = [select id,CS_Transaction_ID__c,Opportunity__c,AccountId,status,Type,Sub_Type__c from case where CS_Transaction_ID__c=:newStatus.transactionNo and status = 'Open' and Type = 'LOC Credit App' and Sub_Type__c = 'Renewal'];
            
            
            if(loccheck.size() == 0){
                if (LOCMilestonesCodes.contains(newStatus.mileStoneStatusCode)){
                    List<Case> createloccase = new List<Case>();
                    
                    
                    try{
                        //query modifed by shravya for ALM 3854
                        // code added by shravya for ALM 3864 start
                        Case Locquery=[select id,CS_Transaction_ID__c,Opportunity__c,AccountId,status,Type,Sub_Type__c from case where CS_Transaction_ID__c=:String.escapeSingleQuotes(newStatus.transactionNo) and status = 'Closed' and Type = 'LOC Credit App' WITH SECURITY_ENFORCED order by createddate DESC   LIMIT 1];
                        system.Debug('Locquery List records' +Locquery);                        
                        if( Locquery!=null ){
                            openNewCase(newStatus, opp , 'Origination', 'LOC Credit App', 'open', 'Capitalstream','Submitted to Credit', exchangerate,Locquery,'Renewal');//.Id ,Locquery.CS_Transaction_ID__c,Locquery.AccountId, Datetime.valueOf(newStatus.transactionStatusStartDate),'Renewal');
                        }
                        system.debug('Create case loc' +createloccase);
                        
                    }
                    // code added by shravya for ALM 3864 end                  
                    catch(DmlException e) {
                        System.debug('The following exception has occurred: ' + e.getMessage());
                    }
                }
            }
            
            Map<String, Integer> caseCounts = new Map<String, Integer>();
            List<String> caseTypes = new List<String>{'Credit Application', 'Rehash', 'LOC Credit App', 'Credit Line Rehash', 'Funding', 'Document Audit'};
                
                List<AggregateResult> results = [
                    SELECT Type, COUNT(Id)
                    FROM Case
                    WHERE CS_Transaction_Id__c = :opp.CS_Transaction_ID__c
                    AND Type IN :caseTypes
                    AND Status = 'Open'
                    GROUP BY Type
                ];
            
            for (AggregateResult result : results) {
                String caseType = (String)result.get('Type');
                Integer count = (Integer)result.get('expr0');
                caseCounts.put(caseType, count);
            }
            
            Integer creditCaseCount = caseCounts.get('Credit Application') != null ? caseCounts.get('Credit Application') : 0; 
            Integer rehashCaseCount = caseCounts.get('Rehash') != null ? caseCounts.get('Rehash') : 0;
            Integer locCaseCount = caseCounts.get('LOC Credit App') != null ? caseCounts.get('LOC Credit App') : 0;
            Integer locRehashCaseCount = caseCounts.get('Credit Line Rehash') != null ? caseCounts.get('Credit Line Rehash') : 0; 
            Integer fundingCaseCount = caseCounts.get('Funding') != null ? caseCounts.get('Funding') : 0; 
            Integer DACaseCount = caseCounts.get('Document Audit') != null ? caseCounts.get('Document Audit') : 0;       
            
            /*if (openRehashCaseCodes.contains(newStatus.mileStoneStatusCode)){
opp.Transaction_Decision_End_Date__c = null;
}
*/
            
            list<Case> updateCaseList = new list<Case>();
            list<KCP_Activities__c> updateKCPList = new list<KCP_Activities__c>();          
            list<Case> existingCaseList = [select id, Type, Transaction_status__c, Last_Decision_Date__c, Approved_Credit__c, status, Owner.Name,OwnerId, Credit_Decision_Status__c, Credit_Risk_Tier__c,
                                           RM_Total_Potential_Exposure__c, RM_Transaction_Decision_Type__c, RM_Approval_Level_Required__c, First_Credit_Decision_Date__c, recordtype.name
                                           from Case where CS_Transaction_Id__c =: opp.CS_Transaction_ID__c and Status != 'Closed' and Status != 'Cancelled'];
            system.debug('existingCaseList:'+existingCaseList);//rmeda
            List<Default_Case_Attributes_for_CS2SF__mdt> lstOfMetadata = new List<Default_Case_Attributes_for_CS2SF__mdt>();
            String assigneduserIdStr = newStatus.assignedUserId;
            lstOfMetadata = [SELECT Id, Developername, FPD_Office__c, FPD_Division__c, FPD_Department__c from Default_Case_Attributes_for_CS2SF__mdt where developername=: assigneduserIdStr];
            String depVar ='' ;
            System.debug('### lstOfMetadata '+lstOfMetadata);
            if(!lstOfMetadata.isEmpty()) {
                depVar = lstOfMetadata[0].FPD_Department__c;
            }
            System.debug('### depVar '+depVar);
            List<Case> relatedCase = [SELECT id,RecordTypeId,OwnerId,AccountId,Dealer_Name__c,Origination_System__c,CS_Transaction_ID__c,Type,ParentId,Sub_Type__c,Opportunity__c,Subject FROM Case where CS_Transaction_ID__c =: newStatus.transactionNo];
            //Added By AV Starts for ALM 2947
            list<user> caseOwner1 = new list<user>();
            list<Group> queueId1 = new list<Group>();
            if (assigneduserIdStr != null && assigneduserIdStr != ''){
                caseOwner1 = [select Id, CWS_ID__c, FPD_Office__c, FPD_Division__c, ManagerId from User where CWS_ID__c =: assigneduserIdStr];
                queueId1 = [select id, DeveloperName from Group where type = 'Queue' and DeveloperName =: assigneduserIdStr limit 1];
            }
            
            //Added By AV Ends for ALM 2947
            
            if (existingCaseList != null && existingCaseList.size() != 0){
                
                system.debug('Entering case updates');  
                list<KCP_Activities__c> updateCreditKCP = new list <KCP_Activities__c>();
                list<User> assignedUser = new list<User>();
                list<User> routedToUser = new list<User>();
                system.debug('transaction status = ' + newStatus.transactionStatus);
                system.debug('milestone status = ' + newStatus.mileStoneStatus);
                
                list<CS_Milestone_Table__mdt> csMilestones = new list<CS_Milestone_Table__mdt>();
                string thequery = 'select CS_Milestone_Name__c, KCP_Activity_Name__c from CS_Milestone_Table__mdt where CS_Milestone_Name__c like \'';
                
                if (newStatus.transactionStatus != '' && newStatus.transactionStatus != null && closeCreditCaseCodes.contains(newStatus.transactionStatus) ){
                    string transQuery = thequery + String.escapeSingleQuotes(newStatus.transactionStatus) + '\'';
                    csMilestones = Database.query(transQuery);
                    system.debug('csMilestones::'+csMilestones);//rmeda
                }
                
                if (newStatus.mileStoneStatus != '' && newStatus.mileStoneStatus != null){
                    string milestoneRP = newStatus.mileStoneStatus.replace('\'','');
                    string milesQuery = thequery + String.escapeSingleQuotes(milestoneRP) + '\'';
                    //system.debug('milestone query = ' + milesQuery);    
                    list<CS_Milestone_Table__mdt> csMilestones2 = database.query(milesQuery);
                    csMilestones.addall(csMilestones2);
                }
                
                
                system.debug('KCP transformation = ' + csMilestones);
                
                if (csMilestones.size() > 0){
                    set<string> csNames = new set<string>();
                    for (CS_Milestone_Table__mdt cs: csMilestones){
                        system.debug('CS Milestone Name = ' + cs.CS_Milestone_Name__c);
                        system.debug('SFDC KCP Name = ' + cs.KCP_Activity_Name__c);
                        csNames.add(cs.KCP_Activity_Name__c);
                    }
                    updateCreditKCP = [select Id, KCP_Activity_Name__c, Assigned_To__c, Actual_Start__c, Actual_Completion__c, case__c 
                                       from KCP_Activities__c where KCP_Activity_Name__c IN: csNames
                                       and Case__c IN: existingCaseList];
                    system.debug('updateCreditKCP:'+updateCreditKCP);//rmeda
                }
                
                if (newStatus.assignedUserId != null && newStatus.assignedUserId != ''){
                    assignedUser = [select Id, CWS_ID__c from User where CWS_ID__c =: newStatus.assignedUserId];
                }
                if (newStatus.decisionRoutedToUserName != null && newStatus.decisionRoutedToUserName != ''){
                    routedToUser = [select Id, CWS_ID__c from User where CWS_ID__c =: newStatus.decisionRoutedToUserName];
                }
                
                system.debug('KCP Activities = ' + updateCreditKCP);
                system.debug('Assigned user = ' + assignedUser);
                system.debug('list of cases = ' + existingCaseList);
                
                //Doc Serv changes
                /*CS_Pending_Reason__c pr = new CS_Pending_Reason__c ();
if (newStatus.followup != null && newStatus.followup.followupItemGroupName != 'Credit Pending Items'){
pr.CS_Ext_ID__c = newStatus.followup.followUpId;
pr.Responsible_Party__c = newStatus.followup.respParty;
pr.Comments__c = newStatus.followup.comments;
pr.Pending_Reason__c = newStatus.followup.pendingReason;
pr.Pending_Reason_Type__c = newStatus.followup.reasonType;
pr.Pending_Status__c = newStatus.followup.pendingStatus;
if (newStatus.followup.requestDate!= null && newStatus.followup.requestDate != ''){
pr.Date_Requested__c = Date.valueof(newStatus.followup.requestDate);
}
if (newStatus.followup.receiveDate != null && newStatus.followup.receiveDate !=''){
pr.Date_Received__c = Date.valueof(newStatus.followup.receiveDate);
}

}
System.debug('### assignedUserId '+newStatus.assignedUserId);
System.debug('### existingCaseList '+existingCaseList);
*/
                
                list<Group> queueId = [select id, developername from Group where type = 'Queue' and name =: newStatus.riskMgmtQueue limit 1];
                
                //List<Case> relatedCase = [SELECT id,RecordTypeId,OwnerId,AccountId,Dealer_Name__c,Origination_System__c,CS_Transaction_ID__c,Type,ParentId,Sub_Type__c,Opportunity__c,Subject FROM Case where CS_Transaction_ID__c =: newStatus.transactionNo];
                list<KCP_Activities__c> corpCred = [select Id, KCP_Activity_Name__c, Actual_Completion__c, Actual_Start__c, case__c
                                                    from KCP_Activities__c where KCP_Activity_Name__c = 'Corporate Credit Analyst Review' and case__c IN: existingCaseList ];
                system.debug('corporate credit analyst list = ' + corpCred);
                List<Case> Dupcases = new List<Case>();
                if(newstatus.mileStoneStatusCode=='EFCANCELLED')
                {
                    cancelDocPrepCase(newStatus);
                }
                
                for (Case c: existingCaseList){
                    
                    if ((c.Type == 'Credit Application' || c.Type == 'LOC Credit App') 
                        && (closeCreditCaseCodes.contains(newStatus.transactionStatus) || closeCreditCaseCodes.contains(newStatus.mileStoneStatusCode))){
                            isCloseCase = true;
                        }else if (c.Type =='Rehash' && closeRehashCaseCodes.contains(newStatus.mileStoneStatusCode)){
                            isCloseCase = true;
                        }
                    if(c.Owner.Name == 'EIS ACCOUNT'){
                        System.debug('### inside npw 2');
                        c.FPD_Office__c = '';
                        c.FPD_Division__c = '';
                        c.FPD_Department__c = depVar;
                    }
                    
                    
                    //ALM 2888
                    c.Credit_Risk_Tier__c = newstatus.creditDecisionRiskTier;
                    // AV code starts for ALM 2947
                    string mlscode = (newstatus.mileStoneStatusCode).toUpperCase();
                    list<CS_Setting__mdt> lstofmilestonemetadata = [select id, value__C from CS_Setting__mdt where DeveloperName = 'CS2SF_Milestone_code'];
                    list<String> lstoflabel = new List<String>();//(lstofmilestonemetadata[0].value__c).split(';');
                    Boolean chkmetadata = false;
                    if(!lstofmilestonemetadata.isEmpty()) {
                        lstoflabel = (lstofmilestonemetadata[0].value__c).split(';');
                        chkmetadata = lstoflabel.contains(mlscode);
                    }
                    
                    if (chkmetadata){
                        if (caseOwner1.size() > 0 && c.type!='Credit to Cash'){
                            c.OwnerId = caseOwner1[0].Id;
                        } else if (queueId1.size() > 0 && c.type!='Credit to Cash'){
                            c.OwnerId = queueId1[0].Id;
                        }
                    }
                    
                    
                    //  system.debug('List of checkDocPrep'+checkDocPrep);
                    //    system.debug('List size'+checkDocPrep.size());
                    
                    /* if(checkDocPrep.size()==0)
{
for(Case doca:relatedCase)
{
if( doca.Type=='Credit Application' && newstatus.mileStoneStatusCode=='EFCFASDOCPREPSTARTED'){
for(Group G:Queuedata)
{
case Doccases = new case();
Doccases.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Origination').getRecordTypeId();
Doccases.OwnerId =G.Id;
Doccases.AccountId = doca.AccountId;
Doccases.Dealer_Name__c = doca.Dealer_Name__c;
Doccases.Origination_System__c = doca.Origination_System__c;
Doccases.CS_Transaction_ID__c = doca.CS_Transaction_ID__c;
Doccases.Type = 'Doc Prep';
Doccases.ParentId = doca.ParentId;
Doccases.Sub_Type__c='Manual Docs';
Doccases.Opportunity__c=doca.Opportunity__c;
Doccases.Subject='CVA';  
// Doccases.OwnerId ='CFAS-CatCVA-Origination';    
Dupcases.add(Doccases);
}
}
}
}
System.debug('List of DupCases'+Dupcases);*/
                    
                    
                    // AV code ends for ALM 2947
                    //Doc Serv changes
                    if (c.Type == 'Funding'){
                        system.debug('im in funding case');
                        c.E_Signature_Documents_Received__c = newstatus.eSignFlag=='1'?'YES':'NO';
                    }
                    
                    if (c.Type == 'Credit to Cash' || c.Type == 'Credit Application' || c.Type == 'LOC Credit App')// Added LOC CREDIT APP for ALM 4931
                    {
                        c.Credit_Submission__c = newstatus.completeSubmission;
                        c.reason_for_incomplete_app_1__c = newstatus.incompleteReason1;
                        c.reason_for_incomplete_app_2__c = newstatus.incompleteReason2;
                    }
                    
                    /*
if (c.Type == 'Credit to Cash'){
pr.Case__c = c.Id;
}*/
                    
                    c.Transaction_status__c = newStatus.transactionStatus;
                    if (openRehashCaseCodes.contains(newStatus.mileStoneStatusCode)){
                        c.Credit_Decision_Status__c = '';
                    }else if (newStatus.transactionDecisionStatus != '' && newStatus.transactionDecisionStatus != null){
                        c.Credit_Decision_Status__c = newStatus.transactionDecisionStatus;
                    }
                    
                    //c.Last_Decision_Date__c = opp.Transaction_Decision_End_Date__c;
                    //c.First_Credit_Decision_Date__c = opp.Transaction_Decision_Start_Date__c;
                    
                    if (creditCaseDecisionCodes.contains(newStatus.mileStoneStatusCode)){
                        if (newStatus.transactionStatusStartDate != null && newStatus.transactionStatusStartDate != '' && c.First_Credit_Decision_Date__c == null){
                            c.First_Credit_Decision_Date__c =  Datetime.valueOf(newStatus.transactionStatusStartDate);
                        }
                                            //Commented by Shravya Channamadhavuni for US_43428
                            c.Last_Decision_Date__c = Datetime.valueOf(newStatus.transactionStatusEndDate);                            
                        if (c.Last_Decision_Date__c == null && newStatus.transactionStatusStartDate != null && newStatus.transactionStatusStartDate != ''){
                            c.Last_Decision_Date__c = Datetime.valueOf(newStatus.transactionStatusStartDate);
                        }
                    } 
                     //Added by Shravya channamadhavuni for US_76952 Start
                      if(EFCUSTACCPTNCCaseCodes2.contains(newStatus.mileStoneStatusCode))
                      {
                           c.Last_Decision_Date__c = Datetime.valueOf(newStatus.transactionStatusEndDate);    
                      }
                    //Added by Shravya channamadhavuni for US_76952 End
                    if (newStatus.transactionDecisionAmount != null && newStatus.transactionDecisionAmount !=''){
                        c.Approved_Credit__c = Decimal.valueOf(newStatus.transactionDecisionAmount);
                    }
                    if(newStatus.totalPotentialExposure != null && newStatus.totalPotentialExposure != ''){
                        c.RM_Total_Potential_Exposure__c = Decimal.valueOf(newStatus.totalPotentialExposure) * exchangerate;
                    }
                    system.debug('total exposure on case = ' + c.RM_Total_Potential_Exposure__c);
                    if (newStatus.transactionDecisionType != null && newStatus.transactionDecisionType !=''){
                        c.RM_Transaction_Decision_Type__c = newStatus.transactionDecisionType;
                    }
                    
                    /*Added by Asha.K as part of ALM3605 - -- START*/
                    if (newStatus.decisionExpiryDate != null && newStatus.decisionExpiryDate !=''){
                        c.Decision_Expires__c = date.valueof(newStatus.decisionExpiryDate);
                    }
                    
                    /*Added by Asha.K as part of ALM3605 - -- END*/
                    
                    
                    
                    Schema.DescribeFieldResult fieldResult = Case.RM_Approval_Level_Required__c.getDescribe();
                    list<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                    list<string> validList = new list<string>();
                    for( Schema.PicklistEntry f : ple)
                    {
                        validList.add(f.getValue());
                    }       
                    if (validList.contains(newStatus.transactionDecisionLevel)){
                        c.RM_Approval_Level_Required__c = newStatus.transactionDecisionLevel;
                    }                   
                    system.debug('risk Mgmt Queue = ' + newStatus.riskMgmtQueue);
                    if (queueId != null && queueId.size() > 0 && c.type != 'Credit to Cash'  && newStatus.mileStoneStatus == 'Risk Management Review Start' ){
                        c.OwnerId = queueId[0].Id;                  
                    }
                    //list<KCP_Activities__c> updateCorpCred = new list<KCP_Activities__c>();
                    system.debug('update KCP');
                    
                    for (KCP_Activities__c kcp: updateCreditKCP){
                        if(c.Id == kcp.case__c ){
                            
                            system.debug('KCP Name = ' + kcp.KCP_Activity_Name__c);
                            system.debug('KCP Start Date = ' + kcp.Actual_Start__c);
                            system.debug('KCP End Date = ' + kcp.Actual_Completion__c);
                            system.debug('new status enddate = ' + newStatus.transactionStatusEndDate);
                            system.debug('routed to user = ' + routedToUser);
                            system.debug('should it be routed to??? ' + routedToUserMilestonesCodes.contains(newStatus.milestoneStatus));
                            system.debug('is it close case?' + isCloseCase);
                            
                            if(routedToUserMilestonesCodes.contains(newStatus.milestoneStatus)){
                                system.debug('going in to Routed to');
                                //Commented by Shravya Channamadhavuni for US_43428
                                    if (routedToUser.size()>0){
                                        kcp.Owner__c = routedToUser[0].Id;
                                    }
                                    kcp.Owner_Name__c = newStatus.decisionRoutedToUserFullName;                                
                            }else {
                                system.debug('going in to Assigned to');
                                if (assignedUser.size()>0){
                                    kcp.Owner__c = assignedUser[0].Id;
                                }
                                kcp.Owner_Name__c = newStatus.assignedUserName;
                            }                           
                            
                            if (kcp.KCP_Activity_Name__c != 'Analyst Activity') {
                                if (newStatus.transactionStatusStartDate != null && newStatus.transactionStatusStartDate != '' && newStatus.milestonestatus != 'Risk Management Review End' ){
                                    kcp.Actual_Start__c = datetime.valueof(newStatus.transactionStatusStartDate);
                                }
                                //Commented by Shravya Channamadhavuni for US_43428
                               if ((newStatus.transactionStatusEndDate != null && newStatus.transactionStatusEndDate != '') && newStatus.milestonestatus != 'Risk Management Review Start' &&  !closeCreditCaseCodes.contains(newStatus.transactionStatus)){
                                        System.debug('### Inside Here Actual Completetion ');
                                        kcp.Actual_Completion__c = datetime.valueof(newStatus.transactionStatusEndDate);
                                    }
                            }
                            
                            if (isCloseCase && kcp.KCP_Activity_Name__c == 'Analyst Activity'){
                                system.debug('KCP Name = ' + kcp.KCP_Activity_Name__c);
                                system.debug('Case Type = ' + c.Type);
                                kcp.Actual_Completion__c = system.now();
                            }
                            System.debug('### kcp '+kcp);
                            updateKCPList.add(kcp);
                        }
                    }
                    
                    if (corpCred.size() > 0){
                        system.debug('update corporate credit analyst');    
                        for (KCP_Activities__c kcp2: corpCred){
                            if (c.Id == kcp2.case__c && kcp2.Actual_Completion__c == null && kcp2.Actual_Start__c != null 
                                && (newStatus.milestonestatus == 'Corporate Credit Manager Review' || newStatus.milestonestatus == 'Chief Risk Officer Review' || newStatus.milestonestatus == 'Vice President, CFSC Review') 
                                && newStatus.transactionStatusStartDate != null && newStatus.transactionStatusStartDate != ''){
                                    kcp2.Actual_Completion__c = datetime.valueof(newStatus.transactionStatusStartDate);
                                    updateKCPList.add(kcp2);
                                } 
                            if (isCloseCase && kcp2.Actual_Start__c != null && kcp2.Actual_Completion__c == null){
                                kcp2.Actual_Completion__c = system.now();
                                updateKCPList.add(kcp2);
                            }
                        }
                    }
                    
                    if (isCloseCase){
                        c.Status = 'Closed';
                    }
                    if (isCancelCase){
                        c.Status = 'Cancelled';
                    }
                    updateCaseList.add(c);
                    
                }
                
                system.debug ('update kcp list = ' + updateKCPList);
                update updateKCPList;
                update updateCaseList;    
                
                /*
//doc serv changes
if (newStatus.followup != null && newStatus.followup.followUpId != null && newStatus.followup.followUpId != '' && pr != null
&& newStatus.followup.followupItemGroupName != 'Credit Pending Items'){
upsert pr CS_Ext_ID__c;
}
*/
            }
            system.debug('Entering case Create');   
            System.debug('### openCreditCaseCodes '+openCreditCaseCodes);
            System.debug('### creditCaseCount '+creditCaseCount);
            System.debug('### newStatus '+newStatus);
            
            System.debug('&&& 1 ' +openCreditCaseCodes.contains(newStatus.mileStoneStatusCode));
            System.debug('&&& 2' +creditCaseCount);
            System.debug('&&& 3' +newStatus.isLOC == 'No');
            System.debug('&&& 4' +newStatus.transactionStatusEndDate);
            
            System.debug('&&& openAutoCaseCodes ' +openAutoCaseCodes);
            System.debug('&&& openRehashCaseCodes' +openRehashCaseCodes);
            System.debug('&&& openFundingCaseCodes ' +openFundingCaseCodes);
            System.debug('&&& openDACaseCodes ' +openDACaseCodes);
            System.debug('&&& newStatus.mileStoneStatusCode ' +newStatus.mileStoneStatusCode);
            System.debug('&&& newStatus.transactionCountryCode ' +newStatus.transactionCountryCode);
            // Added by Shankar ALM 3426 - Start
            list<string> setProfitCenter = new list<String>();
            list<string> setcreditDecisionCodes = new list<String>();
            boolean isCreditDecisionCode = false;
            list<CS_CFCARetailApproval__mdt>  RetailApproval = [select Id,CreditScore__c,ProfitCenter__c,Country__c,DecisionType__c,creditDecisionAutoFlag__c,creditDecisionBy__c,creditDecisionCodes__c from CS_CFCARetailApproval__mdt where Country__c =: newStatus.transactionCountryCode];
            system.debug('**RetailApproval***'+RetailApproval);
            //Removed by Avinash for ALM 3760 for 04/23
            /*
Decimal CreditScore = -1;
if(!RetailApproval.isEmpty() && RetailApproval[0].creditDecisionCodes__c != ''){
setcreditDecisionCodes = RetailApproval[0].creditDecisionCodes__c.split(',');
}
if(newStatus.creditScroreInfo.creditScore != '' ){
CreditScore = decimal.valueof(newStatus.creditScroreInfo.creditScore);
}

// ALM 3532 : Shankar
System.debug('--newStatus.creditDecisionConditions---'+newStatus.creditDecisionConditions);
if(newStatus.creditDecisionConditions != null && newStatus.creditDecisionConditions.creditDecisionCondition != null ){
for(creditDecisionCondition CDC : newStatus.creditDecisionConditions.creditDecisionCondition){
//if(!setcreditDecisionCodes.isEmpty() && setcreditDecisionCodes.contains(CDC.code)){
system.debug('--CDC.code---'+CDC.code);
isCreditDecisionCode = true;
break;
}
}
}
*/
            if(!RetailApproval.isEmpty()){
                //Added by Avinash for ALM 3760 for 04/23
                Decimal catCardAmount = 0;
                if(newStatus.catCardAmount != '' ){
                    catCardAmount = decimal.valueof(newStatus.catCardAmount);
                }
                setProfitCenter = RetailApproval[0].ProfitCenter__c.split(',');
                //Custom metadata data should be configured properly according to the country requirments. EX: US needs to have creditscore 
                /*if((newStatus.transactionStatusEndDate != null && newStatus.transactionStatusEndDate != '') && CFCARetailApprovalCaseCodes.contains(newStatus.mileStoneStatusCode) && setProfitCenter.contains(newStatus.profitCenter)  
&& (RetailApproval[0].CreditScore__c == null || CreditScore >= RetailApproval[0].CreditScore__c)){
if(RetailApproval[0].creditDecisionAutoFlag__c == true){
if(newStatus.creditDecisionAutoFlag == '1' || (newStatus.creditDecisionAutoFlag == '0' && RetailApproval[0].DecisionType__c.split(',').contains(newStatus.transactionDecisionType ))){
openNewCase (newStatus, opp, 'Origination', 'CFCA Retail Approval', 'Open', 'Capitalstream', '', exchangerate,null,'');
}
}else{
openNewCase (newStatus, opp, 'Origination', 'CFCA Retail Approval', 'Open', 'Capitalstream', '', exchangerate,null,'');
}
}

// commented above condition and replaced below for ALM 3532 : Shankar 
if(((newStatus.transactionStatusEndDate == null || newStatus.transactionStatusEndDate == '') && (newStatus.transactionStatusStartDate != null && newStatus.transactionStatusStartDate != '') && CFCARetailApprovalCaseCodes.contains(newStatus.mileStoneStatusCode) && setProfitCenter.contains(newStatus.profitCenter))
&& ((CreditScore >= RetailApproval[0].CreditScore__c && newStatus.creditDecisionBy == RetailApproval[0].creditDecisionBy__c) || (newStatus.creditDecisionBy != RetailApproval[0].creditDecisionBy__c && isCreditDecisionCode) )){
openNewCase (newStatus, opp, 'Origination', 'CFCA Retail Approval', 'Open', 'Capitalstream', '', exchangerate,null,'');
}
*/
                //Added by Avinash for ALM 3760 for 04/23
               //transactionStatusEndDate Commented by Shravya Channamadhavuni for US_43428

                if((newStatus.transactionStatusStartDate != null && newStatus.transactionStatusStartDate != '') && CFCARetailApprovalCaseCodes.contains(newStatus.mileStoneStatusCode) && setProfitCenter.contains(newStatus.profitCenter) && catCardAmount > 0 ){
                       openNewCase (newStatus, opp, 'Origination', 'CFCA Retail Approval', 'Open', 'Capitalstream', '', exchangerate,null,'');
                   }
            }
            
            // Added by Shankar ALM 3426 - End
            //transactionStatusEndDate Commented by Shravya Channamadhavuni for US_43428
            if (openCreditCaseCodes.contains(newStatus.mileStoneStatusCode) && creditCaseCount == 0 && newStatus.isLOC == 'No'){
                system.debug('opening credit to cash case');
                openNewCase (newStatus, opp, 'Origination', 'Credit to Cash', 'Open', 'Capitalstream', 'Submitted to Credit', exchangerate,null,'');
            }            
            system.debug('milestone status code = ' + newStatus.mileStoneStatusCode);
            system.debug('rehash case count = ' + rehashCaseCount);
            string parentId = '';
            Case parentcaseId;
            list<Case> parentCase = [select id,CS_Transaction_ID__c,AccountId from Case where Opportunity__c =: opp.Id and Type = 'Credit to Cash' and Status != 'Closed'];
            if (parentCase.size()>0){
                parentId = parentCase[0].Id;
                parentcaseId = parentCase[0];
            }
            /*if (openAutoCaseCodes.contains(newStatus.mileStoneStatusCode) && parentId != null && parentId !=''){
list<Case> creditAppCase = [select id, status from case where ParentId =: parentId and Type = 'Credit Application' and Opportunity__c =: opp.Id and status = 'Open'];
if (creditAppCase.size() > 0){
creditAppCase[0].status = 'Closed';
}

update creditAppCase;
}*/
            
            
            
            
            if (openRehashCaseCodes.contains(newStatus.mileStoneStatusCode) && rehashCaseCount == 0 && newStatus.isLOC == 'No'){
                system.debug('opening rehash case');
                //Modified by shravya for ALM 3696
                //???openNewCase(newStatus, opp, 'Origination', 'Rehash', 'Open', 'Capitalstream', 'Credit Rehash', exchangerate, parentId,null,'');            
                openNewCase(newStatus, opp, 'Origination', 'Rehash', 'Open', 'Capitalstream', 'Credit Rehash', exchangerate,parentcaseId,newStatus.renegotiationReason);            
            }
            //transactionStatusEndDate Commented by Shravya Channamadhavuni for US_43428
            if (newStatus.isLOC == 'Yes' && openCreditCaseCodes.contains(newStatus.mileStoneStatusCode) && locCaseCount == 0){
                system.debug('opening LOC case');
                openNewCase(newStatus, opp, 'Origination', 'LOC Credit App', 'Open', 'Capitalstream', 'Submitted to Credit', exchangerate,parentcaseId,'');            
            }
            if (newStatus.isLOC == 'Yes' && openRehashCaseCodes.contains(newStatus.mileStoneStatusCode) && locRehashCaseCount == 0){
                system.debug('opening LOC Rehash case');
                //???openNewCase(newStatus, opp, 'Origination', 'Credit Line Rehash', 'Open', 'Capitalstream', 'Rehash', exchangerate,parentId,null);            
                openNewCase(newStatus, opp, 'Origination', 'Credit Line Rehash', 'Open', 'Capitalstream', 'Rehash', exchangerate,parentcaseId,'');            
            }
            if (openFundingCaseCodes.contains(newStatus.mileStoneStatusCode) && fundingCaseCount == 0 && ParentId != ''){
                
                /*list<Case> parentCase = [select id from Case where Opportunity__c =: opp.Id and Type = 'Credit to Cash'];
if (parentCase.size()>0){
parentId = parentCase[0].Id;
}*/
                //???openNewCase(NewStatus, opp, 'Origination', 'Funding', 'Open', 'Capitalstream', 'Funding', exchangerate,parentId,null);
                openNewCase(NewStatus, opp, 'Origination', 'Funding', 'Open', 'Capitalstream', 'Funding', exchangerate,parentcaseId,'');
            }
            if (openDACaseCodes.contains(newStatus.mileStoneStatusCode) && DACaseCount == 0 && ParentId != ''){
                /*list<Case> parentCase = [select id from Case where Opportunity__c =: opp.Id and Type = 'Credit to Cash'];
if (parentCase.size()>0){
parentId = parentCase[0].Id;
}*/
                //???openNewCase(NewStatus, opp, 'Origination', 'Document Audit', 'Open', 'Capitalstream', 'Document Audit', exchangerate,parentId,null);
                openNewCase(NewStatus, opp, 'Origination', 'Document Audit', 'Open', 'Capitalstream', 'Document Audit', exchangerate,parentcaseId,'');
            }
            List<Case> checkDocPrep = new List<Case>();
            //List<Case> relatedCase = new List<Case>();
            string docPrepparentId = '';
            Case docPrepparentcaseId= new Case();
            if(Limits.getQueries() < Limits.getLimitQueries()){
                checkDocPrep = [SELECT id,RecordTypeId,OwnerId,AccountId,Dealer_Name__c,Origination_System__c,CS_Transaction_ID__c,Type,ParentId,Sub_Type__c,Opportunity__c,Subject FROM Case where CS_Transaction_ID__c =: newStatus.transactionNo and type='Doc Prep'];
                //relatedCase = [SELECT id,RecordTypeId,OwnerId,AccountId,Dealer_Name__c,Origination_System__c,CS_Transaction_ID__c,Type,ParentId,Sub_Type__c,Opportunity__c,Subject FROM Case where CS_Transaction_ID__c =: newStatus.transactionNo];
                //if (relatedCase.size()>0){
                //  docPrepparentId = relatedCase[0].Id;
                //  docPrepparentcaseId = relatedCase[0];
                //}
            }
            
            if (relatedCase.size()>0){
                for(case cs : relatedCase){
                    if(cs.Type == 'Doc Prep' ){
                        checkDocPrep.add(cs);
                    }
                }
                docPrepparentId = relatedCase[0].Id;
                docPrepparentcaseId = relatedCase[0];
            }
            system.debug('Docprepmilestonecodes' + Docprepmilestonecodes);
            //transactionStatusEndDate Commented by Shravya Channamadhavuni for US_43428
            if(Docprepmilestonecodes.contains(newStatus.mileStoneStatusCode) && checkDocPrep.size() == 0)
            {
                openNewCase(newStatus, opp, 'Origination', 'Doc Prep', 'Open', 'Capitalstream', 'CVA', exchangerate,docPrepparentcaseId,'Manual Docs'); 
            }
            
        }catch(exception  e){
            system.debug('catch on Opp update: ' + e.getCause() + ' ' + e.getMessage());
            response.Response_Code = 'SfdcOppUpd';
            response.Response_Message = 'Error Cause: ' + e.getCause() + 'Error message: ' + e.getMessage()  + 'Stack Trace: ' + e.getStackTraceString();
            response.Response_Severity = 'Error';
            return response;    
        }
        
        response.Response_Code = 'SFDC20000';
        response.Response_Message = 'Opportunity Successfully Updated to Salesforce';
        response.Response_Severity = 'Info';
        response.Opp_ID = opp.Id;
        return response;
    }
    //    public static void openNewCase(CSStatus newStatus, Opportunity opp, string caseRecordType, string caseType, string caseStatus, string origin, string subject, decimal exchangerate, string parentCaseId,string CsTransactionId,String AccId,Datetime firstCredit,String subtype){
    
    public static void openNewCase(CSStatus newStatus, Opportunity opp, string caseRecordType, string caseType, string caseStatus, string origin, string subject, decimal exchangerate, Case caseQry,String subType){ //,String AccId,Datetime firstCredit,String subtype
        system.debug('### 1 newStatus '+newStatus);
        system.debug('### 1 opp '+opp);
        system.debug('### 1 caseRecordType '+caseRecordType);
        system.debug('### 1 caseType '+caseType);
        system.debug('### 1 caseStatus '+caseStatus);
        system.debug('### 1 origin '+origin);
        system.debug('### 1 subject '+subject);
        system.debug('### 1 exchangerate '+exchangerate);
        
        Case newCase = new Case(); 
        ID parentCaseId ;
        system.debug('Parentcase id' +parentCaseId);
        string CsTransactionId ='';
        ID AccId ;
        ID docPrepParentId;
        Datetime firstCredit =Datetime.valueOf(newStatus.transactionStatusStartDate);
        
        
        
        //ALM3048 Digvijay
        if(caseQry!=null)
        {
            if(caseQry.Id != null)  
                parentCaseId= caseQry.Id;
            if(caseQry.CS_Transaction_ID__c !=null && caseQry.CS_Transaction_ID__c !='')
                CsTransactionId =caseQry.CS_Transaction_ID__c;
            if(caseQry.AccountId !=null)  
                AccId =caseQry.AccountId;
            
        }
        newCase.CS_Transaction_ID__c = CsTransactionId;
        newCase.AccountId = AccId;
        newCase.First_Credit_Decision_Date__c = firstCredit!=null?firstCredit:null;
        newCase.Sub_Type__c = subtype!=null?subtype:'';
        
        // Ends
        
        
        //PERFICIENT: this line is used by the old trigger framework, set the Case_TH_CreditAppCreator,closeCase static variable to false since Case_TH_CreditAppCreator
        //class is called from triggerHandler2 when the trigger is launched
        //Case_TH_CreditAppCreator.closeCase = false;
        //PERFICIENT: this line is used by the new trigger action framework, set the Case_TH_CreditAppCreator,closeCase static variable to false since Case_TH_CreditAppCreator
        //class is called from triggerHandler2 when the trigger is launched, it's the same that the previous code line but using the new helper class
        THelper_Case_CreditAppCreator.closeCase=false;
        //Added starts by Avinash for ALM 2955 9 November
        List<CS_Setting__mdt> lstOfMetdatas = new List<CS_Setting__mdt>();
        lstOfMetdatas = [select id, value__C from CS_Setting__mdt where DeveloperName = 'CreditApp_Close_auto_decision'];
        System.debug('### lstOfMetdatas '+lstOfMetdatas);
        System.debug('$$$ '+!lstOfMetdatas.isEmpty());
        if(!lstOfMetdatas.isEmpty() && newStatus.mileStoneStatusCode == lstOfMetdatas[0].Value__c) {
            System.debug('$$$ uuu');
            //PERFICIENT: this line is used by the old trigger framework, set the Case_TH_CreditAppCreator,closeCase static variable to true since Case_TH_CreditAppCreator
            //class is called from triggerHandler2 when the trigger is launched
            //ALM 3732 March 2023 -- Commented out line below as Case_TH_CreditAppCreator was deleted. 
            //Case_TH_CreditAppCreator.closeCase = true;
            //PERFICIENT: this line is used by the new trigger action framework, set the Case_TH_CreditAppCreator,closeCase static variable to false since Case_TH_CreditAppCreator
            //class is called from triggerHandler2 when the trigger is launched, it's the same that the previous code line but using the new helper class
            THelper_Case_CreditAppCreator.closeCase=true;
        }
        
        //Added ends by Avinash for ALM 2955 9 November
        recordtype caseRT = [select Id from RecordType where DeveloperName =: caseRecordType];
        list<TA_Country__c> country = [select Name, Country_Code__c from TA_Country__c where Country_Code__c =: newStatus.transactionCountryCode];
        newCase.RecordtypeId = caseRT.Id;
        newCase.Type = caseType;
        newCase.Status = caseStatus;
        newCase.Origination_System__c = origin;
        newCase.CS_Transaction_ID__c = opp.CS_Transaction_ID__c;
        newCase.Opportunity__c = newStatus.opportunityId;
        // Added by Avinash for 3008 starts
        if(caseType == 'Funding') {
            newCase.E_Signature_Documents_Received__c = newstatus.eSignFlag=='1'?'YES':'NO';
        }
        
        List<Group> Queuedata = [select id from Group where Type='Queue' and Name='CFAS-CatCVA-Origination' LIMIT 1];
        if(caseType == 'Doc Prep'){
            newCase.OwnerId = Queuedata[0].id;  
        }
        
        // Added by Avinash for 3008 ends
        system.debug('### 2 ');
        if (country.size() >0){
            newCase.Country__c = country[0].Name;
        }  
      
        //Added by Avinash for ALM 3760 for 04/23 
        if(caseType == 'CFCA Retail Approval' && string.isNotBlank(newStatus.catCardAmount) ){
            if(decimal.valueOf(newStatus.catCardAmount)> 0){
                newCase.catCardAmount__c= decimal.valueOf(newStatus.catCardAmount);
            }
                //Added by Shravya Channamadhavuni for US_35835 to populate data into Purpose_of_Application__c
             if(newStatus.purposeOfCreditApplication != null){
                newCase.Purpose_of_Application__c=newStatus.purposeOfCreditApplication;
            }
        }
        system.debug('newStatus.transactionNo' + newStatus.transactionNo);
        newCase.AccountID = opp.AccountID;
        newCase.Subject = subject;
        newCase.Transaction_status__c = newStatus.transactionStatus;
        list<user> caseOwner = new list<user>();
        list<Group> queueId = new list<Group>();
        System.debug('### newStatus.assignedUserId '+newStatus.assignedUserId);
        if (newStatus.assignedUserId != null && newStatus.assignedUserId != ''){
            caseOwner = [select Id, CWS_ID__c, FPD_Office__c, FPD_Division__c, ManagerId from User where CWS_ID__c =: newStatus.assignedUserId];
            queueId = [select id, DeveloperName from Group where type = 'Queue' and DeveloperName =: newStatus.assignedUserId limit 1];
        }
        System.debug('### caseOwner '+caseOwner);
        System.debug('### queueId '+queueId);
        
        if (parentCaseId != null){
            newCase.ParentId = parentCaseId;
        }
        System.debug('### newCase.ParentId '+newCase.ParentId);
        if (caseOwner.size() > 0){
            if (caseType == 'Document Audit' && caseOwner[0].ManagerId != null){
                newCase.OwnerId = caseOwner[0].ManagerId;
            }else{
                newCase.OwnerId = caseOwner[0].Id;
            }            
            newCase.FPD_Office__c = caseOwner[0].FPD_Office__c;
            newCase.FPD_Division__c = caseOwner[0].FPD_Division__c;
            system.debug('new case office and division = ' + newCase.FPD_Office__c + ' ' + newCase.FPD_Division__c);
        }else if (queueId.size() > 0){
            newCase.OwnerId = queueId[0].Id;
            System.debug('### newCase.OwnerId '+newCase.OwnerId);
            //  Check if CS sends a country code. If so, pull the office and division. Otherwise leave office and division blank.
            system.debug('### transactionCountryCode is '+ newStatus.transactionCountryCode);
            if (!String.isBlank(newStatus.transactionCountryCode)){
                try{
                    // added by Avinash starts for ALM2878
                    List<Default_Case_Attributes_for_CS2SF__mdt> lstOfMetadata = new List<Default_Case_Attributes_for_CS2SF__mdt>();
                    lstOfMetadata = [SELECT Id, Developername, FPD_Office__c, FPD_Division__c, FPD_Department__c from Default_Case_Attributes_for_CS2SF__mdt where developername=:queueId[0].developername];
                    if(!lstOfMetadata.isEmpty()) {
                        newCase.FPD_Office__c = lstOfMetadata[0].FPD_Office__c;
                        newCase.FPD_Division__c = lstOfMetadata[0].FPD_Division__c;
                        newCase.FPD_Department__c = lstOfMetadata[0].FPD_Department__c;
                    }
                    // added by Avinash ends
                    /*TA_country__c countryLookup;
countryLookup = [SELECT fpd_division__c, fpd_office__c FROM TA_Country__c   
WHERE country_code__c =: newStatus.transactionCountryCode ];
system.debug('countryLookup  is '+ countryLookup );
newCase.FPD_Office__c = countryLookup.FPD_Office__c;
newCase.FPD_Division__c = countryLookup.FPD_Division__c;*/
                } catch (queryException e){
                    system.debug('No country code \''+ newStatus.transactionCountryCode +'\' in TA_country__C.' );
                    system.debug('catch on Opp update: ' + e.getCause() + ' ' + e.getMessage());
                }
            }
        }
        
        if (newStatus.transactionDecisionAmount != null && newStatus.transactionDecisionAmount != ''){
            newCase.Approved_Credit__c = Decimal.valueOf(newStatus.transactionDecisionAmount);
        }
        if (newStatus.transactionCreatedDate != null && newStatus.transactionCreatedDate != ''){
            newCase.First_Interaction_Date__c =  Datetime.valueOf(newStatus.transactionCreatedDate);
        }
        newCase.Credit_Decision_Status__c = newStatus.transactionDecisionStatus;
        //if (newStatus.transactionDecisionDate != null && newStatus.transactionDecisionDate != ''){
        //  newCase.First_Credit_Decision_Date__c = Datetime.valueOf(newStatus.transactionDecisionDate);
        //}
        newCase.CurrencyISOCode = opp.CurrencyISOCode;
        system.debug('opp total net financed = ' + opp.Total_Net_Financed__c);
        
        if(newStatus.isLOC == 'Yes'){
            newCase.RM_Requested_Amount__c = opp.Amount;
        } else {
            newCase.RM_Requested_Amount__c = opp.Total_Net_Financed__c;         
        }
        system.debug('case total net financed = ' + newCase.RM_Requested_Amount__c);
        system.debug('opportunity customer type = ' + opp.Customer_Type__c);
        newCase.RM_Customer_Type__c = opp.Customer_Type__c;
        newCase.RM_Transaction_Decision_Type__c = newStatus.transactionDecisionType;
        Schema.DescribeFieldResult fieldResult = Case.RM_Approval_Level_Required__c.getDescribe();
        list<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        list<string> validList = new list<string>();
        for( Schema.PicklistEntry f : ple)
        {
            validList.add(f.getValue());
        }       
        if (validList.contains(newStatus.transactionDecisionLevel)){
            newCase.RM_Approval_Level_Required__c = newStatus.transactionDecisionLevel;
        }       
        if (newStatus.totalPotentialExposure != null && newStatus.totalPotentialExposure != ''){
            newCase.RM_Total_Potential_Exposure__c = Decimal.valueof(newStatus.totalPotentialExposure) * exchangerate;
        }
        
        newCase.Dealer_Name__c = opp.Dealer__c ;
        system.debug('new credit case' + newcase.id);
        upsert newCase;     
    }
    
    
    //ALM 2995 Doc Prep Cases - Digvijay
    
    Public static void cancelDocPrepCase(CSStatus newStatus){ 
        List<Case> CancelCases = new List<Case>();
        for(Case c:[select id,type,CS_Transaction_ID__c from Case where CS_Transaction_ID__c =: newStatus.transactionNo and type='Doc Prep'])
        {
            if( newstatus.mileStoneStatusCode=='EFCANCELLED')
                
                c.Status = 'Cancelled';
            Cancelcases.add(c);
        }
        
        Update Cancelcases;
    }
}