public class Logger {
    private final Type type;
    private String groupName = null;

    public Logger(Type type) {
        this.type = type;
    }

    public void groupStart(String groupName) {
        this.groupName = groupName;
    }

    public void groupEnd() {
        this.groupName = null;
    }

    public void debug() {
        debug('');
    }

    public void debug(Object message) {
        log(LoggingLevel.DEBUG, message);
    }

    public void info() {
        info('');
    }

    public void info(Object message) {
        log(LoggingLevel.INFO, message);
    }

    public void error() {
        error('');
    }

    public void error(Object message) {
        log(LoggingLevel.ERROR, message);
    }

    private void log(LoggingLevel level, Object message) {
        String groupPreamble = (
            this.groupName == null
                ? ''
                : '::::: ' + this.groupName + ' :::::' + '|'
        );

        System.debug(
            level,
            String.format(
                '{0}|{1}{2}',
                new List<String> {
                    this.type.toString(),
                    groupPreamble,
                    String.valueOf(message)
                }
            )
        );
    }
}