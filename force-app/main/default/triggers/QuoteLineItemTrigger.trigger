trigger QuoteLineItemTrigger on QuoteLineItem (before update,after update) {
       if(trigger.isBefore){
       Map<Id, Boolean> quoteMap = new Map<Id, Boolean>();
       Set<Id> quoteIds = new Set<Id>();               
       List<Id> finalQuoteId = new List<Id>();                      
       for(QuoteLineItem acc: Trigger.new){
               quoteMap.put(acc.id, acc.Customer_Selection__c);
               quoteIds.add(acc.QuoteId);
        }
        system.debug('quoteIds --------->'+quoteIds);
        String errorMessage ='';
        List<Quote> quoteMaps = ([Select id,(select id, Customer_Selection__c from QuoteLineItems) from quote where id IN :quoteIds]);
        system.debug('quoteMaps --------->'+quoteMaps);
        for(Quote q:quoteMaps)
        {
                    Integer count =0 ;
                    for(QuoteLineItem qli : q.QuoteLineItems)
                    {
                        Boolean qliRecord = quoteMap.get(qli.id);
                        system.debug('#####@#########'+qliRecord);
                        if(qliRecord != null && qliRecord)
                        {
                            ++count;
                            finalQuoteId.add(qli.id);
                        }
                    }

                    if(count ==0)
                    {
                        errorMessage = 'Select atleast one selection';
                    }
                    if(count >1 )
                    {
                         errorMessage = 'Select only one selection per quote';                        
                    }
        }
        if( errorMessage != '')
        {
            for(QuoteLineItem acc: Trigger.new){
                   acc.addError(errorMessage);
            }
        }
        }
        if(trigger.isAfter)
        {
              Set<Id> quoteIds = new Set<Id>();               
               List<Opportunity> ql = new List<Opportunity>();
               for(QuoteLineItem acc: Trigger.new){
                                system.debug('----@@@-----'+acc);
               if(acc.Customer_Selection__c== true)
               {
                    quoteIds.add(acc.quoteId);
                }
                }
                system.debug('---------> Opp ID: '+quoteIds);
                set<id> sId= new set<id>();
                List<Quote> qlist = [select id, OpportunityId from quote where id in :quoteIds];
                for(Quote q:qlist)
                {
                    sId.add(q.OpportunityId);
                }    
                List<Opportunity> oppList= [Select id,CVA_Contract_Generate__c  ,CVADoc_Prepare__c from opportunity where id in :sId];
                for(Opportunity opp: oppList){
                    opp.CVA_Contract_Generate__c  = 'Ready for Contract';
                    ql.add(opp);
                }
                if(ql.size() >0)
                  update ql;
            }  
 }