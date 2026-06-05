public class Schedule_PermissionSet implements Queueable, Database.AllowsCallouts{
    public Id sOppId;
    public Id sUserId;
    public string sAction;
    public string sTemplateName;
    public string sPermissionSetName;
    public Id sOnBehalfOfId;

    public Schedule_PermissionSet (Id sid, id uid, string action, string templateName, string permissionSetName){
        this.sOppId = sid;
        this.sUserId = uid;
        this.sAction = action;
        this.sTemplateName = templateName;
        this.sPermissionSetName = permissionSetName;
    }

    public Schedule_PermissionSet (Id sid, Id uid, string action, string templateName, string permissionSetName, Id onBehalfOfId){
        this.sOppId = sid;
        this.sUserId = uid;
        this.sAction = action;
        this.sTemplateName = templateName;
        this.sPermissionSetName = permissionSetName;
        this.sOnBehalfOfId = onBehalfOfId;
    }

    public void execute(QueueableContext context) {
        System.debug('queue execution.');
        string apiPermissionId = [Select Id from PermissionSet where name = 'API_Enabled_Permission'  limit 1].Id;
        string DocuSignPermissionId = [Select Id from PermissionSet where name = 'DocuSign_Sender'  limit 1].Id;
        List<PermissionSetAssignment> apiAssignmentList = [Select Id from PermissionSetAssignment Where permissionsetId =: apiPermissionId and assigneeId =:sUserId ];
        List<PermissionSetAssignment> DocuSignAssignmentList = [Select Id from PermissionSetAssignment Where permissionsetId =: DocuSignPermissionId and assigneeId =:sUserId ];
        if (sAction == 'add'){
            list<PermissionSetAssignment> addList = new list<PermissionSetAssignment>();
            if(apiAssignmentList.isEmpty()){                
                PermissionSetAssignment setA = new PermissionSetAssignment(permissionsetId = apiPermissionId ,assigneeId =sUserId, ExpirationDate = datetime.now().addminutes(3) );
        		addList.add(setA);
            }
            if(DocuSignAssignmentList.isEmpty()){                
                PermissionSetAssignment setB = new PermissionSetAssignment(permissionsetId = DocuSignPermissionId ,assigneeId =sUserId, ExpirationDate = datetime.now().addminutes(3) );
        		addList.add(setB);
            }
            if (!addList.isEmpty() && this.sOnBehalfOfId == null){
                try{                    
                    insert addList;
                }catch (Exception e){
                    EventBus.publish (new Docusign_Status__e (Status__c = 'Error', Message__c = Label.GC_CVA_Docusign_Error,Record_Id__c = sOppId));
                }
            }
            if(!Test.isRunningTest()){
                GC_CVA_Docusign_Scheduler docusignSchedule = new GC_CVA_Docusign_Scheduler(sOppId, sTemplateName, sOnBehalfOfId);
                System.enqueueJob(docusignSchedule);
            }
            
        }else {
            list<PermissionSetAssignment> deleteList = new list<PermissionSetAssignment>();
            if (!apiAssignmentList.isEmpty()){
                deleteList.addall(apiAssignmentList);
            }
            if (!DocuSignAssignmentList.isEmpty()){
                deleteList.addall(DocuSignAssignmentList);
            }
            delete deleteList;
            
        }
        
        
        
    }
}