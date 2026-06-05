@isTest
public class SB_ContractQueryUtilTest{
  
  @isTest
  static void contractTest(){
  
  Test.startTest();
     SB_TestData.generateContractData();
      Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];
      SB_Contract_Letter__c letterListItem = new SB_Contract_Letter__c(Contract__c = testContract.Id);
      insert letterListItem;
      SB_Contract_Letter__c obj = new SB_Contract_Letter__c(Contract__c = testContract.Id);
      
       Account a = new Account();
        a.Name = 'Test Account';
        insert a;
        
        //insert a contract
        Contract_c__c c = new Contract_c__c();
        c.Name = '005-0072071-002';
        c.Account__c = a.Id;
        insert c;
        
        Buyout__c b = new Buyout__c();
        b.Contract__c = c.Id;
        b.Good_Through_Date__c = date.today();
        b.BO_Man_Net_Present__c = 100000;
        b.BO_Man_Interest_Rate__c = 3.5;
        b.Late_Charges_Due__c = 1000;
        b.Number_of_Payments_Due__c = 30;
        b.BO_Man_Additional_Days_Interest__c = 45;
        b.Partial_Payment__c = 2000;
        b.Buyout_Fee__c = 1000;
        b.Sales_Tax_OR_GST_HST_Rate__c = 1.25;
        insert b;
        
        Asset__c asst = new Asset__c();
            asst.name = 'L SIM';
            asst.serialNumber__c = 'test1';
            asst.SIM_Number__c = 'L123';
            asst.Contract_Number__c = c.Id;
            asst.Account__c = a.id;
            asst.Source__c = 'CN_CCFL_OU';
            asst.Exception_from_Disable__c = true;
            asst.Disable_Derate_Exception_Reason__c = 'I said so.';
            insert asst;
        
           Guarantors__c  g =new Guarantors__c (Contract_Number__c = c.Id, Related_Code__c='02');
           insert g;
           
             Insurance_Coverage__c ins = new Insurance_Coverage__c (Contract__c = c.Id,
              Expiration_Date__c = system.today(), Coverage_Type__c = 'test type');
              insert ins;
    
  
    SB_ContractQueryUtil  sbcontract = new SB_ContractQueryUtil ();
    sbcontract.getContract(obj);
     sbcontract.getBuyoutList (obj,new List<Buyout__c>{b});
     sbcontract.getGuarantorList (obj);
    sbcontract.getAssetList(obj,new List<Asset__c>{asst});
    sbcontract.populateContractInfo(c);
    sbcontract.populateBuyoutInfo(b);
    sbcontract.getInsuranceList(obj,new List<Insurance_Coverage__c>{ins});
     sbcontract.buildInsurance(obj,new List<Insurance_Coverage__c>{ins});
    
    sbcontract.populateInsuranceInfo(ins);
    sbcontract.populateGuarantorInfo(g);
    sbcontract.populateAssetInfo(asst);
    sbcontract.buildAsset(obj,new List<Asset__c>{asst});
    sbcontract.buildBuyouts(obj,new List<Buyout__c>{b});
    sbcontract.buildGuarantors(obj);
 
    
    
      
    
    Test.stopTest();
  
  }

}