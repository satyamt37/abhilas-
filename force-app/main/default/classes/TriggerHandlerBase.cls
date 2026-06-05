public abstract class TriggerHandlerBase {
    protected final Logger logger;
    private final System.Type type;

    public TriggerHandlerBase(System.Type type) {
        this.type = type;
        this.logger = new Logger(type);
    }

    public void run() {
        run(TriggerContext.fromTrigger());
    }

    public virtual void run(TriggerContext context) {
        printContextInfo(context);

        if (!shouldRun(context)) {
            logger.info(
                '"' + type.toString() + '" ' +
                'has determined that it should not execute. Exiting ...'
            );

            return;
        }

        try {
        	TriggerHandlerManager.start(this.type, context.operationType);
        } catch (Exception e) {
            logger.info(
                'Concurrent execution detected for trigger ' +
                type.toString() +
                '; exiting ...');
            return;
        }

        try {
            switch on context.operationType {
                when BEFORE_INSERT {
                    this.beforeInsert(context);
                }
                when AFTER_INSERT {
                    this.afterInsert(context);
                }
                when BEFORE_UPDATE {
                    this.beforeUpdate(context);
                }
                when AFTER_UPDATE {
                    this.afterUpdate(context);
                }
                when BEFORE_DELETE {
                    this.beforeDelete(context);
                }
                when AFTER_DELETE {
                    this.afterDelete(context);
                }
                when AFTER_UNDELETE {
                    this.afterUndelete(context);
                }
            }

            logger.info(String.format(
                'Trigger handler "{0}" executed successfully.',
                new List<String> { this.type.toString() }
            ));
        } finally {
            TriggerHandlerManager.stop(this.type);
        }
    }

    private void printContextInfo(TriggerContext context) {
        logger.debug('==========');
        logger.debug('Trigger handler: ' + this.type.toString());
        logger.debug('Executed by trigger? ' + (
            context.isExecuting
            	? 'YES'
            	: 'NO'
        ));
        logger.debug('# records: ' + (
            context.size == null
            	? '0'
            	: String.valueOf(context.size)
        ));
        logger.debug('Operation: ' + context.operationType.name());
        logger.debug('==========');
    }

    @TestVisible
    protected Boolean isTriggerEnabled(String triggerName) {
        Enable_Triggers__c setting = Enable_Triggers__c.getValues(triggerName);
        Boolean disabledByConfig = (
            setting != null &&
            setting.Disable__c == true
        );

        logger.debug(
            'Is trigger "' + triggerName + '" enabled? ' +
            (disabledByConfig ? 'NO' : 'YES')
        );

        return !disabledByConfig;
    }

    @TestVisible
    protected virtual Boolean shouldRun(TriggerContext context)  { return true; }

    public virtual void beforeInsert(TriggerContext context)  {}
    public virtual void afterInsert(TriggerContext context)   {}

    public virtual void beforeUpdate(TriggerContext context)  {}
    public virtual void afterUpdate(TriggerContext context)   {}
    
    public virtual void beforeDelete(TriggerContext context)  {}
    public virtual void afterDelete(TriggerContext context)   {}

    public virtual void afterUndelete(TriggerContext context) {}
}