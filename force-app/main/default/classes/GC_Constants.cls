public class GC_Constants {
    //Account RecordType
    public static final Id CAT_CREDIT_ACCONT_RECORDTYPEID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type').getRecordTypeId();
    public static final Id VIRTUAL_ACCOUNT_RECORDTYPEID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Virtual_Account_Type').getRecordTypeId();
    
    // String Literals
    public static final String CPC_LINKED = 'CPC linked';   
    public static final String CPC_NOT_LINKED = 'CPC not linked';
    public static final String CERTIFICATE_SENT = 'Certificate Sent';
    public static final String CERTIFICATE_SEND = 'Certificate Send';
    public static final String CERTIFICATE_RESEND = 'Certificate Resend';
    public static final String CERTIFICATE_RESENT = 'Certificate Resent';
    public static final String CAT_CREDIT_SENT = 'Cat Credit Sent';
    public static final String CAT_CREDIT_CUST_RESENT = 'Cat Credit Cust Resent';
    public static final String CAT_CREDIT_CUST_SVC_RESENT = 'Cat Credit Cust Svc Resent';
    public static final String CONTACT_TYPE = 'Other';
    public static final String CONTACT_ROLE = 'Rewards';
}