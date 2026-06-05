/**
* @File Name : GC_LMP_AutoSweepScheduler.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : September 19, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 19, 2025 |   | Initial Version
**/

public with sharing class GC_LMP_AutoSweepScheduler implements Schedulable {
    private String cycleName;
    
	public GC_LMP_AutoSweepScheduler() {
        this.cycleName = ''; // or null, or pull from metadata
    }
    // Constructor to accept cycle name
    public GC_LMP_AutoSweepScheduler(String cycleName) {
        this.cycleName = cycleName;
    }
    
    public void execute(SchedulableContext SC) {
        GC_LMP_AutoSweepBatch b = new GC_LMP_AutoSweepBatch(cycleName);
        Database.executeBatch(b, 100);
    }
}