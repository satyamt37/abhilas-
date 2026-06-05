/*****************************************************************
* Created Date : 09/17/2024
* Class Name : GC_CVA_AR_PricingAPIJob
* Version : v1.0
* Description : This apex job queue is to fire CVA Price Book API and queue the vertex API 
******************************************************************/
public class GC_CVA_AR_PricingAPIJob implements Queueable, Database.AllowsCallouts {
    private Opportunity oppRecord;
    public GC_CVA_AR_PricingAPIJob(Opportunity opprec)
    { 
        this.oppRecord = opprec;
    }
    public void execute(QueueableContext context) {
        GC_CVA_AR_getPriceBookCallout.CVAResponseStatus rsp= GC_CVA_AR_getPriceBookCallout.getQuoteOffer(oppRecord);
        system.debug('###rsp#####'+rsp);
        if(rsp.statusCode =='200')
        {
            System.enqueueJob(new GC_CVA_AR_VertexAPIJob(oppRecord));    
        }
    }
}