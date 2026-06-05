@isTest
public class SB_AccountQueryUtilTest {
  @isTest   
  static void contractTest(){
  
     Test.startTest();
     SB_TestData.generateContractData();
      Account testAccount = [select Id from Account where Name = 'test account' limit 1];
      Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];
      SB_Contract_Letter__c letterListItem = new SB_Contract_Letter__c(Contract__c = testContract.Id);
      insert letterListItem;
      SB_Contract_Letter__c obj = new SB_Contract_Letter__c(Contract__c = testContract.Id);
      SB_Account_Letter__c objAcc = new SB_Account_Letter__c(Account__c = testAccount.Id);
      SB_AccountLetterUtil LetterUtil = new SB_AccountLetterUtil();
      set<Id> contractSet = new set<Id>();
      
      Letter_Reference_Table__mdt testLetter;try{
            testLetter = [
                SELECT Letter_Name__c, Letter_Code__c,Company_Code__c,Country_Code__c,Class__c FROM Letter_Reference_Table__mdt Where Letter_Name__c ='AE Demand Notice Letter' 
                LIMIT 1
            ];
        } catch(Exception e){
            return;
        }
        
       Account acc = new Account();
        acc.Name = 'Test Account';
        insert acc;
        
        //insert a contract
        Contract_c__c cont = new Contract_c__c();
        cont.Name = '005-0072071-002';
        cont.Account__c = acc.Id;
        insert cont;
        
        Buyout__c buy = new Buyout__c();
        buy.Contract__c = cont.Id;
        buy.Good_Through_Date__c = date.today();
        buy.BO_Man_Net_Present__c = 100000;
        buy.BO_Man_Interest_Rate__c = 3.5;
        buy.Late_Charges_Due__c = 1000;
        insert buy;
        
        Asset__c asst = new Asset__c();
            asst.name = 'L SIM';
            asst.serialNumber__c = 'test1';
            asst.SIM_Number__c = 'L123';
            asst.Contract_Number__c = cont.Id;
            asst.Account__c = acc.id;
            asst.Source__c = 'CN_CCFL_OU';
            asst.Exception_from_Disable__c = true;
            asst.Disable_Derate_Exception_Reason__c = 'I said so.';
            insert asst;
        
           
    salesforcerequestdocumentSfaccountreque.SFAccountRequest  testRequest = letterUtil.getXMLRequest(objAcc,testLetter,new List<Asset__c>{asst},new List<Contract_c__c>{testContract});
    System.assertNotEquals(NULL, testRequest);
    salesforcerequestdocumentSfaccountreque.Contract testConReq = new salesforcerequestdocumentSfaccountreque.Contract();
    SB_AccountQueryUtil  sbcontract = new SB_AccountQueryUtil ();
    sbcontract.getAccount(objAcc);
    sbcontract.populateContractInfo(cont,testConReq,new List<Contract_c__c>{testContract});
    sbcontract.getNoteList (objAcc);
    sbcontract.getCovenantList (objAcc);
    sbcontract.getAssetList(new List<Contract_c__c>{testContract},new List<Asset__c>{asst});
    sbcontract.populateAccountInfo(acc);
    sbcontract.populateBuyoutInfo(buy);
    sbcontract.getContractList(objAcc,contractSet,testLetter);
    sbcontract.populateAssetInfo(asst);
    sbcontract.populateNotes(objAcc);
    sbcontract.populateCovenants(objAcc);
    Test.stopTest();
  
  }

}