global class RecordTypeCache {
    private static final Map<String, Map<String, RecordType>> recordTypesByObjectAndName =
        new Map<String, Map<String, RecordType>>();
        //added user story 96006
    private static Map<String, Map<String, Id>> cache =
        new Map<String, Map<String, Id>>();

    // public static Id getId(String objectName, String developerName) {

    //     if (!cache.containsKey(objectName)) {
    //         cache.put(objectName, new Map<String, Id>());

    //         Schema.SObjectType objType = Schema.getGlobalDescribe().get(objectName);
    //         if (objType == null) return null;

    //         Map<String, Schema.RecordTypeInfo> rtInfos =
    //             objType.getDescribe().getRecordTypeInfosByDeveloperName();

    //         for (String devName : rtInfos.keySet()) {
    //             cache.get(objectName).put(
    //                 devName,
    //                 rtInfos.get(devName).getRecordTypeId()
    //             );
    //         }
    //     }

    //     return cache.get(objectName).get(developerName);
    // }
  
    public static ID getId(
        String objectName,
        String typeDeveloperName
    ) {
        RecordType type = get(objectName, typeDeveloperName);
        if (type == null) {
            return null;
        }

        return type.ID;
    }

    public static RecordType get(
        String objectName,
        String typeDeveloperName
    ) {
        if (!recordTypesByObjectAndName.containsKey(objectName)) {
            return queryAndAdd(objectName, typeDeveloperName);
        }

        Map<String, RecordType> objectRecordTypes = recordTypesByObjectAndName.get(objectName);
        if (!objectRecordTypes.containsKey(typeDeveloperName)) {
            return queryAndAdd(objectName, typeDeveloperName);
        }

        return objectRecordTypes.get(typeDeveloperName);
    }

    private static RecordType queryAndAdd(
        final String objectName,
        final String typeDeveloperName
    ) {
        List<RecordType> possibleMatch = [
            SELECT
                r.ID,
                r.BusinessProcessId,
                r.SObjectType,
                r.NamespacePrefix,
                r.DeveloperName,
                toLabel(r.Name),
                r.IsActive,
                r.Description
            FROM RecordType r
            WHERE SObjectType = :objectName
            AND DeveloperName = :typeDeveloperName
            LIMIT 1
        ];

        if (possibleMatch.isEmpty()) {
            return null;
        }

        RecordType match = possibleMatch[0];
        if (!recordTypesByObjectAndName.containsKey(objectName)) {
            recordTypesByObjectAndName.put(objectName, new Map<String, RecordType>());
        }

        Map<String, RecordType> objectRecordTypes = recordTypesByObjectAndName.get(objectName);
        objectRecordTypes.put(typeDeveloperName, match);

        return match;
    }
}