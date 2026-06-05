@isTest
public class GC_CA_Web_SC_OCA_ResWrapperTest {
    public static testMethod void Test_instanciateReqWrapper(){
        GC_CA_Web_SC_OCA_ResWrapper req = new GC_CA_Web_SC_OCA_ResWrapper();
        req.identifiers = new GC_CA_Web_SC_OCA_ResWrapper.identifiers();
        req.application = new GC_CA_Web_SC_OCA_ResWrapper.application();
        
        GC_CA_Web_SC_OCA_ResWrapper.identifiers objIdentifier=new GC_CA_Web_SC_OCA_ResWrapper.identifiers();
        objIdentifier.applicationId='applicationId';
        
        GC_CA_Web_SC_OCA_ResWrapper.application objApplication=new GC_CA_Web_SC_OCA_ResWrapper.application();
        objApplication.corporateCardInformation = new GC_CA_Web_SC_OCA_ResWrapper.corporateCardInformation();
        //objApplication.individualCardInformation = new GC_CA_Web_SC_OCA_ResWrapper.individualCardInformation();
        objApplication.queue='queue';
        objApplication.currentStatus='currentStatus';
        
        GC_CA_Web_SC_OCA_ResWrapper.individualCardInformation objIndividualCardInfo=new GC_CA_Web_SC_OCA_ResWrapper.individualCardInformation();
        objIndividualCardInfo.accountId='accountId';
        objIndividualCardInfo.creditLimit='creditLimit';
        objIndividualCardInfo.productCode='productCode';
        objIndividualCardInfo.customerType='customerType';
        
        GC_CA_Web_SC_OCA_ResWrapper.corporateCardInformation objCorporateCardInfo=new GC_CA_Web_SC_OCA_ResWrapper.corporateCardInformation();
        objCorporateCardInfo.cardNumber='cardNumber';
        objCorporateCardInfo.productCode='productCode';
        objCorporateCardInfo.cardExpiry='cardExpiry';
        objCorporateCardInfo.companyId='companyId';
        objCorporateCardInfo.creditLimit='creditLimit';
        objCorporateCardInfo.accountId='accountId';
        
    }
}