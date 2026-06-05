/**
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-04-05
 *  Description     :   This class handles the processing of dealer transactions return requests.
 * 
 * 
 *  Changed By      :   Rajesh Meda
 *  Created Date    :   2024-04-05
 *  Description     :   Initial Implementation.
 *******************************************************************************/
@RestResource(urlMapping='/catCard/dealer/transactions/return')
global class API_POS_Card_Dealer_TransactionsReturn {
    @httpPost
    global static void run() {
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(RestContext.request, RestContext.response);
    }
}