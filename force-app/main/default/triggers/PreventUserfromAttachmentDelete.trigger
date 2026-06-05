trigger PreventUserfromAttachmentDelete on Attachment (before delete) {
Id sysadmin = [Select Id from Profile where Name = 'System Administrator' limit 1].Id ;
Id btadmin = [Select Id from Profile where Name like 'Delegated Admin%BT%' limit 1].Id ;
List<PermissionSetAssignment> assignment = [SELECT PermissionSetId FROM PermissionSetAssignment WHERE AssigneeId= :UserInfo.getUserId() AND PermissionSet.Name = 'Attachment_Delete_Permission' LIMIT 1];
    if(assignment.size()<=0){
          for(Attachment n : trigger.old){
            if(UserInfo.getProfileId() !=sysadmin && UserInfo.getProfileId() !=btadmin){
                  n.addError('Attachment Records cannot be deleted. Please contact system administrator');
                 return; 
             } 
          } 
    }

  }