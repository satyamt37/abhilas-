@IsTest
public class TA_Cls_advnceQuoteSettingsHandler_UT{
    static TA_QuoteSetting__c insrncCst;
    static TA_QuoteSetting__c prprtyTax;
    
    static{
        insertTestData();  
    }
    
   static testMethod void validateAdvnceConfigSettings_PrprtyTax_UT(){   
    Test.startTest();        
    PageReference pageRef = Page.TA_VF_Config_AdvanceSettings;
    pageRef.getParameters().put('type','Tax1');
    Test.setCurrentPage(pageRef);   
        
    TA_Cls_advnceQuoteSettingsHandler clsObj1 = new TA_Cls_advnceQuoteSettingsHandler();
        
    ApexPages.StandardController sc = new ApexPages.standardController(prprtyTax); 
    TA_Cls_advnceQuoteSettingsHandler clsObj = new TA_Cls_advnceQuoteSettingsHandler(sc);
    TA_Cls_advnceQuoteSettingsHandler.machPrice = 100000;
    TA_Cls_advnceQuoteSettingsHandler.trm = 36;
    TA_Cls_advnceQuoteSettingsHandler.cntry = 'Japan';
    TA_Cls_advnceQuoteSettingsHandler.recId = sc.getId();
    clsObj.checkCalculation();
    Test.stopTest();    
   } 
    
   static testMethod void validateAdvnceConfigSettings_Insurance_UT(){   
    Test.startTest();        
    PageReference pageRef = Page.TA_VF_Config_AdvanceSettings;
    pageRef.getParameters().put('type','PhysicalDamageInsurance');
    Test.setCurrentPage(pageRef);   
        
    TA_Cls_advnceQuoteSettingsHandler clsObj1 = new TA_Cls_advnceQuoteSettingsHandler();
        
    ApexPages.StandardController sc = new ApexPages.standardController(insrncCst); 
    TA_Cls_advnceQuoteSettingsHandler clsObj = new TA_Cls_advnceQuoteSettingsHandler(sc);
    TA_Cls_advnceQuoteSettingsHandler.machPrice = 100000;
    TA_Cls_advnceQuoteSettingsHandler.trm = 36;
    TA_Cls_advnceQuoteSettingsHandler.cntry = 'Japan';
    TA_Cls_advnceQuoteSettingsHandler.residualVal = 2000;
    TA_Cls_advnceQuoteSettingsHandler.skipmnths=2;
    TA_Cls_advnceQuoteSettingsHandler.recId = sc.getId();
    clsObj.checkCalculation();
    Test.stopTest();    
   }    

    static void insertTestData(){
        Map<String,String> mapRType = TA_Cls_GenericUtility.getRTypesBySobjName('TA_QuoteSetting__c');
        List<TA_Advance_QuoteSettings__c> cstmStngs = new List<TA_Advance_QuoteSettings__c>();
        List<TA_QuoteSetting__c> qtStngsLst = new List<TA_QuoteSetting__c>();
        
        //INSERT COUNTRY
        TA_Country__c cntry= new TA_Country__c();
        cntry.Name='JAPAN';
        cntry.Country_Code__c='JP';
        cntry.Geo_Region__c='Asia Pacific';
        insert cntry;
        
        //INSERT ADVANCE CUSTOM SETTINGS
        TA_Advance_QuoteSettings__c t = new TA_Advance_QuoteSettings__c(Name = 'JapanPropertyTax1-12',
                                                                       Start_Term__c = 1,
                                                                       End_Term__c = 12,
                                                                       Multiplication_Factor__c = 84.05,
                                                                       Rate__c = 1.400000);
        cstmStngs.add(t);
        
        TA_Advance_QuoteSettings__c t1 =new TA_Advance_QuoteSettings__c(Name = 'JapanPropertyTax13-24',
                                                                       Start_Term__c = 13,
                                                                       End_Term__c = 24,
                                                                       Multiplication_Factor__c = 84.05,
                                                                       Rate__c = 1.400000);
        cstmStngs.add(t1);
        
        TA_Advance_QuoteSettings__c t2 =new TA_Advance_QuoteSettings__c(Name = 'JapanPropertyTax25-36',
                                                                       Start_Term__c = 25,
                                                                       End_Term__c= 36,
                                                                       Multiplication_Factor__c = 84.05,
                                                                       Rate__c = 1.400000);
        cstmStngs.add(t2);  
        
        TA_Advance_QuoteSettings__c t3 =new TA_Advance_QuoteSettings__c(Name = 'JapanPropertyTax37-48',
                                                                       Start_Term__c = 37,
                                                                       End_Term__c = 48,
                                                                       Multiplication_Factor__c = 84.05,
                                                                       Rate__c = 1.400000);
        cstmStngs.add(t3);  

        TA_Advance_QuoteSettings__c t4 =new TA_Advance_QuoteSettings__c(Name = 'JapanInsurancePremiumRate', 
                                                                        Rate__c = 0.0096);
        cstmStngs.add(t4);        
        insert cstmStngs; 
        
        //INSERT PROPERTY TAX QUOTE SETTINGS 
        prprtyTax = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                Database_Field__c = 'Tax1',
                                                English_field_Name__c = 'Property Tax',
                                                Field_Type__c = 'Free Form - Percent',
                                                Default_value__c = '0.04');
        qtStngsLst.add(prprtyTax);
        
        //INSERT INSURANCE QUOTE SETTINGS  
        insrncCst = new TA_QuoteSetting__c(Country_Field__c = cntry.id,
                                                RecordTypeId = mapRType.get('TA_RT_Quote_Input_Record_Type'),
                                                Database_Field__c = 'PhysicalDamageInsurance',
                                                English_field_Name__c = 'Insurance Cost',
                                                Field_Type__c = 'Free Form - Percent',
                                                Default_value__c = '0.0096');
        qtStngsLst.add(insrncCst);
        
        insert qtStngsLst;
    }

}