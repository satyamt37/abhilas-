/*****************************
Author: Twinkle Ambade (Perficient)
Date : 06/07/2022
Description : Schedular Class for CVA_AftermarketOpportunityExpirationBatch
*******************************/


global class CVA_AftermarketOppExpScheduler implements System.Schedulable{
	global void execute(System.SchedulableContext SC){
		//Create the object of the batch class
		CVA_AftermarketOppExpBatch conBatch = new CVA_AftermarketOppExpBatch();
		//Execute Batch Job..
		Database.executeBatch(conBatch, conBatch.maxBatchSize);
	}
}