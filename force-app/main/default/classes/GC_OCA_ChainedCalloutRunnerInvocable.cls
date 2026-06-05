/**
 * @description Invocable Apex wrapper around GC_OCA_ChainedCalloutRunner so that
 *              Salesforce Flows can kick off the chained Queueable callout sequence
 *              (PayHistory → Bridger → SOS) for a given OCA record.
 *
 *              Used by Flow: GC_OCA_InvokeQueueableChain_PaperApp
 *
 * @author Ganesh Nemmani
 * @date   2026-02-14
 */
public with sharing class GC_OCA_ChainedCalloutRunnerInvocable {

    /**
     * @description Static recursion guard that prevents the invocable from
     *              re-entering within the same transaction. This stops the
     *              cascading double-enqueue that occurs when
     *              prepopulateOCAForCallouts() updates the OCA, which re-fires
     *              the record-triggered flow, which calls this invocable again.
     */
    private static Boolean isRunning = false;

    /**
     * @description Input wrapper for the invocable method.
     */
    public class FlowInput {
        @InvocableVariable(label='OCA Record Id' description='The Id of the Online Credit Application record' required=true)
        public Id ocaId;
    }

    /**
     * @description Output wrapper returned to the Flow.
     */
    public class FlowOutput {
        @InvocableVariable(label='Queueable Job Id' description='The Id of the first enqueued Queueable job')
        public Id jobId;

        @InvocableVariable(label='Success' description='Whether the queueable chain was successfully enqueued')
        public Boolean isSuccess;

        @InvocableVariable(label='Error Message' description='Error message if the chain failed to start')
        public String errorMessage;
    }

    /**
     * @description Invocable method that starts the chained callout sequence with
     *              prepopulation of change-tracking flags.
     *
     * @param inputs List of FlowInput (bulkified, but typically just one record)
     * @return List of FlowOutput with job Id and success status
     */
    @InvocableMethod(
        label='Run OCA Chained Callouts (Paper App)'
        description='Kicks off PayHistory → Bridger → SOS queueable chain for a given OCA record with prepopulation of change flags.'
        category='OCA Processing'
    )
    public static List<FlowOutput> runChainedCallouts(List<FlowInput> inputs) {
        List<FlowOutput> outputs = new List<FlowOutput>();

        // Recursion guard: if already running in this transaction, skip gracefully.
        // This prevents the double-enqueue scenario where prepopulateOCAForCallouts()
        // updates the OCA, which re-fires the trigger flow, which calls this again.
        if (isRunning) {
            for (FlowInput input : inputs) {
                FlowOutput output = new FlowOutput();
                output.isSuccess = true;
                output.errorMessage = 'Skipped: chain already running in this transaction for OCA ' + input.ocaId;
                System.debug(LoggingLevel.WARN, 'GC_OCA_ChainedCalloutRunnerInvocable: Recursion guard – skipping re-entry for OCA ' + input.ocaId);
                outputs.add(output);
            }
            return outputs;
        }

        isRunning = true;
        try {
            for (FlowInput input : inputs) {
                FlowOutput output = new FlowOutput();
                try {
                    Id jobId = GC_OCA_ChainedCalloutRunner.runWithPrepopulation(input.ocaId);
                    output.jobId = jobId;
                    output.isSuccess = true;
                    output.errorMessage = null;
                    System.debug(LoggingLevel.DEBUG, 'GC_OCA_ChainedCalloutRunnerInvocable: Successfully enqueued chain for OCA ' + input.ocaId + ', Job Id: ' + jobId);
                } catch (Exception ex) {
                    output.jobId = null;
                    output.isSuccess = false;
                    output.errorMessage = ex.getMessage();
                    System.debug(LoggingLevel.ERROR, 'GC_OCA_ChainedCalloutRunnerInvocable: Error for OCA ' + input.ocaId + ': ' + ex.getMessage());
                }
                outputs.add(output);
            }
        } finally {
            isRunning = false;
        }

        return outputs;
    }
}