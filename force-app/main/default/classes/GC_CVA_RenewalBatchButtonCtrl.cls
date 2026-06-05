public without sharing class GC_CVA_RenewalBatchButtonCtrl {
    public static Boolean isTestBypass = false;
    
    @AuraEnabled  
    public static void executeBatch(Id opportunityId) {  
        if (opportunityId == null) {  
            throw new AuraHandledException('Opportunity ID is required.');  
        }  
 
        try {  
            String currentUserId = UserInfo.getUserId();  
 
            
            List<PermissionSet> apiPermissionList = [SELECT Id FROM PermissionSet WHERE Name = 'API_Enabled_Permission' with system_mode LIMIT 1];  
            List<PermissionSet> docusignPermissionList = [SELECT Id FROM PermissionSet WHERE Name = 'DocuSign_Sender' with system_mode LIMIT 1];  
 
            String apiPermissionId = apiPermissionList[0].Id;  
            String docusignPermissionId = docusignPermissionList[0].Id;  
 
            
            List<PermissionSetAssignment> existingAssignments = [  
                SELECT Id, PermissionSetId  
                FROM PermissionSetAssignment  
                WHERE AssigneeId = :currentUserId  
                AND PermissionSetId IN (:apiPermissionId, :docusignPermissionId) with system_mode
            ];  
 			
           
            if (!existingAssignments.isEmpty()) {  
               
                    
                    Database.delete(existingAssignments, false, System.AccessLevel.system_mode);  
                 
            }  
        
            
            List<PermissionSetAssignment> addList = new List<PermissionSetAssignment>();  
            addList.add(new PermissionSetAssignment(  
                PermissionSetId = apiPermissionId,  
                AssigneeId = currentUserId  
                
            ));  
 
            addList.add(new PermissionSetAssignment(  
                PermissionSetId = docusignPermissionId,  
                AssigneeId = currentUserId
                 
            ));  
 
            if (!addList.isEmpty()) {  
                Database.insert(addList, false, System.AccessLevel.system_mode);  
                 
            }  
 
            
            if (!Test.isRunningTest() || isTestBypass) { 
                
                Database.executeBatch(new GC_CVA_AutoRenewalBatch(opportunityId), 1);  
                
            }  
        } catch (Exception e) {  
            throw new AuraHandledException('Error: ' + e.getMessage());  
        }  
    }  
}