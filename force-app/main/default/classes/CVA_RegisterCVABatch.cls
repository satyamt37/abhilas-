global with sharing class CVA_RegisterCVABatch implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful, Schedulable{
    public static final String AFTERMARKET_REC_Type_ID = AdminUtility.getAccountRecordTypeId('Aftermarket');
    public static final String CANCELLED = 'Cancelled';
    public static List<CVA_Registration_Dealer_Codes__mdt> dealerCodes = CVA_Registration_Dealer_Codes__mdt.getAll().values();
    public static set<string> SET_DEALER_CODES = getDealerCodes();
    public static list<Asset__c> lstUpdateAsset = new list<Asset__c>();
    public static list<CVARegistration__mdt> equipmentType = [select Id,value__c from CVARegistration__mdt where label = 'equipmentType' WITH USER_MODE]; 
    public static Integer CVABOOKINGDAYS = Integer.ValueOf(dealerCodes[0].CVA_Booking_Days__c);
    public Map<String, String> resultMap = new Map<String, String>();
    public static set<string> getDealerCodes(){
        set<string> setDealerCodes = new set<string>();
        if(!dealerCodes.isEmpty()){
            setDealerCodes.addAll(dealerCodes[0].DealerCodes__c.split(','));
        }
        system.debug('**setDealerCodes**'+setDealerCodes);
        return setDealerCodes;
    }
    global void execute(SchedulableContext ctx){
         	system.debug('**in scheduler execute**');
        	CVA_RegisterCVABatch btch = new CVA_RegisterCVABatch();
        database.executeBatch(btch,Integer.valueOf(dealerCodes[0].batchsize__c)); //50
    }
    global Database.QueryLocator start(Database.BatchableContext bc){
        String Query  = ' SELECT Id';/*, Name, CVA_Application__c, CVA_Branch__c, CVA_Component_Group__c, CVA_Customer_Equipment_Name__c,CVA_Customer_Equipment_Number__c, CVA_Registration_Date__c, CVA_Registration_ID__c,';
        Query+=	 'CVA_Serial_Number__c,CVA_Include_Alert_Mgmt_Advice__c, CVA_Include_Cat_Oil__c, CVA_Include_CMA_Recommendation__c, CVA_Include_Complete_Mech_Install__c, CVA_Include_Dealer_Labor__c, CVA_Include_Electrical_Install__c,';
        Query+=  'CVA_Include_Preventative_Maintenance__c, CVA_Include_Repair__c, CVA_Inspection__c, CVA_Inspection_Type__c, CVA_Oil_Sampling__c, CVA_Is_Global_Customer__c, Contract_Number__r.Dealer_Code__c, Equipment_Classification__c,';
        Query+= 'Product_Group__c,Make__c,Machine_Serial_Number__c,SerialNumber__c, Model__c, Expected_Termination_Date__c, CVA_Connectivity_Device_Formula__c, Work_Industry__c, ASSETDETAILDESCR__c, Effective_Date__c, Additional_Asset_Description__c,'; 
        Query+= 'CVA_CFAS_Contract_Number__c, CVA_Product_Type__c, CVA_Include_Maintenance_Parts__c, CVA_Starting_Hours__c, CVA_Hours__c';*/
        Query+=  ' FROM Asset__c';
        String WhereCondition = ' where ( Not CVA_Serial_Number__c like \'Test%\' )';
        WhereCondition += ' AND recordtypeId = \''+AFTERMARKET_REC_Type_ID+'\'';
        WhereCondition += ' AND CVA_Status__c != \''+CANCELLED+'\'';
        WhereCondition += ' AND CVA_Registration_ID__c = \'\'';
        WhereCondition += ' AND Effective_Date__c != Null ';
        WhereCondition += ' AND Contract_Number__r.CVA_Booking_Date__c = LAST_N_DAYS: '+CVABOOKINGDAYS;
        system.debug('**SET_DEALER_CODES***'+SET_DEALER_CODES);
        WhereCondition += ' AND (Account__r.Customer_Division__c = \'Corporate Account\' OR ';
        WhereCondition += ' Dealer_Code__c IN: SET_DEALER_CODES )';
        WhereCondition += ' WITH USER_MODE ';
        Query = Query + WhereCondition ; 
        system.debug('***Query**'+Query);
        return Database.getQueryLocator(Query);
        
    } 
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        List<Id> idList = new List<Id>();
        for(sObject obj : scope){
            idList.add(obj.Id);
        }
        CVA_RegisterCVABatchTest.testResultMap = CVA_RegisterCVAController.makeCVARegistrationCall(idList);
    }
    global void finish(Database.BatchableContext bc){}
}