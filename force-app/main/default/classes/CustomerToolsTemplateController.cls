public class CustomerToolsTemplateController{
	public string lang {get; set;}
	public string country {get; set;}
    public string page {get; set;}
    public Integer remainder {get; set;}
    public static final String NONE = 'None';
    public String CountryCode {get; set;}
	
	public Boolean isWelcome {
		get {
			String strurl = ApexPages.currentPage().getUrl();
			String temp = strurl.split('apex/')[1];
			page = temp.split('\\?')[0];
			page = page.toLowerCase();
			
            if (page =='ct_welcome') {
               	return true;
			}
			return false;
		}
	}
	
	public string getContactLink(){
		string country = ApexPages.currentPage().getParameters().get('country');
		string lang = ApexPages.currentPage().getParameters().get('lang');
		string contactName = 'contact_';
		system.debug('country is ' + country + ' and language is ' + lang);
		if ((country != null && country != '') || (lang != null && lang != '')){
			contactName = contactName + country + lang;
		}
		else{
			contactName = contactName + 'usen';
		}
		system.debug ('contact name = ' + contactName);
		Customer_Tools_Links__c contactLink = Customer_Tools_Links__c.getInstance(contactName);
		system.debug ('contact us link = ' + contactLink);
		return contactLink.url__c;
	}
	
	public menuField[] nav_items {
		get {
			List <menuField> nav_items = new List<menuField>();
			Integer width = 0;
			//FIXME create & use labels
			if (country == 'us') {
				nav_items.add(new menuField(system.Label.Financial_Solutions, 'customer_solutions'));
				nav_items.add(new menuField(system.Label.Lease_Own_Comparison_Tool, 'decisiontree'));
				nav_items.add(new menuField(system.Label.Payment_Calculator, 'financecalculator'));
				nav_items.add(new menuField(system.Label.Physical_Damage_Calculator, 'catinsurance'));
				nav_items.add(new menuField(system.Label.Apply_for_Credit, 'http://finance.cat.com/creditapp'));
				width= width + 142 + 210 + 144 + 199 + 121;
			} else if (country == 'ca') {
				nav_items.add(new menuField(system.Label.Financial_Solutions, 'customer_solutions'));
				nav_items.add(new menuField(system.Label.Payment_Calculator, 'financecalculator'));
				if (lang == 'en'){
					nav_items.add(new menuField(system.Label.Apply_for_Credit, 'http://cafinance.cat.com/cda/files/4519317/7/ContinuingCreditApp.pdf'));
					width= width + 142 + 144 + 121;
				}else{
					nav_items.add(new menuField(system.Label.Apply_for_Credit, 'http://cafinance.cat.com/cda/files/4519317/511/ContinuingCreditApp_FR.pdf'));
					width= width + 182 + 177 + 146;
				}
				
				
			} else if (country == 'cl') {
				nav_items.add(new menuField(system.Label.Payment_Calculator, 'financecalculator'));
				if (lang == 'en'){
					nav_items.add(new menuField(system.Label.Apply_for_Credit, 'http://clfinance.cat.com/cda/files/2692087/7/CreditAppENG.pdf'));
					width= width + 144 + 121;
				}else{
					nav_items.add(new menuField(system.Label.Apply_for_Credit, 'http://clfinance.cat.com/cda/files/2692087/9/CreditApplicationSPANISH.pdf'));
					width= width + 153 + 121;				
				}
				
			} else if (country == 'au') {
				nav_items.add(new menuField(system.Label.Lease_Own_Comparison_Tool, 'decisiontree'));
				nav_items.add(new menuField(system.Label.Payment_Calculator, 'financecalculator'));
				nav_items.add(new menuField(system.Label.Apply_for_Credit, 'http://aufinance.cat.com/cda/files/2674836/7/AusCFSCCreditCoverLetter1013.pdf'));
				width= width + 210 + 144 + 121;
			} else if (country == 'fr') {
				if (lang == 'en'){
					nav_items.add(new menuField(system.Label.Lease_Own_Comparison_Tool, 'decisiontree'));
					//nav_items.add(new menuField(system.Label.Apply_for_Credit, 'http://finance.cat.com/creditapp'));
					width= width - 50;
				}else
					nav_items.add(new menuField(system.Label.Lease_Own_Comparison_Tool, 'decisiontree'));
					//nav_items.add(new menuField(system.Label.Apply_for_Credit, 'http://finance.cat.com/creditapp'));
					width= width + 266;
			} else if (country == 'de') {
				nav_items.add(new menuField(system.Label.Lease_Own_Comparison_Tool, 'decisiontree'));
				//nav_items.add(new menuField(system.Label.Apply_for_Credit, 'http://finance.cat.com/creditapp'));
				width= width + 210;
			}
			
			//nav_items.add(new menuField(system.Label.Apply_for_Credit, 'http://finance.cat.com/creditapp'));
			//width= width + 121;
            remainder = ((960 - width)/2)-1; 
			return nav_items;
		}
		set {}
	}
	
	public CustomerToolsTemplateController(){
    	lang = ApexPages.currentPage().getParameters().get('lang');
    	country = ApexPages.currentPage().getParameters().get('country');
    	if (country == 'us'){
    		CountryCode = system.label.United_States;}
    	if (country == 'ca'){
    		CountryCode = system.label.Canada;}
    	if (country == 'cl'){
    		CountryCode = system.label.Chile;}
    	if (country == 'de'){
    		CountryCode = system.label.Germany;}
    	if (country == 'fr'){
    		CountryCode = system.label.France;}
    	if (country == 'au'){
    		CountryCode = system.label.Australia;}
	}
	
	public void getCountryLang(){
		lang = ApexPages.currentPage().getParameters().get('lang');
    	country = ApexPages.currentPage().getParameters().get('country');
	}
	
	public class menuField{
		public String label{get;set;}
		public String link{get;set;}
		public menuField(String newLabel, String newLink) {
			label = newLabel;
			link = newLink;
	}
	
	public boolean isSelected(String currentPage, String newPage){
			return currentPage.split('\\?')[0].equals(newPage.split('\\?')[0]);
		}	public String sClass{get;set;}
	}
}