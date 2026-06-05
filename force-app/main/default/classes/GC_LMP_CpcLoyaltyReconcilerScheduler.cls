/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_LMP_CpcLoyaltyReconcilerScheduler.cls
- @date : 31 DEC 2025
-
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 32 DEC 2025     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
public with sharing class GC_LMP_CpcLoyaltyReconcilerScheduler implements Schedulable{
   		private String startParam;
    	private String endParam;
        
        public GC_LMP_CpcLoyaltyReconcilerScheduler(String startParam, String endParam) {
        this.startParam = startParam;
        this.endParam = endParam;
    }
        
    
	public void execute(SchedulableContext SC) {
        
        GC_LMP_CpcLoyaltyReconcilerBatch b = new GC_LMP_CpcLoyaltyReconcilerBatch(startParam, endParam);
        Database.executeBatch(b, 100);
    }
}