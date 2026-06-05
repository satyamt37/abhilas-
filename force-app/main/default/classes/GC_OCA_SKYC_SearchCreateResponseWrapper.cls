/*
***********************************************************************
Apex Class Name    : GC_OCA_SKYC_SearchCreateResponseWrapper
Created Date       : Sep 22, 2025
@description       : Task - 81491
@author            : Niraj Baghele
Modification Log:
Ver   Date         Author                               Modification
1.0   09-22-2-25   Niraj Baghele                        Initial Version
***********************************************************************
*/
public with sharing class GC_OCA_SKYC_SearchCreateResponseWrapper {
    public String transactionId;
    public String matchRank;
    public String applicationId;
    public String treeURL;
    public String isSuccess;
    public cls_status status;

    public class cls_status{
        public String statusCode;
        public String message;
        public String severity;
    }

    public static GC_OCA_SKYC_SearchCreateResponseWrapper parse(String json) {
        return (GC_OCA_SKYC_SearchCreateResponseWrapper) System.JSON.deserialize(json, GC_OCA_SKYC_SearchCreateResponseWrapper.class);
    }
}