@isTest
private class LoggerTest {
    @isTest
    static void testLogging() {
        Test.startTest();
        Logger log = new Logger(LoggerTest.class);
        log.groupStart('TestGroup');
        log.debug('Debug message');
        log.debug();
        log.info('Info message');
        log.info();
        log.error('Error message');
        log.error();
        log.groupEnd();
        Test.stopTest();
        //We cannot assert System.debug output, but we can ensure no exceptions were thrown
    }
}