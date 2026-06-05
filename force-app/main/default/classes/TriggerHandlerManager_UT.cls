@IsTest
public class TriggerHandlerManager_UT {
    public class MySampleTriggerHandler {}

    @IsTest
    public static void isRunning_handlerRunning_returnsTrue() {
        TriggerHandlerManager.running.put(
            MySampleTriggerHandler.class,
            TriggerOperation.BEFORE_UPDATE
        );

        System.assertEquals(
            true,
            TriggerHandlerManager.isRunning(MySampleTriggerHandler.class)
        );
    }

    @IsTest
    public static void isRunning_handlerNotRunning_returnsFalse() {
        // Since we haven't added it to the map of running handlers,
        // MySampleTriggerHandler should not be registered as "running"
        System.assertEquals(
            false,
            TriggerHandlerManager.isRunning(MySampleTriggerHandler.class)
        );
    }

    @IsTest
    public static void getOperationType_handlerRunning_returnsCorrectOperationType() {
        TriggerOperation expected = TriggerOperation.BEFORE_UPDATE;
        TriggerHandlerManager.running.put(
            MySampleTriggerHandler.class,
            expected
        );

        System.assertEquals(
            expected,
            TriggerHandlerManager.getOperationType(MySampleTriggerHandler.class)
        );
    }

    @IsTest
    public static void getOperationType_handlerNotRunning_returnsNull() {
        // Since we haven't added it to the map of running handlers,
        // MySampleTriggerHandler should not have an operation registered
        System.assertEquals(
            null,
            TriggerHandlerManager.getOperationType(MySampleTriggerHandler.class)
        );
    }

    @IsTest
    public static void start_handlerNotRunning_registeredAsRunning() {
        TriggerHandlerManager.start(
            MySampleTriggerHandler.class,
            TriggerOperation.BEFORE_UPDATE
        );

        System.assertEquals(
            true,
            TriggerHandlerManager.isRunning(MySampleTriggerHandler.class)
        );
    }

    @IsTest
    public static void start_handlerAlreadyRunning_throwsException() {
        TriggerHandlerManager.start(
            MySampleTriggerHandler.class,
            TriggerOperation.BEFORE_UPDATE
        );

        try {
            TriggerHandlerManager.start(
                MySampleTriggerHandler.class,
                TriggerOperation.AFTER_UNDELETE
            );

            System.assert(
                false,
                'Starting the same trigger handler twice should ' +
                'throw an exception, but did not'
            );
        } catch (Exception e) {
            // We expect an exception here, so
            // the test implicitly passes if
            // we make it this far.
        }
    }

    @IsTest
    public static void stop_handlerRunning_unregistersAsRunning() {
        TriggerHandlerManager.start(
            MySampleTriggerHandler.class,
            TriggerOperation.AFTER_INSERT
        );

        // The handler should be running now
        System.assertEquals(
            true,
            TriggerHandlerManager.isRunning(MySampleTriggerHandler.class)
        );

        TriggerHandlerManager.stop(MySampleTriggerHandler.class);

        // The handler should no longer be running after we stop it
        System.assertEquals(
            false,
            TriggerHandlerManager.isRunning(MySampleTriggerHandler.class)
        );
    }

    @IsTest
    public static void stop_handlerNotRunning_doesNothing() {
        // Since we haven't started MySampleTriggerHandler,
        // it's not running according to TriggerHandlerManager
        TriggerHandlerManager.stop(MySampleTriggerHandler.class);

        // As long as we don't get any errors or exceptions,
        // this test passes
    }
}