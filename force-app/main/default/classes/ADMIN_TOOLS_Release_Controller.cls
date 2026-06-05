public class ADMIN_TOOLS_Release_Controller {
    @AuraEnabled
    public static List<Map<String, String>> getAttachments(Id recID) {
        // Checking with Object and Type
        List<String> atts = new List<String>();
        List<Map<String, String>> items = new List<Map<String, String>>();
        
        
        list<ContentDocumentLink> lst=[Select ContentDocument.Id, ContentDocument.Title FROM ContentDocumentLink WHERE LinkedEntityId = :recID AND ContentDocument.FileExtension = 'csv' AND (NOT ContentDocument.Title like '%SFGEN%')];
        
        for(ContentDocumentLink att : lst){
            atts.add(String.valueOf(att.ContentDocument.Title));
            items.add(new Map<String, String>{'value' => att.ContentDocument.Id, 'label' => att.ContentDocument.Title});
        }
        system.debug('List of Attachments: '+atts);
        return items;
    }
    
    @AuraEnabled
    public static List<Map<String, String>> getReleases(Id recID) {
        // Checking with Object and Type
        List<String> rels = new List<String>();
        List<Map<String, String>> items = new List<Map<String, String>>();
        
        Date relDate = [Select Release__r.Release_Date__c FROM Release_Item__c WHERE Id = :recID].Release__r.Release_Date__c;
        if (relDate!=null){
            list<Release__c> lst=[Select Id, Name, Release_Date__c FROM Release__c WHERE Release_Date__c > :relDate ORDER BY Release_Date__c ASC];
            for(Release__c rel : lst){
                rels.add(String.valueOf(rel.Name));
                items.add(new Map<String, String>{'value' => rel.Id, 'label' => rel.Name + '  /  Release Date: ' + rel.Release_Date__c.format()});
            }
            system.debug('List of Attachments: '+ rels);
        }
        
        
        return items;
    }
    
    @AuraEnabled
    public static String getUserInfo(){      
        Id recUserId = UserInfo.getUserId(); 
        
        String userId = String.valueOf(recUserId);
        return userId;
    }
    
    @AuraEnabled
    public static String relItemTransfer(Id recID,Id relID, String strReason){
        String msgDel = compDelete(null,recID,'All');
        Release_Item__c relItem = [SELECT Transferred_Reasons__c, Transferred_Releases__c FROM Release_Item__c WHERE Id = :recID];
        String relName = [SELECT Name FROM Release__c WHERE Id=:relID].Name;
        
        if (msgDel != null){
            relItem.Id = recID;
            relItem.Release__c = relID;
            if (relItem.Transferred_Releases__c != null){
                relItem.Transferred_Reasons__c = relItem.Transferred_Reasons__c + '\n\n' + relName + '\n' + strReason;
                relItem.Transferred_Releases__c = relItem.Transferred_Releases__c + '\n' + relName;
                
            }else{
                relItem.Transferred_Reasons__c = relName + '\n' + strReason;
            	relItem.Transferred_Releases__c = relName;
            }
            update relItem;
        }
        
        return 'Transfer Complete';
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
        Id relCompRecTID = [Select Id From RecordType Where DeveloperName = 'Release_Component'].Id;
        //Id existCompRecTID = [Select Id From RecordType Where DeveloperName = 'Existing_Component'].Id;
        Id releaseID = [Select Release__c From Release_Item__c Where Id=:recID LIMIT 1].Release__c;
        List<Component__c> complist;
        List<Component__c> compListIDs = new List<Component__c>();
        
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
            Component__c comp = new Component__c();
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
            comp.RecordTypeId=relCompRecTID;
            comp.Release_Item__c = recID;
            
            compListIDs.add(comp);
        }
        insert compListIDs;
        for (Component__c c : compListIDs){
            string recordString = c.Id+','+c.Type__c+','+c.Name+','+c.File_Path__c+','+c.Object__c+','+c.RecordTypeId+','+c.Release_Item__c+'\n';
            compCSVFile = compCSVFile +recordString;
        }
        
        //system.debug( 'Comp List ' + compListIDs );
        msgCSVCreated = createCSV(recID,compCSVFile,'Not Test');        
        String compCompare = compCompareProcess(recID);
        return 'Completed';
        
    }    
    
    @AuraEnabled 
    public static String compCompareProcess(Id recID){
        //system.debug( 'Release ID ' + relID );
        Id relID = [Select Release__c FROM Release_Item__c WHERE Id=:recID].Release__c;
        
        
        
        List<Current_Component_Conflict__c> curCompConList = new List<Current_Component_Conflict__c>();
        List<Historical_Component_Conflict__c> histCompConList = new List<Historical_Component_Conflict__c>();
        List<Component__c> compUpdate = new List<Component__c>();
        
        List<Component__c> compListIDs = [SELECT Id, Release_Item__c, Release_Item__r.Release__c, Release_Item__r.Owner__c, Name, File_Path__c,Object__c,Change_Action__c, Conflict_Scanned__c FROM Component__c WHERE Release_Item__c=:recID AND Conflict_Scanned__c=FALSE AND Change_Action__c!='Created' LIMIT 200];
        List<Component__c> currentCompList = [SELECT Id, Release_Item__c, Release_Item__r.Release__c, Release_Item__r.Owner__c, Name, File_Path__c,Object__c FROM Component__c WHERE Release_Item__r.Release__c=:relID];
        List<Component__c> historicCompList = [SELECT Id, Release_Item__c, Release_Item__r.Release__c, Release_Item__r.Owner__c, Name, File_Path__c,Object__c FROM Component__c WHERE Release_Item__r.Release__c!=:relID];
        List<Admin_Activity_Component__c> admActListIDs = [SELECT Id, Admin_Activity__c, Admin_Activity__r.OwnerId, Name, File_Path__c,Object__c,Change_Action__c, Conflict_Scanned__c FROM Admin_Activity_Component__c];
        
        
        for (Component__c c : compListIDs){            
            for (Component__c comComp : currentCompList){
                if(c.Release_Item__c != comComp.Release_Item__c && c.Name == comComp.Name && c.Object__c == comComp.Object__c){
                    Current_Component_Conflict__c curCompCon = new Current_Component_Conflict__c();
                    curCompCon.Component__c = c.Id;
                    curCompCon.Release_Item__c = c.Release_Item__c;
                    curCompCon.Conflicted_Release_Item__c = comComp.Release_Item__c;
                    curCompCon.Conflicted_Owner__c = comComp.Release_Item__r.Owner__c;
                    curCompConList.add(curCompCon);
                    
                    c.Conflicted__c = TRUE;
                }
            }
            for(Component__c comComp : historicCompList){
                if(c.Name == comComp.Name && c.Object__c == comComp.Object__c){
                    Historical_Component_Conflict__c histCompCon = new Historical_Component_Conflict__c();
                    histCompCon.Component__c = c.Id;
                    histCompCon.Release_Item__c = c.Release_Item__c;
                    histCompCon.Historical_Release_Item__c = comComp.Release_Item__c;
                    histCompCon.Release__c = relID;
                    histCompCon.Conflicted_Release__c = comComp.Release_Item__r.Release__c;
                    histCompCon.Conflicted_Owner__c = comComp.Release_Item__r.Owner__c;
                    histCompConList.add(histCompCon);
                }
            }
            for(Admin_Activity_Component__c comComp : admActListIDs){
                if(c.Name == comComp.Name && c.Object__c == comComp.Object__c){
                    Historical_Component_Conflict__c histCompCon = new Historical_Component_Conflict__c();
                    histCompCon.Component__c = c.Id;
                    histCompCon.Release_Item__c = c.Release_Item__c;
                    histCompCon.Admin_Activity__c = comComp.Admin_Activity__c;
                    histCompCon.Release__c = relID;
                    histCompCon.Conflicted_Owner__c = comComp.Admin_Activity__r.OwnerId;
                    histCompConList.add(histCompCon);
                }
            }
            c.Conflict_Scanned__c = TRUE;
            compUpdate.add(c);                                                  
        }           
        if(curCompConList.size()!=0){
            insert curCompConList;
        }
        if(histCompConList.size()!=0){
            insert histCompConList;
        }
        if(compUpdate.size()!=0){
            Update compUpdate;
        }
        
        
        String Message = 'Completed';
        return Message;
    }
    
    @AuraEnabled 
    public static string genComps(Id relID){
        system.debug('Rel ID: '+String.valueOf(relID));
        
        string status = 'COMPLETE';
        String compCSVFile = 'TYPE,COMPONENT,FILE PATH,CHANGE ACTION,RELEASE,RELEASE ITEM,OWNER'+'\n' ;
        
        List<Component__c> compList = [SELECT Component_Name_Long__c,Type__c, File_Path__c, Change_Action__c,Release_Item__r.Name,Release_Item__r.Owner__r.Name,Release_Item__r.Release__r.Name FROM Component__c Where Release_Item__r.Release__c = :relID];
        if(compList.size()>0){
            for (Component__c c : compList){
                string recordString = c.Type__c+','+c.Component_Name_Long__c+','+c.File_Path__c+','+c.Change_Action__c+','+c.Release_Item__r.Release__r.Name+','+c.Release_Item__r.Name+','+c.Release_Item__r.Owner__r.Name+'\n';
                compCSVFile = compCSVFile +recordString;
            }
            String msgCSVCreated = createCSV(relID,compCSVFile,'Not Test');
        } else {
            status = 'No Components Found';            
        }
        
        
        return status;    
    }
    
    public static string createCSV(Id recID, String csvBlob, String createType){
        datetime myDateTime = datetime.now();
        string mydtstring = mydatetime.format();
        
        ContentVersion cv = new ContentVersion();
        if(createType=='TEST'){
            cv.Title = 'UploadedTest';
        }else{
            cv.Title = 'UploadedComps_SFGEN_'+ mydtstring;
        }       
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
    public static String compDelete(String compBlob, Id relItemID, String deleteType){
        system.debug( 'Rec: ' + relItemID);
        
        if(deleteType=='All'){
            List<Component__c> relItemCompList = [SELECT Id FROM Component__c WHERE Release_Item__c=:relItemID];
            system.debug( 'Comp List: ' + relItemCompList);
            
            list<ContentDocumentLink> fileList=[Select Id FROM ContentDocumentLink WHERE LinkedEntityId = :relItemID AND ContentDocument.FileExtension = 'csv' AND ContentDocument.Title like '%SFGEN%'];
            if (relItemCompList.size() != 0){
                delete relItemCompList;                
            }
            if (fileList.size() != 0){
                delete fileList;                
            }
        }
        
        return 'Deletion Complete';
        
    }
    
    @AuraEnabled 
    public static String relClose(Id relID){
        system.debug( 'Rec: ' + relID);
        
        List<Release_Item__c> relItemList = [SELECT Id FROM Release_Item__c WHERE Release__c=:relId];
        system.debug( 'Comp List: ' + relItemList);
        
        Release__c curRel = new Release__c(
            Id = relID,
            Status__c = 'Closed'
        );
        
        for (Release_Item__c r : relItemList){
            r.Status__c = 'Closed';            
        }
        
        update curRel;
        update relItemList;
        
        return 'Release Closed';
        
    }
    
}