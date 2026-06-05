trigger UpdateAssetOnCaseAssetDelete on CaseAssets__c (before insert, after insert, before update, before delete) {

	if( trigger.isBefore && ( Trigger.isInsert || Trigger.IsUpdate ) ){ 
		for (CaseAssets__c CaseAsset : Trigger.new) {
			if( CaseAsset.Case_Closed__c == true ){
				CaseAsset.addError( 'Cannot Add, Edit, or Delete Case Assets on a Closed Case' );
			}
		}
	}

	if( trigger.isAfter && trigger.isInsert ){

		list<Id> assetsInsert = new list<Id>{};
		list<Id> casesInsert = new list<Id>{};

		for (CaseAssets__c CaseAsset : Trigger.new) {
			assetsInsert.add(CaseAsset.Asset__c);
			casesInsert.add(CaseAsset.Case__c);
		}

		list<Asset__c> UpdateList = new list<Asset__c>();

		list<CaseAssets__c> caList = [ Select c.Case__r.Type, c.Case__c, c.Case_Closed__c, c.Asset__c From CaseAssets__c c 
		                               WHERE c.Case__c IN :casesInsert AND ( c.Case__r.Type = 'Legal Action' OR c.Case__r.Type = 'Repossession' ) ] ;

		map<id, CaseAssets__c> caMap = new map<id, CaseAssets__c>() ;

		for( CaseAssets__c ca: caList ){
			caMap.put( ca.Asset__c, ca );
		}

		list<Asset__c> assets = [SELECT Id, Repossession__c,Legal_Flag__c FROM Asset__c WHERE Id IN :assetsInsert];

		for(Asset__c d: assets){
			Boolean updateAsset = false;
			if ( caMap.containsKey(d.id) && caMap.get(d.id).Case__r.Type == 'Repossession'){
				if(d.Repossession__c != true){
					d.Repossession__c = true;
					updateAsset = true;
				}
			}
			if (caMap.containsKey(d.id) && caMap.get(d.id).Case__r.Type == 'Legal Action'){
				if(d.Legal_Flag__c != true){
					d.Legal_Flag__c = true;
					updateAsset = true;
				}
			}
			if(updateAsset){
				UpdateList.add(d);
			}
		}
		if(!UpdateList.isEmpty()){
			update UpdateList;
		}
	}

	if( trigger.isBefore && Trigger.isDelete ){
		set<id> assetDelete = new set<id>();

		for (CaseAssets__c CaseAsset : System.Trigger.old) {
			if(CaseAsset.Case_Closed__c==TRUE){
				CaseAsset.addError('Cannot Add, Edit, or Delete Case Assets on a Closed Case');
			}
			assetDelete.add(CaseAsset.Asset__c);
		}

		GC_CVA_RelatedRecordShareHandler.deleteRelatedRecordShares(System.Trigger.old);

		list<Asset__c> assets = [SELECT Id, Repossession__c,Legal_Flag__c FROM Asset__c WHERE Id IN :assetDelete AND ( Legal_Flag__c = true OR Repossession__c = true ) ];

		for( Asset__c a: assets ){
			a.Legal_Flag__c = false ;
			a.Repossession__c = false ;
		}

		update assets;
	}
}