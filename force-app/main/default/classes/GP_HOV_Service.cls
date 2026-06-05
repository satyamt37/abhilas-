public with sharing class GP_HOV_Service {
    public class DOCDNAExtract_element {
        public GP_HOV.UserInfo Security;
        public GP_HOV.Query QueryXML;
        private String[] Security_type_info = new String[]{'Security','http://SalesForceToHOV','UserInfo','1','1','true'};
        private String[] QueryXML_type_info = new String[]{'QueryXML','http://SalesForceToHOV','Query','1','1','true'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV/SalesForceToHOV_Interface','false','false'};
        private String[] field_order_type_info = new String[]{'Security','QueryXML'};
    }
    public class SalesForceToHOV_SalesForceToHOV_InterfaceHttpPort {
        /*///ALM 1431 kjhb removing wssecurtiy to replace with Salesforce named credential 6/2016
        public WSSecurityUtil.Security_element Security_datapower; //kjhb ALM 653 GIS datapower integration Nov 2015
        private String Security_datapower_hns = 'Security=http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd';//kjhb ALM 653 GIS datapower integration Nov 2015
        WS_Security__c ws = [SELECT User_Name__c,Password__c from WS_Security__c where Name ='DataPower_GIS_HRD' LIMIT 1];//kjhb ALM 653 GIS datapower integration Nov 2015 
        ////public String endpoint_x = 'https://fpdwstst.cat.com/SalesForceToHOVWeb/sca/SalesForceToHOV';//kjhb ALM 653 GIS datapower integration Nov 2015 
        
        public String endpoint_x = GP_Properties__c.getInstance('WPS Environment-InfoLease').value__c + '/SalesForceToHOVWeb/sca/SalesForceToHOV';
		*/
        public String endpoint_x = 'callout:GISDataPower_FPDMiddleware_HOV/SalesForceToHOVWeb/sca/SalesForceToHOV'; //KJHB ALM 1431 6/2016 implementing Salesforce Named Credentials
        public Map<String,String> inputHttpHeaders_x;
        public Map<String,String> outputHttpHeaders_x;
        public String clientCertName_x;
        public String clientCert_x;
        public String clientCertPasswd_x;
        public Integer timeout_x;
        private String[] ns_map_type_info = new String[]{'http://SalesForceToHOV/SalesForceToHOV_Interface', 'GP_HOV_Service', 'http://SalesForceToHOV', 'GP_HOV', 'http://www.w3.org/2004/08/xop/include', 'GP_HOV_Include'};
        
        public GP_HOV.Results DOCDNAExtract(GP_HOV.UserInfo Security,GP_HOV.Query QueryXML) {
            
            //kjhb ALM 1431 6/2016 removing wssecurity// Security_datapower = new WSSecurityUtil.Security_element(ws.User_Name__c,ws.Password__c); //kjhb ALM 653 GIS datapower integration Nov 2015
            
            GP_HOV_Service.DOCDNAExtract_element request_x = new GP_HOV_Service.DOCDNAExtract_element();
            GP_HOV_Service.DOCDNAExtractResponse_element response_x;
            
            request_x.Security = Security;
            request_x.QueryXML = QueryXML;
            
            Map<String, GP_HOV_Service.DOCDNAExtractResponse_element> response_map_x = new Map<String, GP_HOV_Service.DOCDNAExtractResponse_element>();
            response_map_x.put('response_x', response_x);
          	
           	endpoint_x = 'callout:GISDataPower_FPDMiddleware_HOV_ContractInvoices';//kjhb ALM_1814 May 2017 - iib migration
           	system.debug('kjhb end DOCDNAExtract IIB endpoint_x: '+ endpoint_x);//kjhb ALM_1814 May 2017 - iib migration            
            
            WebServiceCallout.invoke(
              this,
              request_x,
              response_map_x,
              new String[]{endpoint_x,
              '',
              'http://SalesForceToHOV/SalesForceToHOV_Interface',
              'DOCDNAExtract',
              'http://SalesForceToHOV/SalesForceToHOV_Interface',
              'DOCDNAExtractResponse',
              'GP_HOV_Service.DOCDNAExtractResponse_element'}
            );
            response_x = response_map_x.get('response_x');
            return response_x.Result;
        }
    }
    public class DOCDNAExtractResponse_element {
        public GP_HOV.Results Result;
        private String[] Result_type_info = new String[]{'Result','http://SalesForceToHOV','Results','1','1','true'};
        private String[] apex_schema_type_info = new String[]{'http://SalesForceToHOV/SalesForceToHOV_Interface','false','false'};
        private String[] field_order_type_info = new String[]{'Result'};
    }
}