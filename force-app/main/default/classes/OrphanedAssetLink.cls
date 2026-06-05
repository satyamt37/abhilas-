public class OrphanedAssetLink {
    
    public string assetId;
    public boolean isValidUser = false;  
    
    public OrphanedAssetLink(){
        if(apexPages.currentPage().getParameters() != null && ApexPages.currentPage().getParameters().get('assetId') != null)
            assetId = ApexPages.currentPage().getParameters().get('assetId');
        system.debug('************assetId: '+assetId);
        if(assetId != null && assetId != ''){
            String userIds = Label.OrphanedAssetLinkAccess;
            if(userIds != null){
                userIds = userIds.toLowerCase();
            }
            system.debug('************userIds: '+userIds);    
            
            String currentUserId = userinfo.getUserId(); 
            if(currentUserId != null){
                currentUserId = currentUserId.toLowerCase();
                if(currentUserId.length() == 18){
                    currentUserId = currentUserId.substring(0,currentUserId.length()-3);
                }
            }
            system.debug('************currentUserId: '+currentUserId);  
            
            isValidUser = userIds.contains(currentUserId);
            system.debug('************isValidUser: '+isValidUser);  
        }
        else{
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR, 'This functionality is for Assets.'));
        }
        
    }
    
    public pagereference processData(){
        if(isValidUser){
            return getAsset();
        }
        else{
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR, 'You do not have access to perform this operation. Please contact System Administrator.'));
        } 
        return null;
    }
    
    public pagereference getAsset(){
        List<Asset__c> assetList = new List<Asset__c>();
        
        assetList = [select id,Orphaned_Asset__c,Contract_Number__c,Account__c,Model__c,SOURCE__c from Asset__c where id = :assetId limit 1];
        
        if(assetList != null && assetList.size() > 0){
            if(assetList[0].Model__c != null &&  assetList[0].SOURCE__c != null){
                
                List<Contract_c__c> contractList = new List<Contract_c__c>();
                contractList = [select id,Account__c from Contract_c__c where name = :assetList[0].Model__c and SOURCE__c =: assetList[0].SOURCE__c limit 1];
                
                system.debug('********contractList: '+contractList);
                if(contractList != null && contractList.size() > 0){
                    assetList[0].Contract_Number__c = contractList[0].id;
                    assetList[0].Orphaned_Asset__c = true;
                    assetList[0].Account__c = contractList[0].Account__c;
                    try{
                        update assetList[0];
                        return new pagereference('/'+assetList[0].id);
                    }
                    catch(Exception e){
                        ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR, 'Error: '+e.getMessage()));
                    }
                    
                }
                else{
                    ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR, 'No Contract found basis Model and Source Database.'));
                }
                
            }
            else{
                ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR, 'Source database and Model is required for this functionality.'));
            }
        }
        else{
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR, 'This feature is unavailable for selected record.'));
        }
        return null;
    }
    
}