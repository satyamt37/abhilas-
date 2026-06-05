public with sharing class GC_OCA_CA_ESC_CalloutWrapper implements Database.AllowsCallouts {
//CA ESC business search callout
    public static  GC_OCA_CA_ESCResponseWrapper caESCCallout(Online_Credit_Application__c ocaData) {

        // WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();
        
        String namedCred = 'callout:GISDataPower_FPDMiddleware_ESC';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_ESC_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_ESC_URL').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
        // System.debug('endpoint== '+endpoint);
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000); //max tim 
        req.setHeader('Content-Type', 'application/json');
        // req.setHeader('Authorization',  authString);       
        req.setBody(GC_OCA_CA_ESCCalloutbody(ocaData));
        // System.debug('ocaData '+ocaData);
              
        Http http1 = new Http();
        HttpResponse response = new HttpResponse();
        response = http1.send(req);
        system.debug('request body '+req.getBody());
        GC_OCA_CA_ESCResponseWrapper respWrap = parseResponse(response.getBody());
        system.debug('ESC response body'+response.getBody());
        System.debug('ESC respWrap '+respWrap);

       return respWrap;
        
    } // end method  
    
    public static string GC_OCA_CA_ESCCalloutbody(Online_Credit_Application__c ocaData) {

        GC_OCA_CA_ESC_ReqWrapper request = new GC_OCA_CA_ESC_ReqWrapper();
        request.transactionId = ocaData.Name;//'OCA_NUMBER';
        // system.debug('USER Country'+ GC_OCA_Utils.getLanguageLocale(ocaData.OCA_Locale__c));
        request.Country = GC_OCA_Utils.getLanguageLocale(ocaData.OCA_Locale__c);//'CA';
        request.ProvState = ocaData.Account__r.ShippingState;
        request.BusName = ocaData.Account__r.Name;//'DAIRY FARM';
        // request.BusNumber = ''; // As per wesley this is not currently needed

        return JSON.serialize(request);

    }

    // private static string getOCACountry(){
    //     return GC_Utility.getCountry();
    // }
    
public class GC_OCA_CA_ESC_ReqWrapper{
	public String transactionId { get; set; }
    public String Country { get; set; }
    public String ProvState { get; set; }
    public String BusName { get; set; }
    // public String BusNumber { get; set; }
}

public class GC_OCA_CA_ESCResponseWrapper{
    public String transactionId;
	public List<Errors> Errors;
	public List<Errors> Warnings;
	public List<Results> Results;
	public String Status;
	public String OrderReference;
}

public class Errors {
}

	public class Results {
		public Boolean IsActive;
		public String CorpName;
		public String CorpNumber;
		public String IncorpDate;
		public String CorpStatus;
		public String CorpProv;
		public String City;
		public String BusinessEntityType;
        public String Score; //public Object Score;
		public String StatusDate;
		public String Active;
		public String FullStatus;
		public String HomeJuris;
		public String NameStatus;
		public String AnnualReturnCompliance;//public Object AnnualReturnCompliance;
		public Boolean CloseMatch;
		public String EntityType;
		public String ChangeType;// public Object ChangeType;
		public String ChangeName;// public Object ChangeName;
		public String ChangeNumber;//public Object ChangeNumber;
		public Double ConfidenceScore;
		public Double NameScore;
		public String NumberScore;// public Object NumberScore;
		public String FormationDateScore;// public Object FormationDateScore;
		public Double JurisdictionScore;
		public String TypeScore;// public Object TypeScore;
	}

	
	public static GC_OCA_CA_ESCResponseWrapper parseResponse(String json) {
		return (GC_OCA_CA_ESCResponseWrapper) System.JSON.deserialize(json, GC_OCA_CA_ESCResponseWrapper.class);
	}
}