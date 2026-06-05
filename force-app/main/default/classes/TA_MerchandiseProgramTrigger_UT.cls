@isTest(seeAllData=false)
private class TA_MerchandiseProgramTrigger_UT{
    static TA_MerchandiseProgram__c merchProgram;
    static TA_Country__c countr = new TA_Country__c();
    static list <TA_Country__c> countryList = new list <TA_Country__c>();
  static{
          insertCountries(); 
         insertMerchandisePrograms();
    }
 static testMethod void testMethod1() {
     test.startTest();
     merchProgram.Variance_Type__c ='Target Rate';
     TA_MerchandiseProgram__c me=[select Variance_Type__c from TA_MerchandiseProgram__c];
     system.assertEquals('Target Rate',  merchProgram.Variance_Type__c);
     update merchProgram;
     
     test.stopTest();
}
    static void insertCountries(){
           countryList = new list<TA_Country__c>();
           countr= new TA_Country__c();
           countr.Name='United States';
           countr.Country_Code__c='US';
           countr.CurrencyIsoCode = 'USD';
           insert countr;
   }
       
       
  static void insertMerchandisePrograms(){
      
      
    
      
           merchProgram= new TA_MerchandiseProgram__c();           
           merchProgram.Description__c='Description';
           merchProgram.Disclaimer__c='Disclaimer';
           merchProgram.End_Date__c=System.Today()+1;           
           merchProgram.Start_Date__c=System.Today();           
           merchProgram.Stackable__c=true;
           merchProgram.USED_NEW__c='USED';
           merchProgram.VariancePercent__c = 10.00;
           merchProgram.Variance_Type__c ='Percent';
       merchProgram.Country__c= countr.Id;
           merchProgram.CurrencyIsoCode = countr.CurrencyIsoCode;
           merchProgram.Name = 'New Merch Prg';
           insert merchProgram;   
           TA_MerchandiseProgram__c me=[select Variance_Type__c from TA_MerchandiseProgram__c];
           system.assertNotEquals('Target Rate',  merchProgram.Variance_Type__c);
           TA_Merchandise_Settings__c ts = new TA_Merchandise_Settings__c();
           ts.Merchandise_Program__c = merchProgram.id;
           ts.Currency__c ='USD';
           insert ts;
       }
}