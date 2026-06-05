@istest(seealldata = false)
public class PendingReasonTriggerclassTest {
    
    public static testmethod void UpdatePendingCasesTest()
    {
		CS_Pending_Reason__c obj = new CS_Pending_Reason__c();
        
       
        Case cs1 =new Case();
        cs1.Subject='test';
        cs1.status='Open';
        cs1.Priority='Medium';
        cs1.Type='Credit to Cash';
        insert cs1;
        List<case> cslist=new List<Case>();
        Case cs =new Case();
        cs.Subject='test';
        cs.status='Open';
        cs.Priority='Medium';
        cs.ParentId = cs1.id;
        cs.Type='Credit to Cash';
        cslist.add(cs);
        Case cs2 =new Case();
        cs2.Subject='test';
        cs2.status='Open';
        cs2.Priority='Medium';
        cs2.ParentId = cs1.id;
        cs2.Type='Funding';
        cslist.add(cs2);
        insert cslist;
        
        obj.case__c = cslist[0].id;
        obj.Pending_Reason__c ='Advance Payment Missing';
        obj.Responsible_Party__c ='Dealer';
        insert obj;
        
    }

}