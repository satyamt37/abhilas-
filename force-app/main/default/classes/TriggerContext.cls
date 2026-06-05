public class TriggerContext {
    public Boolean isExecuting              { get; private set; }
    
    public Boolean isInsert                 { get; private set; }
    public Boolean isUpdate                 { get; private set; }
    public Boolean isDelete                 { get; private set; }
    public Boolean isUndelete               { get; private set; }

    public Boolean isBefore                 { get; private set; }
    public Boolean isAfter                  { get; private set; }

    public List<SObject> oldList            { get; private set; }
    public Map<ID, SObject> oldMap          { get; private set; }

    public List<SObject> newList            { get; private set; }
    public Map<ID, SObject> newMap          { get; private set; }

    public TriggerOperation operationType   { get; private set; }
    public Integer size                     { get; private set; }

    public TriggerContext(
        Boolean isExecuting,
        
        Boolean isInsert,
        Boolean isUpdate,
        Boolean isDelete,
        Boolean isUndelete,
        
        Boolean isBefore,
        Boolean isAfter,

        List<SObject> oldList,
        Map<ID, SObject> oldMap,

        List<SObject> newList,
        Map<ID, SObject> newMap,

        TriggerOperation operationType,
        Integer size
    ) {
        this.isExecuting = isExecuting;
                
        this.isInsert = isInsert;
        this.isUpdate = isUpdate;
        this.isDelete = isDelete;
        this.isUndelete = isUndelete;
                
        this.isBefore = isBefore;
        this.isAfter = isAfter;

        this.oldList = oldList;
        this.oldMap = oldMap;

        this.newList = newList;
        this.newMap = newMap;

        this.operationType = operationType;
        this.size = size;
    }

    public static TriggerContext fromTrigger() {
        return new TriggerContext(
            Trigger.isExecuting,
            
            Trigger.isInsert,
            Trigger.isUpdate,
            Trigger.isDelete,
            Trigger.isUndelete,

            Trigger.isBefore,
            Trigger.isAfter,

            Trigger.old,
            Trigger.oldMap,

            Trigger.new,
            Trigger.newMap,

            Trigger.operationType,
            Trigger.size
        );
    }
}