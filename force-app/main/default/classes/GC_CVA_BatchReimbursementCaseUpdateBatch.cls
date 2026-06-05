global with sharing class GC_CVA_BatchReimbursementCaseUpdateBatch implements Database.Batchable<sObject>, Database.Stateful{
    public List<Case> passedInCases;
	public List<Case> casesToUpdate;
	public List<Case> casesToReprocess;
	
	public GC_CVA_BatchReimbursementCaseUpdateBatch(List<Case> cases) {
		this.passedInCases = cases;
		this.casesToUpdate = new List<Case>();
		this.casesToReprocess = new List<Case>();
    }

	global Iterable<SObject> start(Database.BatchableContext bc){
		return this.passedInCases;
	}

	global void execute(Database.BatchableContext BC, List<SObject> cases) {
		for(Case c : (List<Case>) cases){
			if(this.casesToUpdate.size()<this.getMaxBatchIterationSize()){
				this.casesToUpdate.add(c);
			} else {
				this.casesToReprocess.add(c);
			}
		}
	}

	global void finish(Database.BatchableContext BC){
		if(!this.casesToUpdate.isEmpty()){
			GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave();
			ssv.doUpdate(this.casesToUpdate);
		}
		if(!this.casesToReprocess.isEmpty()){
			GC_CVA_BatchReimbursementCaseUpdateBatch myBatch = new GC_CVA_BatchReimbursementCaseUpdateBatch(this.casesToReprocess);
			if(!Test.isRunningTest()){
				Database.executeBatch(myBatch, myBatch.getMaxBatchIterationSize());
			} else {
				GC_CVA_BatchReimbursementControllerTest.testCasesToUpdate = this.casesToReprocess;
			}
		}
	}

	public Integer getMaxBatchIterationSize(){
		Integer maxBatchSize = 1;
		String maxBatchSizeString = GC_CVA_Utilities.getSetting('MaxBatchSize', null, 'GC_CVA_BatchReimbursementCaseUpdateBatch');
		if(Test.isRunningTest() && GC_CVA_BatchReimbursementControllerTest.forceError==true){
			maxBatchSizeString = 'hello';
		}
		if(String.isNotBlank(maxBatchSizeString)){
			try{
				maxBatchSize = Integer.valueOf(maxBatchSizeString);
			} catch(Exception e){
				maxBatchSize = maxBatchSize;
			}
		}
		return maxBatchSize;
	}
}