public class SFWSRequestContractLetter {
    //brad test
    
    public class Customer {
        public String custName;
        public String custPhone;
        public String custEmail;
        public String custShipToAddr;
        public String custShipToCity;
        public String custShipToStateProv;
        public String custShipToPostal;
        public String custShipToCountry;
        
        public String custDealer;
        public String dealerCode;
        public String dealShipToAddr;
        public String dealShipToCity;
        public String dealShipToStateProv;
        public String dealShipToPostal;
        public String dealShipToCountry;
        
        private String[] custName_type_info = new String[]{'custName','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] custPhone_type_info = new String[]{'custPhone','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] custEmail_type_info = new String[]{'custEmail','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] custShipToAddr_type_info = new String[]{'custShipToAddr','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
    	private String[] custShipToCity_type_info = new String[]{'custShipToCity','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] custShipToStateProv_type_info = new String[]{'custShipToStateProv','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] custShipToPostal_type_info = new String[]{'custShipToPostal','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] custShipToCountry_type_info = new String[]{'custShipToCountry','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        
        private String[] custDealer_type_info = new String[]{'custDealer','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] dealerCode_type_info = new String[]{'dealerCode','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] dealShipToAddr_type_info = new String[]{'dealShipToAddr','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] dealShipToCity_type_info = new String[]{'dealShipToCity','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] dealShipToStateProv_type_info = new String[]{'dealShipToStateProv','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] dealShipToPostal_type_info = new String[]{'dealShipToPostal','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] dealShipToCountry_type_info = new String[]{'dealShipToCountry','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
      
        private String[] apex_schema_type_info = new String[]{'http://SalesForceWebService/SalesForceRequest','false','false'};
        private String[] field_order_type_info = new String[]{
        	'custName', 'custPhone', 'custEmail', 'custShipToAddr', 'custShipToCity', 'custShipToStateProv', 'custShipToPostal', 'custShipToCountry',
            'custDealer',  'dealerCode', 'dealShipToAddr', 'dealShipToCity', 'dealShipToStateProv', 'dealShipToPostal', 'dealShipToCountry'
        };
    }
    
    public class Contract {
        public String cvaPrice;
        public String cvaTax;
        public String cvaPurchasePrice;
        public String cvaTotalPrice;
        public String totalTax;
        public String totalPurchasePrice;
        public String cvaDescription;
        public String digitalProduct;
        public String coveredEquipment;
        public String serialNumber;
        public String contractRef;
        
        private String[] cvaPrice_type_info = new String[]{'cvaPrice','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] cvaTax_type_info = new String[]{'cvaTax','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] cvaPurchasePrice_type_info = new String[]{'cvaPurchasePrice','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] cvaTotalPrice_type_info = new String[]{'cvaTotalPrice','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] totalTax_type_info = new String[]{'totalTax','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] totalPurchasePrice_type_info = new String[]{'totalPurchasePrice','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] cvaDescription_type_info = new String[]{'cvaDescription','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] digitalProduct_type_info = new String[]{'digitalProduct','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] coveredEquipment_type_info = new String[]{'coveredEquipment','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] serialNumber_type_info = new String[]{'serialNumber','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] contractRef_type_info = new String[]{'contractRef','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};            
    }
    
    public class Letter {
        public String RequestId ;
        public String CountryCode;
        public String CompanyCode;
        public String LetterCode;
        public String LetterDescription;
        private String[] RequestId_type_info = new String[]{'RequestId','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] CountryCode_type_info = new String[]{'CountryCode','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] CompanyCode_type_info = new String[]{'CompanyCode','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] LetterCode_type_info = new String[]{'LetterCode','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] LetterDescription_type_info = new String[]{'LetterDescription','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceWebService/SalesForceRequest','false','false'};
        private String[] field_order_type_info = new String[]{'RequestId','CountryCode','CompanyCode','LetterCode','LetterDescription'};
    }
    
    public class DocumentRequestType {
        public SFWSRequestContractLetter.ContractLetterRequestType DocumentRequest;
        private String[] DocumentRequest_type_info = new String[]{'DocumentRequest','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceWebService/SalesForceRequest','false','false'};
        private String[] field_order_type_info = new String[]{'DocumentRequest'};
    }
    
    public class ContractLetterRequestType {
        public SFWSRequestContractLetter.Letter Letter;
        public SFWSRequestContractLetter.Customer Customer;
        public SFWSRequestContractLetter.Contract Contract;
        //public SFWSRequestContractLetter.Quote Quote;
        private String[] Letter_type_info = new String[]{'Letter','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] Customer_type_info = new String[]{'Customer','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] Contract_type_info = new String[]{'Contract','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        //private String[] Quote_type_info = new String[]{'Quote','http://SalesForceWebService/SalesForceRequest',null,'1','1','false'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceWebService/SalesForceRequest','false','false'};
        private String[] field_order_type_info = new String[]{'Letter','Customer','Contract'};
    }
    
    public class ContractLetterResponse {
        public String DocumentResponse;
        private String[] DocumentResponse_type_info = new String[]{'DocumentResponse','http://SalesForceWebService/SalesForceRequest',null,'1','1','true'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceWebService/SalesForceRequest','false','false'};
        private String[] field_order_type_info = new String[]{'DocumentResponse'};
    }  
    
    public class iib_APP_DOC_getContractLetterSFDCSOAP {
        // public String endpoint_x = 'https://fpdwsq.rd.cat.com:9443/DOC/PRE/getcontractlettersfdc';
        public String endpoint_x = 'callout:GISDataPower_FPDMiddleware_CVA_ContractLetter'; 
        public Map<String,String> inputHttpHeaders_x;
        public Map<String,String> outputHttpHeaders_x;
        public String clientCertName_x;
        public String clientCert_x;
        public String clientCertPasswd_x;
        public Integer timeout_x = 120000;
        private String[] ns_map_type_info = new String[]{'http://SalesForceWebService/SalesForceRequest', 'SFWSRequestContractletter'};
            
        public String getContractLetter(SFWSRequestContractletter.ContractLetterRequestType DocumentRequest) {
            System.debug('WSDL :::::::::::::::::::::'+DocumentRequest);
            SFWSRequestContractletter.DocumentRequestType request_x = new SFWSRequestContractletter.DocumentRequestType();
            request_x.DocumentRequest = DocumentRequest;
            System.debug('WSDL :::::::::::::::::::::'+request_x);
            SFWSRequestContractletter.ContractLetterResponse response_x;
            Map<String, SFWSRequestContractletter.ContractLetterResponse> response_map_x = new Map<String, SFWSRequestContractletter.ContractLetterResponse>();
            response_map_x.put('response_x', response_x);
            WebServiceCallout.invoke(
                this,
                request_x,
                response_map_x,
                new String[]{endpoint_x,
                    'http://SalesForceWebService/SalesForceRequest',
                    'http://SalesForceWebService/SalesForceRequest',
                    'getContractLetter',
                    'http://SalesForceWebService/SalesForceRequest',
                    'getContractLetterResponse',
                    'SFWSRequestContractletter.ContractLetterResponse'}
            );
            response_x = response_map_x.get('response_x');
            System.debug('===> request_x' + request_x);
            System.debug('===> response_x' + response_x);
            
            return response_x.DocumentResponse;
        }
    }
}