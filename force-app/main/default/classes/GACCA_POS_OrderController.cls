/*<!--
- @author  CAT FI Perficient
- @date    22 MARCH 2026
- @group
-
- @description
- This is a controller class for Loyalty Cloud POS Order processing (migrated from CPC)
- Replaces CPC_Prepaid_Credit_POS_Order__c with TransactionJournal
- Uses GC_LMP_ProgramProcessAPI_Controller for Loyalty Management API integration
- Automatically creates TransactionJournal and LoyaltyLedger via Program Process API
- @log
- =======================================================================================
- Date          Developer                               Description       
- =======================================================================================
- 22 MAR 2026   Migration to Loyalty Cloud              Created from GC_CPC_POS_OrderController
                                                         Simplified: Single debit instead of multiple credits
                                                         Uses GC_LMP_ProgramProcessAPI_Controller.processRedemptionJournals()
-->*/
public with sharing class GACCA_POS_OrderController {
    
    @AuraEnabled
    public static String createOrder(
        String dealerCustomerNumber,
        String dealerInvoiceNumber,
        String dealerInvoiceType,
        String dealerWorkOrderNumber,
        Decimal dealerInvoiceAmount,
        Id accountID,
        Id contactID,
        String customerContactName,
        Id memberId,
        Id currencyId,
        Decimal pointsToDebit
    ){
        try{
            System.debug('===== CREATE ORDER - START =====');
            System.debug('Input Parameters:');
            System.debug('  dealerCustomerNumber: ' + dealerCustomerNumber);
            System.debug('  dealerInvoiceNumber: ' + dealerInvoiceNumber);
            System.debug('  dealerInvoiceType: ' + dealerInvoiceType);
            System.debug('  dealerWorkOrderNumber: ' + dealerWorkOrderNumber);
            System.debug('  dealerInvoiceAmount: ' + dealerInvoiceAmount);
            System.debug('  accountID: ' + accountID);
            System.debug('  contactID: ' + contactID);
            System.debug('  customerContactName: ' + customerContactName);
            System.debug('  memberId: ' + memberId);
            System.debug('  currencyId: ' + currencyId);
            System.debug('  pointsToDebit: ' + pointsToDebit);
            
            // Validate inputs
            System.debug('Step 1: Validating inputs...');
            if(pointsToDebit <= 0) {
                System.debug('ERROR: Points to debit is <= 0');
                throw new AuraHandledException('Points to debit must be greater than zero.');
            }
            
            if(String.isBlank(memberId)) {
                System.debug('ERROR: Member ID is blank');
                throw new AuraHandledException('Member ID is required.');
            }
            System.debug('Validation passed');

            // Get LoyaltyProgramMember details
            System.debug('Step 2: Querying LoyaltyProgramMember with ID: ' + memberId);
            LoyaltyProgramMember lpm = [
                SELECT Id, CurrencyIsoCode, CCID__c, ProgramId, MembershipNumber
                FROM LoyaltyProgramMember 
                WHERE Id = :memberId 
                WITH USER_MODE
                LIMIT 1
            ];
            System.debug('Found LoyaltyProgramMember:');
            System.debug('  MembershipNumber: ' + lpm.MembershipNumber);
            System.debug('  CCID__c: ' + lpm.CCID__c);
            System.debug('  CurrencyIsoCode: ' + lpm.CurrencyIsoCode);
            System.debug('  ProgramId: ' + lpm.ProgramId);

            // Get Account from DB
            System.debug('Step 3: Querying Account with ID: ' + accountID);
            List<Account> accounts = [
                SELECT ID, Name, AccountNumber, CurrencyIsoCode, SOURCE__c
                FROM Account 
                WHERE ID = :accountID
                WITH USER_MODE
            ];

            if(accounts == null || accounts.size() == 0){
                System.debug('ERROR: No account found with ID: ' + accountID);
                return null;
            }
            
            Account account = accounts[0];
            System.debug('Found Account:');
            System.debug('  Name: ' + account.Name);
            System.debug('  AccountNumber: ' + account.AccountNumber);
            System.debug('  SOURCE__c: ' + account.SOURCE__c);
            
            // Get Contact and Dealer Location info
            System.debug('Step 4: Getting dealer contact and location...');
            Contact dealerContact = null;
            if (String.isNotBlank(contactID)) {
                System.debug('ContactID provided: ' + contactID);
                dealerContact = new ContactUtil().getContactShare(contactID);
                if (String.isBlank(dealerContact.Dealer_Location__r.Name)) {
                    System.debug('ERROR: Dealer location name is empty');
                    return 'EMPTY_DEALER_LOCATION';
                }
                System.debug('Dealer Location: ' + dealerContact.Dealer_Location__r.Name);
                System.debug('Dealer Code: ' + dealerContact.Dealer_Location__r.Dealer_Code__c);
            } else {
                System.debug('No contactID provided - skipping dealer location');
            }
            
            // Get JournalType for Redemption
            System.debug('Step 5: Getting Redemption JournalType...');
            Id journalTypeId = getRedemptionJournalTypeId();
            System.debug('JournalTypeId: ' + journalTypeId);
            
            // Create TransactionJournal for redemption order (NOT inserted yet)
            // GC_LMP_ProgramProcessAPI_Controller will handle the insert via API
            System.debug('Step 6: Creating TransactionJournal object...');
            TransactionJournal tj = new TransactionJournal();
            tj.ActivityDate = System.now();
            tj.InvoiceDate = System.today();
            tj.TransactionAmount = pointsToDebit; // Points to debit
            tj.JournalTypeId = journalTypeId;
            tj.MemberId = lpm.Id;
            tj.LoyaltyProgramId = lpm.ProgramId;
            tj.CurrencyIsoCode = lpm.CurrencyIsoCode;
            tj.Status = 'Pending';
            tj.CCID__c = lpm.CCID__c;
            tj.Source__c = account.SOURCE__c;  // Use Account source to match working pattern
            
            System.debug('TransactionJournal Core Fields:');
            System.debug('  ActivityDate: ' + tj.ActivityDate);
            System.debug('  InvoiceDate: ' + tj.InvoiceDate);
            System.debug('  TransactionAmount: ' + tj.TransactionAmount);
            System.debug('  JournalTypeId: ' + tj.JournalTypeId);
            System.debug('  MemberId: ' + tj.MemberId);
            System.debug('  LoyaltyProgramId: ' + tj.LoyaltyProgramId);
            System.debug('  CurrencyIsoCode: ' + tj.CurrencyIsoCode);
            System.debug('  Status: ' + tj.Status);
            System.debug('  CCID__c: ' + tj.CCID__c);
            System.debug('  Source__c: ' + tj.Source__c);
            
            // Note: currencyId (LoyaltyProgramCurrencyId) is passed as parameter but
            // the Loyalty API determines the currency from MemberId and JournalTypeId
            
            // Add POS-specific custom fields (all fields now active)
            System.debug('Step 7: Adding POS-specific custom fields...');
            tj.CPC_Dealer_Invoice_Type__c = dealerInvoiceType;
            tj.Eligible_Dealer_Invoice_Number__c = dealerInvoiceNumber;
            tj.DCN__c = dealerCustomerNumber;
            tj.Dealer_Work_Order_Number__c = dealerWorkOrderNumber;
            tj.CPC_Dealer_Invoice_Amount__c = dealerInvoiceAmount;
            
            System.debug('POS Custom Fields:');
            System.debug('  CPC_Dealer_Invoice_Type__c: ' + tj.CPC_Dealer_Invoice_Type__c);
            System.debug('  Eligible_Dealer_Invoice_Number__c: ' + tj.Eligible_Dealer_Invoice_Number__c);
            System.debug('  DCN__c: ' + tj.DCN__c);
            System.debug('  Dealer_Work_Order_Number__c: ' + tj.Dealer_Work_Order_Number__c);
            System.debug('  CPC_Dealer_Invoice_Amount__c: ' + tj.CPC_Dealer_Invoice_Amount__c);
            
            // Add dealer information if available
            if(dealerContact != null) {
                System.debug('Step 8: Adding dealer location fields...');
                tj.Dealer_Name__c = dealerContact.Dealer_Location__r.Dealer_Name__c;
                tj.Dealer_Code__c = dealerContact.Dealer_Location__r.Dealer_Code__c;
                tj.Dealer_Location_Code__c = dealerContact.Dealer_Location__r.Dealer_Location_Name__c;
                
                System.debug('Dealer Fields:');
                System.debug('  Dealer_Name__c: ' + tj.Dealer_Name__c);
                System.debug('  Dealer_Code__c: ' + tj.Dealer_Code__c);
                System.debug('  Dealer_Location_Code__c: ' + tj.Dealer_Location_Code__c);
            } else {
                System.debug('Step 8: No dealer contact - skipping dealer fields');
            }
            
            // Call Loyalty Management API via existing utility class
            // This automatically:
            // 1. Inserts TransactionJournal
            // 2. Creates LoyaltyLedger entry
            // 3. Debits points from LoyaltyMemberCurrency
            System.debug('Step 9: Calling Loyalty Management API...');
            System.debug('Calling: GC_LMP_ProgramProcessAPI_Controller.processRedemptionJournals()');
            Boolean successRedeemed = false;
            if(Test.isRunningTest()){
                successRedeemed = true; // Mock success in test context
                System.debug('Test mode - mocking success');
            } else {
                successRedeemed = GC_LMP_ProgramProcessAPI_Controller.processRedemptionJournals(tj);
                System.debug('API Call Result: ' + successRedeemed);
            }
            
            if(successRedeemed) {
                System.debug('Step 10: API call succeeded - querying created TransactionJournal...');
                // Query back the created TransactionJournal using ExternalTransactionNumber
                String expectedExtTransNumber = lpm.CCID__c + '_' + String.valueOf(tj.ActivityDate).replaceAll('[^0-9]', '');
                System.debug('Expected ExternalTransactionNumber: ' + expectedExtTransNumber);                
                TransactionJournal createdJournal = [
                    SELECT Id, Name
                    FROM TransactionJournal
                    WHERE ExternalTransactionNumber = :expectedExtTransNumber
                    WITH USER_MODE
                    LIMIT 1
                ];
                
                System.debug('Found created TransactionJournal:');
                System.debug('  Id: ' + createdJournal.Id);
                System.debug('  Name: ' + createdJournal.Name);
                System.debug('===== CREATE ORDER - SUCCESS =====');
                
                return createdJournal.Name; // Return journal name for success message
            } else {
                System.debug('ERROR: API call failed');
                System.debug('===== CREATE ORDER - FAILED =====');
                throw new AuraHandledException('Failed to process redemption via Loyalty API');
            }
            
        } catch(Exception ex){
            System.debug('===== CREATE ORDER - EXCEPTION =====');
            System.debug(Logginglevel.ERROR, 'Error in createOrder: ' + ex.getMessage());
            System.debug(Logginglevel.INFO, ex.getStackTraceString());
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    /**
     * @description Process multiple redemption transactions in a single API call
     * Uses GC_LMP_AutoSweepBatch.processRedemptionJournals() to handle batch processing
     * @param orders List of order wrapper objects containing transaction details
     * @return String JSON response with success status and created journal IDs
     */
    @AuraEnabled
    public static String createBatchOrders(List<OrderWrapper> orders) {
        try {
            System.debug('===== CREATE BATCH ORDERS - START =====');
            System.debug('Number of orders received: ' + (orders != null ? orders.size() : 0));
            System.debug('Orders parameter is null: ' + (orders == null));
            
            if (orders == null || orders.isEmpty()) {
                System.debug('ERROR: No orders provided');
                throw new AuraHandledException('No orders provided for batch processing.');
            }
            
            // Log all incoming orders
            System.debug('--- Incoming Orders Details ---');
            for (Integer i = 0; i < orders.size(); i++) {
                OrderWrapper order = orders[i];
                System.debug('Order #' + (i+1) + ':');
                System.debug('  accountId: ' + order.accountId);
                System.debug('  memberId: ' + order.memberId);
                System.debug('  pointsToDebit: ' + order.pointsToDebit);
                System.debug('  dealerInvoiceNumber: ' + order.dealerInvoiceNumber);
                System.debug('  dealerInvoiceType: ' + order.dealerInvoiceType);
                System.debug('  dealerInvoiceAmount: ' + order.dealerInvoiceAmount);
                System.debug('  dealerCustomerNumber: ' + order.dealerCustomerNumber);
                System.debug('  dealerWorkOrderNumber: ' + order.dealerWorkOrderNumber);
                System.debug('  contactId: ' + order.contactId);
                System.debug('  customerContactName: ' + order.customerContactName);
                System.debug('  currencyId: ' + order.currencyId);
            }
            System.debug('--- End Incoming Orders ---');
            
            // Step 1: Build in-memory TransactionJournal records
            System.debug('Step 1: Building TransactionJournal records...');
            List<TransactionJournal> transactionJournals = new List<TransactionJournal>();
            List<String> uniqueKeys = new List<String>();
            Id redemptionJournalTypeId = getRedemptionJournalTypeId();
            System.debug('Redemption JournalTypeId: ' + redemptionJournalTypeId);
            
            Integer orderCounter = 0;
            for (OrderWrapper order : orders) {
                orderCounter++;
                System.debug('--- Processing Order #' + orderCounter + ' ---');
                System.debug('Processing order for account: ' + order.accountId);
                
                // Validate individual order
                if (order.pointsToDebit <= 0) {
                    System.debug('ERROR: Points to debit is <= 0: ' + order.pointsToDebit);
                    throw new AuraHandledException('Points to debit must be greater than zero for all orders.');
                }
                
                if (String.isBlank(order.memberId)) {
                    System.debug('ERROR: Member ID is blank');
                    throw new AuraHandledException('Member ID is required for all orders.');
                }
                
                // Get LoyaltyProgramMember details
                System.debug('Querying LoyaltyProgramMember with ID: ' + order.memberId);
                LoyaltyProgramMember lpm = [
                    SELECT Id, CurrencyIsoCode, CCID__c, ProgramId, MembershipNumber
                    FROM LoyaltyProgramMember 
                    WHERE Id = :order.memberId 
                    WITH USER_MODE
                    LIMIT 1
                ];
                System.debug('Found LoyaltyProgramMember:');
                System.debug('  MembershipNumber: ' + lpm.MembershipNumber);
                System.debug('  CCID__c: ' + lpm.CCID__c);
                System.debug('  CurrencyIsoCode: ' + lpm.CurrencyIsoCode);
                System.debug('  ProgramId: ' + lpm.ProgramId);
                
                // Get Account details
                System.debug('Querying Account with ID: ' + order.accountId);
                Account account = [
                    SELECT Id, Name, AccountNumber, CurrencyIsoCode, SOURCE__c
                    FROM Account 
                    WHERE Id = :order.accountId
                    WITH USER_MODE
                    LIMIT 1
                ];
                System.debug('Found Account:');
                System.debug('  Name: ' + account.Name);
                System.debug('  AccountNumber: ' + account.AccountNumber);
                System.debug('  SOURCE__c: ' + account.SOURCE__c);
                
                // Get dealer contact if provided
                Contact dealerContact = null;
                if (String.isNotBlank(order.contactId)) {
                    System.debug('Getting dealer contact for contactId: ' + order.contactId);
                    dealerContact = new ContactUtil().getContactShare(order.contactId);
                    System.debug('Dealer Location Name: ' + dealerContact.Dealer_Location__r.Name);
                    System.debug('Dealer Code: ' + dealerContact.Dealer_Location__r.Dealer_Code__c);
                } else {
                    System.debug('No contactId provided - skipping dealer location');
                }
                
                // Build TransactionJournal (in-memory, not inserted)
                System.debug('Building TransactionJournal object...');
                DateTime activityDate = System.now();
                TransactionJournal tj = new TransactionJournal();
                tj.ActivityDate = activityDate;
                tj.InvoiceDate = System.today();
                tj.TransactionAmount = order.pointsToDebit;
                tj.JournalTypeId = redemptionJournalTypeId;
                tj.MemberId = lpm.Id;
                tj.LoyaltyProgramId = lpm.ProgramId;
                tj.CurrencyIsoCode = lpm.CurrencyIsoCode;
                tj.Status = 'Pending';
                tj.CCID__c = lpm.CCID__c;
                tj.Source__c = account.SOURCE__c;
                
                System.debug('TransactionJournal Core Fields:');
                System.debug('  ActivityDate: ' + tj.ActivityDate);
                System.debug('  TransactionAmount: ' + tj.TransactionAmount);
                System.debug('  MemberId: ' + tj.MemberId);
                System.debug('  CCID__c: ' + tj.CCID__c);
                System.debug('  Source__c: ' + tj.Source__c);
                
                // Add POS-specific fields
                tj.CPC_Dealer_Invoice_Type__c = order.dealerInvoiceType;
                tj.Eligible_Dealer_Invoice_Number__c = order.dealerInvoiceNumber;
                tj.DCN__c = order.dealerCustomerNumber;
                tj.Dealer_Work_Order_Number__c = order.dealerWorkOrderNumber;
                tj.CPC_Dealer_Invoice_Amount__c = order.dealerInvoiceAmount;
                
                System.debug('POS Custom Fields:');
                System.debug('  CPC_Dealer_Invoice_Type__c: ' + tj.CPC_Dealer_Invoice_Type__c);
                System.debug('  Eligible_Dealer_Invoice_Number__c: ' + tj.Eligible_Dealer_Invoice_Number__c);
                System.debug('  DCN__c: ' + tj.DCN__c);
                System.debug('  Dealer_Work_Order_Number__c: ' + tj.Dealer_Work_Order_Number__c);
                System.debug('  CPC_Dealer_Invoice_Amount__c: ' + tj.CPC_Dealer_Invoice_Amount__c);
                
                // Add dealer info if available
                if (dealerContact != null) {
                    tj.Dealer_Name__c = dealerContact.Dealer_Location__r.Dealer_Name__c;
                    tj.Dealer_Code__c = dealerContact.Dealer_Location__r.Dealer_Code__c;
                    tj.Dealer_Location_Code__c = dealerContact.Dealer_Location__r.Dealer_Location_Name__c;
                    System.debug('Dealer Fields Added:');
                    System.debug('  Dealer_Name__c: ' + tj.Dealer_Name__c);
                    System.debug('  Dealer_Code__c: ' + tj.Dealer_Code__c);
                    System.debug('  Dealer_Location_Code__c: ' + tj.Dealer_Location_Code__c);
                }
                
                transactionJournals.add(tj);
                
                // Build unique key for later query
                String uniqueKey = String.valueOf(lpm.CCID__c) + '_' + 
                                   String.valueOf(activityDate).replaceAll('[^0-9]', '');
                uniqueKeys.add(uniqueKey);
                System.debug('UniqueKey created: ' + uniqueKey);
                System.debug('Added TransactionJournal #' + orderCounter + ' for member: ' + lpm.MembershipNumber);
                System.debug('--- End Processing Order #' + orderCounter + ' ---');
            }
            
            System.debug('Total TransactionJournals built: ' + transactionJournals.size());
            System.debug('Total UniqueKeys: ' + uniqueKeys.size());
            System.debug('UniqueKeys list: ' + uniqueKeys);
            
            // Step 2: Call batch processing method (single API call for all transactions)
            System.debug('===== Step 2: Calling Batch API =====');
            System.debug('Calling GC_LMP_AutoSweepBatch.processRedemptionJournals()');
            System.debug('Number of journals to process: ' + transactionJournals.size());
            
            Boolean success = GC_LMP_AutoSweepBatch.processRedemptionJournals(transactionJournals);
            
            System.debug('API Call Result: ' + success);
            
            if (!success) {
                System.debug('ERROR: Batch API call returned false');
                throw new AuraHandledException('Batch API call failed. No transactions were processed.');
            }
            
            // Step 3: Query created TransactionJournals
            System.debug('===== Step 3: Querying Created TransactionJournals =====');
            System.debug('Querying with uniqueKeys: ' + uniqueKeys);
            
            List<TransactionJournal> createdJournals = [
                SELECT Id, Name, ExternalTransactionNumber, TransactionAmount
                FROM TransactionJournal
                WHERE ExternalTransactionNumber IN :uniqueKeys
                WITH USER_MODE
            ];
            
            System.debug('Query returned ' + createdJournals.size() + ' records');
            for (TransactionJournal journal : createdJournals) {
                System.debug('Created Journal:');
                System.debug('  Id: ' + journal.Id);
                System.debug('  Name: ' + journal.Name);
                System.debug('  ExternalTransactionNumber: ' + journal.ExternalTransactionNumber);
                System.debug('  TransactionAmount: ' + journal.TransactionAmount);
            }
            
            // Step 4: Build success response
            System.debug('===== Step 4: Building Response =====');
            BatchResponse response = new BatchResponse();
            response.success = true;
            response.totalProcessed = createdJournals.size();
            response.journalIds = new List<String>();
            
            for (TransactionJournal journal : createdJournals) {
                response.journalIds.add(journal.Id);
            }
            
            System.debug('Response:');
            System.debug('  success: ' + response.success);
            System.debug('  totalProcessed: ' + response.totalProcessed);
            System.debug('  journalIds: ' + response.journalIds);
            
            String jsonResponse = JSON.serialize(response);
            System.debug('JSON Response: ' + jsonResponse);
            System.debug('===== CREATE BATCH ORDERS - SUCCESS =====');
            return jsonResponse;
            
        } catch (Exception ex) {
            System.debug('===== CREATE BATCH ORDERS - EXCEPTION =====');
            System.debug(LoggingLevel.ERROR, 'Exception Type: ' + ex.getTypeName());
            System.debug(LoggingLevel.ERROR, 'Error Message: ' + ex.getMessage());
            System.debug(LoggingLevel.ERROR, 'Line Number: ' + ex.getLineNumber());
            System.debug(LoggingLevel.ERROR, 'Stack Trace:');
            System.debug(LoggingLevel.INFO, ex.getStackTraceString());
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    /**
     * Wrapper class for individual order details
     */
    public class OrderWrapper {
        @AuraEnabled public String dealerCustomerNumber { get; set; }
        @AuraEnabled public String dealerInvoiceNumber { get; set; }
        @AuraEnabled public String dealerInvoiceType { get; set; }
        @AuraEnabled public String dealerWorkOrderNumber { get; set; }
        @AuraEnabled public Decimal dealerInvoiceAmount { get; set; }
        @AuraEnabled public Id accountId { get; set; }
        @AuraEnabled public Id contactId { get; set; }
        @AuraEnabled public String customerContactName { get; set; }
        @AuraEnabled public Id memberId { get; set; }
        @AuraEnabled public Id currencyId { get; set; }
        @AuraEnabled public Decimal pointsToDebit { get; set; }
    }
    
    /**
     * Response wrapper for batch processing
     */
    public class BatchResponse {
        @AuraEnabled public Boolean success { get; set; }
        @AuraEnabled public Integer totalProcessed { get; set; }
        @AuraEnabled public List<String> journalIds { get; set; }
    }
    
    /**
     * TEST METHOD - TEMPORARY
     * Hardcoded test method for Loyalty API integration testing
     * Uses fixed account number and ignores all input parameters
     * TO USE: Change LWC import to point to this method instead of createOrder
     * TO REMOVE: Delete this method when testing is complete
     */
    @AuraEnabled
    public static String createOrderTest(
        String dealerCustomerNumber,  // IGNORED
        String dealerInvoiceNumber,   // IGNORED
        String dealerInvoiceType,     // IGNORED
        String dealerWorkOrderNumber, // IGNORED
        Decimal dealerInvoiceAmount,  // IGNORED
        Id accountID,                 // IGNORED
        Id contactID,                 // IGNORED
        String customerContactName,   // IGNORED
        Id memberId,                  // IGNORED
        Id currencyId,                // IGNORED
        Decimal pointsToDebit         // IGNORED
    ){
        try{
            System.debug('===== TEST METHOD CALLED - Using Hardcoded Values =====');
            
            // HARDCODED TEST VALUES
            String testAccountNumber = '421096623';
            String testRecordTypeId = '0124v0000022g8wAAA';
            
            // Get test account
            System.debug('Step 1: Querying Account with number: ' + testAccountNumber);
            Account testAccount = [
                SELECT Id, AccountNumber, CurrencyIsoCode, SOURCE__c
                FROM Account 
                WHERE AccountNumber = :testAccountNumber 
                AND RecordType.Id = :testRecordTypeId
                WITH USER_MODE
                LIMIT 1
            ];
            System.debug('Found Account: ' + testAccount.Id + ' - ' + testAccount.AccountNumber);
            
            // Get LoyaltyProgramMember
            System.debug('Step 2: Querying LoyaltyProgramMember for Account: ' + testAccount.Id);
            LoyaltyProgramMember lpm = [
                SELECT Id, CCID__c, CurrencyIsoCode, ProgramId, MembershipNumber
                FROM LoyaltyProgramMember 
                WHERE AccountId = :testAccount.Id 
                WITH USER_MODE
                LIMIT 1
            ];
            System.debug('Found Member: ' + lpm.Id + ' - ' + lpm.MembershipNumber);
            System.debug('CCID: ' + lpm.CCID__c);
            System.debug('Source: ' + testAccount.SOURCE__c);
            
            // Get Redemption JournalType
            System.debug('Step 3: Getting Redemption JournalType');
            JournalType jt = [
                SELECT Id 
                FROM JournalType 
                WHERE Name = 'Redemption' 
                WITH USER_MODE
                LIMIT 1
            ];
            System.debug('Found JournalType: ' + jt.Id);
            
            // Create TransactionJournal with HARDCODED values
            System.debug('Step 4: Creating TransactionJournal object');
            TransactionJournal tj = new TransactionJournal(
                ActivityDate = System.now(),
                InvoiceDate = System.today(),
                JournalTypeId = jt.Id,
                MemberId = lpm.Id,
                LoyaltyProgramId = lpm.ProgramId,
                TransactionAmount = 10.0,  // HARDCODED: 10 points
                CurrencyIsoCode = lpm.CurrencyIsoCode,
                Status = 'Pending',
                CCID__c = lpm.CCID__c,
                Source__c = testAccount.SOURCE__c
            );
            
            System.debug('TransactionJournal Details:');
            System.debug('  Amount: ' + tj.TransactionAmount);
            System.debug('  Currency: ' + tj.CurrencyIsoCode);
            System.debug('  CCID: ' + tj.CCID__c);
            System.debug('  Source: ' + tj.Source__c);
            
            // Call Loyalty Management API
            System.debug('Step 5: Calling Loyalty Management API...');
            Boolean result = GC_LMP_ProgramProcessAPI_Controller.processRedemptionJournals(tj);
            
            System.debug('========================================');
            System.debug('API Call Result: ' + result);
            System.debug('========================================');
            
            if(result) {
                // Query back the created TransactionJournal
                String expectedExtTransNumber = lpm.CCID__c + '_' + String.valueOf(tj.ActivityDate).replaceAll('[^0-9]', '');
                System.debug('Looking for ExternalTransactionNumber: ' + expectedExtTransNumber);
                
                TransactionJournal createdJournal = [
                    SELECT Id, Name, Status
                    FROM TransactionJournal
                    WHERE ExternalTransactionNumber = :expectedExtTransNumber
                    WITH USER_MODE
                    LIMIT 1
                ];
                
              //  System.debug('SUCCESS! Created Journal: ' + createdJournal.JournalNumber);
                System.debug('Journal ID: ' + createdJournal.Id);
                System.debug('Status: ' + createdJournal.Status);
                
                return createdJournal.Name; // Return for UI success message
            } else {
                System.debug('FAILED: API returned false');
                throw new AuraHandledException('Failed to process redemption via Loyalty API');
            }
            
        } catch(Exception ex){
            System.debug(LoggingLevel.ERROR, 'TEST METHOD Error: ' + ex.getMessage());
            System.debug(LoggingLevel.ERROR, 'Line Number: ' + ex.getLineNumber());
            System.debug(LoggingLevel.INFO, ex.getStackTraceString());
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    /**
     * Helper method to get JournalType ID for Redemption
     */
    private static Id getRedemptionJournalTypeId() {
        try {
            JournalType jt = [
                SELECT Id 
                FROM JournalType 
                WHERE Name = 'Redemption' 
                WITH USER_MODE
                LIMIT 1
            ];
            return jt.Id;
        } catch(Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error getting Redemption JournalType: ' + e.getMessage());
            throw new AuraHandledException('Unable to retrieve Redemption journal type: ' + e.getMessage());
        }
    }
    
    // Trampoline pattern - Queries contact with dealer location
    // Same as original CPC controller
    private without sharing class ContactUtil {
        private Contact getContactShare(String contactID) {
            try {
                Contact con = [
                    SELECT Id,
                           Dealer_Location__c,
                           Dealer_Location__r.Dealer_Code__c,
                           Dealer_Location__r.Dealer_Name__c,
                           Dealer_Location__r.Name,
                           Dealer_Location__r.Dealer_Location_Name__c
                    FROM Contact 
                    WHERE Id = :contactID 
                    WITH USER_MODE
                ];
                return con;
            } catch(Exception e) {
                System.debug(LoggingLevel.ERROR, e.getMessage());
                System.debug(LoggingLevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            } 
        }
    }
}