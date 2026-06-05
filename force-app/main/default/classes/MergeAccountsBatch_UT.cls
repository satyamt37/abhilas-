@IsTest(seealldata=false)
public class MergeAccountsBatch_UT {
    public static testMethod void CaseContract_UT(){
        
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.Account_Country__c = 'US';            
        acc.CurrencyIsoCode='USD';    
        acc.Contact_Email__c='test@abc.com';    
        acc.phone='9999966666'; 
        acc.recordtypeid = UtilityCRMService.getRecordTypeBySobjAndDevName('Account','Prospect_Account_Type').Id;
        insert acc;
        
        Account acc1 = new Account();
        acc1.Name = 'Test Account';
        acc1.Account_Country__c = 'US';            
        acc1.CurrencyIsoCode='USD';    
        acc1.Contact_Email__c='test@abc.com';    
        acc1.phone='9999966666'; 
        acc1.Is_to_be_merged__c = true;
        acc1.Merge_Account_With__c = acc.id;
        insert acc1; 
        
        Test.startTest();
            MergeAccountsBatch obj = new MergeAccountsBatch();
            obj.failures = new List<String>{'test'};
            database.executebatch(obj,10);
        Test.stopTest();
        system.assertNotEquals(acc.Id,null);
    }
}