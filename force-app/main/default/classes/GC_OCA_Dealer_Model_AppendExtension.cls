//Adding this as part of story #56454 changes(Krishna Sanka)
 //Created Date: March 2025
public with sharing class GC_OCA_Dealer_Model_AppendExtension {

  // Property declaration
 public Online_Credit_Application__c  currentOCA {get; set; }
 public String contentVersionId {get; set; }
 public string Accepted_Agreement = 'Dealer Terms Accepted';
 public string Agreement_Accepted = 'AgreementAccepted';
 public String contentDistributionUrl {get; set; }

    public GC_OCA_Dealer_Model_AppendExtension(ApexPages.StandardController controller) {
       currentOCA  =(Online_Credit_Application__c) controller.getRecord();
      // getContentVersionId();

    }
    
   

   public void getContentVersionId() {
    if (currentOCA == null || currentOCA.dealer_name__c == null) {
       // System.debug('ERROR: currentOCA or Dealer ID is null!');
        return;
    }

    // Step 1: Get the Signed Agreement Accepted record for the related OCA
    Id filterId = currentOCA.Id;
    String query = 'SELECT Id FROM Signed_Agreement__c WHERE Online_Credit_Application__c =:filterId And Name='+'\'' + Accepted_Agreement +'\' limit 1';
    
    List<Signed_Agreement__c> termsAgreement = GC_OCA_ApplicantInformation_SytemContext.executeDynamicQuery(query, filterId);
    
    if (termsAgreement.isEmpty()) {
        //System.debug(' ERROR: No signed agreement record ' );
        contentVersionId = null;
        return;
    }

    Id termId = termsAgreement[0].Id;

    // Step 2: Get ContentDocumentLink using Terms and Agreement ID
    String contentQuery = 'SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =:termId  LIMIT 1';
    
    List<ContentDocumentLink> conDocLink = GC_OCA_ApplicantInformation_SytemContext.executeContentDocument(contentQuery, termId);
    
    if (conDocLink.isEmpty()) {
       // System.debug('ERROR: No ContentDocumentLink found for Term ID: ' + termId);
        contentVersionId = null;
        return;
    }

    // Step 3: Assign ContentDocumentId to contentVersionId
 	 String condocId = conDocLink[0].ContentDocumentId;
 	 String contentVersionQuery = 'SELECT Id,ContentLocation,ContentModifiedById,ContentModifiedDate,ContentSize,ContentUrl,VersionDataUrl,VersionNumber,contentDocumentId FROM ContentVersion where contentDocumentId=:condocId';
     List<ContentVersion> contentVersionList =  GC_OCA_ApplicantInformation_SytemContext.executeContentVersion(contentVersionQuery, condocId);
       if(!contentVersionList.isEmpty()){
           contentVersionId = contentVersionList[0].id;
          //  System.debug('SUCCESS: Found ContentDocumentId: ' + contentVersionId);
          ContentDistribution cdn = new ContentDistribution();  
     
           contentVersionId = contentVersionList[0].id;
           ContentDistribution cd = new ContentDistribution();
           cd.Name =Agreement_Accepted;
           cd.contentVersionId = contentVersionId;
           cd.PreferencesPasswordRequired = true;
           cd.PreferencesAllowOriginalDownload = true;
       	   cd.PreferencesAllowPDFDownload = true;
           cd.PreferencesAllowViewInBrowser = true;
           cd.PreferencesNotifyOnVisit = false;
        //   cd.ExpiryDate = System.now().addMinutes(5);
           cdn = (ContentDistribution) GC_OCA_ApplicantInformation_SytemContext.executeDML(cd,false,true,false);
           cdn.PreferencesPasswordRequired = false;
           cdn = (ContentDistribution) GC_OCA_ApplicantInformation_SytemContext.executeDML(cdn,false,false,true);

           list<ContentDistribution> contentList = [select Id, ContentDocumentId, DistributionPublicUrl, ContentDownloadUrl from ContentDistribution where id =:cdn.id with user_mode];
           if(!contentList.isEmpty()){
               contentDistributionUrl = contentList[0].DistributionPublicUrl;
           }
       
       }
      // System.debug('SUCCESS: Found ContentDocumentId: ' + contentVersionId);
   
}

              
    
        
     

}