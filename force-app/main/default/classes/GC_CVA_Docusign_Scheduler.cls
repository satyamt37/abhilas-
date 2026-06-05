public class GC_CVA_Docusign_Scheduler implements Queueable, Database.AllowsCallouts{
    
    public Id sOppId;
    public string sTemplateName;
    public Id sOnBehalfOfId;

    public GC_CVA_Docusign_Scheduler (Id sid, string templateName){
        this.sOppId = sid;
        this.sTemplateName = templateName;
    }

    public GC_CVA_Docusign_Scheduler (Id sid, string templateName, Id onBehalfOfId){
        this.sOppId = sid;
        this.sTemplateName = templateName;
        this.sOnBehalfOfId = onBehalfOfId;
    }

    public void execute(QueueableContext context) {
        System.debug('queue execution.');
        GC_CVA_Docusign_Callout.sendEnvelopefromFlow(sOppId, sTemplateName, sOnBehalfOfId);
    }
}