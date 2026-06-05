public with sharing class GC_OCA_BlazeResponseWrapper{
	public String transactionId;	//OCA-US-Credit-123
	public cls_scoringResult scoringResult;
	public cls_bureau_data bureau_data;
	public cls_statusHandler statusHandler;
	public cls_appFlow[] appFlow;
	public cls_blazeMessaging[] blazeMessaging;

	
	public class cls_scoringResult {
		public String creditClassification;	//
		public String requestStatus;	//Completed
		public String decision;	//Pended for Analyst Review
		public cls_scoringRuleReason[] scoringRuleReason;
		public cls_scoredCharacteristics[] scoredCharacteristics;
		public cls_conditionalApprovalTerms conditionalApprovalTerms;
		public Integer remainingLineOfCredit;	//0
		public cls_aggressiveCreditTerms aggressiveCreditTerms;
		public cls_conservativeCreditTerms conservativeCreditTerms;
	}
	public class cls_conditionalApprovalTerms {
		public Decimal requestedCreditAmount;	//25000.0
		public Decimal approvedCreditAmount;	//15000.0
		public cls_additionalTerms additionalTerms;
	}
	public class cls_additionalTerms {
		public cls_term[] term;
	}
	public class cls_term {
	}
	public class cls_scoredCharacteristics {
		public String characteristicName;	//PO
		public String partialScore;	//Minimum ownership not represented
	}
	public class cls_scoringRuleReason {
		public String code;	//PO
		public String description;	//Minimum ownership not represented
	}
	public class cls_aggressiveCreditTerms {
		public Double financedAmount;	//20345.34
		public cls_creditTermsItems[] creditTermsItems;
	}
	public class cls_creditTermsItems {
		public String code;	//D07
		public String displayText;	//ISC or Finance Lease or Finance Lease $1
		public String value;	//ISC, Finance Lease, or Finance Lease $1
		public String type;	//Finance Type
	}
	public class cls_conservativeCreditTerms {
		public Double financedAmount;	//10225.45
		public cls_creditTermsItems[] creditTermsItems;
	}
	public class cls_bureau_data {
		public cls_paynet paynet;
		public cls_experian_consumer experian_consumer;
		public cls_experian_commercial experian_commercial;
		public cls_equifax_commercial equifax_commercial;
		public cls_equifax_consumer equifax_consumer;
		public cls_buroDeCredito_commercial buroDeCredito_commercial;
		public cls_buroDeCredito_consumer buroDeCredito_consumer; // US:48474
       // public cls_dnbConsumer dnbConsumer;
        public cls_dnbCommercial dnbCommercial;

	}
   /* public class cls_dnbConsumer{
		public Boolean hasJudgment;
		public Boolean hasBankruptcy;
		public Boolean hasSummons;
        public Boolean hasOtherPublicRecord;
		public Boolean hasDefault;
		public Boolean scoreCardType;
        public String score;
        public String scoreDate;
 	}*/
     public class cls_dnbCommercial{
		public String courtActionsCount;
		public String enquiriesCount;
		public String collectionsCount;
        public String defaultsCount;
        public String directorsCount;
		public String directorCourtActionCount;
		public String registeredChargesCount;
        public String directorFailedBusinessesCount;
        public String tradeReferencesCount;
        public String companyStatus;
        public String drsScore;
 	}
	public class cls_buroDeCredito_commercial{
		public String bureauReasonCode1;
		public String bureauReasonCode2;
		public String bureauReasonCode3;
		public String bureauReasonCode4;
	}
	// added for US:48474
	public class cls_buroDeCredito_consumer{
		public String bureauReasonCode1;
		public String bureauReasonCode2;
		public String bureauReasonCode3;
		public String bureauReasonCode4;

	}
	public class cls_paynet {
		public Integer master_score;	//649
		public Double high_credit_amt;	//126853.8
		public Integer open_contracts_cnt;	//0
		public Integer closed_contracts_cnt;	//2
		public String time_on_file_mos;	//3
	 }
	public class cls_equifax_consumer {
		public Integer master_score;	//774
		public String master_score_type;	//
		public Integer total_revolving_accounts;	//5
		public String public_records_count;	//
		public String bankruptcy_indicator;	//N
	}
	public class cls_experian_consumer {
		public Integer master_score;	//774
		public String master_score_type;	//
		public Integer total_revolving_accounts;	//5
		public String public_records_count;	//
		public String bankruptcy_indicator;	//N
	}
	public class cls_equifax_commercial {
		public Decimal time_on_file_mos;	//5
		public String bankruptcy_indicator;	//N
		public String collections_count;	//2
		public cls_public_records[] public_records;
		public string public_records_consolidated;
	}
	public class cls_experian_commercial {
		public Decimal time_on_file_mos;	//5
		public String bankruptcy_indicator;	//N
		public String collections_count;	//2
		public cls_public_records[] public_records;
		public string public_records_consolidated;
	}
	public class cls_public_records {
		public String type;	//tax_lien
		public String status;	//
		public Integer amount;	//123
	}
	public class cls_statusHandler {
		public cls_requests[] requests;
		public cls_responses[] responses;
	}
	public class cls_requests {
		public String customMessage;	//
		public String language;	//
		public String originComponent;	//
		public String originSystem;	//
		public String systemMessageCode;	//
	}
	public class cls_responses {
		public String messageCode;	//04070
		public String messageText;	//! Customer is approved for a $500,000 Line of Credit !
		public String originComponent;	//PolicyDecision
		public String originSystem;	//Blaze
		public String priority;	//10
		public String severity;	//I
		public String requestStatus;	//Completed
	}
	public class cls_appFlow {
		public String stepName;	//PolicyDecision [Build 944_1]
		public String stepStatus;	//ok
		public String stepStartDateTime;	//2022-05-03T14:26:59.39
		public String stepEndDateTime;	//2022-05-03T14:27:01.802
	}
	public class cls_blazeMessaging {
		public String messageSource;	//PolicyDecision.prepareDataFN
		public String messageText;	//PayHistoryStatus: Favorable
		public String messageDateTime;	//2022-05-03T14:26:21.055
	}
	public static GC_OCA_BlazeResponseWrapper parse(String json){
		return (GC_OCA_BlazeResponseWrapper) System.JSON.deserialize(json, GC_OCA_BlazeResponseWrapper.class);
	}

	
}