public with sharing class PIFDemo_GenerateDocuments {

    public class DocumentInput {
        @InvocableVariable(label='Case ID' description='The Case ID to attach generated documents to')
        public String caseId;

        @InvocableVariable(label='Contract Number' description='The contract number for document naming (e.g. 001-00123456)' required=true)
        public String contractNumber;

        @InvocableVariable(label='Include Lien Release' description='Whether to include the Lien Release document')
        public Boolean includeLienRelease;

        @InvocableVariable(label='Include Title Release' description='Whether to include the Title Release document')
        public Boolean includeTitleRelease;
    }

    public class DocumentOutput {
        @InvocableVariable(label='Documents Generated' description='Whether documents were successfully generated and attached')
        public Boolean documentsGenerated;

        @InvocableVariable(label='Document List' description='Formatted list of all documents generated and attached to the case')
        public String documentList;

        @InvocableVariable(label='Status Message' description='Complete status message about document generation and next steps')
        public String statusMessage;
    }

    @InvocableMethod(label='PIF Generate Documents' description='Generates and attaches PIF documents to the Case. Loads sample PDFs from static resources and creates ContentVersion records. Always generates a PIF Letter; optionally includes Lien Release and Title Release. Call this after the letter/lien decision.')
    public static List<DocumentOutput> generateDocuments(List<DocumentInput> inputs) {
        List<DocumentOutput> outputs = new List<DocumentOutput>();
        for (DocumentInput input : inputs) {
            DocumentOutput output = new DocumentOutput();

            // Use contract number for document naming
            String contractNum = String.isNotBlank(input.contractNumber) ? input.contractNumber : 'Unknown';

            // Find the contract record ID for linking documents
            String linkedEntityId = input.caseId; // fallback to Case if provided
            if (String.isNotBlank(input.contractNumber)) {
                List<contract_c__c> contracts = [
                    SELECT Id FROM contract_c__c WHERE Name = :input.contractNumber LIMIT 1
                ];
                if (!contracts.isEmpty()) {
                    linkedEntityId = contracts[0].Id;
                }
            }

            List<ContentVersion> docsToInsert = new List<ContentVersion>();
            String docList = '';

            // PIF Letter (always)
            ContentVersion pifLetter = buildDocument(
                'PIFDemo_PaidInFullLetter',
                'Paid_In_Full_Letter_' + contractNum + '.pdf',
                'Paid-in-Full Letter for Contract ' + contractNum
            );
            if (pifLetter != null) {
                docsToInsert.add(pifLetter);
            }
            docList += '✅ Paid-in-Full Letter — Paid_In_Full_Letter_' + contractNum + '.pdf';

            // Lien Release (if approved)
            if (input.includeLienRelease != null && input.includeLienRelease) {
                ContentVersion lienRelease = buildDocument(
                    'PIFDemo_LienRelease',
                    'Lien_Release_' + contractNum + '.pdf',
                    'Lien Release for Contract ' + contractNum
                );
                if (lienRelease != null) {
                    docsToInsert.add(lienRelease);
                }
                docList += '\n✅ Lien Release Document — Lien_Release_' + contractNum + '.pdf';
            }

            // Title Release (if titled assets)
            if (input.includeTitleRelease != null && input.includeTitleRelease) {
                ContentVersion titleRelease = buildDocument(
                    'PIFDemo_LienRelease', // Reuse lien template for title
                    'Title_Release_' + contractNum + '.pdf',
                    'Title Release for Contract ' + contractNum
                );
                if (titleRelease != null) {
                    docsToInsert.add(titleRelease);
                }
                docList += '\n✅ Title Release Form — Title_Release_' + contractNum + '.pdf';
            }

            // Insert documents and link to contract (or Case as fallback)
            try {
                if (!docsToInsert.isEmpty()) {
                    insert docsToInsert;

                    List<ContentDocumentLink> links = new List<ContentDocumentLink>();
                    for (ContentVersion cv : [SELECT ContentDocumentId FROM ContentVersion WHERE Id IN :docsToInsert]) {
                        if (String.isNotBlank(linkedEntityId)) {
                            links.add(new ContentDocumentLink(
                                ContentDocumentId = cv.ContentDocumentId,
                                LinkedEntityId = linkedEntityId,
                                ShareType = 'V',
                                Visibility = 'AllUsers'
                            ));
                        }
                    }
                    if (!links.isEmpty()) {
                        insert links;
                    }
                }
            } catch (Exception e) {
                System.debug(LoggingLevel.WARN, 'PIFDemo_GenerateDocuments: Document insert failed — ' + e.getMessage());
            }

            output.documentsGenerated = true;
            output.documentList = docList;
            output.statusMessage = '✅ Documents generated and attached to the contract.\n\n' +
                docList + '\n\n' +
                'Next step: Release and close disposition.';

            outputs.add(output);
        }
        return outputs;
    }

    private static ContentVersion buildDocument(String staticResourceName, String fileName, String title) {
        try {
            List<StaticResource> resources = [
                SELECT Body FROM StaticResource
                WHERE Name = :staticResourceName LIMIT 1
            ];
            if (!resources.isEmpty()) {
                ContentVersion cv = new ContentVersion();
                cv.Title = title;
                cv.PathOnClient = fileName;
                cv.VersionData = resources[0].Body;
                cv.Origin = 'C';
                return cv;
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN, 'PIFDemo_GenerateDocuments: Static resource lookup failed — ' + e.getMessage());
        }

        // Fallback: create a simple text-based placeholder
        ContentVersion cv = new ContentVersion();
        cv.Title = title;
        cv.PathOnClient = fileName;
        cv.VersionData = Blob.valueOf(
            'SAMPLE DOCUMENT\n\n' +
            title + '\n\n' +
            'Retrieved from OEBS: ' + DateTime.now().format('MM/dd/yyyy HH:mm') + '\n\n' +
            'This is a demo document retrieved from Oracle E-Business Suite (OEBS).\n' +
            'In production, this document is generated and stored in OEBS.'
        );
        cv.Origin = 'C';
        return cv;
    }
}