@isTest
private class LEX_TA_VF_ConfigureMerchProgramContTest {
	@testSetup
	static void insertTestData(){
    	Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        
        TA_Country__c cntry= new TA_Country__c();
        cntry.Name='US';
        cntry.Country_Code__c='US';
        cntry.Geo_Region__c='North America';
        insert cntry;
        
        TA_MerchandiseProgram__c merchPrgrm = new TA_MerchandiseProgram__c(Description__c='Description',Disclaimer__c='Disclaimer',
                                                  End_Date__c=System.Today()+1,Start_Date__c=System.Today(),
                                                  Stackable__c=true,VariancePercent__c = 10.00,USED_NEW__c='USED',
                                                  Name = 'New Merch Prg',Country__c = cntry.Id);
        insert merchPrgrm;
        
        TA_Merchandise_Settings__c mSet = new TA_Merchandise_Settings__c(Max_Term__c = 12,Min_Term__c= 1,
                                          Variance_Amount_or_Rate__c = '1234',Financial_Products__c = 'Loan;Lease',
                                          Risk_Rating__c = 'Standard;Gold',Currency__c = 'USD,AUD',
                                          Max_Down_Payment__c = '2345',Min_Down_Payment__c = '1234',
                                          Merchandise_Program__c = merchPrgrm.id);  
       insert mSet; 
       
        List<TA_QuoteSetting__c> qtStngsList = new List<TA_QuoteSetting__c>();
        
        //Insert data for TA_QuoteSetting with record type as 'Quote Input Record type'
        TA_QuoteSetting__c quoteInSetting = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
        										RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                Database_Field__c = 'Currency',
                                                English_field_Name__c = 'Currency',
                                                Field_Type__c = 'Choice',
                                                Default_value__c = 'USD',                                
                                                Choices__c = 'USD,AUD,EUR,GBP');
        qtStngsList.add(quoteInSetting);
        
        TA_QuoteSetting__c quoteInSetting1 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                Database_Field__c = 'PartnershipLevel',
                                                English_field_Name__c = 'Risk Rating',
                                                Field_Type__c = 'Choice',
                                                Default_value__c = 'Silver',                                                
                                                Choices__c = 'Silver,Gold,Standard,Platinum,Diamond');
        qtStngsList.add(quoteInSetting1);
         
        //Insert data for TA_QuoteSetting with record type as 'Financial Product Record Type'
        TA_QuoteSetting__c finPrdSetting = new TA_QuoteSetting__c(Country_Field__c = cntry.id,        
                                                RecordTypeId = mapRType.get('TA_RT_Financial_Product_Record_Type'),
                                                Database_Field__c = 'Loan',
                                                English_field_Name__c = 'Loan',
                                                BOR_Field_Type__c = 'Free Form-Amount',
                                                BOR_Default_value__c = '1234');
        qtStngsList.add(finPrdSetting);
        
        TA_QuoteSetting__c finPrdSetting1 = new TA_QuoteSetting__c(Country_Field__c = cntry.id,      
                                                RecordTypeId = mapRType.get('TA_RT_Financial_Product_Record_Type'),
                                                Database_Field__c = 'Lease',
                                                English_field_Name__c = 'Lease',
                                                BOR_Field_Type__c = 'Free Form-Amount',
                                                BOR_Default_value__c = '1234');
        qtStngsList.add(finPrdSetting1); 
        
        TA_QuoteSetting__c finPrdSetting2 = new TA_QuoteSetting__c(Country_Field__c = cntry.id ,      
                                                RecordTypeId = mapRType.get('TA_RT_Financial_Product_Record_Type'),
                                                Database_Field__c = 'OperatingLease',
                                                English_field_Name__c = 'Operating Lease',
                                                BOR_Field_Type__c = 'Free Form-Amount',
                                                BOR_Default_value__c = '1345');
        qtStngsList.add(finPrdSetting2);            
        insert qtStngsList;    
    } 

    @isTest
    static void testgetInitializationData(){
    	TA_MerchandiseProgram__c merchPrgrm = [Select Id from TA_MerchandiseProgram__c limit 1];
    	List<LEX_TA_VF_ConfigureMerchProgramControler.MerchSetWrapper> response = LEX_TA_VF_ConfigureMerchProgramControler.getInitializationData(merchPrgrm.Id);
    	System.assert(response.size() > 0);
    }
	
	@isTest
    static void testinitializeMerchSettings(){
    	TA_MerchandiseProgram__c merchPrgrm = [Select Id from TA_MerchandiseProgram__c limit 1];
    	LEX_TA_VF_ConfigureMerchProgramControler.MerchSetWrapper response = LEX_TA_VF_ConfigureMerchProgramControler.initializeMerchSettings(merchPrgrm.Id);
    	System.assert(response != null);
    }

    @isTest
    static void testsaveSettings(){
    	TA_MerchandiseProgram__c merchPrgrm = [Select Id from TA_MerchandiseProgram__c limit 1];
    	List<LEX_TA_VF_ConfigureMerchProgramControler.MerchSetWrapper> initializationData = LEX_TA_VF_ConfigureMerchProgramControler.getInitializationData(merchPrgrm.Id);
    	LEX_TA_VF_ConfigureMerchProgramControler.ResponseWrapper response = LEX_TA_VF_ConfigureMerchProgramControler.saveSettings(JSON.serialize(initializationData));
    	System.assert(response.isSuccess);
    }

    @isTest
    static void testdeleteMerchSettings(){
    	TA_MerchandiseProgram__c merchPrgrm = [Select Id from TA_MerchandiseProgram__c limit 1];
    	List<LEX_TA_VF_ConfigureMerchProgramControler.MerchSetWrapper> initializationData = LEX_TA_VF_ConfigureMerchProgramControler.getInitializationData(merchPrgrm.Id);
    	LEX_TA_VF_ConfigureMerchProgramControler.ResponseWrapper response = LEX_TA_VF_ConfigureMerchProgramControler.deleteMerchSettings(initializationData[0].merchSet.Id, JSON.serialize(initializationData));
    	System.assert(response.isSuccess);
    }

}