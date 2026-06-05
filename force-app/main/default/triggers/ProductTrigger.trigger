trigger ProductTrigger on Product2 (after insert) {
	PrinceBookEntryTriggerHandler handler = new PrinceBookEntryTriggerHandler();
	if(Trigger.isInsert){
		list<Product2> prdList = new list<Product2>();
		for (Product2 p: trigger.new){
			if (p.VMT_Asset_Id__c != null && p.isActive == true){
				prdList.add(p);
			}
		}  
		handler.AddPriceBookEntrytoInsert(prdList);
	}    
}