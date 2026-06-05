/**
 * @description Service class for the OCA Submit API.
 *              Contains all business logic for processing an Online Credit Application submission.
 *              Orchestrates validation, data mapping, record creation, and transaction management.
 *              Follows the SHOP pattern with Database.setSavepoint() and Database.rollback().
 * @author Auto-generated
 * @date 2026-02-15
 */
public with sharing class OCA_Credit_AI_SubmitService {

    // Holds validation error details for the current transaction
    private static OCA_Credit_AI_SubmitResponseWrapper lastValidationResponse;

    /**
     * @description Processes the OCA submission request end-to-end.
     *              Creates Account, Contact, OCA, and Owner records in a single transaction.
     * @param requestBody The raw JSON request body string
     * @return OCA_Credit_AI_SubmitResponseWrapper containing success or error response
     */
    public static OCA_Credit_AI_SubmitResponseWrapper processSubmission(String requestBody) {
        Savepoint trans = Database.setSavepoint();

        try {
            // 1. Deserialize and validate request
            OCA_Credit_AI_SubmitRequestWrapper request = deserializeAndValidateWithErrors(requestBody);
            if (request == null) {
                return lastValidationResponse;
            }

            // 2. Create Account
            Id accountId = createAccount(request);

            // 3. Create Contact
            Id contactId = createContact(request, accountId);

            // 4. Find dealer account
            Id dealerId = findDealerAccount(request.preliminaryQuestions?.dealerCode);

            // 5. Create OCA
            Id ocaId = createOca(request, accountId, contactId, dealerId);

            // 6. Retrieve OCA Name
            String ocaName = retrieveOcaName(ocaId);
            if (ocaName == null) {
                return OCA_Credit_AI_SubmitResponseWrapper.createError(
                    '500.003',
                    'Unable to retrieve created OCA record'
                );
            }

            // 7. Create Owner records
            createOwnerRecords(request, accountId, contactId, ocaId);

            // 8. Return success response
            return OCA_Credit_AI_SubmitResponseWrapper.createSuccess(ocaId, ocaName);

        } catch (JSONException jsonEx) {
            Database.rollback(trans);
            return OCA_Credit_AI_SubmitResponseWrapper.createError(
                '400.002',
                'Invalid JSON request format: ' + jsonEx.getMessage()
            );
        } catch (DmlException dmlEx) {
            Database.rollback(trans);
            return OCA_Credit_AI_SubmitResponseWrapper.createError(
                '500.002',
                'Database error: ' + dmlEx.getMessage() + ' : ' + dmlEx.getStackTraceString()
            );
        } catch (Exception ex) {
            Database.rollback(trans);
            return OCA_Credit_AI_SubmitResponseWrapper.createError(
                '500.001',
                ex.getMessage() + ' : ' + ex.getStackTraceString()
            );
        }
    }

    /**
     * @description Deserializes and validates the request
     * @param requestBody The raw JSON request body string
     * @return Validated request wrapper or null if validation fails
     */
    private static OCA_Credit_AI_SubmitRequestWrapper deserializeAndValidateWithErrors(String requestBody) {
        // TODO: REVERT to JSON.deserializeStrict once LLM output is stable
        OCA_Credit_AI_SubmitRequestWrapper request = (OCA_Credit_AI_SubmitRequestWrapper) JSON.deserialize(
            requestBody, OCA_Credit_AI_SubmitRequestWrapper.class
        );

        OCA_Credit_AI_Validator.ValidationResult validation = OCA_Credit_AI_Validator.validate(request);
        if (!validation.isValid) {
            System.debug(LoggingLevel.ERROR, '[OCA_Submit] Validation errors: ' + validation.getErrorString());
            lastValidationResponse = OCA_Credit_AI_SubmitResponseWrapper.createError(
                '400.001',
                'Validation failed: ' + validation.getErrorString()
            );
            return null;
        }
        return request;
    }

    /**
     * @description Creates Account record
     * @param request The validated request wrapper
     * @return Created Account ID
     */
    private static Id createAccount(OCA_Credit_AI_SubmitRequestWrapper request) {
        Account acct = OCA_Credit_AI_DataMapper.mapAccount(request);
        insert as user acct;
        return acct.Id;
    }

    /**
     * @description Creates Contact record
     * @param request The validated request wrapper
     * @param accountId The parent Account ID
     * @return Created Contact ID
     */
    private static Id createContact(OCA_Credit_AI_SubmitRequestWrapper request, Id accountId) {
        Contact con = OCA_Credit_AI_DataMapper.mapContact(request, accountId);
        insert as user con;
        return con.Id;
    }

    /**
     * @description Creates OCA record with optional dealer account link
     * @param request The validated request wrapper
     * @param accountId The created Account ID
     * @param contactId The created Contact ID
     * @param dealerId The dealer Account ID (optional)
     * @return Created OCA record ID
     */
    private static Id createOca(
        OCA_Credit_AI_SubmitRequestWrapper request,
        Id accountId,
        Id contactId,
        Id dealerId
    ) {
        Online_Credit_Application__c oca = OCA_Credit_AI_DataMapper.mapOCA(request, accountId, contactId);
        oca.Owner_1__c = contactId;

        if (dealerId != null) {
            oca.Dealer_Name__c = dealerId;
        }

        insert as user oca;
        return oca.Id;
    }

    /**
     * @description Finds dealer account by dealer code
     * @param dealerCode The dealer code to search for
     * @return Dealer Account ID or null if not found
     */
    private static Id findDealerAccount(String dealerCode) {
        if (String.isBlank(dealerCode)) {
            return null;
        }

        List<Account> dealerAccounts = [
            SELECT Id
            FROM Account
            WHERE Dealer_Code_del__c = :dealerCode
            AND Enabled_for_OCA__c = TRUE
            WITH USER_MODE
            LIMIT 1
        ];

        return dealerAccounts.isEmpty() ? null : dealerAccounts[0].Id;
    }

    /**
     * @description Retrieves the auto-generated OCA Name field
     * @param ocaId The OCA record ID
     * @return OCA Name or null if not found
     */
    private static String retrieveOcaName(Id ocaId) {
        List<Online_Credit_Application__c> ocaList = [
            SELECT Name
            FROM Online_Credit_Application__c
            WHERE Id = :ocaId
            WITH USER_MODE
            LIMIT 1
        ];

        return ocaList.isEmpty() ? null : ocaList[0].Name;
    }

    /**
     * @description Creates primary and co-applicant owner records
     * @param request The validated request wrapper
     * @param accountId The primary account ID
     * @param contactId The primary contact ID
     * @param ocaId The OCA record ID
     */
    private static void createOwnerRecords(
        OCA_Credit_AI_SubmitRequestWrapper request,
        Id accountId,
        Id contactId,
        Id ocaId
    ) {
        // Create primary owner
        Online_Credit_Application_Owner__c primaryOwner = OCA_Credit_AI_DataMapper.mapPrimaryOwner(
            request, contactId, ocaId
        );
        insert as user primaryOwner;

        // Create co-applicant contacts and owners if present
        if (request.coApplicants == null || request.coApplicants.isEmpty()) {
            return;
        }

        List<Contact> coApplicantContacts = OCA_Credit_AI_DataMapper.mapCoApplicantContacts(
            request.coApplicants,
            accountId
        );

        if (coApplicantContacts.isEmpty()) {
            return;
        }

        insert as user coApplicantContacts;

        List<Id> coApplicantContactIds = new List<Id>();
        for (Contact coAppCon : coApplicantContacts) {
            coApplicantContactIds.add(coAppCon.Id);
        }

        List<Online_Credit_Application_Owner__c> coApplicantOwners = OCA_Credit_AI_DataMapper.mapCoApplicantOwners(
            request.coApplicants, ocaId, coApplicantContactIds
        );

        if (!coApplicantOwners.isEmpty()) {
            insert as user coApplicantOwners;
        }
    }

}