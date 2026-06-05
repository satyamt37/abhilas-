trigger QuoteTrigger on Quote (before insert, before update) {
	
	
	QuoteTriggerHandler handler = new QuoteTriggerHandler();
	if (Trigger.isBefore) {
		if (Trigger.isupdate) {
			list<Quote> quote2Update = new list<Quote>();
			for (Quote q : Trigger.new) {
				Quote oldQuote = Trigger.oldMap.get(q.Id);		
				if (oldQuote != null && oldQuote.FPD_Office__c!= q.FPD_Office__c)
				{
					system.debug('new quote office value = ' + q.FPD_Office__c);
					quote2Update.add(q);
				}
			}
			Handler.updateKCPTargetWithQuoteOffice(quote2Update);
        }
        if (Trigger.isInsert) {
        	Handler.updateKCPTarget(Trigger.new);
		}
	}
}