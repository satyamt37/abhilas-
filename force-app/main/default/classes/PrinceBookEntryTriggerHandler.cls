public with sharing class PrinceBookEntryTriggerHandler {
	
	public void AddPriceBookEntrytoInsert (list<Product2> newProductsList){
		list<PricebookEntry> newPBList =  new list<PricebookEntry>();
		list<CURRENCYTYPE> activeCurrencyList = [select id, IsoCode, isactive from CURRENCYTYPE where isactive = true ];
		list<Pricebook2> stdPB = [select id, name from pricebook2 where isStandard = true];
		
		if(stdPB.size() > 0 && activeCurrencyList.size() > 0){
			for (Product2 p: newProductsList){
				for(CURRENCYTYPE c: activeCurrencyList){
					PricebookEntry pb = new PricebookEntry();
					pb.product2ID = p.Id;
					pb.PriceBook2Id = stdPB[0].Id;
					pb.CurrencyIsoCode = c.IsoCode;
					pb.UnitPrice = 0;
					pb.isActive = true;
					
					newPBList.add(pb);
				}
			}
		}
		insert newPBList;
	}
	
	
	
}