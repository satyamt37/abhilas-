public without sharing class RequestCancellationHandler {
    public RequestCancellationHandler(string contractId, String reason, String notes) {
        createRequestToCancel (contractId, reason, notes);
    }

    public static String createRequestToCancel(string contractId, String reason, String notes){
        try {
            // get queue info
            User curUser = [SELECT Id, Country, Portal_Country__c FROM User WHERE Id = :UserInfo.getUserId()];
            String country = (curUser.Portal_Country__c!=null) ? curUser.Portal_Country__c : curUser.Country;
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
            String ownerName = settings.GC_CVA_Fulfillment_Queue__c;
            String queueId = GC_CVA_Utilities.findCaseQueue(ownerName.replace('-', '_'));

            List<Contract_c__c> contractList = [SELECT Id , Dealer_Name__c from Contract_c__c  WHERE Id = : contractId LIMIT 1];
            List<Asset__c> AssetList = [SELECT Id , CVA_Serial_Number__c FROM Asset__c WHERE  Contract_Number__c = : contractId LIMIT 1 ];
            Id portfolioManagementRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.PORTFOLIO_MANAGEMENT).getRecordTypeId();
            
            createRefundCase(contractId, portfolioManagementRecordTypeId, queueId, System.Label.GC_CVA_RefundRequest, TRUE, System.Label.GC_CVA_Online_Origin, 
            System.Label.GC_CVA_Terminations, System.Label.GC_CVA_CFASRefund, AssetList[0].CVA_Serial_Number__c,contractList[0].Dealer_Name__c, AssetList[0].Id, 'Check');
            
            createCancellationCase(contractId, portfolioManagementRecordTypeId, queueId, System.Label.GC_CVA_Customer_SupportAgreementCancellation, FALSE, 
            System.Label.GC_CVA_Online_Origin, '', System.Label.GC_CVA_Cancellation, AssetList[0].CVA_Serial_Number__c,contractList[0].Dealer_Name__c, AssetList[0].Id, '');
            return 'success';
        } catch (Exception e) {
            System.debug('get message '+e.getMessage());
            System.debug('get LineNumber '+e.getLineNumber());
            return e.getMessage();
        }
    }

    @future
    public static void createCancellationCase(Id contractId, String recTypeId, String ownerId, String type, Boolean sendDateTime, String origin,
    String SubType, String description, String subject, String accName, String assetId, String subType1){
        String createCancellationCase = createCases(contractId, recTypeId, ownerId, type, sendDateTime, origin, subType, description, subject, accName, assetId, subType1);
        System.debug('createCancellationCase '+createCancellationCase);
    }

    @future
    public static void createRefundCase(Id contractId, String recTypeId, String ownerId, String type, Boolean sendDateTime, String origin,
    String SubType, String description, String subject, String accName, String assetId, String subType1){
        String createRefundCase = createCases(contractId, recTypeId, ownerId, type, sendDateTime, origin, subType, description, subject, accName, assetId, subType1);
        System.debug('createRefundCase '+createRefundCase);
    }

    public static String createCases(Id contractId, String recTypeId, String ownerId, String type, Boolean sendDateTime, String origin,
String SubType, String description, String subject, String accName, String assetId, String subType1) {
    Case refundCase = new Case ();
    try{
        refundCase.recordTypeId =  recTypeId;
        refundCase.OwnerId = ownerId;
        refundCase.Type = type;
        refundCase.Customer_Request_Open_Date__c = sendDateTime == TRUE ? System.today() : null;
        refundCase.Origin = origin;
        refundCase.Sub_Type__c =SubType;
        refundCase.Sub_Type_1__c = subType1 != '' ? subType1 : '';
        refundCase.Description = description;
        refundCase.Subject = subject;
        refundCase.Dealer_Name__c = accName;

        insert refundCase;

        if(refundCase.Id != null) {
            CaseAssets__c objCaseAssets = new CaseAssets__c();
            objCaseAssets.Case__c = refundCase.Id;
            objCaseAssets.Asset__c = assetId;
            insert objCaseAssets;

            CaseContract__c objCaseContract = new CaseContract__c();
            objCaseContract.Case__c = refundCase.Id;
            objCaseContract.Contract__c = contractId;
            insert objCaseContract;
        }

        
    } catch(Exception e) {
        System.debug('get message '+e.getMessage());
        System.debug('get LineNumber '+e.getLineNumber());
    }
    return refundCase.Id;
}
}