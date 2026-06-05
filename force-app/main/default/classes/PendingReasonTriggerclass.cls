public class PendingReasonTriggerclass {
      public static void UpdatePendingCases(){
                List<Case> ChildCases = new List<Case>();
               List<Case> Casestoupdate = new List<Case>();
                set<ID> PendingReasonToUpdate = new set<ID>();
           List<case> CreditCashRecords = new list<case>();
                for(CS_Pending_Reason__c Pending:(List<CS_Pending_Reason__c>)trigger.new)
                {
                    if(pending.Case__c!=NULL && (pending.Responsible_Party__c!='Cat_Financial'))
                    {
                        PendingReasonToUpdate.add(Pending.Case__c);
                    }
                    
                }
          
          if(PendingReasonToUpdate.size()>0)
          {
              CreditCashRecords = [select id,ParentId,parent.Opportunity__c,Parent_Case_Type__c,Type,Opportunity__c from Case where parentid in :PendingReasonToUpdate];
          }
             for(CS_Pending_Reason__c Pending:(List<CS_Pending_Reason__c>)trigger.new)
                {
                    if(pending.Case__c!=NULL && (pending.Responsible_Party__c!='Cat_Financial'))
                    {   
                        for(Case c:CreditCashRecords)
                        {
                       
                            if(c.ParentId ==pending.Case__c && c.Parent_Case_Type__c=='Credit to Cash'&&c.Type=='Funding' && c.parent.Opportunity__c ==c.Opportunity__c)
                            {
                                c.Complete_Docs_Package__c = False;
                                ChildCases.add(c);
                              }
                           /* set<id> setOppIds = new set<id>();
                            for(Case CE:ChildCases)
                            {
                                if(CE.Opportunity__c == c.Opportunity__c && setOppIds.contains(ce.id) == false)
                                {
                                    Casestoupdate.add(CE);
                                    setOppIds.add(CE.id);
                                }
                            }*/
                        }
                    }
                }
          if(ChildCases.size()>0)
                  update ChildCases;
              

       }
         
                            
 }