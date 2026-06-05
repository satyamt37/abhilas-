public class GC_OCA_CA_EIDFirstCallout_RespWrap{
	@AuraEnabled
	public String transactionId;	//OCA-00012345
	@AuraEnabled
	public cls_status status;
	@AuraEnabled
	public String transactionKey;	//0000000006628000000020009
	@AuraEnabled
	public String interactiveQueryId;	//1
	@AuraEnabled
	public String inquiryId;
	@AuraEnabled
	public String authenticationId;

	@AuraEnabled
	public cls_questions[] questions;
	 public class cls_status {
		@AuraEnabled
		public String statusCode;	//200
		@AuraEnabled
		public String subStatusCode;	//200
		@AuraEnabled
		public String message;	//SUCCESS
	}

	public	class cls_questions {
		@AuraEnabled
		public String questionId;	//1
		@AuraEnabled
		public String questionText;	//Your credit file indicates you may have a mortgage loan. Please choose the credit provider for this account from the following options.
		@AuraEnabled
		public cls_answerChoice[] answerChoice;
		@AuraEnabled
		public String answerSelected;
	}

	public	class cls_answerChoice {
		@AuraEnabled
		public String answerId;	//1
		@AuraEnabled
		public String correctAnswer;	//false
		@AuraEnabled
		public String answerText;	//BANK OF TOKYO
		@AuraEnabled
		public String selectedOption;	
	}
	

	@AuraEnabled
	public static GC_OCA_CA_EIDFirstCallout_RespWrap parse(String json){
		return (GC_OCA_CA_EIDFirstCallout_RespWrap) System.JSON.deserialize(json, GC_OCA_CA_EIDFirstCallout_RespWrap.class);
	}


}