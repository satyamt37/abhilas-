@isTest
public class GC_CA_Web_SC_OCA_ReqWrapperTest {
	@testSetup 
    static void  setupTestData(){
        
     
    }
    // Test method
    public static testMethod void Test_instanciateReqWrapper(){

        GC_CA_Web_SC_OCA_ReqWrapper req = new GC_CA_Web_SC_OCA_ReqWrapper();

        req.application = new GC_CA_Web_SC_OCA_ReqWrapper.application();
        req.application.dataDisplayId='dataDisplayId';
        req.application.strategyId='strategyId';
        req.application.processingModel='processingModel';
        req.application.correspondenceAddressIds = new GC_CA_Web_SC_OCA_ReqWrapper.correspondenceAddressIds ();     
        req.application.correspondenceAddressIds.statement='statement';
        req.application.correspondenceAddressIds.card='card';
        req.application.correspondenceAddressIds.generalCorrespondence='generalCorrespondence';
        req.application.dateApplicationReceived='dateApplicationReceived'; 
        req.application.userAttributes = new list<GC_CA_Web_SC_OCA_ReqWrapper.userAttributes>();
        req.application.userAttributes.add(new GC_CA_Web_SC_OCA_ReqWrapper.userAttributes());
        req.application.applicantSigned='applicantSigned';

        req.companyInformation = new GC_CA_Web_SC_OCA_ReqWrapper.companyInformation();
        req.companyInformation.companyType='companyType';
        req.companyInformation.invoiceBilling='invoiceBilling';
        req.companyInformation.type='type';
        req.companyInformation.cycle='cycle';
        req.companyInformation.multipleProductCodesAllowed='multipleProductCodesAllowed';
        
        req.companyInformation.totalBusinessReporting= new GC_CA_Web_SC_OCA_ReqWrapper.totalBusinessReporting(); 
        
        req.companyInformation.billingType='billingType';
        req.companyInformation.reissueLevel='reissueLevel';
        req.companyInformation.multipleClientProductCodesAllowed='multipleClientProductCodesAllowed';
        req.companyInformation.statement='statement';
        req.companyInformation.embossCompanyName='embossCompanyName';
        req.companyInformation.defaultCompanyAddress='defaultCompanyAddress';
        req.companyInformation.currencyV='currencyV';
        req.companyInformation.ownership='ownership';
                
        req.companyInformation.authorizedContactInformation=new  GC_CA_Web_SC_OCA_ReqWrapper.authorizedContactInformation();
        req.companyInformation.authorizedContactInformation.contactPhone3='contactPhone3';

        req.customerInformation = new list<GC_CA_Web_SC_OCA_ReqWrapper.customerInformation>();

        GC_CA_Web_SC_OCA_ReqWrapper.customerInformation cust = new GC_CA_Web_SC_OCA_ReqWrapper.customerInformation();
        req.customerInformation.add(cust);

        cust.applicantId = 'id';
        cust.account = new GC_CA_Web_SC_OCA_ReqWrapper.account();
        
        cust.account.accountType='accountType';
        cust.account.businessName='businessName';
        cust.account.clientProductCode='clientProductCode';       
        cust.account.totalBusinessReporting = new GC_CA_Web_SC_OCA_ReqWrapper.totalBusinessReporting();
        cust.account.productCode='productCode';
        cust.account.nameOnCard='nameOnCard';
        cust.account.correspondenceAddressIds = new GC_CA_Web_SC_OCA_ReqWrapper.correspondenceAddressIds();

        cust.account.correspondenceAddressIds.statement='statement';
        cust.account.correspondenceAddressIds.card='card';
        cust.account.correspondenceAddressIds.generalCorrespondence='generalCorrespondence';

        
        cust.account.providerInformation = new GC_CA_Web_SC_OCA_ReqWrapper.providerInformation();

        cust.account.providerInformation.id1='1';
        cust.account.branch='branch';
        cust.account.percentOwnership ='percentOwnership';
        cust.account.primaryStatus='primaryStatus';    
        
        req.applicant= new list<GC_CA_Web_SC_OCA_ReqWrapper.applicant>();
        GC_CA_Web_SC_OCA_ReqWrapper.applicant app = new GC_CA_Web_SC_OCA_ReqWrapper.applicant();
        req.applicant.add(app);
        app.ssn='ssn';
        app.type='type';
        app.emailAddress='emailAddress';
        app.language='language';
        app.requestedLimit='requestedLimit';
        app.dateOfBirth='dateOfBirth';
        app.phoneNumber=new GC_CA_Web_SC_OCA_ReqWrapper.phoneNumber();
        app.phoneNumber.cell='cell';
        app.phoneNumber.home='home';
 
        app.deliveryType='deliveryType';
        app.nationality='nationality';
        app.address=new list<GC_CA_Web_SC_OCA_ReqWrapper.address>();

        GC_CA_Web_SC_OCA_ReqWrapper.address add = new GC_CA_Web_SC_OCA_ReqWrapper.address();
        app.address.add(add);

        add.city='city';
        add.countryCode='countryCode';
        add.postalCode='postalCode';
        add.description='description';
        add.stateProvince='stateProvince';
        add.type='type';
        add.overrideAddressValidation='overrideAddressValidation';
        add.line1='line1';
        add.addressId='addressId';
        add.contactName='contactName';
        add.yearsAtAddress='yearsAtAddress';             

        app.name=new GC_CA_Web_SC_OCA_ReqWrapper.name(); 
        // public income income='';
        app.employer=new list<GC_CA_Web_SC_OCA_ReqWrapper.employer>() ;
        app.relationship='relationship';
        app.applicantId='applicantId';
        app.ownerPercent ='ownerPercent ';
        app.numberOfCards=4;

        GC_CA_Web_SC_OCA_ReqWrapper.users users = new GC_CA_Web_SC_OCA_ReqWrapper.users('userId', 'value','code');   

        GC_CA_Web_SC_OCA_ReqWrapper.userData userData =new GC_CA_Web_SC_OCA_ReqWrapper.userData ();
        userData.id='';
        userData.value='';

        GC_CA_Web_SC_OCA_ReqWrapper.termsDisclosureInformation termsDisclosureInformation =new  GC_CA_Web_SC_OCA_ReqWrapper.termsDisclosureInformation();
       termsDisclosureInformation.alternateDisclosure= new GC_CA_Web_SC_OCA_ReqWrapper.alternateDisclosure() ;
       termsDisclosureInformation.alternateDisclosure.groupId='';
        termsDisclosureInformation.groupId='';

        GC_CA_Web_SC_OCA_ReqWrapper.payee payee =new GC_CA_Web_SC_OCA_ReqWrapper.payee () ;
        //public address address='';
        payee.accountNumber='';
        payee.recipientName='';

        GC_CA_Web_SC_OCA_ReqWrapper.ownerInformation ownerInformation = new GC_CA_Web_SC_OCA_ReqWrapper.ownerInformation(); 
        ownerInformation.line1='';
        ownerInformation.stateProvince='';
        ownerInformation.dateOfBirth='';
        ownerInformation.postalCode='';
        ownerInformation.line3='';
        ownerInformation.countryCode='';
        ownerInformation.line2='';
        ownerInformation.city='';
        ownerInformation.nationality='';
        ownerInformation.line4='';

        GC_CA_Web_SC_OCA_ReqWrapper.loyaltyRewards loyaltyRewards = new GC_CA_Web_SC_OCA_ReqWrapper.loyaltyRewards();
        loyaltyRewards.isEnrolled='';
        loyaltyRewards.overRideARQ='';
        loyaltyRewards.rewardsProgramId2='';
        loyaltyRewards.earnedAt='';
        loyaltyRewards.rewardsProgramId1='';

        GC_CA_Web_SC_OCA_ReqWrapper.levels levels = new GC_CA_Web_SC_OCA_ReqWrapper.levels();
        levels.value='';
        levels.id='';

        GC_CA_Web_SC_OCA_ReqWrapper.processingModel  processingModel = new GC_CA_Web_SC_OCA_ReqWrapper.processingModel ();
        processingModel.bulkShipment='';
        processingModel.statement='';
        processingModel.groupAuthorization='';
        processingModel.invoiceBilling='';
        processingModel.statementSort='';
        processingModel.productCode='';
        processingModel.individualAuthorization='';


        GC_CA_Web_SC_OCA_ReqWrapper.income  income = new GC_CA_Web_SC_OCA_ReqWrapper.income ();
        //public list<amount> amount='';

        GC_CA_Web_SC_OCA_ReqWrapper.employer  employer = new GC_CA_Web_SC_OCA_ReqWrapper.employer ();
        employer.name='';
        //public businessPhone businessPhone='';
        employer.type='';

        GC_CA_Web_SC_OCA_ReqWrapper.checking  checking = new GC_CA_Web_SC_OCA_ReqWrapper.checking ();
        checking.routingNumber='';
        checking.type='';
        checking.accountNumber='';
        checking.financialInstitutionCountryCode='';

        GC_CA_Web_SC_OCA_ReqWrapper.cashInformation  cashInformation = new GC_CA_Web_SC_OCA_ReqWrapper.cashInformation ();
        cashInformation.amount='';
        cashInformation.cashMethod='';

        GC_CA_Web_SC_OCA_ReqWrapper.businessPhone  businessPhone = new GC_CA_Web_SC_OCA_ReqWrapper.businessPhone ();
        businessPhone.extension='';
        businessPhone.phoneNumber='';

        GC_CA_Web_SC_OCA_ReqWrapper.balanceTransfer  balanceTransfer = new GC_CA_Web_SC_OCA_ReqWrapper.balanceTransfer ();
        balanceTransfer.payee =payee;
        balanceTransfer.amount='';

        GC_CA_Web_SC_OCA_ReqWrapper.autoPayment  autoPayment = new GC_CA_Web_SC_OCA_ReqWrapper.autoPayment ();
        autoPayment.misc='';
        autoPayment.processingModel='';

        GC_CA_Web_SC_OCA_ReqWrapper.amount  amount = new GC_CA_Web_SC_OCA_ReqWrapper.amount ();
        amount.frequency='';
        amount.value='';

        GC_CA_Web_SC_OCA_ReqWrapper.alternateDisclosure  alternateDisclosure = new GC_CA_Web_SC_OCA_ReqWrapper.alternateDisclosure ();
        alternateDisclosure.groupId='';

        GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes  accountAttributes = new GC_CA_Web_SC_OCA_ReqWrapper.accountAttributes ();        
        accountAttributes.value='';
        accountAttributes.attributeId='';

    }

}