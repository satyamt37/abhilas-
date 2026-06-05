public with sharing class GC_getBaseUrl {
    @InvocableMethod(label='Get Base URL' description='Returns the Salesforce instance URL')
    public static List<String> getInstanceURL() {
        String baseurl = URL.getOrgDomainURL().toExternalForm();
        return new List<String>{ baseurl };
    }
}