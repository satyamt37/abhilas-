/*****************************************************************
* Created Date : 09/17/2024
* Class Name : GC_CVA_AR_VertexAPIJob
* Version : v1.0
* Description : This apex job queue is to fire CVA Vertex API and queue the Edocs API 
******************************************************************/
public class GC_CVA_AR_VertexAPIJob implements Queueable, Database.AllowsCallouts {
    private Opportunity currOppty;
    
    public GC_CVA_AR_VertexAPIJob(Opportunity currentOpportunity) {
        this.currOppty = currentOpportunity;
    }
    
    public void execute(QueueableContext context) {
        system.debug('##################Vertex '+ this.currOppty);
        boolean stepSuccess = GC_CVA_Vertex_API_Callout.vertexCalloutResult(currOppty.Id);
        system.debug('##################Vertex step Success '+ stepSuccess);
        //Chain this step to next step (eDocs)
        if (stepSuccess) {
            System.enqueueJob(new GC_CVA_AR_EdocsAPIJob(currOppty));
        }
    }
}