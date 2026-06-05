public class TriggerHandlerManager {
    public class ParallelExecutionException extends Exception {}

    private static Logger logger = new Logger(TriggerHandlerManager.class);
    
    @TestVisible
    private static Map<System.Type, System.TriggerOperation> running =
        new Map<System.Type, System.TriggerOperation>();

    public static void start(System.Type type, System.TriggerOperation operation) {
        if (isRunning(type)) {
            throwParallelExecutionException(type, operation);
        }

        logger.info(String.format(
            'The trigger handler "{0}" is now running in "{1}" mode.',
            new List<String> {
                type.toString(),
                operation.name()
            }
        ));

        running.put(type, operation);
    }

    public static void stop(System.Type type) {
        if (!isRunning(type)) {
            return;
        }

        running.remove(type);

        logger.info(String.format(
            'The trigger handler "{0}" is no longer running.',
            new List<String> { type.toString() }
        ));
    }

    public static Boolean isRunning(System.Type type) {
        return running.containsKey(type);
    }

    public static System.TriggerOperation getOperationType(System.Type type) {
        return running.get(type);
    }

    private static void throwParallelExecutionException(
        System.Type type,
        System.TriggerOperation operation
    ) {
        String message = String.format(
            'The trigger handler "{0}" is attempting to execute in parallel with itself! ' +
            'Running operation: "{1}"; ' +
            'Attempted operation: "{2}"',
            new List<String> {
                type.toString(),
                getOperationType(type).name(),
                operation.name()
            }
        );

        throw new ParallelExecutionException(message);
    }
}