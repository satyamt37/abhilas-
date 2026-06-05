/**
 * Author - Santoshi (Perficient)
 * Purpose - This class will contain all the reusable Query Filters, Error Handling and Callouts.
 */
public virtual class GC_CA_DomainLayer {
    
    public static final string WEB_SERVICE_CALLOUT = 'WebService Callout';
    public static final string SALESFORCE = 'Salesforce';
    public static final string GC_CA_STATEMENTS = 'GC_CA_Statements';
    public static final string GC_CA_INVOICE = 'GC_CA_Invoice';
    public static final string INVOICE_CARD_SUMMARY = 'Invoice Card Summary';
    public static final string STATEMENT_CARD_SUMMARY = 'Statement Card Summary';
    public static final string GC_CA_CATCARD_TAXINFO = 'GC_CA_TaxInformation';
    public static final string IBU = 'IBU';
    public static final string IBC = 'IBC';
    public static final string All = 'All';
    // Class processing query.
    public class QueryEditor {
        public String QUERY_WHERE {
            get;
            private set;
        }
        public string objName {
            get;
            private set;
        }
        public string QUERY_FIELDS {
            get;
            private set;
        }
        public string QUERY_SELECT {
            get;
            private set;
        }
        public string QUERY_FROM {
            get;
            private set;
        }
        public List < SObject > ResultSet {
            get;
            private set;
        }
        public string QUERY {
            get;
            private set;
        }

        // Contructor  to only create query
        public QueryEditor(String obName, String whereQuery) {
            objName = obName;
            QUERY_WHERE = whereQuery;
            QUERY_SELECT = 'Select '; 
            QUERY_FROM = ' FROM ';
            QUERY = buildQueryAllString();
            System.debug('Inside this constructor--' + QUERY);
            ResultSet = executeQuery();
        }

        public QueryEditor(String obName, String whereQuery, String qs, boolean hasRelationFields) {
            objName = obName;
            QUERY_WHERE = whereQuery;
            QUERY_SELECT = 'Select ';
            QUERY_FROM = ' FROM ';
            if (hasRelationFields) {
                QUERY_SELECT = qs;
            }
            ResultSet = executeQuery();
        }

        public QueryEditor(String obName, String whereQuery, String querySelect, String queryFields) {
            objName = obName;
            QUERY_WHERE = whereQuery;
            QUERY_FIELDS = queryFields;
            QUERY_SELECT = 'Select ';
            QUERY_FROM = ' FROM ';
            ResultSet = executeQueryWithFields();
        }

        // Retrievs the field definition for a given object.
        public List < Schema.DescribeFieldResult > getFieldMap() {
            List < Schema.DescribeFieldResult > fields = new List < Schema.DescribeFieldResult > ();
            SObjectType accountType = Schema.getGlobalDescribe().get(objName);
            Map < String, Schema.SObjectField > mfields = accountType.getDescribe().fields.getMap();
            for (Schema.SObjectField sof: mfields.values()) {
                fields.add(sof.getDescribe());
            }
            return fields;
        }

        //Build the Query String
        private String buildQueryAllString() {
            String query = QUERY_SELECT;
            List < Schema.DescribeFieldResult > queryFields = getFieldMap();
            for (Schema.DescribeFieldResult dfr: queryFields) {
                if (dfr.getType() != Schema.DisplayType.LOCATION) {
                    query = query + dfr.getName() + ',';
                }
            }
            query = query.subString(0, query.length() - 1);
            query = query + QUERY_FROM + ' ';
            query = query + objName + ' ';
            query = query + QUERY_WHERE;
            system.debug('Build Query11 == ' + QUERY_WHERE);
            system.debug('Build Query == ' + query);
            return query;
        }

        //Build the Query String
        private String buildQueryFields() {
            String query = QUERY_SELECT;
            query = query + QUERY_FIELDS;
            query = query.subString(0, query.length() - 1);
            query = query + QUERY_FROM + ' ';
            query = query + objName + ' ';
            query = query + QUERY_WHERE;
            system.debug('Build Query == ' + query);
            return query;
        }

        //Build the Query String
        private List < SObject > executeQuery() {
            datetime dt = System.now() - 1;
            List < SObject > recList = Database.query(buildQueryAllString());
            return recList;
        }

        // //Build the Query String
        private List < SObject > executeQueryWithFields() {
            List < SObject > recList = Database.query(buildQueryFields());
            return recList;
        }
    }
    // public class Error Class
    public class ErrorHandler {
         public String endpoint_URL{get;private set;}
         public String requestBody {get;private set;}
        public String errorType {get;private set;}
         public String errorCode {get;private set;}
        public String recordURL {get;private set;}
        public String responseMessage {get;private set;} 
        public String functionality {get;private set;} // Salesforce or Webservice (Constaand declaration)
        public String stackTrace {get;private set;}  // get stack trace when functionality is salesforce
        public String actionName {get;private set;} 
        public String objectId {
            get;
            private set;
        }
        public String errorDetails {
            get;
            private set;
        }
        public String interfaceName {
            get;
            private set;
        }
        public String objectName {
            get;
            private set;
        }
        //Use this constructor for exception haandling callouts. 
        public ErrorHandler(String endpointURL,String request, String errorMessage, String response,String errorTypeStr, String functionalityName, Boolean createCase,Online_Credit_Application__c oca, String queueId ){
            endpoint_URL = endpointURL;
             requestBody = request;
            errorCode = errorMessage;
          errorType = errorTypeStr;
            responseMessage = response;
            functionality = functionalityName;
            //
            
            if(createCase == true){
                    createCaseForOCACardException(oca,queueId);
            }
         // insertLogs();  
        }
        // public ErrorHandler(String functionalityName,String stackTrace, String errorCode,String operationName,String recURL,Boolean salesforce){
        //     functionality = functionalityName;
        //     stackTrace = stackTrace;
        //     errorCode = errorCode;
        //     actionName = operationName;
        //      objectId = recURL;
        //     if(!String.isblank(recURL)){
        //         recURL = System.Url.getSalesforceBaseURL().toExternalForm() +'/'+ recURL;
        //     }
        //     recordURL = recURL;
        //    // insertSalesforceExceptionLogs();
        // }

        //New method created.
        public ErrorHandler(String className, String methodName, String errorDetails, String interfaceName, String objectName, String objectId) {
            this.errorDetails = className + ' ' + methodName + ' ' + errorDetails;
            this.interfaceName = interfaceName;
            this.objectName = objectName;
            this.objectId = objectId;
            insertSalesforceExceptionLogs();
        }

        public void insertSalesforceExceptionLogs() {
            try {
                Database.DMLOptions dml = new Database.DMLOptions();
                dml.allowFieldTruncation = true;
                
                //Integration_Error__c errorLog = new Integration_Error__c(Functionality_Name__c = functionality, 
                //                                                         Error_Code__c = errorCode, 	Message__c = stackTrace,   Record_URL__c = recordURL,Error_Type__c = SALESFORCE,
                //                                                         Action__c = actionName, ObjectID__c = objectId);
                //  errorLog.setOptions(dml);
                //  insert errorLog; 
               // System.debug(error.id + '=====' + error.Interface_Name__c);
            } catch (Exception e) {
                System.debug('Error in inserting error records ..' + e);
                System.debug(LOGGINGLEVEL.INFO, 'Error in inserting error records ..' + e);
            }
        }

        public void createCaseForOCACardException(Online_Credit_Application__c oca,String queueId ) {
            try {
                Database.DMLOptions dml = new Database.DMLOptions();
                dml.allowFieldTruncation = true;
                recordtype caseRT = [select Id from RecordType where DeveloperName = 'Origination'];
                Case newCase = new Case(OCA_Number__c = oca.Id, OCA_Contact_Name__c = oca.Business_Contact__c,
                AccountId=oca.Account__c ,OwnerId = queueId ,RecordtypeId = caseRT.Id, OCA_Error_Message__c = errorCode,
                Description = 'endpointurl - callout:GISDataPower_FPDMiddleware_SearchAPI' + 'request - ' + requestBody,Type = functionality, 
                OCA_Error_Comments__c = responseMessage
                
                ); // request
                newcase.setOptions(dml);
                insert newCase;
                System.debug('Inserted newCase======>'+newCase);

                //Integration_Error__c errorLog = new Integration_Error__c(Functionality_Name__c = functionality, 
                //                                                         Error_Code__c = errorCode, 	Message__c = stackTrace,   Record_URL__c = recordURL,Error_Type__c = SALESFORCE,
                //                                                         Action__c = actionName, ObjectID__c = objectId);
                //  errorLog.setOptions(dml);
                //  insert errorLog; 
               // System.debug(error.id + '=====' + error.Interface_Name__c);
            } catch (Exception e) {
                System.debug('Error in inserting error records ..' + e);
                System.debug(LOGGINGLEVEL.INFO, 'Error in inserting error records ..' + e);
            }
        }

    }

    /**
     * Retrieves recordtype id for the given sobject.
     *
     * @param sobject name and recordtype name
     * @return recordtype Id
     */
    public static String getSobjectsRecordtypeId(String objName, String RecordtypeName) {
        //Generate a map of tokens for the sObjects in your organization
        Map < String, Schema.SObjectType > gd = Schema.getGlobalDescribe();
        //Retrieve the describe result for the desired object
        DescribeSObjectResult result = gd.get(objName).getDescribe();
        //Generate a map of tokens for all the Record Types for the desired object
        Map < String, Schema.RecordTypeInfo > recordTypeInfo = result.getRecordTypeInfosByName();
        system.debug('RECORD TYPES:' + recordTypeInfo);
        String recId = recordTypeInfo.get(RecordtypeName).getRecordTypeId();
        return recId;
    }

    /**
     * This Method logs an error in cutom object
     * @param String - exception , message, code, functionality
     * @return void method 
     */
    public static void logError(Exception e, String functionalityName, String recId) {
        //     ErrorHandler err;
        //  // err = new PRFT_Error(functionalityName,e.getStackTraceString(),String.valueof(e),recId,true);
        System.debug(LOGGINGLEVEL.INFO + 'Logged error in Integration Object' + e.getStackTraceString());

    }

    /**
     * This Method  logs any validation error from callout.
     * @param String -  Functionality Name, Error Message
     * @return void method 
     */
    public static void logError(String functionalityName, String errorMessage) {
        //     ErrorHandler err;
        //  // err = new PRFT_Error(functionalityName,e.getStackTraceString(),String.valueof(e),recId,true);
        System.debug(LOGGINGLEVEL.INFO + 'Error From ' + functionalityName+' - '+errorMessage);

    }

    /**
     * Converts set to String
     */
    public static String setToString(Set <String> mapKeySet) {
        String newSetStr = '';
        for (String str: mapKeySet)
            newSetStr += '\'' + str + '\',';
        newSetStr = newSetStr.lastIndexOf(',') > 0 ? '(' + newSetStr.substring(0, newSetStr.lastIndexOf(',')) + ')' : newSetStr;
        System.debug('quoteKeySet() :  newSetStr ============ ' + newSetStr);
        return newSetStr;

    }

    /**
     * Accesses current user records.
     **/
    public static User retrieveUserInfo() {
        String userId = UserInfo.getUserId();
        QueryEditor qr = new QueryEditor('User', 'WHERE Id = \'' + userId + '\' ', 'Select Profile.Name,', true);
        User CurrentUserInfo = (User) qr.ResultSet[0];
        System.debug(' $$$$$$ CurrentUserInfo = ' + CurrentUserInfo);
        return CurrentUserInfo;
    }

}