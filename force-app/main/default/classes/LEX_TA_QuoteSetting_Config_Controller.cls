public with sharing class LEX_TA_QuoteSetting_Config_Controller {
    @Auraenabled
    public static List<ConfigSetWrapper> getInitializationData(string qsId, boolean isDefault){
    
        TA_QuoteSetting__c qSetting = [select Country_Field__c from TA_QuoteSetting__c where id =: qsId];
        List<ConfigSetWrapper> quoteSettingsList = new List<ConfigSetWrapper>();

        List <TA_Quotesetting_Config__c> quoteSettingsConfigList;
        if(isDefault) {
            quoteSettingsConfigList =  [SELECT Id, quotecurrency__c, DefaultSetting__c, 
                                       Financial_Products__c, Max_Downpay__c, MaxTerm__c, 
                                       Min_Downpay__c, MinTerm__c, Partnership__c, Quotesetting__c, 
                                       Rate__c 
                                       FROM TA_Quotesetting_Config__c 
                                       WHERE Quotesetting__c =: qsId AND DefaultSetting__c =: true
                                       WITH SECURITY_ENFORCED LIMIT 1];
        }else{
            quoteSettingsConfigList = [SELECT Id, quotecurrency__c, DefaultSetting__c, Financial_Products__c, 
                                       Max_Downpay__c, MaxTerm__c, Min_Downpay__c, MinTerm__c, Partnership__c, 
                                       Quotesetting__c, Rate__c 
                                       FROM TA_Quotesetting_Config__c 
                                       WHERE Quotesetting__c =: qsId and DefaultSetting__c =: false
                                       WITH SECURITY_ENFORCED
                                       ORDER BY MinTerm__c];
        }
        List<SelectOption> partnerList = new List<SelectOption>();
        List<SelectOption> finPrdcts = new List<SelectOption>();
        List<SelectOption> crncyList = new List<SelectOption>(); 
        getDBFields(partnerList, finPrdcts, crncyList,qSetting.Country_Field__c);

        //POPULATE CHECKBOXES OF DIFFERENT DATABASE FIELDS WITH RESPECTIVE VALUES
        for (TA_Quotesetting_Config__c qst: quoteSettingsConfigList) {
            ConfigSetWrapper wrpr = new ConfigSetWrapper();
            wrpr.finPrdcts = new List < chkBoxWrpr > ();
            wrpr.crncyList = new List < chkBoxWrpr > ();
            wrpr.partnerList = new List<chkBoxWrpr>();
            wrpr.quoteSet = qst;
          
            //POPULATE CHECKBOXES FOR partnership FROM DATABASE 
            for(SelectOption rt : partnerList){     
              if(qst.Partnership__c !=null && qst.Partnership__c.contains(rt.getLabel())){
                  wrpr.partnerList.add(new chkBoxWrpr(rt.getLabel(),true));   
              }
              else{
                  wrpr.partnerList.add(new chkBoxWrpr(rt.getLabel(),false));  
              }            
            }
          
            //POPULATE CHECKBOXES FOR FINANCIAL PRODUCTS FROM DATABASE
            for (SelectOption rt: finPrdcts) {
              if (qst.Financial_Products__c != null && qst.Financial_Products__c.contains(rt.getLabel())) 
                wrpr.finPrdcts.add(new chkBoxWrpr(rt.getLabel(), true));
              else 
                wrpr.finPrdcts.add(new chkBoxWrpr(rt.getLabel(), false));
            }

            //POPULATE CHECKBOXES FOR CURRENCIES FROM DATABASE 
            for (SelectOption rt: crncyList) {
         
              if (qst.quotecurrency__c != null && qst.quotecurrency__c.contains(rt.getLabel())) 
                wrpr.crncyList.add(new chkBoxWrpr(rt.getLabel(), true));
              else 
                wrpr.crncyList.add(new chkBoxWrpr(rt.getLabel(), false));
            }
            quoteSettingsList.add(wrpr);
        }
        
        if (isDefault && quoteSettingsList.size() != 1) {
            quoteSettingsList.add(initilizeDefaultConfigSet(qsId, finPrdcts, crncyList));
        } 

        return quoteSettingsList;
    }    

  	@Auraenabled
  	public static  ResponseWrapper saveSettings(string qsStngsListJSON) {
  		ResponseWrapper response = new ResponseWrapper();    
       	try{
       		List<TA_Quotesetting_Config__c> recordsToUpsert = new List<TA_Quotesetting_Config__c>();
       		List<ConfigSetWrapper> qsStngsList = (List<ConfigSetWrapper>)JSON.deserialize(qsStngsListJSON, List<ConfigSetWrapper>.Class);
        		for (ConfigSetWrapper m: qsStngsList) {
         			String rtngs = null;
         			String fncPrdcts = null;
         			String crnc = null;      
  	           	//SAVE VALUES FOR partnership
  	      		if(m.partnerList != null)
  	      		{
  	      			for(chkBoxWrpr r : m.partnerList){
  	       				if(r.selected == true){
  	         				if(rtngs == null)
  	          					rtngs = r.value;
  	         				else
  	          					rtngs += ';'+r.value; 
  	          
  	        				m.quoteSet.Partnership__c = rtngs;         
  	       				}                     
  	      			}
  	      		}
  	       
  	       		//SAVE VALUES FOR FINANCIAL PRODUCTS MULTIPICKLIST
  		       	for (chkBoxWrpr r: m.finPrdcts) {
  		        	if (r.selected == true) {
  		         		if (fncPrdcts == null)
  		          			fncPrdcts = r.value;
  		         		else
  		          			fncPrdcts += ';' + r.value;
  		         		m.quoteSet.Financial_Products__c = fncPrdcts;
  		        	}
  		       	}
  	    
  		       	//SAVE VALUES FOR currency list
  		       	for (chkBoxWrpr r: m.crncyList) {
  		        	if (r.selected == true) {
  		         		if (crnc == null)
  		          			crnc = r.value;
  		         			else
  		          		crnc += ';' + r.value;
  		         
  		         		m.quoteSet.quotecurrency__c = crnc;
  		        	}
  		       	}
  	       		//Add to upsert list
  	       		recordsToUpsert.add(m.quoteSet);
        		}
                /*We chose not to use Security.StripInaccessible here because of the Master-Detail bug, 
                and because this object FLS is already secured with the permission set. */
        		upsert recordsToUpsert;
        		response.isSuccess = true;
        		response.quoteStngsList = qsStngsList;
       	}
       	catch(Exception ex){
       		response.isSuccess = false;
       		response.message = ex.getMessage();
       	}
      	return response;
    }

    @Auraenabled
    public static ResponseWrapper deleteQuoteSettings(string delQuoteSettId,string qsStngsListJSON) {
        ResponseWrapper response = new ResponseWrapper();
        try{
          List<ConfigSetWrapper> qsStngsList = (List<ConfigSetWrapper>)JSON.deserialize(qsStngsListJSON, List<ConfigSetWrapper>.Class);
            Integer indx = 0;
            for (Integer i = 0; i < qsStngsList.size(); i++) {
                if (qsStngsList[i].quoteSet.Id == delQuoteSettId) {
                    List<TA_Quotesetting_Config__c> recordsToDelete = new List<TA_Quotesetting_Config__c>();
                    TA_Quotesetting_Config__c t = new TA_Quotesetting_Config__c(id = delQuoteSettId);
                    recordsToDelete.add(t);
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPSERTABLE,recordsToDelete);
                    recordsToDelete = securityDecision.getRecords();
                    Database.DELETE(recordsToDelete, AccessLevel.USER_MODE);
                  indx = i;
                  break;
                }
              }
              qsStngsList.remove(indx);
              response.isSuccess = true;
              response.quoteStngsList = qsStngsList;
        }
        catch(Exception ex){
            response.isSuccess = false;
            response.message = ex.getMessage();
        }
     
        return response;
    }

    @Auraenabled 
    public static ConfigSetWrapper initializeOptionQuoteSettings(string qsId) {
        TA_QuoteSetting__c qSetting = [select Country_Field__c from TA_QuoteSetting__c where id =: qsId];

        List<SelectOption> partnerList = new List<SelectOption>();
        List<SelectOption> finPrdcts = new List<SelectOption>();
        List<SelectOption> crncyList = new List<SelectOption>(); 
        getDBFields(partnerList, finPrdcts, crncyList,qSetting.Country_Field__c);


        ConfigSetWrapper mwrpr = new ConfigSetWrapper();
        mwrpr.partnerList =new List<chkBoxWrpr>();
        mwrpr.finPrdcts = new List<chkBoxWrpr> ();
        mwrpr.crncyList = new List<chkBoxWrpr> ();
       
          //ADD UNCHECKED CHECKBOXES FOR Partner List
          for(SelectOption r :partnerList){
            chkBoxWrpr c =new chkBoxWrpr(r.getLabel(),false);   
            mwrpr.partnerList.add(c);        
          }
        //ADD UNCHECKED finProdES FOR FINANCIAL PRODUCTS
        for (SelectOption r: finPrdcts) {
            chkBoxWrpr c = new chkBoxWrpr(r.getLabel(), false);
            mwrpr.finPrdcts.add(c);
        }
      
        //ADD UNCHECKED finProdES FOR CURRENCY
        for (SelectOption r: crncyList) {
            chkBoxWrpr c = new chkBoxWrpr(r.getLabel(), false);
            mwrpr.crncyList.add(c);
        }
        mwrpr.quoteSet = new TA_Quotesetting_Config__c();
        mwrpr.quoteSet.DefaultSetting__c = false;
        mwrpr.quoteSet.Quotesetting__c = qsId; //ASSIGN Quote Setting
        return mwrpr;
      }

      public static void getDBFields(List<SelectOption> partnerList, List<SelectOption> finPrdcts, List<SelectOption> crncyList,
      								string country) {
       
       	List <TA_QuoteSetting__c> qtStngs = [SELECT Country_Field__c, RecordType.DeveloperName, Database_Field__c, English_Field_Name__c,
        									Choices__c, Country_Field__r.Available_Partnership_Levels__c 
        									FROM TA_QuoteSetting__c 
        									WHERE
        									Country_Field__c =: country AND(RecordType.DeveloperName = 'TA_RT_Quote_Input_Record_Type'
         									OR RecordType.DeveloperName = 'TA_RT_Financial_Product_Record_Type') WITH SECURITY_ENFORCED
        									ORDER BY English_Field_Name__c ASC];
      
  	    for (TA_QuoteSetting__c qt: qtStngs) {
  	      	//POPULATE FINANCIAL PRODUCTS AVAILABLE FOR THE COUNTRY  
  	      	if (qt.RecordType.DeveloperName == 'TA_RT_Financial_Product_Record_Type')
  	       		finPrdcts.add(new SelectOption(qt.Database_Field__c, qt.English_Field_Name__c));
  	    
  	      	//POPULATE CURRENCIES  
  	      	if (qt.RecordType.DeveloperName == 'TA_RT_Quote_Input_Record_Type' && qt.Database_field__c == 'Currency') {
  	       		String crncies = qt.Choices__c;
  	       		if (crncies.contains(',')) { //MULTIPLE CURRENCY VALUE PRESENT FOR THE COUNTRY
  	        		for (String c: crncies.split(',')) {
  	         			SelectOption entry = new SelectOption(c, c);
  	         			crncyList.add(entry);
  	        		}
  	       		} 
  	       		else { //SINGLE CURRENCY VALUE PRESENT FOR THE COUNTRY
  	        		crncyList.add(new SelectOption(crncies, crncies));
  	       		}
  	      	}
  	      
  	      	//POPULATE RISK RATINGS  
  	        if(qt.RecordType.DeveloperName == 'TA_RT_Quote_Input_Record_Type' && qt.Database_field__c == 'PartnershipLevel'){
  	          	String rtngs = qt.Choices__c;
  	          	if(rtngs.contains(',')){        //MULTIPLE RISK RATINGS VALUE PRESENT FOR THE COUNTRY
  	           		for(String c : rtngs.split(',')) {  
  	             		SelectOption entry = new SelectOption(c,c);
  	            		partnerList.add(entry);
  	           		}
  	         	}
  	         	else{
  	         		//SINGLE RISK partnership VALUE PRESENT FOR THE COUNTRY
  	           		partnerList.add(new SelectOption(rtngs, rtngs));   
  	         	}         
  	        } 
  	    }
  	}

    private static ConfigSetWrapper initilizeDefaultConfigSet(string qsId, List<SelectOption> finPrdcts, List<SelectOption> crncyList){
        ConfigSetWrapper qwrpr = new ConfigSetWrapper();
        qwrpr.finPrdcts = new List <chkBoxWrpr> ();
        qwrpr.crncyList = new List <chkBoxWrpr> ();
        
        //ADD UNCHECKED finProdES FOR FINANCIAL PRODUCTS
        for (SelectOption r: finPrdcts) {
          chkBoxWrpr c = new chkBoxWrpr(r.getLabel(), false);
          qwrpr.finPrdcts.add(c);
        }
  
        //ADD UNCHECKED finProdES FOR CURRENCY
        for (SelectOption r: crncyList) {
          chkBoxWrpr c = new chkBoxWrpr(r.getLabel(), false);
          qwrpr.crncyList.add(c);
        }
  
        qwrpr.quoteSet = new TA_Quotesetting_Config__c();
        qwrpr.quoteSet.DefaultSetting__c = true;
        qwrpr.quoteSet.Quotesetting__c = qsId; //ASSIGN Quote setting
        return qwrpr;
    }

    public class ResponseWrapper implements GC_Aattributeable{
     	@Auraenabled
     	public List<ConfigSetWrapper> quoteStngsList;
     	@Auraenabled
     	public boolean isSuccess {get;set;}
     	@Auraenabled
     	public string message {get;set;}
     }

  	//WRAPPER CLASS FOR MERCHANDISE SETTINGS	
   	public class ConfigSetWrapper implements GC_Aattributeable{
     		//VARIABLES  
     		@Auraenabled    
     		public TA_Quotesetting_Config__c quoteSet{get;set;}
     		@Auraenabled
     		public List<chkBoxWrpr> partnerList{get;set;}
     		@Auraenabled
     		public List<chkBoxWrpr> finPrdcts{get;set;}
     		@Auraenabled
     		public List<chkBoxWrpr> crncyList{get;set;}     
   	}
 
   	//WRAPPER CLASS FOR POPULATING finProdES FOR CURRENCY,FINANCIAL PRODUCTS AND RISK RATING
   	public class chkBoxWrpr implements GC_Aattributeable{
      	//VARIABLES
      	@Auraenabled     
      	public Boolean selected{get;set;}
      	@Auraenabled
      	public String value{get;set;} 
      
      	//PARAMETERISED CONSTRUCTOR
      	public chkBoxWrpr(String val,Boolean isSelected){
        		this.selected = isSelected;
        		this.value = val;
      	}
   	}
}