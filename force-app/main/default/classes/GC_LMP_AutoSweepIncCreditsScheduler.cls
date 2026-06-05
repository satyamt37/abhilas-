/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_LMP_AutoSweepIncCreditsScheduler.cls
- @date : 18 NOV 2025
-
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 18 NOV 2025     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/

public with sharing class GC_LMP_AutoSweepIncCreditsScheduler implements Schedulable {
    private String cycleName;
    
    // Constructor to accept cycle name
    public GC_LMP_AutoSweepIncCreditsScheduler(String cycleName) {
        this.cycleName = cycleName;
    }
    
    public void execute(SchedulableContext SC) {
        GC_LMP_AutoSweepIncCreditsBalBatch b = new GC_LMP_AutoSweepIncCreditsBalBatch(cycleName);
        Database.executeBatch(b, 100);
    }
}