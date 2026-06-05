@IsTest
public class TA_MQA_DealerLogoControllerTest {
    static testMethod void  testDealerLogo(){
        Document fileDoc = null;
        fileDoc = new Document();
        fileDoc.Name = 'Logo';
        fileDoc.Body = EncodingUtil.base64Decode('some data');
        fileDoc.FolderId = UserInfo.getUserId();
        fileDoc.ContentType = 'application/pdf';
        fileDoc.IsPublic = true;
        insert fileDoc;

        Account dealerAccount = GC_TestUtil.createDealerAccount('Dealer');
        dealerAccount.Logo_URL__c = 'https://catfinancial--testInstance.content.force.com/servlet/servlet.FileDownload?file='+fileDoc.Id;
        update dealerAccount;

        User u = GC_TestUtil.createUSDealerUser(dealerAccount);

        Test.startTest();
        System.runAs(u){
            String logo = TA_MQA_DealerLogoController.getDealerLogo();
        }
        Test.stopTest();
    }
}