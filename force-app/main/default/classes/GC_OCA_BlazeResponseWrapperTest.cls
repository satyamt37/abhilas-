@isTest
public class GC_OCA_BlazeResponseWrapperTest {
    
    public static testmethod void testGC_OCA_BlazeResponseWrapper(){
        
        GC_OCA_BlazeResponseWrapper res = new GC_OCA_BlazeResponseWrapper();
        res.transactionId = 'OCA-US-Credit-123';
        GC_OCA_BlazeResponseWrapper.cls_scoringResult class1 = new  GC_OCA_BlazeResponseWrapper.cls_scoringResult();
        class1.creditClassification = '';
        class1.requestStatus = 'Completed';
        class1.decision = 'Pended for Review';
        res.scoringResult = class1;
        
        List<GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason> srr = new List<GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason>();
        GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason class2 = new GC_OCA_BlazeResponseWrapper.cls_scoringRuleReason();
        class2.code = 'PO';
        class2.description = 'Minimum ownership not represented';
        res.scoringResult.scoringRuleReason = srr;
        
        
        GC_OCA_BlazeResponseWrapper.cls_bureau_data class3 = new GC_OCA_BlazeResponseWrapper.cls_bureau_data(); 
        GC_OCA_BlazeResponseWrapper.cls_paynet c1 = new  GC_OCA_BlazeResponseWrapper.cls_paynet();
        c1.master_score= 649;
        c1.high_credit_amt= 126853.8;
        c1.open_contracts_cnt= 0;
        c1.closed_contracts_cnt=12;
        c1.time_on_file_mos = '3';
        // res.bureau_data.paynet.open_contracts_cnt + res.bureau_data.paynet.closed_contracts_cnt = class3;
        //res.bureau_data.paynet = class3;
        
        GC_OCA_BlazeResponseWrapper.cls_experian_consumer c2 = new GC_OCA_BlazeResponseWrapper.cls_experian_consumer();
        c2.master_score=774;
        c2.master_score_type='';	
        c2.total_revolving_accounts=5;
        c2.public_records_count='';	
        c2.bankruptcy_indicator='N';
        
        GC_OCA_BlazeResponseWrapper.cls_experian_commercial c3 = new GC_OCA_BlazeResponseWrapper.cls_experian_commercial();
        c3.time_on_file_mos=5;
        c3.bankruptcy_indicator='N';
        c3.collections_count='2';
        List<GC_OCA_BlazeResponseWrapper.cls_public_records> pr = new List<GC_OCA_BlazeResponseWrapper.cls_public_records>();
        GC_OCA_BlazeResponseWrapper.cls_public_records prClass = new GC_OCA_BlazeResponseWrapper.cls_public_records();
        
        prClass.type='tax_lien';	//tax_lien
        prClass.status='200';	//
        prClass.amount = 123;	
       // res.bureau_data.experian_commercial.public_records = pr;
        c3.public_records_consolidated='';
        
        GC_OCA_BlazeResponseWrapper.cls_statusHandler class4 = new GC_OCA_BlazeResponseWrapper.cls_statusHandler();
        GC_OCA_BlazeResponseWrapper.cls_requests clsReq = new GC_OCA_BlazeResponseWrapper.cls_requests();
        List< GC_OCA_BlazeResponseWrapper.cls_requests> clsReqList = new List <GC_OCA_BlazeResponseWrapper.cls_requests>();
        clsReq.customMessage = '';
        clsReq.language = '';	//
        clsReq.originComponent = '';	//
        clsReq.originSystem = '';	//
        clsReq.systemMessageCode= '';	//
        // res.statusHandler.requests = clsReqList;
        
        GC_OCA_BlazeResponseWrapper.cls_responses clsRes = new GC_OCA_BlazeResponseWrapper.cls_responses();
        List<GC_OCA_BlazeResponseWrapper.cls_responses> clsResList = new List<GC_OCA_BlazeResponseWrapper.cls_responses>();
        clsRes.messageCode= '04070';
        clsRes.messageText = 'Customer is approved for a $500,000 Line of Credit !';
        clsRes.originComponent ='PolicyDecision';
        clsRes.originSystem = 'Blaze';
        clsRes.priority = '10';
        clsRes.severity = 'I';
        clsRes.requestStatus = 'Completed';
        // res.statusHandler.responses = clsResList;

        
        GC_OCA_BlazeResponseWrapper.cls_appFlow class5 = new GC_OCA_BlazeResponseWrapper.cls_appFlow ();
        List<GC_OCA_BlazeResponseWrapper.cls_appFlow> class5List = new List<GC_OCA_BlazeResponseWrapper.cls_appFlow> ();

		class5.stepName = 'PolicyDecision [Build 944_1]';
		class5.stepStatus = 'ok';	
		class5.stepStartDateTime = '2022-05-03T14:26:59.39';
		class5.stepEndDateTime = '2022-05-03T14:27:01.802';
        res.appFlow =  class5List;     

         GC_OCA_BlazeResponseWrapper.cls_blazeMessaging class6 = new GC_OCA_BlazeResponseWrapper.cls_blazeMessaging();
         List<GC_OCA_BlazeResponseWrapper.cls_blazeMessaging> class6List = new List<GC_OCA_BlazeResponseWrapper.cls_blazeMessaging>();
		class6.messageSource = 'PolicyDecision.prepareDataFN';
		class6.messageText =	'PayHistoryStatus: Favorable';
		class6.messageDateTime = '2022-05-03T14:26:21.055';
        res.blazeMessaging = class6List;
        
        String jsonStr = JSON.serialize(res);
        GC_OCA_BlazeResponseWrapper.parse(jsonStr);
        
        
    }
}