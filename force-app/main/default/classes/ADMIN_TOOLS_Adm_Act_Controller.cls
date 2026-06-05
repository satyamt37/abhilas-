public WITH SHARING class ADMIN_TOOLS_Adm_Act_Controller {
    
    public class RecInfoWrapper{
        //Set return variables for field information
        @AuraEnabled
        public String recTypeId;
        @AuraEnabled
        public String userId;
        @AuraEnabled
        public String objName;
        @AuraEnabled
        public String queueId;
        @AuraEnabled
        public String changeNote;
        @AuraEnabled
        public String arBranch;
        @AuraEnabled
        public String arComLabel;
        @AuraEnabled
        public Integer adminDuration;
        
        @AuraEnabled
        public String recTypeName;
        @AuraEnabled
        public String recTransType;
        @AuraEnabled
        public Id recPrevOwner;
        @AuraEnabled
        public String recPrevOwnerName;
        @AuraEnabled
        public Id recNewOwner;
        @AuraEnabled
        public String recNewOwnerName;
        
        @AuraEnabled
        public Integer recAccountCount;
        @AuraEnabled
        public Integer recOpptsCount;
        @AuraEnabled
        public Integer recContactCount;
        @AuraEnabled
        public Integer recSalesToolsCount;
    }
    
    @AuraEnabled
    public static RecInfoWrapper getRecordInfo(string recID, string actionReq, string qType){
        System.debug('Record ID: '+recID);
        System.debug('Action: '+actionReq);
        RecInfoWrapper riw= new RecInfoWrapper();
        
        Id recUserId = UserInfo.getUserId();
        Integer userPerm = [SELECT count() FROM PermissionSetAssignment WHERE PermissionSet.Name = 'GIS_Salesforce_Cybersecurity_Access' AND AssigneeId = :recUserId WITH USER_MODE];
        Id recTypeId;
        Id qId;
        List<Group> qList;
        Admin_Activity__c adAct = new Admin_Activity__c();
        Release_Item__c relItem = new Release_Item__c();
        
        if(actionReq=='PAR'){
            if(userPerm>0){
                recTypeId = [Select Id From RecordType Where DeveloperName = 'GIS_Break_Glass_PAR'].Id;
                qId = [Select Id from Group where  Type = 'Queue' AND DEVELOPERNAME = 'GIS_Break_Glass_Alert'].Id;
            }else{
                recTypeId = [Select Id From RecordType Where DeveloperName = 'System_Admin_Access'].Id;
                qId = [Select Id from Group where  Type = 'Queue' AND DEVELOPERNAME = 'Admin_Access_Approval'].Id;  
            }
            
        }else if(actionReq=='SME'){
            recTypeId = [Select Id From RecordType Where DeveloperName = 'Question_for_SME'].Id;
            if(qType!=null){
                qList = new List<Group>([Select Id, Name from Group where  Type = 'Queue' AND DEVELOPERNAME LIKE 'SME_Queue%']);
                for(Group g :qlist){
                    if(g.Name.Contains(qType)){
                        qID=g.Id;                    
                    }          
                }
                
            }
        }else if(actionReq=='Request'){
            recTypeId = [Select Id From RecordType Where DeveloperName = 'Merge_Request'].Id;
            if(qType!=null){
                qList = new List<Group>([Select Id, Name from Group where  Type = 'Queue' AND DEVELOPERNAME LIKE 'SME_Queue%']);
                for(Group g :qlist){
                    if(g.Name.Contains(qType)){
                        qID=g.Id;                    
                    }          
                }
                
            }
        }
        
        
        String sObjName = Id.valueOf(recID).getSObjectType().getDescribe().getName();
        if(sObjName=='Admin_Activity__c'){
            adAct = [Select Notes_on_Changes__c, AutoRabit_Branch__c, AutoRabit_Commit_Label__c From Admin_Activity__c Where Id =:recID WITH USER_MODE];
            riw.changeNote = adAct.Notes_on_Changes__c;
            riw.arBranch = adAct.AutoRabit_Branch__c;
            riw.arComLabel = adAct.AutoRabit_Commit_Label__c;                    
        }else if(sObjName=='Release_Item__c'){
            relItem = [Select Notes_on_Changes__c, AutoRabit_Branch__c, AutoRabit_Commit_Label__c From Release_Item__c Where Id =:recID WITH USER_MODE];
            riw.changeNote = relItem.Notes_on_Changes__c;
            riw.arBranch = relItem.AutoRabit_Branch__c;
            riw.arComLabel = relItem.AutoRabit_Commit_Label__c;
        }
        
        
        riw.recTypeId = String.valueOf(recTypeId);
        riw.userId = String.valueOf(recUserId);
        riw.objName = sObjName;
        riw.queueId = String.valueOf(qId);
        
        //ALM 3826 - srodkc 
        //Make PAR admin length configurable by metadata; detect Sandboxes
        String sandboxName = DomainParser.parse(DomainCreator.getOrgMyDomainHostname()).getSandboxName();
        Boolean isSandbox = !String.isEmpty(sandboxName);
        PAR_Setting__mdt parSettings = [SELECT Prod_Admin_Duration__c, Sandbox_Admin_Duration__c FROM PAR_Setting__mdt WHERE DeveloperName='Admin_Requests' WITH USER_MODE LIMIT 1];       
        if(isSandbox){
            riw.adminDuration = parSettings.Sandbox_Admin_Duration__c.intValue();
        }
        else {
            riw.adminDuration = parSettings.Prod_Admin_Duration__c.intValue();
        }
        
        return riw;
    }
    
    @AuraEnabled
    public static RecInfoWrapper getAdmActRecordInfo(string recID){
        System.debug('Record ID: '+recID);
        RecInfoWrapper riw = new RecInfoWrapper();
        
        //Query the Meta Data Type using the provided field name
        Admin_Activity__c aaRecInfo = [SELECT RecordType.Name, Record_Transfer_Type__c, Previous_Record_Owner__c, New_Record_Owner__c,Previous_Record_Owner__r.Name, New_Record_Owner__r.Name FROM Admin_Activity__c where Id=:recID WITH USER_MODE];
        
        riw.recTypeName = aaRecInfo.RecordType.Name;
        riw.recTransType = aaRecInfo.Record_Transfer_Type__c;
        if(riw.recTransType =='All Records'){
            riw.recPrevOwner = aaRecInfo.Previous_Record_Owner__c;
            riw.recPrevOwnerName = aaRecInfo.Previous_Record_Owner__r.Name;
        } else{
            riw.recPrevOwner = aaRecInfo.Previous_Record_Owner__c;
            riw.recPrevOwnerName = 'MultiOwner';
        }
        
        riw.recNewOwner = aaRecInfo.New_Record_Owner__c;
        riw.recNewOwnerName = aaRecInfo.New_Record_Owner__r.Name;
        
        return riw;
    }
    
   /* @Future
    public static void updateParUser(String parAction, Id userID, DateTime reqStart, DateTime reqExpire, String reqProId, String prevProID, String reqPARID, Boolean userAFR){
        if(parAction=='Approve'){
            User updateUser = new User(
                Id = userID,
                Requested_Access_Start_Date_Time__c = reqStart,
                Requested_Access_Expiration_Date_Time__c = reqExpire,
                Requested_Access_Profile_ID__c = reqProId,
                Previous_Access_Profile_ID__c = prevProID,
                PAR_ID__c = reqPARID
            );
            update updateUser;
        }else {
            User updateUser = new User(
                Id = userID,
                ProfileId = Id.valueOf(prevProID),
                Requested_Access_Start_Date_Time__c = null,
                Requested_Access_Expiration_Date_Time__c = null,
                Requested_Access_Profile_ID__c = null,
                Previous_Access_Profile_ID__c = null,
                PAR_ID__c = null,
                Access_Flow_Running__c = false
            );
            update updateUser;
            
        }
    }*/
    @InvocableMethod
    public static List<String> InvokedActions(List<Id> PARID){                   
        System.debug('Object Type: '+PARID[0].getSobjectType());
        String objectType = String.valueOf(PARID[0].getSobjectType());
        If (PARID.size()!=0){
            String compCSVFile = 'ID,Date,User,Source,Namespace Prefix,Action,Display,Section,Delegate User'+'\n' ;
            Profile_Access_Request__c u = [SELECT Id,Requested_By__c,Requested_Access_Expiration_Date_Time__c,Requested_Access_Start_Date_Time__c FROM Profile_Access_Request__c WHERE Id = :PARID WITH USER_MODE];
            List<SetupAuditTrail> listSAT = [SELECT Action,CreatedByContext,CreatedById,CreatedBy.Name,CreatedByIssuer,CreatedDate,DelegateUser,Display,Id,ResponsibleNamespacePrefix,Section FROM SetupAuditTrail WHERE CreatedDate >= :u.Requested_Access_Start_Date_Time__c AND CreatedDate <= :u.Requested_Access_Expiration_Date_Time__c AND CreatedById = :u.Requested_By__c WITH USER_MODE];
            if(listSAT.size()!=0){
                for (SetupAuditTrail sat : listSAT){
                    string recordString = sat.Id+','+sat.CreatedDate+','+sat.CreatedBy.Name+','+sat.ResponsibleNamespacePrefix+','+sat.Action+','+sat.Display+','+sat.Section+','+sat.DelegateUser+'\n';
                    compCSVFile = compCSVFile +recordString;
                }
                String msgCSVCreated = createCSV(u.Id,compCSVFile,'userSAT');
            }            
            //updateParUser('Close',u.Id, null,null,null,u.Previous_Access_Profile_ID__c,null,null);
            
        } 
        
        return PARID;     
    }
    
    
    @AuraEnabled
    public static String getUserPerm(String actionReq, Boolean Test){
        String rtnMsg;
        integer permCount;
        Id recUserId = UserInfo.getUserId();
        System.debug('UserId: '+recUserId);
        System.debug('Action Req: '+actionReq);
        if(Test==null){
            Test=false;
        }
        
        if (actionReq == 'SME'){
            permCount= [SELECT count() FROM PermissionSetAssignment WHERE AssigneeId = :recUserId AND PermissionSet.Name = 'SME_Analyst' WITH USER_MODE];           
        }     
        
        
        System.debug('Perm Count: '+permCount);
        
        if (permCount>0||Test){
            rtnMsg = String.valueOf(recUserId);            
        }else{
            rtnMsg = 'Access Denied';
        }
        
        return rtnMsg;
        
    }
    @AuraEnabled
    public static String smeAction(Id recID,String actionStatus){
        Subject_Matter_Expert__c smeRec = new Subject_Matter_Expert__c();
        String msg;
        smeRec.Id = recID;
        if(actionStatus=='Resolve'){
            smeRec.Status__c = 'Resolved';
        }else{
            smeRec.Status__c = 'Canceled';            
        }
        if(smeRec.Status__c!=null){
            msg='SME ' + smeRec.Status__c;
            update as user smeRec;
        }        
        
        return msg;        
    }
    
    @AuraEnabled
    public static String parAction(Id recID,String actionType, Boolean Test){
        String rtnMsg;
        if(Test==null){
            Test=false;
        }
        
        Profile_Access_Request__c parRec = [SELECT Admin_Activity__c,Reviewed_By__c,Date_Approved__c,Id,IsDeleted,OwnerId,RecordTypeId,Release_Item__c,Requested_Access_Expiration_Date_Time__c,Requested_Access_Start_Date_Time__c,Requested_By__c,Status__c FROM Profile_Access_Request__c WHERE Id = :recID WITH USER_MODE];
        
        
        Id recUserId = UserInfo.getUserId();
        
        Id reqUserId = parRec.Requested_By__c;
        //User reqUser = [SELECT Id,PAR_ID__c,ProfileId,Previous_Access_Profile_ID__c FROM User WHERE Id = :reqUserId WITH USER_MODE];
        
        //Id sysAdminId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
        
        integer permCount= [SELECT count() FROM PermissionSetAssignment WHERE AssigneeId = :recUserId AND PermissionSet.Name = 'Profile_Access_Request_Approver' WITH USER_MODE];
        System.debug('Perm Count: '+permCount);
        
        //ALM 3826 - srodkc 
        //Make PAR admin length configurable by metadata; detect Sandboxes
        List<PAR_Setting__mdt> adminSettings = [SELECT Prod_Admin_Duration__c, 	Sandbox_Admin_Duration__c, Permission_Set__c
                                             FROM PAR_Setting__mdt
                                             WHERE DeveloperName='Admin_Requests' WITH USER_MODE
                                             LIMIT 1];
        List<PermissionSetAssignment> psa = [SELECT Id, PermissionSet.Label, AssigneeId FROM PermissionSetAssignment WHERE AssigneeId =: reqUserId and permissionset.Label =: adminSettings[0].Permission_Set__c WITH USER_MODE];
        Integer adminDuration;     
        String sandboxName = DomainParser.parse(DomainCreator.getOrgMyDomainHostname()).getSandboxName();
        if(!String.isEmpty(sandboxName)){
        	adminDuration = adminSettings[0].Sandbox_Admin_Duration__c.intValue();  
        }
        else{
            adminDuration = adminSettings[0].Prod_Admin_Duration__c.intValue();
        }
        
        if(actionType == 'Approve'){
            if (permCount>0||Test){
                if (psa.isEmpty()){
                    parRec.Status__c = 'Approved';
                    parRec.Reviewed_By__c=recUserId;
                    parRec.Date_Approved__c = Date.today();
                    
                    //reqUser.PAR_ID__c = parRec.Id;
                    if (parRec.Requested_Access_Start_Date_Time__c<DateTime.now()){
                        //reqUser.Requested_Access_Start_Date_Time__c = DateTime.now();
                        //reqUser.Requested_Access_Expiration_Date_Time__c = DateTime.now().addDays(adminDuration);
                        parRec.Requested_Access_Expiration_Date_Time__c = DateTime.now().addDays(adminDuration);
                        parRec.Actual_Access_Start_Date_Time__c = DateTime.now();
                    }else{
                        //reqUser.Requested_Access_Start_Date_Time__c = parRec.Requested_Access_Start_Date_Time__c;
                        //reqUser.Requested_Access_Expiration_Date_Time__c = parRec.Requested_Access_Expiration_Date_Time__c;
                        parRec.Actual_Access_Start_Date_Time__c = parRec.Requested_Access_Start_Date_Time__c;
                    }
                    //reqUser.Previous_Access_Profile_ID__c=String.valueOf(reqUser.ProfileId);
                    //reqUser.Requested_Access_Profile_ID__c=String.valueOf(sysAdminId);
                    //reqUser.PAR_ID__c = String.valueOf(parRec.Id);
                    
                    
                    update as user parRec;
                    
                    //updateParUser(actionType,reqUser.Id, reqUser.Requested_Access_Start_Date_Time__c,reqUser.Requested_Access_Expiration_Date_Time__c,reqUser.Requested_Access_Profile_ID__c,reqUser.Previous_Access_Profile_ID__c,reqUser.PAR_ID__c,null);
                    
                    rtnMsg = 'Request Approved';
                }else{
                    rtnMsg = 'User has alread been approved for Admin Access!';
                }
                
            }else{
                rtnMsg = 'You do not have the right access to Approve this request.';
            }
            
        }else if(actionType == 'Deny'){
            if (permCount>0||Test){
                if (parRec.Status__c!='Approved'){
                    parRec.Status__c = 'Denied';
                    parRec.Reviewed_By__c=recUserId;
                    
                    update as user parRec;
                    rtnMsg = 'Request Denied';
                }else{
                    rtnMsg = 'Approved Request cannot be denied, only canceled!';
                }
                
                
                
            }else{
                rtnMsg = 'You do not have the right access to Deny this request.';
            }
            
        }else if(actionType == 'Complete'){
            if (parRec.Status__c!='Approved'){
                rtnMsg = 'Only Approved Requests can be completed!';
            }else{
                //System.debug('User PAR ID: '+reqUser.PAR_ID__c);
                System.debug('PAR ID: '+String.valueOf(parRec.Id));
                //if(reqUser.PAR_ID__c == String.valueOf(parRec.Id)){
                    //reqUser.ProfileId = reqUser.Previous_Access_Profile_ID__c;
                    //reqUser.Requested_Access_Start_Date_Time__c = null;
                    //reqUser.Requested_Access_Expiration_Date_Time__c = null;
                    //reqUser.Previous_Access_Profile_ID__c=null;
                    //reqUser.Requested_Access_Profile_ID__c=null;
                    //reqUser.PAR_ID__c = null;
                    //reqUser.Access_Flow_Running__c = false;
                    
                    parRec.Status__c = 'Completed';
                    
                    update as user parRec;
                    //updateParUser(actionType,reqUser.Id,null,null,null,reqUser.Previous_Access_Profile_ID__c,null,false);
                    List<Id> parId = new List<Id>();
                    parId.add(parRec.Id);
                    InvokedActions(parId);
                //}
                rtnMsg = 'Request Completed';
            }
            
        }else{
            if (parRec.Status__c=='Denied' || parRec.Status__c=='Completed'){
                rtnMsg = 'Denied or Completed requests cannot be canceled!';
            }else{
                //System.debug('User PAR ID: '+reqUser.PAR_ID__c);
                System.debug('PAR ID: '+String.valueOf(parRec.Id));
                //if(reqUser.PAR_ID__c == String.valueOf(parRec.Id)){
                    //reqUser.ProfileId = reqUser.Previous_Access_Profile_ID__c;
                    //reqUser.Requested_Access_Start_Date_Time__c = null;
                    //reqUser.Requested_Access_Expiration_Date_Time__c = null;
                    //reqUser.Previous_Access_Profile_ID__c=null;
                    //reqUser.Requested_Access_Profile_ID__c=null;
                    //reqUser.PAR_ID__c = null;
                    //reqUser.Access_Flow_Running__c = false;
                    
                    parRec.Status__c = 'Canceled';
                    
                    //update as user parRec;
                    //updateParUser(actionType,reqUser.Id,null,null,null,reqUser.Previous_Access_Profile_ID__c,null,false);
                    List<Id> parId = new List<Id>();
                    parId.add(parRec.Id);
                    InvokedActions(parId);
                //}else{
                    //parRec.Status__c = 'Canceled';
                    update as user parRec;
                //}
                rtnMsg = 'Request Canceled';
            }
            
        }
        
        return rtnMsg;
    }
    
    @AuraEnabled
    public static List<Map<String, String>> getAttachments(Id recID) {
        // Checking with Object and Type
        List<String> atts = new List<String>();
        List<Map<String, String>> items = new List<Map<String, String>>();
        
        
        list<ContentDocumentLink> lst=[Select ContentDocument.Id, ContentDocument.Title FROM ContentDocumentLink WHERE LinkedEntityId = :recID AND ContentDocument.FileExtension = 'csv' AND (NOT ContentDocument.Title like '%SFGEN%') WITH USER_MODE];
        
        for(ContentDocumentLink att : lst){
            atts.add(String.valueOf(att.ContentDocument.Title));
            items.add(new Map<String, String>{'value' => att.ContentDocument.Id, 'label' => att.ContentDocument.Title});
        }
        system.debug('List of Attachments: '+atts);
        return items;
    }
    
    @AuraEnabled
    public static String importCSV(Id recID,Id docID, String listType, String subComp){
        system.debug( 'Rec: ' + recID);
        system.debug( 'Doc ID: ' + docID);
        system.debug( 'List Type: ' + listType);
        system.debug( 'Sub Comp: ' + subComp);
        
        Blob csvFileBody;
        String compString;
        String[] csvFileLines;
        
        List<Admin_Activity_Component__c> complist;
        List<Admin_Activity_Component__c> compListIDs = new List<Admin_Activity_Component__c>();
        
        Integer index;
        
        //List of comps for Blob for CSV creation
        String compCSVFile = 'ID,TYPE__C,NAME,FILE_PATH__C,OBJECT__C,RECORDTYPEID,RELEASE_ITEM__C'+'\n' ;
        String msgCSVCreated;
        system.debug( 'listType: ' + listType);
        
        if(listType=='CSV'){
            csvFileBody = [SELECT VersionData FROM ContentVersion WHERE ContentDocumentId = :docID LIMIT 1].VersionData;
            //system.debug( 'Version Data: ' + csvFileBody );
            // Read CSV file body and store it in variable
            compString = csvFileBody.toString();
            //system.debug( 'CSV: ' + csvAsString );
            
            index=1;            
        }else{
            compString=subComp;
            system.debug( 'comp string: ' + subComp);
            index=0;
        }  
        
        // Split CSV String to lines
        csvFileLines = compString.split('\n');
        //system.debug( 'CSV Lines: ' + csvFileLines );
        
        system.debug( 'Index: ' + index);
        
        // Iterate CSV file lines and retrieve one column at a time.
        for(Integer i=index;i < csvFileLines.size(); i++){
            Admin_Activity_Component__c comp = new Admin_Activity_Component__c();
            String[] csvRecordData = csvFileLines[i].split(',');
            comp.Type__c = csvRecordData[0];
            //system.debug( 'Type: ' + comp.Type__c );
            
            comp.Component_Name_Long__c = csvRecordData[1];
            
            comp.File_Path__c = csvRecordData[2];
            //system.debug( 'File Path: ' + comp.File_Path__c );  
            
            String[] filePath = csvRecordData[2].split('/');
            if(filePath[1]=='objects'){
                String[] objName = filePath[2].split('\\.');
                comp.Object__c = objName[0];
                String[] compName = csvRecordData[1].split('\\.');
                system.debug( 'Object FP: ' + compName);
                if(compName.size()==1){
                    comp.Name = compName[0];
                }else{
                    comp.Name = compName[1];
                }        
            }else if(filePath[1]=='layouts'){
                String[] objName = filePath[2].split('-',2);
                comp.Object__c = objName[0];
                String[] compName = objName[1].split('\\.');
                comp.Name = compName[0];
            }else if(csvRecordData[0]=='Button' || csvRecordData[0]=='CustomMetadata' || csvRecordData[0]=='WorkflowAlert' || csvRecordData[0]=='WorkflowRule'){
                String[] compName = csvRecordData[1].split('\\.');
                comp.Object__c = compName[0];
                comp.Name = compName[1];
            }else {
                comp.Object__c = csvRecordData[0];
                comp.Name = csvRecordData[1];                
            }
            
            system.debug('Action: ' + csvRecordData[3]);
            comp.Change_Action__c=csvRecordData[3];
            comp.Admin_Activity__c = recID;
            
            compListIDs.add(comp);
        }
        insert as user compListIDs;
        for (Admin_Activity_Component__c c : compListIDs){
            string recordString = c.Id+','+c.Type__c+','+c.Name+','+c.File_Path__c+','+c.Object__c+','+c.Admin_Activity__c+'\n';
            compCSVFile = compCSVFile +recordString;
        }
        
        //system.debug( 'Comp List ' + compListIDs );
        msgCSVCreated = createCSV(recID,compCSVFile,'Not Test');        
        String compCompare = compCompareProcess(recID);
        return 'Completed';
        
    }    
    
    @AuraEnabled 
    public static String compCompareProcess(Id recID){
        
        List<Historical_Component_Conflict__c> histCompConList = new List<Historical_Component_Conflict__c>();
        List<Admin_Activity_Component__c> compUpdate = new List<Admin_Activity_Component__c>();
        
        List<Admin_Activity_Component__c> compListIDs = [SELECT Id, Admin_Activity__c, Admin_Activity__r.OwnerId, Name, File_Path__c,Object__c,Change_Action__c, Conflict_Scanned__c FROM Admin_Activity_Component__c WHERE Admin_Activity__c=:recID AND Conflict_Scanned__c=FALSE AND Change_Action__c!='Created' WITH USER_MODE LIMIT 200];
        List<Component__c> relCompList = [SELECT Id, Release_Item__c, Release_Item__r.Release__c, Release_Item__r.Owner__c, Name, File_Path__c,Object__c FROM Component__c WITH USER_MODE];
        
        
        for (Admin_Activity_Component__c c : compListIDs){            
            for(Component__c comComp : relCompList){
                if(c.Name == comComp.Name && c.Object__c == comComp.Object__c){
                    Historical_Component_Conflict__c histCompCon = new Historical_Component_Conflict__c();
                    histCompCon.Admin_Activity_Component__c = c.Id;
                    histCompCon.Admin_Activity__c = c.Admin_Activity__c;
                    histCompCon.Component__c = comComp.Id;
                    histCompCon.Historical_Release_Item__c = comComp.Release_Item__c;
                    histCompCon.Conflicted_Release__c = comComp.Release_Item__r.Release__c;
                    histCompCon.Conflicted_Owner__c = comComp.Release_Item__r.Owner__c;
                    histCompConList.add(histCompCon);
                }
            }
            c.Conflict_Scanned__c = TRUE;
            compUpdate.add(c);                                                  
        }
        
        if(histCompConList.size()!=0){
            insert as user histCompConList;
        }
        if(compUpdate.size()!=0){
            system.debug('~~~ comp '+compUpdate);
            //Update as user compUpdate;
            SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, compUpdate);
            update securityDecisionOCAUpdate.getRecords();
        }
        
        
        String Message = 'Completed';
        return Message;
    }
    
    public static string createCSV(Id recID, String csvBlob, String createType){
        datetime myDateTime = datetime.now();
        string mydtstring = mydatetime.format();
        
        ContentVersion cv = new ContentVersion();
        if(createType=='TEST'){
            cv.Title = 'UploadedTest';
        }else if(createType=='userSAT'){
            cv.Title = 'SetupAuditTrailExtract_'+ mydtstring;
        }else{
            cv.Title = 'UploadedComps_SFGEN_'+ mydtstring;
        }      
        cv.PathOnClient = cv.Title +'.csv';
        cv.VersionData = Blob.valueOf(csvBlob);
        cv.ContentLocation = 'S';
        insert as user cv;
        Id csvID = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv.Id].ContentDocumentId;
        
        system.debug('ConDocID: '+String.valueOf(csvID));
        system.debug('ConVerID: '+String.valueOf(cv.Id));
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = csvID;
        cdl.LinkedEntityId = recID;
        insert as user cdl;
        
        string status = 'COMPLETE';
        return status;    
    }
    
    @AuraEnabled 
    public static String compDelete(String compBlob, Id relItemID, String deleteType){
        system.debug( 'Rec: ' + relItemID);
        
        if(deleteType=='All'){
            List<Admin_Activity_Component__c> relItemCompList = [SELECT Id FROM Admin_Activity_Component__c WHERE Admin_Activity__c=:relItemId WITH USER_MODE];
            List<Historical_Component_Conflict__c> hisItemCompList = [SELECT Id FROM Historical_Component_Conflict__c WHERE Admin_Activity__c=:relItemId WITH USER_MODE];
            system.debug( 'Comp List: ' + relItemCompList);
            
            list<ContentDocumentLink> fileList=[Select Id FROM ContentDocumentLink WHERE LinkedEntityId = :relItemID AND ContentDocument.FileExtension = 'csv' AND ContentDocument.Title like '%SFGEN%' WITH USER_MODE];
            
            delete as user relItemCompList;
            delete as user hisItemCompList;
            delete as user fileList;
        }
        
        return 'Deletion Complete';
        
    }
    
    /*
* Placeholder for User Record Transfer Code for July Release
* 
@AuraEnabled
public static List<String> getAttachments(Id recID) {
// Checking with Object and Type
List<String> atts = new List<String>();

list<ContentDocumentLink> lst=[Select ContentDocument.Title FROM ContentDocumentLink WHERE LinkedEntityId = :recID AND ContentDocument.FileExtension = 'csv'];

for(ContentDocumentLink att : lst){
atts.add(String.valueOf(att.ContentDocument.Title));
}
system.debug('List of Attachments: '+atts);
return atts;
}
public static List<Account> getAccounts(Id userID) {
// Checking with Object and Type
list<Account> userAccounts = [SELECT Id, Account_Manager__c FROM Account where Account_Manager__c=:userID];
return userAccounts;
}
public static List<Opportunity> getOppts(Id userID) {
// Checking with Object and Type
list<Opportunity> userOppts = [SELECT Id, OwnerId FROM Opportunity where OwnerId=:userID AND (NOT StageName LIKE '%Closed%')];
return userOppts;
}
public static List<Contact> getContacts(Id userID) {
// Checking with Object and Type
list<Contact> userContacts = [SELECT Id, OwnerId FROM Contact where OwnerId=:userID];
return userContacts;
}
public static List<Account_Mgmt__c> getSalesTools(Id userID) {
// Checking with Object and Type
list<Account_Mgmt__c> userSalesTools = [SELECT Id, Territory_Manager__c FROM Account_Mgmt__c where Territory_Manager__c=:userID];
return userSalesTools;
}
public class RecInfoWrapper{
@AuraEnabled
public String recTypeName;
@AuraEnabled
public String recTransType;
@AuraEnabled
public Id recPrevOwner;
@AuraEnabled
public String recPrevOwnerName;
@AuraEnabled
public Id recNewOwner;
@AuraEnabled
public String recNewOwnerName;

@AuraEnabled
public Integer recAccountCount;
@AuraEnabled
public Integer recOpptsCount;
@AuraEnabled
public Integer recContactCount;
@AuraEnabled
public Integer recSalesToolsCount;
}

@AuraEnabled
public static RecInfoWrapper getRecInfo(Id recID){
RecInfoWrapper riw = new RecInfoWrapper();

//Query the Meta Data Type using the provided field name
Admin_Activity__c aaRecInfo = [SELECT RecordType.Name, Record_Transfer_Type__c, Previous_Record_Owner__c, New_Record_Owner__c,Previous_Record_Owner__r.Name, New_Record_Owner__r.Name FROM Admin_Activity__c where Id=:recID];

riw.recTypeName = aaRecInfo.RecordType.Name;
riw.recTransType = aaRecInfo.Record_Transfer_Type__c;
if(riw.recTransType =='All Records'){
riw.recPrevOwner = aaRecInfo.Previous_Record_Owner__c;
riw.recPrevOwnerName = aaRecInfo.Previous_Record_Owner__r.Name;
} else{
riw.recPrevOwner = aaRecInfo.Previous_Record_Owner__c;
riw.recPrevOwnerName = 'MultiOwner';
}

riw.recNewOwner = aaRecInfo.New_Record_Owner__c;
riw.recNewOwnerName = aaRecInfo.New_Record_Owner__r.Name;

return riw;
}

@AuraEnabled
public static RecInfoWrapper getAllRecords(Id userID,String userName, Id recID){
RecInfoWrapper riw = new RecInfoWrapper();
system.debug('recAccountCount: '+String.valueOf(userID));
String msgCSVCreated;
//Query the records to be moved
list<Account> userAccounts = getAccounts(userID);
if(userAccounts.Size()!=0){
String header = 'Id,Account_Manager__c \n';
String accountCSVFile = header ;
for(Account a: userAccounts){
string recordString = '"'+a.Id+'","'+a.Account_Manager__c +'"\n';
accountCSVFile = accountCSVFile +recordString;
}
msgCSVCreated = createCSV(userName,recID,accountCSVFile,'Account_Old');
}

list<Opportunity> userOppts = getOppts(userID);
if(userOppts.Size()!=0){
String header = 'Id,OwnerId \n';
String opptsCSVFile = header ;
for(Opportunity o: userOppts){
string recordString = '"'+o.Id+'","'+o.OwnerId +'"\n';
opptsCSVFile = opptsCSVFile +recordString;
}
msgCSVCreated = createCSV(userName,recID,opptsCSVFile,'Opportunity_Old');
}

list<Contact> userContacts = getContacts(userID);
if(userContacts.Size()!=0){
String header = 'Id,OwnerId \n';
String contactCSVFile = header ;
for(Contact c: userContacts){
string recordString = '"'+c.Id+'","'+c.OwnerId +'"\n';
contactCSVFile = contactCSVFile +recordString;
}
msgCSVCreated = createCSV(userName,recID,contactCSVFile,'Contact_Old');
}

list<Account_Mgmt__c> userSalesTools = getSalesTools(userID);        
if(userSalesTools.Size()!=0){
String header = 'Id,Territory_Manager__c \n';
String salestoolCSVFile = header ;
for(Account_Mgmt__c am: userSalesTools){
string recordString = '"'+am.Id+'","'+am.Territory_Manager__c +'"\n';
salestoolCSVFile = salestoolCSVFile +recordString;
}
msgCSVCreated = createCSV(userName,recID,salestoolCSVFile,'Sales_Tools_Old');
}

riw.recAccountCount = userAccounts.Size();
riw.recOpptsCount = userOppts.Size();
riw.recContactCount = userContacts.Size();
riw.recSalesToolsCount = userSalesTools.Size();
system.debug('recAccountCount: '+String.valueOf(riw.recAccountCount));
system.debug('recOpptsCount: '+String.valueOf(riw.recOpptsCount));
system.debug('recContactCount: '+String.valueOf(riw.recContactCount));
system.debug('recSalesToolsCount: '+String.valueOf(riw.recSalesToolsCount));
return riw;
}

public static string createCSV(String userName,Id recID, String csvBlob,String csvObject){
ContentVersion cv = new ContentVersion();
cv.Title = userName +'_'+ csvObject;
cv.PathOnClient = cv.Title +'.csv';
cv.VersionData = Blob.valueOf(csvBlob);
cv.ContentLocation = 'S';
insert cv;
Id csvID = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv.Id].ContentDocumentId;

system.debug('ConDocID: '+String.valueOf(csvID));
system.debug('ConVerID: '+String.valueOf(cv.Id));
ContentDocumentLink cdl = new ContentDocumentLink();
cdl.ContentDocumentId = csvID;
cdl.LinkedEntityId = recID;
insert cdl;

string status = 'COMPLETE';
return status;    
}

@AuraEnabled
public static List<Account> importCSV(String strTitle, Id recID){
Blob csvFileBody;
String csvAsString;
String[] csvFileLines;
List<account> accountList;
List<account> accountListComplete;

Id cdID=[Select ContentDocument.Id FROM ContentDocumentLink WHERE LinkedEntityId = :recID AND ContentDocument.FileExtension = 'csv' AND ContentDocument.Title = :strTitle LIMIT 1].Id;

csvFileBody = [SELECT VersionData FROM ContentVersion WHERE ContentDocumentId = :cdID LIMIT 1].VersionData;

// Read CSV file body and store it in variable
csvAsString = csvFileBody.toString();

// Split CSV String to lines
csvFileLines = csvAsString.split('\n');

// Iterate CSV file lines and retrieve one column at a time.
for(Integer i=1; i < csvFileLines.size(); i++){
Account accObj = new Account() ;
String[] csvRecordData = csvFileLines[i].split(',');
accObj.id = csvRecordData[0];
accountList.add(accObj);
}

if(accountlist.Size()!=0){
for (Account a: accountList){
List<Account> acctTemp = [SELECT Id, Account_Manager__c FROM Account where Account_Manager__c=:a.Id];
for (Account acct: acctTemp){
accountListComplete.add(acct);
}
}
}

system.debug('Import Account List: '+accountListComplete);
return accountListComplete;
}

@AuraEnabled
public static String transferRecs(Id userOldID,Id userNewID,String userOldName,String userNewName,Id recID){
String msgCSVCreated;

//Query the records to be moved
list<Account> userAccounts = getAccounts(userOldID);
if(userAccounts.Size()!=0){
for (Account a: userAccounts){
a.Account_Manager__c = userNewID;                
}
Database.SaveResult[] srAccountList = Database.update(userAccounts, false);

String accountSuccessCSVFile ='';

String accountErrorCSVFile = '';
for (Integer i = 0; i < userAccounts.size(); i++){
Database.SaveResult sr = srAccountList[i];
Account result = userAccounts[i];
if (!sr.isSuccess()) {
string recordString = '"'+result.Id+'","'+result.Account_Manager__c+'","'+'SUCCESS' +'"\n';
accountSuccessCSVFile = accountSuccessCSVFile +recordString;
}else{ 
System.debug(result.Id);
for(Database.Error err : sr.getErrors()) {
string recordString = '"'+result.Id+'","'+result.Account_Manager__c+'","'+err.getMessage() +'"\n';
accountErrorCSVFile = accountErrorCSVFile +recordString;
}
}
}
if(accountSuccessCSVFile!=''){
String successHeader = 'Id,Account_Manager__c,Status \n';
accountSuccessCSVFile = successHeader + accountSuccessCSVFile;
msgCSVCreated = createCSV(userNewName,recID,accountSuccessCSVFile,'Account_Success');
}
if(accountErrorCSVFile!=''){
String errorHeader = 'Id,Account_Manager__c,Error \n';
accountErrorCSVFile = errorHeader + accountErrorCSVFile;
msgCSVCreated = createCSV(userOldName,recID,accountErrorCSVFile,'Account_Errors');
}
}

list<Opportunity> userOppts = getOppts(userOldID);
if(userOppts.Size()!=0){
for (Opportunity o: userOppts){
o.OwnerId = userNewID;                
}
Database.SaveResult[] srOpptsList = Database.update(userOppts, false);
String opptSuccessCSVFile = '' ;
String opptErrorCSVFile = '' ;

for (Integer i = 0; i < userOppts.size(); i++){
Database.SaveResult sr = srOpptsList[i];
Opportunity result = userOppts[i];
System.debug(result.Id);
if (!sr.isSuccess()) {
string recordString = '"'+result.Id+'","'+result.OwnerId+'","'+'SUCCESS' +'"\n';
opptSuccessCSVFile = opptSuccessCSVFile +recordString;
}else{ 
System.debug(result.Id);
for(Database.Error err : sr.getErrors()) {
string recordString = '"'+result.Id+'","'+result.OwnerId+'","'+err.getMessage() +'"\n';
opptErrorCSVFile = opptErrorCSVFile +recordString;
}
}
}
if(opptSuccessCSVFile!=''){
String successHeader = 'Id,Account_Manager__c,Status \n';
opptSuccessCSVFile = successHeader + opptSuccessCSVFile;
msgCSVCreated = createCSV(userNewName,recID,opptSuccessCSVFile,'Oppts_Success');
}
if(opptErrorCSVFile!=''){
String errorHeader = 'Id,OwnerId,Error \n';
opptErrorCSVFile = errorHeader + opptErrorCSVFile;
msgCSVCreated = createCSV(userOldName,recID,opptErrorCSVFile,'Oppts_Errors');
}            
}

list<Contact> userContacts = getContacts(userOldID);
if(userContacts.Size()!=0){
for (Contact c: userContacts){
c.OwnerId = userNewID;                
}
Database.SaveResult[] srContactsList = Database.update(userContacts, false);
String header = 'Id,OwnerId,Error \n';
String conErrorCSVFile = header ;
for (Integer i = 0; i < userContacts.size(); i++){
Database.SaveResult sr = srContactsList[i];
Contact result = userContacts[i];
System.debug(result.Id);
for(Database.Error err : sr.getErrors()) {
string recordString = '"'+result.Id+'","'+result.OwnerId+'","'+err.getMessage() +'"\n';
conErrorCSVFile = conErrorCSVFile +recordString;
}   
}
msgCSVCreated = createCSV(userOldName,recID,conErrorCSVFile,'Contact_Errors');
}

list<Account_Mgmt__c> userSalesTools = getSalesTools(userOldID);        
if(userSalesTools.Size()!=0){
for (Account_Mgmt__c st: userSalesTools){
st.Territory_Manager__c = userNewID;                
}
Database.SaveResult[] srAccountList = Database.update(userSalesTools, false);
String header = 'Id,Territory_Manager__c,Error \n';
String salestoolErrorCSVFile = header ;
for (Integer i = 0; i < userSalesTools.size(); i++){
Database.SaveResult sr = srAccountList[i];
Account_Mgmt__c result = userSalesTools[i];
System.debug(result.Id);
for(Database.Error err : sr.getErrors()) {
string recordString = '"'+result.Id+'","'+result.Territory_Manager__c+'","'+err.getMessage() +'"\n';
salestoolErrorCSVFile = salestoolErrorCSVFile +recordString;
}   
}
msgCSVCreated = createCSV(userOldName,recID,salestoolErrorCSVFile,'Sales_Tools_Errors');
}
return 'riw';
}

@AuraEnabled
public static RecInfoWrapper getSelectRecords(String csvName,Id recID){
system.debug('Made it to SelectRecords');
system.debug('Import Account List: '+csvName);
RecInfoWrapper riw = new RecInfoWrapper();
String msgCSVCreated;
List<account> accountlist = importCSV(csvName, recID);
List<opportunity> opptlist;
List<contact> contactlist;
List<Account_Mgmt__c> salestoolslist;


system.debug('Import Account List: '+accountlist);
if(accountlist.Size()!=0){
for (Account a: accountlist){
List<opportunity> opptTemp = [SELECT Id, OwnerId FROM Opportunity where AccountId=:a.Id AND (NOT StageName LIKE '%Closed%')];
for (Opportunity o: opptTemp){
opptlist.add(o);
}

List<contact> contactTemp =  [SELECT Id, OwnerId FROM Contact where AccountId=:a.Id];           
for (Contact c: contactTemp){
contactlist.add(c);
}

List<Account_Mgmt__c> stTemp = [SELECT Id, Territory_Manager__c FROM Account_Mgmt__c where Account__c=:a.Id];
for (Account_Mgmt__c st: stTemp){
salestoolslist.add(st);
}            
}

String header = 'Id,Account_Manager__c \n';
String accountCSVFile = header ;
for(Account a: accountlist){
string recordString = '"'+a.Id+'","'+a.Account_Manager__c +'"\n';
accountCSVFile = accountCSVFile +recordString;
}
msgCSVCreated = createCSV('MultiOwner',recID,accountCSVFile,'Account_Old');
}

if(opptlist.Size()!=0){
String header = 'Id,OwnerId \n';
String opptsCSVFile = header ;
for(Opportunity o: opptlist){
string recordString = '"'+o.Id+'","'+o.OwnerId +'"\n';
opptsCSVFile = opptsCSVFile +recordString;
}
msgCSVCreated = createCSV('MultiOwner',recID,opptsCSVFile,'Opportunity_Old');
}

if(contactlist.Size()!=0){
String header = 'Id,OwnerId \n';
String contactCSVFile = header ;
for(Contact c: contactlist){
string recordString = '"'+c.Id+'","'+c.OwnerId +'"\n';
contactCSVFile = contactCSVFile +recordString;
}
msgCSVCreated = createCSV('MultiOwner',recID,contactCSVFile,'Contact_Old');
}

if(salestoolslist.Size()!=0){
String header = 'Id,Territory_Manager__c \n';
String salestoolCSVFile = header ;
for(Account_Mgmt__c am: salestoolslist){
string recordString = '"'+am.Id+'","'+am.Territory_Manager__c +'"\n';
salestoolCSVFile = salestoolCSVFile +recordString;
}
msgCSVCreated = createCSV('MultiOwner',recID,salestoolCSVFile,'Sales_Tools_Old');
}

riw.recAccountCount = accountlist.Size();
riw.recOpptsCount = opptlist.Size();
riw.recContactCount = contactlist.Size();
riw.recSalesToolsCount = salestoolslist.Size();

return riw;
}
*/
    
}