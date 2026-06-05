/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_LMP_AutoSweepDecCreditsScheduler.cls
- @date : 18 NOV 2025
-
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 18 NOV 2025     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/

public with sharing class GC_LMP_AutoSweepDecCreditsScheduler implements Schedulable {
    private String cycleName;
    
    // Constructor to accept cycle name
    public GC_LMP_AutoSweepDecCreditsScheduler(String cycleName) {
        this.cycleName = cycleName;
    }
    
    public void execute(SchedulableContext SC) {
        GC_LMP_AutoSweepDecCreditsBalBatch b = new GC_LMP_AutoSweepDecCreditsBalBatch(cycleName);
        Database.executeBatch(b, 100);
    }
}