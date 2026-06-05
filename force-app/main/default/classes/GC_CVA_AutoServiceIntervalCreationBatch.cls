global with sharing class GC_CVA_AutoServiceIntervalCreationBatch implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful, Schedulable{
    public static List<CVA_AutoCaseCreationServiceInterval__mdt> caseCreateSettings = CVA_AutoCaseCreationServiceInterval__mdt.getAll().values();
    String productLinkValue = GC_CVA_Utilities.getSetting('Field', 'Connectivity Device - Linked', null);
    String noProductLinkValue = GC_CVA_Utilities.getSetting('Field', 'Connectivity Device - No Link', null);
    String otherProductLinkValue = GC_CVA_Utilities.getSetting('Field', 'Connectivity Device - Other', null);
    public static set<string> SET_CVA_STATUS = getcvaStatus();
    public static set<string> getcvaStatus(){
        set<string> setCVAStatus = new set<string>();
        if(!caseCreateSettings.isEmpty()){
            setCVAStatus.addAll(caseCreateSettings[0].CVAStatus__c.split(','));
        }
        return setCVAStatus;
    }
    private List<Id> contracts;

    global GC_CVA_AutoServiceIntervalCreationBatch(){
        this.contracts = new List<Id>();
    }
    global GC_CVA_AutoServiceIntervalCreationBatch(List<Id> contractIds){
        String prefix = Schema.Contract_c__c.getSObjectType().getDescribe().getKeyPrefix();
        this.contracts = new List<Id>();
        for(Id cId : contractIds){
            String idString = cId.toString().trim().replaceAll('[^a-zA-Z0-9]', '');
            if(String.isNotEmpty(idString) && idString.startsWithIgnoreCase(prefix) && (idString.length()==15 || idString.length()==18)){
                this.contracts.add(idString);
            }
        }
    }
    global void execute(SchedulableContext ctx){
        GC_CVA_AutoServiceIntervalCreationBatch btch = new GC_CVA_AutoServiceIntervalCreationBatch();
        database.executeBatch(btch,Integer.valueOf(caseCreateSettings[0].batchSize__c)); //1000
    }
    global Database.QueryLocator start(Database.BatchableContext bc){
        String Inspection = '%Inspection%';
        Map<String, Object> bindmap = new Map<String, Object>{
            'Inspection' => Inspection,
            'SET_CVA_STATUS' => SET_CVA_STATUS
        };
        if(! this.contracts.isEmpty()){
            bindmap.put('contracts', this.contracts);
        }
        String Query  = ' select Asset__r.Id,Asset__r.Name,Asset__r.Preventative_Maintenance__c,Asset__r.Generation__c,Asset__r.PL_Machine_Status_TimeStamp__c,' +
                        ' Asset__r.Current_Hours__c,Asset__r.Model__c,Asset__r.Effective_Date__c,Asset__r.Agreement_Type__c,Asset__r.Product_Group__c,Asset__r.Interval__c,Asset__r.CVA_Hours__c,' +
                        ' Asset__r.CVA_Years__c,Asset__r.Equipment_Configuration__c,Asset__r.CVA_Starting_Hours__c,Asset__r.Dealer_Code__c,Asset__r.CVA_Connectivity_Device__c,' +
                        ' Asset__r.Account__c,Asset__r.Contract_Number__r.Account__c,Asset__r.Contract_Number__r.Dealer_Name__c,Asset__r.Contract_Number__r.CVA_Expected_Termination_Date__c,Asset__r.Contract_Number__c,' +
                        ' Id,Interval_Name__c,Interval_Sequence__c,ACC_Case_Sub_Type_1__c  from Preventative_Maintenance__c ' +
                        ' where Asset__r.Contract_Number__r.CVA_Expected_Termination_Date__c > today and Asset__r.Contract_Number__r.CVA_Status__c IN :SET_CVA_STATUS ' +
                        ' and Interval_Name__c != \'\' and Interval_Sequence__c != 0 and Interval_Sequence__c != null and (NOT Interval_Name__c LIKE :Inspection) ';
        if(! this.contracts.isEmpty()){
            Query += ' and Asset__r.Contract_Number__c IN :contracts ';
        }
        Query  += ' order by Asset__r.SerialNumber__c,Interval_Sequence__c asc';
        return Database.getQueryLocatorWithBinds(String.escapeSingleQuotes(Query).replace('\\\'\\\'', '\'\''), bindmap, System.AccessLevel.USER_MODE);
    }
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        list<Preventative_Maintenance__c> lstPM = new list<Preventative_Maintenance__c>();
        map<string, list<Case>> mapSNINVsLstCase = new map<string, list<Case>>(); //Map of Case SNIN to list<case>
        map<string, List<Case>> mapPMRecordToCases = new map<string, List<Case>>(); //Map of PM values to Cases
        map<string, list<Case>> mapSerialNumberVsLstCase = new map<string, list<Case>>(); //Map of Case serialNumber to list<case>
        map<string,list<Preventative_Maintenance__c>> mapSNVsPM = new map<string,list<Preventative_Maintenance__c>>(); // create this a global variable to hold the values for all the batch transactions
        lstPM = (List<Preventative_Maintenance__c>)scope;
		set<string> pmAssets = new set<string>();
		set<string> pmContracts = new set<string>();
		for(Preventative_Maintenance__c pm : lstPM){
			pmAssets.add(pm.Asset__r.Id);
			pmContracts.add(pm.Asset__r.Contract_Number__c);
		}
        
        // get all the records from scope to get all related records values
        list<Preventative_Maintenance__c> lstPMFull = new list<Preventative_Maintenance__c>();
        list<string> lstSNSubtype1 = new list<String>();
        list<string> lstSNumber = new list<String>();
        list<string> listPMIds = new List<String>();
        for(Preventative_Maintenance__c PM : [  
            select Asset__r.Id,Asset__r.Name,Asset__r.Preventative_Maintenance__c,Asset__r.Generation__c,Asset__r.PL_Machine_Status_TimeStamp__c, Completed__c, Completion_Date__c, 
            Asset__r.Current_Hours__c,Asset__r.SerialNumber__c,Asset__r.Model__c,Asset__r.Effective_Date__c,Asset__r.Agreement_Type__c,Asset__r.Product_Group__c,Asset__r.Interval__c,Asset__r.CVA_Hours__c,
            Asset__r.CVA_Years__c,Asset__r.Equipment_Configuration__c,Asset__r.CVA_Starting_Hours__c,Asset__r.Dealer_Code__c,Asset__r.CVA_Connectivity_Device__c,Asset__r.Contract_Number__r.CVA_Expected_Termination_Date__c,
            Asset__r.Account__c,Asset__r.Contract_Number__r.Account__c,Asset__r.Contract_Number__r.Dealer_Name__c,Asset__r.Contract_Number__c,Asset__r.CVA_Last_Interval_Hours__c,
            Id,Interval_Name__c,Interval__c,Interval_Sequence__c,ACC_Case_Sub_Type_1__c,ACC_Case_Hours__c,ACC_SN_Case_Sub_Type_1__c  from Preventative_Maintenance__c 
            where Asset__r.Contract_Number__r.CVA_Expected_Termination_Date__c > today and Asset__r.Contract_Number__r.CVA_Status__c = 'Active' 
            and Interval_Name__c != '' and Interval_Sequence__c != 0 and Interval_Sequence__c != null and (NOT Interval_Name__c LIKE '%Inspection%')  and ID IN:lstPM 
            WITH USER_MODE order by Asset__r.SerialNumber__c,Interval_Sequence__c asc
        ]){
            lstSNSubtype1.add(pm.ACC_SN_Case_Sub_Type_1__c);
            // for new 'Used' logic that no longer uses a string value representing pm.Interval_Sequence__c as Sub_Type_1__c
            String accSNCaseSubType1 = pm.Asset__r.SerialNumber__c + pm.Interval_Sequence__c.toString();
            if(pm.ACC_SN_Case_Sub_Type_1__c != accSNCaseSubType1){
                lstSNSubtype1.add(accSNCaseSubType1);
            }
            lstSNumber.add(pm.Asset__r.SerialNumber__c);
            lstPMFull.add(pm);
            listPMIds.add(pm.Id); // because all SI cases should have this value populated now
        }
        //get all the cases as per the report
        for(case cse : [
            select Id,subject,ACC_SNINFormula__c,CaseNumber,Type,Sub_Type__c, Sub_Type_1__c, Months_Due__c, CVA_Interval__c, CreatedDate,status,ACC_Case_Age__c, Preventative_Maintenance__c from case where type='Service Interval' AND Preventative_Maintenance__r.Asset__c IN :pmAssets 
            AND Preventative_Maintenance__r.Asset__r.Contract_Number__c IN :pmContracts and ( status IN ('Open','Closed','Pending') or(status = 'Cancelled' and CVA_Interval__c  = 'Unfulfilled' ) or (status = 'Cancelled' and CVA_Interval__c = 'Annual-Deferred' ) ) 
            and subject != '' and (Preventative_Maintenance__c IN :listPMIds OR ACC_SNINFormula__c IN:lstSNSubtype1 or Subject IN:lstSNumber) WITH USER_MODE
        ]){
            // Map with serial Number + SUb Type for calculation
            if(mapSNINVsLstCase.containsKey(cse.ACC_SNINFormula__c)){
                list<case> lstCse = mapSNINVsLstCase.get(cse.ACC_SNINFormula__c);
                lstCse.add(cse);
                mapSNINVsLstCase.put(cse.ACC_SNINFormula__c,lstCse);
            }else{
                mapSNINVsLstCase.put(cse.ACC_SNINFormula__c,new List<Case> {cse});
            }
            // map the case to the corresponding PM record
            if(mapPMRecordToCases.containsKey(cse.Preventative_Maintenance__c)){
                list<case> lstCse = mapPMRecordToCases.get(cse.Preventative_Maintenance__c);
                lstCse.add(cse);
                mapPMRecordToCases.put(cse.Preventative_Maintenance__c,lstCse);
            }else{
                mapPMRecordToCases.put(cse.Preventative_Maintenance__c,new List<Case> {cse});
            }
            // Map with serial Number for case age calculation
            if(mapSerialNumberVsLstCase.containsKey(cse.Subject)){
                list<case> lstCse = mapSerialNumberVsLstCase.get(cse.Subject);
                lstCse.add(cse);
                mapSerialNumberVsLstCase.put(cse.Subject,lstCse);
            }else{
                mapSerialNumberVsLstCase.put(cse.Subject,new List<Case> {cse});
            }
        }
        // map to create new case records
        map<string,case> mapAutoCase = new map<string,case>();
        set<String> setDealerCodes = new set<string>();
        // to get the minimum values of the PM list and do the calc here instead of below
        set<string> setSerialNumber = new set<string>();
		set<string> setAssetIds = new set<string>();
        for(Preventative_Maintenance__c pm:lstPMFull){
            setSerialNumber.add(pm.Asset__r.SerialNumber__c);
			setAssetIds.add(pm.Asset__c);
            setDealerCodes.add(pm.Asset__r.Dealer_Code__c);
        }
        list<Group> CFASCatCVAPortfolio = [select Id from group where Type = 'Queue' and developerName = 'CFAS_CatCVA_Portfolio' WITH USER_MODE];
        map<string,Account> mapDealerVsAccount = new Map<String,Account>(); // For mapping Dealer with Dealer code
        for(Account acc: [select Id,Name,Dealer_Code_del__c from account where Dealer_Code_del__c IN:setDealerCodes and SOURCE__c = 'US_CFSC_OU' and RecordType.Name = 'Unison Dealer Account Type' WITH USER_MODE]){
            mapDealerVsAccount.put(acc.Dealer_Code_del__c,acc);
        }
        for(Preventative_Maintenance__c prevMainRec : [
            select Asset__r.Id,Asset__r.Name,Asset__r.Preventative_Maintenance__c,Asset__r.Generation__c,Asset__r.PL_Machine_Status_TimeStamp__c, Completed__c, Completion_Date__c,
            Asset__r.Current_Hours__c,Asset__r.SerialNumber__c,Asset__r.Model__c,Asset__r.Effective_Date__c,Asset__r.Agreement_Type__c,Asset__r.Product_Group__c,Asset__r.Interval__c,Asset__r.CVA_Hours__c,
            Asset__r.CVA_Years__c,Asset__r.Equipment_Configuration__c,Asset__r.CVA_Starting_Hours__c,Asset__r.Dealer_Code__c,Asset__r.CVA_Connectivity_Device__c,
            Asset__r.Account__c,Asset__r.Contract_Number__r.Account__c,Asset__r.Contract_Number__r.Dealer_Name__c,Asset__r.Contract_Number__r.CVA_Expected_Termination_Date__c,Asset__r.Contract_Number__c,
            Id,Interval_Name__c,Interval__c,Interval_Sequence__c,ACC_Case_Sub_Type_1__c,ACC_Case_Hours__c,ACC_SN_Case_Sub_Type_1__c  from Preventative_Maintenance__c 
            where Asset__r.Contract_Number__r.CVA_Expected_Termination_Date__c > today and Asset__r.Contract_Number__r.CVA_Status__c = 'Active' 
            and Interval_Name__c != '' and Interval_Sequence__c != 0 and Interval_Sequence__c != null and  (NOT Interval_Name__c LIKE '%Inspection%')  and Asset__r.SerialNumber__c IN:setSerialNumber and Asset__c IN :setAssetIds 
            WITH USER_MODE order by Asset__r.SerialNumber__c,Interval_Sequence__c asc
        ]){
            if(mapSNVsPM.containsKey(prevMainRec.Asset__r.SerialNumber__c) && mapSNVsPM.get(prevMainRec.Asset__r.SerialNumber__c) != null){
                list<Preventative_Maintenance__c> lstExtPM = mapSNVsPM.get(prevMainRec.Asset__r.SerialNumber__c);
                lstExtPM.add(prevMainRec);
                mapSNVsPM.put(prevMainRec.Asset__r.SerialNumber__c,lstExtPM);
            }else{
                mapSNVsPM.put(prevMainRec.Asset__r.SerialNumber__c,new List<Preventative_Maintenance__c> {prevMainRec});
            }                                   
        }
        Id caseRecTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Customer Services').getRecordTypeId();
        list<Preventative_Maintenance__c> lstPMUpdate = new list<Preventative_Maintenance__c>();
        for(Preventative_Maintenance__c pm:lstPMFull){
            try{
                //Generate the mapSNVsPM to replicate MINIF from excel
                boolean caseExist = mapSNINVsLstCase.containsKey(pm.ACC_SN_Case_Sub_Type_1__c); //mapSNINVsCase.containsKey(pm.ACC_SN_Case_Sub_Type_1__c);
                List<Case> existingCases = new List<Case>();
                if(caseExist){
                    existingCases = mapSNINVsLstCase.get(pm.ACC_SN_Case_Sub_Type_1__c);
                } else {
                    String accSNCaseSubType1 = pm.Asset__r.SerialNumber__c + pm.Interval_Sequence__c.toString();
                    caseExist = mapSNINVsLstCase.containsKey(accSNCaseSubType1);
                    if(caseExist){
                        existingCases = mapSNINVsLstCase.get(accSNCaseSubType1);
                    } else {
                        caseExist = mapPMRecordToCases.containsKey(pm.Id);
                        if(caseExist){
                            existingCases = mapPMRecordToCases.get(pm.Id);
                        }
                    }
                }
                boolean AnnualCaseDefferedExist =  false; // modifying this formual to below caseExist && mapSNINVsCase.get(pm.ACC_SN_Case_Sub_Type_1__c).CVA_Interval__c == 'Annual-Deferred' ? true : false ;
                if(caseExist){
                    for(case cse: existingCases){
                        if(cse.CVA_Interval__c == 'Annual-Deferred'){
                            AnnualCaseDefferedExist = true;
                            break;
                        }
                    }
                } else {
					// handle instances where the PM is fulfilled but no SI case was ever logged
					caseExist = ( pm.Completed__c=='YES' || pm.Completion_Date__c!=null ) ? true : false; 
				}
                boolean AnnualDefferedCreated =  caseExist && existingCases.size() > 1;
                boolean isConnectedCase = false;
                boolean isNonConnectedCase = false;
                boolean isAnnualBreakInNeeded = false;
                boolean isAnnualCase = false;
                boolean isAnnualCaseAgeCheck = false;
                Date AnnualProjectedDate;
                long avgHourPerMonth = 0;
                Integer firstInterval;
                Decimal IntervalSeq;
                Date hoursProjectedDate;
                string annualCaseNeedsCreation = '';
                String intervalAnnual = 'Not First';
                Integer intervalAnnualCalc ;
                Decimal cvaStartingHours;
                Decimal cvaCurrentHours;
                Integer minHoursForAnnual = 0;
                if(pm.Asset__r.CVA_Starting_Hours__c == null || pm.Asset__r.CVA_Starting_Hours__c == 0){
                    cvaStartingHours = 0;
                }else{
                    cvaStartingHours = pm.Asset__r.CVA_Starting_Hours__c;
                }
                if(pm.Asset__r.Current_Hours__c == null || pm.Asset__r.Current_Hours__c == 0){
                    cvaCurrentHours = 0;
                }else{
                    cvaCurrentHours = pm.Asset__r.Current_Hours__c.setScale(0);
                }
                //isAnnualCaseAgeCheck
                if(mapSerialNumberVsLstCase.containsKey(pm.Asset__r.SerialNumber__c)){
                    for(case cse: mapSerialNumberVsLstCase.get(pm.Asset__r.SerialNumber__c)){
                        if(cse.ACC_Case_Age__c == pm.Asset__r.SerialNumber__c){
                            isAnnualCaseAgeCheck = true;
                        }
                    }
                } else if(mapPMRecordToCases.containsKey(pm.Id)){
                    for(case cse: mapPMRecordToCases.get(pm.Id)){
                        if(cse.ACC_Case_Age__c == pm.Asset__r.SerialNumber__c){
                            isAnnualCaseAgeCheck = true;
                        }
                    }
                }
                
                if(mapSNVsPM.containsKey(pm.Asset__r.SerialNumber__c) && mapSNVsPM.get(pm.Asset__r.SerialNumber__c)[0].Interval_Sequence__c == 250){
                    intervalAnnualCalc = 500;
                    minHoursForAnnual = 500;
                }
                for(Preventative_Maintenance__c pmRecord : mapSNVsPM.get(pm.Asset__r.SerialNumber__c)){
                    Integer pmHours = Integer.valueOf(pmRecord.Interval_Sequence__c);
                    boolean caseExistsForPm = mapSNINVsLstCase.containsKey(pmRecord.ACC_SN_Case_Sub_Type_1__c); //mapSNINVsCase.containsKey(pm.ACC_SN_Case_Sub_Type_1__c);
                    if(! caseExistsForPm){
                        String accSNCaseSubType1 = pmRecord.Asset__r.SerialNumber__c + pmRecord.Interval_Sequence__c.toString();
                        caseExistsForPm = mapSNINVsLstCase.containsKey(accSNCaseSubType1);
                    }
                    if( !caseExistsForPm){
                        caseExistsForPm = mapPMRecordToCases.containsKey(pmRecord.Id);
                    }
                    if(!caseExistsForPm && pmHours >= minHoursForAnnual){
                        intervalAnnualCalc = pmHours;
                        break;
                    }
                }
                if(intervalAnnualCalc == pm.Interval_Sequence__c){
                    intervalAnnual = 'First Interval';
                }
                String descriptionConcat = pm.Interval_Sequence__c + ' / '+ pm.Asset__r.Preventative_Maintenance__c + ' / '+ pm.Asset__r.Equipment_Configuration__c+' / '+ pm.Asset__r.Generation__c;
                if(pm.Asset__r.Agreement_Type__c.contains('New')){
                    IntervalSeq = pm.Interval_Sequence__c / Integer.valueOf(pm.Asset__r.Interval__c) ;
                }else if(mapSNVsPM.containsKey(pm.Asset__r.SerialNumber__c) ) {
                    List<Preventative_Maintenance__c> mappedPMs = mapSNVsPM.get(pm.Asset__r.SerialNumber__c);
                    Decimal firstMappedInterval = mappedPMs[0].Interval_Sequence__c;
                    if(firstMappedInterval == 250 && mappedPMs.size() > 1){
                        firstMappedInterval = mappedPMs[1].Interval_Sequence__c;
                    }
                    if(pm.Interval_Sequence__c == firstMappedInterval){
                        IntervalSeq = 1;
                    }
                    else{
                        IntervalSeq = (pm.Interval_Sequence__c - mapSNVsPM.get(pm.Asset__r.SerialNumber__c)[0].Interval_Sequence__c) / Integer.valueOf(pm.Asset__r.Interval__c);
                    }
                }
                Integer addMonthsISeq = (Integer.valueOf(IntervalSeq) * 12); 
                if(Math.mod(addMonthsISeq, 12) == 0) {
                    // move it back a month so we don't bump into expiration date
                    addMonthsISeq -= 1;
                }
                AnnualProjectedDate = pm.Asset__r.Effective_Date__c.addMonths(addMonthsISeq);
                Decimal CVAYears = Decimal.ValueOf(pm.Asset__r.CVA_Years__c);
                Decimal CVAHours = pm.Asset__r.CVA_Hours__c ;
                Decimal interval = Decimal.ValueOf(pm.Asset__r.Interval__c);
                Integer monthsAdd =  Integer.ValueOf((CVAYears / (CVAHours/interval))*IntervalSeq);
                Date IntervalDate = pm.Asset__r.Effective_Date__c.addMonths(monthsAdd);
                // the date we should force the first interval to open if it hasn't already and is not within hours
                Date forceFirstIntervalDate = pm.Asset__r.Effective_Date__c.addMonths(11); 

                if(pm.ACC_Case_Hours__c == 'Within Hours' && pm.Asset__r.CVA_Connectivity_Device__c == productLinkValue &&  ( !caseExist || (AnnualCaseDefferedExist && !AnnualDefferedCreated))){
                    isConnectedCase = true;
                    // create case for connected scenario
                }
                else if((pm.Asset__r.CVA_Connectivity_Device__c == noProductLinkValue || pm.Asset__r.CVA_Connectivity_Device__c == otherProductLinkValue) && 
                        (!caseExist || AnnualCaseDefferedExist ) && IntervalDate <= system.today() && IntervalDate >= system.today().addDays(-3)){
                    isNonConnectedCase = true;
                    // Non-Connected Case Needed, create here
                }
                else if(!isNonConnectedCase && !isConnectedCase && !AnnualCaseDefferedExist && (Date.today() >= forceFirstIntervalDate) 
                        && !caseExist &&  !isAnnualCaseAgeCheck && intervalAnnual == 'First Interval'){
                    // create Annual case here
                    isAnnualCase = true;
                }
                string cvaIntervalFormula ='';
                if(isAnnualCase && !isNonConnectedCase && !isConnectedCase){
                    cvaIntervalFormula = 'Annual';
                }else if(pm.Interval_Sequence__c == 250 && isNonConnectedCase){
                    cvaIntervalFormula = 'Minor Non-Connected';
                }
                else if(pm.Interval_Sequence__c != 250 && isNonConnectedCase){
                    cvaIntervalFormula = 'Major Non-Connected';
                }
                else if(pm.Interval_Sequence__c == pm.Asset__r.CVA_Last_Interval_Hours__c){
                    cvaIntervalFormula = 'Final';
                }
                else if(pm.Asset__r.CVA_Connectivity_Device__c == productLinkValue && pm.Interval_Sequence__c == 250){
                    cvaIntervalFormula = 'Minor Connected';
                }
                try{
                    Decimal avgHourPerMonthCalc = ( cvaCurrentHours - cvaStartingHours)/(pm.Asset__r.Effective_Date__c.daysBetween(Date.ValueOf(pm.Asset__r.PL_Machine_Status_TimeStamp__c)))*30.437;
                    if( avgHourPerMonthCalc > 0 ){
                        avgHourPerMonth =  avgHourPerMonthCalc.round(System.RoundingMode.UP);
                    }
                }catch(exception e){}
                if(pm.Asset__r.CVA_Starting_Hours__c == 0 || pm.Asset__r.CVA_Starting_Hours__c == null){
                    firstInterval = Integer.valueOf(pm.Asset__r.Interval__c);
                }else if(pm.Asset__r.CVA_Starting_Hours__c >= (ceilingNearest(pm.Asset__r.CVA_Starting_Hours__c,500 )-100)){
                    firstInterval = ceilingNearest(pm.Asset__r.CVA_Starting_Hours__c,1000 );
                }else if(pm.Asset__r.CVA_Starting_Hours__c < (ceilingNearest(pm.Asset__r.CVA_Starting_Hours__c,500 )-100)){
                    firstInterval = ceilingNearest(pm.Asset__r.CVA_Starting_Hours__c,500 );
                }
                try{
                    Integer hoursProjectedMonthsCalc = Integer.ValueOf((pm.Interval_Sequence__c - firstInterval)/avgHourPerMonth);
                    hoursProjectedDate = pm.Asset__r.Effective_Date__c.addMonths(hoursProjectedMonthsCalc);
                }catch(exception e){
                    Integer hoursProjectedMonthsCalc2 = Integer.valueOf(pm.Asset__r.CVA_Years__c);
                    hoursProjectedDate = pm.Asset__r.Effective_Date__c.addMonths(hoursProjectedMonthsCalc2);
                }
                if(AnnualProjectedDate < hoursProjectedDate){
                    annualCaseNeedsCreation = 'Annual Case Created';
                }else{
                    annualCaseNeedsCreation = 'Hours Monitored';
                }
                if(cvaIntervalFormula == ''){
                    cvaIntervalFormula = 'Major Connected';
                }
                if(pm.Completed__c!='YES' && pm.Completion_Date__c==null && (isConnectedCase || isAnnualBreakInNeeded || isNonConnectedCase || isAnnualCase /*|| isExpiringContractCaseNeeded*/)){
                    string casetype = '';
                    if(isConnectedCase){
                        casetype = 'connected case';
                    }else if(isAnnualBreakInNeeded){
                        casetype = 'Annual break in case';
                    }
                    else if(isAnnualCase){
                        casetype = 'Annual case';
                    }
                    else if(isNonConnectedCase){
                        casetype = 'Non connected case';
                    }
                    case cse = new case();
                    cse.Subject = pm.Asset__r.SerialNumber__c;
                    cse.Type= 'Service Interval';
                    cse.recordTypeId = caseRecTypeId;
                    cse.Sub_Type__c= pm.Asset__r.Agreement_Type__c.contains('New') ? 'New' : 'Used';
                    //cse.Sub_Type_1__c= pm.ACC_Case_Sub_Type_1__c; // formula no longer needed now that used no longer uses 'PM' values
                    cse.Sub_Type_1__c= pm.Interval_Sequence__c.toString();
                    cse.CVA_Interval__c= cvaIntervalFormula; 
                    if(pm.Asset__r.Current_Hours__c != null){
                        cse.CVA_Fulfillment_Starting_Hours__c=  Math.round(pm.Asset__r.Current_Hours__c);
                    }
                    cse.CVA_Fulfillment_Target_Hours__c= pm.Interval_Sequence__c;
                    cse.Description= descriptionConcat;
                    if(mapDealerVsAccount.containsKey(pm.Asset__r.Dealer_Code__c)){
                    }
                    cse.Dealer_Name__c= mapDealerVsAccount.containsKey(pm.Asset__r.Dealer_Code__c) ? mapDealerVsAccount.get(pm.Asset__r.Dealer_Code__c).Id : null;
                    cse.OwnerId= CFASCatCVAPortfolio[0].Id;
                    cse.AccountId= pm.Asset__r.Account__c;
                    cse.Preventative_Maintenance__c= pm.Id;
                    cse.Origin = 'Other';
                    cse.FPD_Department__c = 'Cash Applications';
                    cse.FPD_Division__c = 'CFAS';
                    cse.FPD_Office__c = 'CVA - Americas';
                    if(!mapAutoCase.containsKey(pm.Asset__r.SerialNumber__c)){
                        mapAutoCase.put(pm.Asset__r.SerialNumber__c,cse);
                    }
                    Preventative_Maintenance__c PMtoUpdate = new Preventative_Maintenance__c();
                    PMtoUpdate.Id = pm.Id;
                    PMtoUpdate.CVA_Fulfillment_Target_Hours__c = pm.Interval_Sequence__c;
                     if(pm.Asset__r.Current_Hours__c != null){
                        PMtoUpdate.Fulfillment_Starting_Hours__c =  Math.round(pm.Asset__r.Current_Hours__c);
                    }
                    lstPMUpdate.add(PMtoUpdate);
                }
            }
            catch(exception e){}
        }
        
        if(!mapAutoCase.isEmpty()){
            Database.SaveResult[] srList =  database.Insert(mapAutoCase.values(),false, System.AccessLevel.USER_MODE);
            for(Database.SaveResult sr : srList){
                if(sr.isSuccess() == false){
                    System.debug('saveResultErrors :: ');
                    System.debug(JSON.serializePretty(sr.getErrors()));
                }
            }
        }
        list<CaseContract__c> lstCaseContract = new list<CaseContract__c>();
        list<CaseAssets__c> lstCaseAsset = new list<CaseAssets__c>();
        list<case> lstCseUpdate = new list<case>();
        Id caseContractRecTypeId = Schema.SObjectType.CaseContract__c.getRecordTypeInfosByName().get('Case Contracts').getRecordTypeId();
        for(case cse: [select Id,Preventative_Maintenance__c, Preventative_Maintenance__r.Asset__c, Preventative_Maintenance__r.Asset__r.Contract_Number__c from case where Id IN:mapAutoCase.values() WITH USER_MODE]){
            case cs = new case();
            cs.Id = cse.Id;
            cs.FPD_Department__c = 'Cash Applications';
            cs.FPD_Division__c = 'CFAS';
            cs.FPD_Office__c = 'CVA - Americas';
            lstCseUpdate.add(cs);
            if(cse.Preventative_Maintenance__c != null){
                if(cse.Preventative_Maintenance__r.Asset__r.Contract_Number__c != null){
                    CaseContract__c cseCon = new CaseContract__c();
                    cseCon.Case__c = cse.Id;
                    cseCon.RecordTypeId = caseContractRecTypeId;
                    cseCon.Contract__c = cse.Preventative_Maintenance__r.Asset__r.Contract_Number__c;
                    lstCaseContract.add(cseCon);
                }
                if(cse.Preventative_Maintenance__r.Asset__c != null){
                    CaseAssets__c cseAsst = new CaseAssets__c();
                    cseAsst.Asset__c = cse.Preventative_Maintenance__r.Asset__c;
                    cseAsst.Case__c = cse.Id;
                    lstCaseAsset.add(cseAsst);
                }
            }
        }
        if(!lstCseUpdate.isEmpty()){
            Database.SaveResult[] SR = Database.update(lstCseUpdate,false, System.AccessLevel.USER_MODE);
        }
        if(!lstCaseContract.isEmpty()){
            Database.SaveResult[] srList =  database.Insert(lstCaseContract,false, System.AccessLevel.USER_MODE);
        }
        if(!lstCaseAsset.isEmpty()){
            Database.SaveResult[] srList =  database.Insert(lstCaseAsset,false, System.AccessLevel.USER_MODE);
        }
        if(!lstPMUpdate.isEmpty()){
            Database.SaveResult[] SR = Database.update(lstPMUpdate,false, System.AccessLevel.USER_MODE);
        }
       
    }
    public static Integer ceilingNearest(Decimal value, Integer nearest){
        try{
            Double numberToRound = ((Double) value) / nearest;
            Decimal numberDeci = Decimal.valueOf(numberToRound);
            return Integer.valueOf(Math.ceil(numberDeci)*nearest);
        }catch(exception e){
            return null;
        }
    }
    
    global void finish(Database.BatchableContext bc){
        CVA_AutoCaseCleanupBatch cleanup = new CVA_AutoCaseCleanupBatch(bc.getJobId());
        Database.executeBatch(cleanup);
    }
    
}