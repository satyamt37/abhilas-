public with sharing class GC_LMP_ProgramProcessAPI_Controller {
    //Static API Strings
    private static String apiVersion = '61.0';
    private static String loyaltyProgramName = '/' + EncodingUtil.urlEncode('Cat Vantage Rewards', 'UTF-8');
    private static String processName = 'RedemptionProcess';

    //Static Transaction Journal Strings
    private static String journalTypeName = 'Redemption';
    private static String journalStatus = 'Pending';

    //Method Start
    public static Boolean processRedemptionJournals(TransactionJournal transactionRecord) {
        Map<TransactionJournal, Boolean> transactionJournalResults = new Map<TransactionJournal, Boolean>();
        String requestBody = '';
        try{
        	requestBody = wrapRequestBody(transactionRecord);
        } catch(Exception e){
            requestBody = '';
            System.debug('Exception encountered formatting request body');
        }
            
        String namedCred  = 'callout:LMP_ProgramProcess_API';
        String payload =  requestBody;
        HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        Http http= new Http();              
        //Sample endpoint
        ///services/data/v{{version}}/connect/loyalty/programs/:loyaltyProgramName/program-processes/:processName
        String endpoint = namedCred + loyaltyProgramName + '/program-processes/' + processName;

        request.setEndpoint(endpoint);
        request.setmethod('POST');
        request.setTimeout(120000);
        try{
        	request.setBody(payload);
        } catch(Exception e){
            System.debug('JSON Exception setting request Body');
        }
        response = http.send(request);

        SFResponseWrapper calloutResponse = (SFResponseWrapper) JSON.deserialize(response.getBody(), SFResponseWrapper.class);

        if(calloutResponse.Status != null){
            return Boolean.valueOf(calloutResponse.Status);
       	} else {
            return false;
        }
    }

    public static String wrapRequestBody(transactionJournal generatedTransactionJournal){
        //Wrap the Transaction Journal
        wrappedTransactionJournal stringTransactionJournal = new wrappedTransactionJournal();
        stringTransactionJournal.ActivityDate = String.valueOf(generatedTransactionJournal.ActivityDate).replace(' ','T') + 'Z'; 
        stringTransactionJournal.InvoiceDate = String.valueOf(generatedTransactionJournal.InvoiceDate);//'2024-10-14';
        stringTransactionJournal.JournalTypeName = journalTypeName;
        stringTransactionJournal.MemberId = String.valueOf(generatedTransactionJournal.MemberId);
        stringTransactionJournal.TransactionAmount = String.valueOf(generatedTransactionJournal.TransactionAmount);//'20.0';
        stringTransactionJournal.customOriginalTransactionAmountC = String.valueOf(generatedTransactionJournal.TransactionAmount);//'20.0';
        stringTransactionJournal.CurrencyIsoCode = String.valueOf(generatedTransactionJournal.CurrencyIsoCode);//'USD';
        stringTransactionJournal.Status = journalStatus;//'Pending';
        stringTransactionJournal.ExternalTransactionNumber = String.valueOf(generatedTransactionJournal.CCID__c) + '_' + stringTransactionJournal.ActivityDate.replaceAll('[^0-9]', '');
        stringTransactionJournal.customSourceC = generatedTransactionJournal.Source__c;//'Pending';
        stringTransactionJournal.customCCIDC = generatedTransactionJournal.CCID__c;//'Pending';
        //Wrap and Format the rest of Request Body
        List<ProcessParameters> wrappedBody = new List<ProcessParameters>();
        Decimal PointsToDebit = generatedTransactionJournal.TransactionAmount;
        ProcessParameters wrappedSingleBody = new ProcessParameters();
        wrappedSingleBody.TransactionJournal = stringTransactionJournal;
        wrappedSingleBody.PointsToDebit = PointsToDebit;
        wrappedBody.add(wrappedSingleBody);
        requestBody newRequest = new requestBody();
        newRequest.processParameters = wrappedBody;
        //Turn Wrapped Request Body into JSON Format String
        String jsonString =JSON.serialize(newRequest,false);
        //Custom Field variable names should match
        String oldCCIDVariableName = 'customCCIDC';
        String newCCIDVariableName = 'CCID__c';
        String oldSourceVariableName = 'customSourceC';
        String newSourceVariableName = 'Source__c';
        String oldTransVariableName = 'customOriginalTransactionAmountC';
        String newTransVariableName = 'Original_Transaction_Amount__c';
        jsonString = jsonString.replace(oldCCIDVariableName,newCCIDVariableName);
        jsonString = jsonString.replace(oldSourceVariableName,newSourceVariableName);
        jsonString = jsonString.replace(oldTransVariableName,newTransVariableName);
       
        return jsonString;
    }
    
    public class requestBody {
        public List<ProcessParameters> processParameters;
        
        public requestBody(){}
    }

    public class ProcessParameters {
        public wrappedTransactionJournal TransactionJournal;
        public Decimal PointsToDebit;

        public ProcessParameters(){}
    }
    
    //Transaction Journal Record should cover this

    public class wrappedTransactionJournal {
        public String ActivityDate;
        public String ExternalTransactionNumber;
        public String InvoiceDate;
        public String JournalTypeName;
        public String MemberId;
        public String TransactionAmount;
        public String CurrencyIsoCode;
        public String Status;
        //Do not change variable names
        public String customSourceC;
        public String customCCIDC;
        public String customOriginalTransactionAmountC;
        
        public wrappedTransactionJournal(){}
    }


//Response Wrapper
    public class SFResponseWrapper {
        public String Message ;
        public OutputParameters OutputParameters ;
        public SimulationDetails SimulationDetails ;
        public Boolean Status ;

        public SFResponseWrapper() {}
    }

    public class OutputParameters {
        public List<Results> Results;

        public OutputParameters(){}
    }

    public class Results {
        public Decimal PointsDebited ;
    }

    public class SimulationDetails {
        public SimulationDetails(){}
    }
}