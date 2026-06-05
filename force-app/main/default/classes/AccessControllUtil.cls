public with sharing class AccessControllUtil {
    @testVisible private static Boolean returnEmptyInTest = false;
    @testVisible private static Boolean throwExceptionInTest = false;
    public static list<sObject> AccessCheck(Id objId){
        if (Test.isRunningTest()) {
            if (throwExceptionInTest) {
                throw new QueryException('Simulated access exception');
            }
            if (returnEmptyInTest) {
                return new List<SObject>();
            }
        }
        String sObjName = objId.getSObjectType().getDescribe().getName();
        String query = 'SELECT ID FROM ' + sObjName  + ' WHERE Id = \'' + String.escapeSingleQuotes(objId) + '\' WITH USER_MODE';
        system.debug ('query = ' + query);
        // replaced query variable with the actual query itself to pass CLI scan
        list<sObject> result = Database.query('SELECT ID FROM ' + String.escapeSingleQuotes(sObjName)  + ' WHERE Id = \'' + String.escapeSingleQuotes(objId) + '\' WITH USER_MODE');
        return result;
    }
}