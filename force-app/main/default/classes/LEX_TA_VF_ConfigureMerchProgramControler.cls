public with sharing class LEX_TA_VF_ConfigureMerchProgramControler {

	@Auraenabled
	public static List<MerchSetWrapper> getInitializationData(string mrchPrgrmId){
		TA_MerchandiseProgram__c merchPrgrm = [Select Id, Country__c from TA_MerchandiseProgram__c where Id =: mrchPrgrmId];

		List<TA_Merchandise_Settings__c> merchSettingsList = [SELECT Id,Max_Term__c,Min_Term__c,Variance_Amount_or_Rate__c,
															 Financial_Products__c, Risk_Rating__c,Currency__c,Max_Down_Payment__c,
															 Min_Down_Payment__c 
															 from 
                                             				TA_Merchandise_Settings__c  
                                             				WHERE Merchandise_Program__c =:mrchPrgrmId
															WITH SECURITY_ENFORCED
                                             				ORDER By Min_Term__c];

        List<MerchSetWrapper> merchStngsList = new List<MerchSetWrapper>();      
      	List<SelectOption> rskRatings = new List<SelectOption>();
      	List<SelectOption> finPrdcts = new List<SelectOption>();
      	List<SelectOption> crncyList = new List<SelectOption>(); 
      	populateQuoteSettings(rskRatings, finPrdcts, crncyList, merchPrgrm.country__c);
      	

      	//POPULATE CHECKBOXES OF DIFFERENT DATABASE FIELDS WITH RESPECTIVE VALUES
      	for(TA_Merchandise_Settings__c mst: merchSettingsList){
	        MerchSetWrapper wrpr = new MerchSetWrapper();
	        wrpr.rskRatings = new List<chkBoxWrpr>();
	        wrpr.finPrdcts= new List<chkBoxWrpr>();
	        wrpr.crncyList= new List<chkBoxWrpr>();
	        wrpr.merchSet = mst;
        
        	//POPULATE CHECKBOXES FOR RISK RATING FROM DATABASE 
        	for(SelectOption rt : rskRatings){
         		if(mst.Risk_Rating__c != null && mst.Risk_Rating__c.contains(rt.getLabel())){
           			wrpr.rskRatings.add(new chkBoxWrpr(rt.getLabel(),true));   
         		}
         		else{
          			wrpr.rskRatings.add(new chkBoxWrpr(rt.getLabel(),false));  
         		}            
        	}
        
	        //POPULATE CHECKBOXES FOR FINANCIAL PRODUCTS FROM DATABASE
	        for(SelectOption rt : finPrdcts){ 
	         	if(mst.Financial_Products__c != null && mst.Financial_Products__c.contains(rt.getLabel()))
	           		wrpr.finPrdcts.add(new chkBoxWrpr(rt.getLabel(),true));
	         	else 
	           		wrpr.finPrdcts.add(new chkBoxWrpr(rt.getLabel(),false)); 
	        }
	          
	        //POPULATE CHECKBOXES FOR CURRENCIES FROM DATABASE 
	        for(SelectOption rt : crncyList){  
	         	if(mst.Currency__c != null && mst.Currency__c.contains(rt.getLabel()))
	           		wrpr.crncyList.add(new chkBoxWrpr(rt.getLabel(),true));
	         	else 
	           		wrpr.crncyList.add(new chkBoxWrpr(rt.getLabel(),false));  
	        }       
	        merchStngsList.add(wrpr);    
      	} 
      	return merchStngsList; 
	}

    @Auraenabled    
    public static ResponseWrapper saveSettings(string merchStngsListJSON){
    	ResponseWrapper response = new ResponseWrapper();    	
    	try{
    		List<MerchSetWrapper> merchStngsList = (List<MerchSetWrapper>)JSON.deserialize(merchStngsListJSON, List<MerchSetWrapper>.Class);
    		List<TA_Merchandise_Settings__c> recordsToUpsert = new List<TA_Merchandise_Settings__c>();
	     	if(merchStngsList <> null){
	      		for(MerchSetWrapper m : merchStngsList){
			       	String rtngs = null;
			       	String fncPrdcts = null;
			       	String crnc = null;
	          
	      			//SAVE VALUES FOR RISK RATING MULTIPICKLIST
	      			for(chkBoxWrpr r : m.rskRatings){
	       				if(r.selected == true){
	         				if(rtngs == null)
	          					rtngs = r.value;
	         				else
	          					rtngs += ';'+r.value; 
	        				m.merchSet.Risk_Rating__c = rtngs;         
	       				}                     
	      			}
	      
	     			//SAVE VALUES FOR FINANCIAL PRODUCTS MULTIPICKLIST
	      			for(chkBoxWrpr r : m.finPrdcts){
	       				if(r.selected == true){
	         				if(fncPrdcts == null)
	          					fncPrdcts = r.value;
	         				else
	          					fncPrdcts += ';'+r.value;
	        				m.merchSet.Financial_Products__c = fncPrdcts;      
	       				}        
	      			}
	      
	     			//SAVE VALUES FOR FINANCIAL PRODUCTS MULTIPICKLIST
	      			for(chkBoxWrpr r : m.crncyList){
	       				if(r.selected == true){
	         				if(crnc == null)
	          					crnc = r.value;
	         				else
	          					crnc += ';'+r.value; 
	         				m.merchSet.Currency__c =crnc;   
	       				}        
	      			} 
	      			//Add to UPSERT MERCHANDISE List
	      			recordsToUpsert.add(m.merchSet);   
	       			//upsert m.merchSet;  
	     		}
                /*We chose not to use Security.StripInaccessible here because of the Master-Detail bug, 
                and because this object FLS is already secured with the permission set. */
	     		upsert recordsToUpsert; 
	    	}
	    	response.isSuccess = true;
	    	response.merchStngsList = merchStngsList;
	    }
	    catch(Exception ex){
	    	response.isSuccess = false;
	    	response.message = ex.getMessage();
	    }
     	return response;
    }

    @Auraenabled   
    public static MerchSetWrapper initializeMerchSettings(string mrchPrgrmId){  
    	TA_MerchandiseProgram__c merchPrgrm = [Select Id, Country__c from TA_MerchandiseProgram__c where Id =: mrchPrgrmId WITH SECURITY_ENFORCED];
    	List<MerchSetWrapper> merchStngsList = new List<MerchSetWrapper>();      
      	List<SelectOption> rskRatings = new List<SelectOption>();
      	List<SelectOption> finPrdcts = new List<SelectOption>();
      	List<SelectOption> crncyList = new List<SelectOption>(); 
      	populateQuoteSettings(rskRatings, finPrdcts, crncyList, merchPrgrm.country__c);

       	MerchSetWrapper mwrpr = new MerchSetWrapper();
       	mwrpr.rskRatings =new List<chkBoxWrpr>();
       	mwrpr.finPrdcts =new List<chkBoxWrpr>();
       	mwrpr.crncyList =new List<chkBoxWrpr>();
       	//ADD UNCHECKED CHECKBOXES FOR RISK RATINGS
       	for(SelectOption r :rskRatings){
        	chkBoxWrpr c =new chkBoxWrpr(r.getLabel(),false);   
        	mwrpr.rskRatings.add(c);        
       	}
       
       	//ADD UNCHECKED CHECKBOXES FOR FINANCIAL PRODUCTS
       	for(SelectOption r :finPrdcts ){
        	chkBoxWrpr c =new chkBoxWrpr(r.getLabel(),false);   
        	mwrpr.finPrdcts.add(c);        
       	}
       
       	//ADD UNCHECKED CHECKBOXES FOR CURRENCY
       	for(SelectOption r :crncyList){
        	chkBoxWrpr c =new chkBoxWrpr(r.getLabel(),false);   
        	mwrpr.crncyList.add(c);        
       	}
       
       	mwrpr.merchSet = new TA_Merchandise_Settings__c(); 
       	mwrpr.merchSet.Merchandise_Program__c = mrchPrgrmId;	//ASSIGN MERCHANDISE PROGRAM
       	merchStngsList.add(mwrpr);

       	return mwrpr;
     }

     public static void populateQuoteSettings(List<SelectOption> rskRatings, List<SelectOption> finPrdcts, List<SelectOption> crncyList, string country){
     	List<TA_QuoteSetting__c> qtStngs = 
                [SELECT RecordType.DeveloperName,Database_Field__c,English_Field_Name__c,Choices__c,
                 Country_Field__r.Available_Partnership_Levels__c 
                 from TA_QuoteSetting__c WHERE 
                 Country_Field__c =: country AND (RecordType.DeveloperName = 'TA_RT_Quote_Input_Record_Type' 
                 OR RecordType.DeveloperName = 'TA_RT_Financial_Product_Record_Type') WITH SECURITY_ENFORCED
                 ORDER BY English_Field_Name__c ASC];
      
                                                          
      	for (TA_QuoteSetting__c qt : qtStngs ){   
	        //POPULATE FINANCIAL PRODUCTS AVAILABLE FOR THE COUNTRY  
	        if(qt.RecordType.DeveloperName == 'TA_RT_Financial_Product_Record_Type')          
	        	finPrdcts.add(new SelectOption(qt.Database_Field__c, qt.English_Field_Name__c));
	         
	        //POPULATE CURRENCIES  
	        if(qt.RecordType.DeveloperName == 'TA_RT_Quote_Input_Record_Type' && qt.Database_field__c == 'Currency' ){
	          	String crncies = qt.Choices__c;
	          	if(crncies.contains(',')){        //MULTIPLE CURRENCY VALUE PRESENT FOR THE COUNTRY
	           		for(String c : crncies.split(',')) {  
	             		SelectOption entry = new SelectOption(c,c);
	            		crncyList.add(entry);
	           		}
	         	}
	         	else{                            //SINGLE CURRENCY VALUE PRESENT FOR THE COUNTRY
	           		crncyList.add(new SelectOption(crncies , crncies));   
	         	}         
	        }
        
	        //POPULATE RISK RATINGS  
	        if(qt.RecordType.DeveloperName == 'TA_RT_Quote_Input_Record_Type' && qt.Database_field__c == 'PartnershipLevel'){
	        	String rtngs = qt.Choices__c;
	          	if(rtngs.contains(',')){        //MULTIPLE RISK RATINGS VALUE PRESENT FOR THE COUNTRY
	           		for(String c : rtngs.split(',')) {  
	             		SelectOption entry = new SelectOption(c,c);
	            		rskRatings.add(entry);
	           		}
	         	}
	         	else{                            //SINGLE RISK RATING VALUE PRESENT FOR THE COUNTRY
	           		rskRatings.add(new SelectOption(rtngs, rtngs));   
	         	}         
	        }       
      	}  

     }

     @Auraenabled
     public static ResponseWrapper deleteMerchSettings(string delMerchSettId, string merchStngsListJSON){   
     	ResponseWrapper response = new ResponseWrapper();
     	try{ 
     		List<MerchSetWrapper> merchStngsList = (List<MerchSetWrapper>)JSON.deserialize(merchStngsListJSON, List<MerchSetWrapper>.Class);
	      	Integer indx=0;
	      
	       	for(Integer i=0; i<merchStngsList.size(); i++){          
	        	if(merchStngsList[i].merchSet.Id == delMerchSettId){
	          		TA_Merchandise_Settings__c t =new TA_Merchandise_Settings__c (id=delMerchSettId);
                    System.debug('t---> '+t);
                    System.debug('delMerchSettId---> '+delMerchSettId);
	          		delete t; 
	          		indx = i;  
	          		break;                
	        	}        
	       	}
	       	merchStngsList.remove(indx);  

	       	response.merchStngsList = merchStngsList;
	       	response.isSuccess = true;
	    }
	    catch(Exception ex){
	    	response.isSuccess = false;
	    	response.message = ex.getMessage();
	    }   
       
       	return response; 
     }

     public class ResponseWrapper implements GC_Aattributeable{
     	@Auraenabled
     	public List<MerchSetWrapper> merchStngsList;
     	@Auraenabled
     	public boolean isSuccess {get;set;}
     	@Auraenabled
     	public string message {get;set;}
     }
	
	//WRAPPER CLASS FOR MERCHANDISE SETTINGS
    public class MerchSetWrapper implements GC_Aattributeable{
       //VARIABLES  
       @Auraenabled	
       public TA_Merchandise_Settings__c merchSet{get;set;}
        @Auraenabled	
       public List<chkBoxWrpr> rskRatings{get;set;}
        @Auraenabled	
       public List<chkBoxWrpr> finPrdcts{get;set;}
        @Auraenabled	
       public List<chkBoxWrpr> crncyList{get;set;}   

       public MerchSetWrapper(){
       		this.rskRatings = new List<chkBoxWrpr>();
       		this.finPrdcts = new List<chkBoxWrpr>();
       		this.crncyList = new List<chkBoxWrpr>();
       } 
    }
     
     //WRAPPER CLASS FOR POPULATING CHECKBOXES FOR CURRENCY,FINANCIAL PRODUCTS AND RISK RATING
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