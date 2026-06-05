/**
* @description: REST Resource for AccountHierarchy.
* @author: Shanker Deva (CAT)
* @date: Feb 2026
*/

public with sharing class GC_CA_CCA_AccountHierarchyHandler {

    /**
     * Handles the request to fetch Account Hierarchy.
     */
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req, GC_MCF_API_Utility.UserContext context) {
        
        String accountId = context.accountId;
        User currentUser = context.currentUser;

        // Access check
        if (!GC_MCF_API_Utility.hasRecordAccess(currentUser != null ? currentUser.Id : null, accountId)) {
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_403,
                GC_MCF_API_Constants.ERROR_SUB_CODE_403_001,
                GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS
            );
        } 
        else{
            GC_CA_CCA_AccountManagementApiModels.GetAccountHierarchyResponse accHierarchy =
                new GC_CA_CCA_AccountManagementApiModels.GetAccountHierarchyResponse();

            List<Lex_AccountHierarcyTreeController.AccountHierarcyWrapper> lexTree = Lex_AccountHierarcyTreeController.getHierarcy(accountId);
			System.debug('lexTree '+lexTree);
            accHierarchy.relatedAccounts = new List<GC_CA_CCA_AccountManagementApiModels.AccountDetails>();
            mapLexHierarchyToAccountDetails(lexTree, accHierarchy.relatedAccounts);

            //determine the parent account
            String parentId = Lex_AccountHierarcyTreeController.FindParent(accountId);
            List<GC_CA_CCA_AccountManagementApiModels.AccountDetails> tempAccs = new List<GC_CA_CCA_AccountManagementApiModels.AccountDetails>();
            for (GC_CA_CCA_AccountManagementApiModels.AccountDetails acc : accHierarchy.relatedAccounts) {
                if (acc.accountId == parentId) {
                    accHierarchy.account = acc;
                }else {
                    tempAccs.add(acc);
                }
            }
            accHierarchy.relatedAccounts = tempAccs;
            GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(accHierarchy, true);
            System.enqueueJob(
                    new GC_CA_CatCentralIntegrationLogsQueueable(
                        'AccountHierarchyHandler','GC_CA_CCA_AccountHierarchyHandler',req.httpMethod,req.requestURI,accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(apiResponse),null,true,null
                    ));
            return new GC_MCF_API_Utility.ApiResponse(accHierarchy, true);
            // return new GC_MCF_API_Utility.ApiResponse(JSON.serialize(accHierarchy, true));
        }
    }


    private static void mapLexHierarchyToAccountDetails(
        List<Lex_AccountHierarcyTreeController.AccountHierarcyWrapper> nodes,
        List<GC_CA_CCA_AccountManagementApiModels.AccountDetails> outList
    ) {
        if (nodes == null || outList == null) return;
        for (Lex_AccountHierarcyTreeController.AccountHierarcyWrapper n : nodes) {
            if (n == null) continue;
            GC_CA_CCA_AccountManagementApiModels.AccountDetails accDetails = new GC_CA_CCA_AccountManagementApiModels.AccountDetails();
            accDetails.accountId = n.name;        
            accDetails.accountName = n.label;    
            if (n.metatext != null && n.metatext.length() > 0) {
              
                List<String> tokens = n.metatext.split(',');
                for (String raw : tokens) {
                    String p = raw == null ? null : raw.trim();
                    if (p != null && p.length() >= 4) {
                       
                        String digits = p.replaceAll('[^0-9]', '');
                        if (!String.isBlank(digits) && digits.length() >= 4) {
                            accDetails.catCardLastFourDigits = digits.right(4);
                            break;
                        } else {
                            accDetails.catCardLastFourDigits = p.right(4);
                            break;
                        }
                    }
                }

                // Extract classification as 'Corporate' or 'Individual' when present in metatext.
                String lc = n.metatext.toLowerCase();
                if (accDetails.accountClassification == null) {
                    if (lc.contains('corporate')) accDetails.accountClassification = 'Corporate';
                    else if (lc.contains('individual')) accDetails.accountClassification = 'Individual';
                }
            }
            outList.add(accDetails);

            if (n.items != null && !n.items.isEmpty()) {
                mapLexHierarchyToAccountDetails(n.items, outList);
            }
        }
    }

}