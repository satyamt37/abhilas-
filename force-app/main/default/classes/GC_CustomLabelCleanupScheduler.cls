global with sharing class GC_CustomLabelCleanupScheduler implements Schedulable {
    private String passedInContext;
    private String passedInMetaName;
    global GC_CustomLabelCleanupScheduler(){}
    global GC_CustomLabelCleanupScheduler(String passedInContext){
        this();
        this.passedInContext = passedInContext;
    }
    global GC_CustomLabelCleanupScheduler(String passedInContext, String passedInMetaName){
        this(passedInContext);
        this.passedInMetaName = passedInMetaName;
    }
    global void execute(SchedulableContext sc) {
        GC_CustomLabelCleanupSetting__mdt setting = GC_CustomLabelCleanupSetting__mdt.getInstance('BatchSize');
        GC_CustomLabelCleanupBatch obj = new GC_CustomLabelCleanupBatch(this.passedInContext, this.passedInMetaName);
        Database.executeBatch(obj, Integer.valueOf(setting.Value__c));
    }
}