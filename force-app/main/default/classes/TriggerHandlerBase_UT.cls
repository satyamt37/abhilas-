@IsTest
public class TriggerHandlerBase_UT {
    @IsTest
    public static void run_shouldRunReturnsFalse_doesNotRun() {
        FakeTriggerHandler handler = new FakeTriggerHandler();
        handler.testShouldRun = false;

        handler.run(createFakeContext(TriggerOperation.AFTER_UPDATE));

        System.assertEquals(
            null,
            handler.registeredOperation
        );
        System.assertEquals(
            null,
            handler.executedOperation
        );
    }

    @IsTest
    public static void run_shouldRunReturnsTrue_registersWithTriggerHandlerManager() {
        FakeTriggerHandler handler = new FakeTriggerHandler();

        TriggerOperation operation = TriggerOperation.AFTER_UPDATE;
        handler.run(createFakeContext(operation));

        System.assertEquals(
            operation,
            handler.registeredOperation
        );
    }
    
    @IsTest
    public static void run_alreadyRunning_catchesExceptionAndExits() {
        FakeTriggerHandler handler = new FakeTriggerHandler();
        
        // Act as if the trigger handler is already running
        TriggerHandlerManager.start(FakeTriggerHandler.class, TriggerOperation.BEFORE_INSERT);
        
        // This should run without throwing any exceptions
        TriggerContext fakeContext = createFakeContext(TriggerOperation.AFTER_INSERT);
        System.assertEquals(true, handler.shouldRun(fakeContext));
        handler.run(fakeContext);
        
        // BUT, no operations should have been executed
        System.assertEquals(null, handler.executedOperation);
    }

    @IsTest
    public static void run_finishesRunning_unregistersWithTriggerHandlerManager() {
        FakeTriggerHandler handler = new FakeTriggerHandler();
        handler.run(createFakeContext(TriggerOperation.AFTER_UPDATE));

        System.assertEquals(
            true,
            handler.didUnregister
        );
    }

    @IsTest
    public static void run_callsCorrectMethodForOperationType() {
        for (TriggerOperation operation : TriggerOperation.values()) {
            System.assertEquals(
                true,
                calledCorrectMethodForOperation(operation)
            );
        }
    }

    @IsTest
    public static void shouldRun_notOverridden_returnsTrue() {
        DefaultTriggerHandlerImpl handler = new DefaultTriggerHandlerImpl();
        System.assertEquals(
            true,
            handler.shouldRun(createFakeContext(TriggerOperation.BEFORE_INSERT))
        );
    }

    @IsTest
    public static void isTriggerEnabled_noSetting_returnsTrue() {
        DefaultTriggerHandlerImpl handler = new DefaultTriggerHandlerImpl();
        System.assertEquals(true, handler.isTriggerEnabled('NonExistentSetting'));
    }

    @IsTest
    public static void isTriggerEnabled_settingUnchecked_returnsTrue() {
        Enable_Triggers__c setting = new Enable_Triggers__c(
            Name = 'MyTriggerSetting',
            Disable__c = false
        );
        insert setting;

        Enable_Triggers__c settingExists = Enable_Triggers__c.getValues(setting.Name);
        System.assert(settingExists != null);

        DefaultTriggerHandlerImpl handler = new DefaultTriggerHandlerImpl();
        System.assertEquals(true, handler.isTriggerEnabled(setting.Name));
    }

    @IsTest
    public static void isTriggerEnabled_settingChecked_returnsFalse() {
        Enable_Triggers__c setting = new Enable_Triggers__c(
            Name = 'MyTriggerSetting',
            Disable__c = true
        );
        insert setting;

        Enable_Triggers__c settingExists = Enable_Triggers__c.getValues(setting.Name);
        System.assert(settingExists != null);

        DefaultTriggerHandlerImpl handler = new DefaultTriggerHandlerImpl();
        System.assertEquals(false, handler.isTriggerEnabled(setting.Name));
    }

    private static Boolean calledCorrectMethodForOperation(TriggerOperation operation) {
        FakeTriggerHandler handler = new FakeTriggerHandler();
        handler.run(createFakeContext(operation));

        return (operation == handler.executedOperation);
    }

    private static TriggerContext createFakeContext(TriggerOperation operation) {
        TriggerContext context = new TriggerContext(
            false,
            (
                operation == TriggerOperation.BEFORE_INSERT ||
                operation == TriggerOperation.AFTER_INSERT
            ),
            (
                operation == TriggerOperation.BEFORE_UPDATE ||
                operation == TriggerOperation.AFTER_UPDATE
            ),
            (
                operation == TriggerOperation.BEFORE_DELETE ||
                operation == TriggerOperation.AFTER_DELETE
            ),
            (operation == TriggerOperation.AFTER_UNDELETE),
            (
                operation == TriggerOperation.BEFORE_INSERT ||
                operation == TriggerOperation.BEFORE_UPDATE ||
                operation == TriggerOperation.BEFORE_DELETE
            ),
            (
                operation == TriggerOperation.AFTER_INSERT ||
                operation == TriggerOperation.AFTER_UPDATE ||
                operation == TriggerOperation.AFTER_DELETE ||
                operation == TriggerOperation.AFTER_UNDELETE
            ),
            new List<SObject>(),
            new Map<ID, SObject>(),
            new List<SObject>(),
            new Map<ID, SObject>(),
            operation,
            0
        );

        return context;
    }

    public class DefaultTriggerHandlerImpl extends TriggerHandlerBase {
        public DefaultTriggerHandlerImpl() {
            super(DefaultTriggerHandlerImpl.class);
        }
    }

    public class FakeTriggerHandler extends TriggerHandlerBase {
        public Boolean testShouldRun = true;

        public TriggerOperation executedOperation { get; private set; }
        
        public TriggerOperation registeredOperation { get; private set; }
        public Boolean didUnregister { get; private set; }
        
        public FakeTriggerHandler() {
            super(FakeTriggerHandler.class);
            
            this.testShouldRun = true;
            this.didUnregister = false;
        }

        public override void run(TriggerContext context) {
            super.run(context);
            this.didUnregister = (
                this.registeredOperation != null &&
                !TriggerHandlerManager.isRunning(FakeTriggerHandler.class)
            );
        }

        public override Boolean shouldRun(TriggerContext context) {
            return this.testShouldRun;
        }

        public override void beforeInsert(TriggerContext context) {
            setRegisteredOperation();
            this.executedOperation = TriggerOperation.BEFORE_INSERT;
        }

        public override void afterInsert(TriggerContext context) {
            setRegisteredOperation();
            this.executedOperation = TriggerOperation.AFTER_INSERT;
        }

        public override void beforeUpdate(TriggerContext context) {
            setRegisteredOperation();
            this.executedOperation = TriggerOperation.BEFORE_UPDATE;
        }

        public override void afterUpdate(TriggerContext context) {
            setRegisteredOperation();
            this.executedOperation = TriggerOperation.AFTER_UPDATE;
        }

        public override void beforeDelete(TriggerContext context) {
            setRegisteredOperation();
            this.executedOperation = TriggerOperation.BEFORE_DELETE;
        }

        public override void afterDelete(TriggerContext context) {
            setRegisteredOperation();
            this.executedOperation = TriggerOperation.AFTER_DELETE;
        }

        public override void afterUndelete(TriggerContext context) {
            setRegisteredOperation();
            this.executedOperation = TriggerOperation.AFTER_UNDELETE;
        }

        private void setRegisteredOperation() {
            this.registeredOperation =
                TriggerHandlerManager.getOperationType(FakeTriggerHandler.class);
        }
    }
}