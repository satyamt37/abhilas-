public with sharing class LEX_KCP_Insert_Plan_Controller {
	/* Method returns list of activity name type options*/
	@Auraenabled
	public static List<GC_Utility.PicklistOption> getActivityNameTypes(){
		List<GC_Utility.PicklistOption> letterTypes = new List<GC_Utility.PicklistOption>();
		Schema.DescribeFieldResult fieldResult = Plan_Activities__c.Activity_Name__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for(Schema.PicklistEntry p : ple)
		{
			letterTypes.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
		}
		return letterTypes;
	}

	@auraEnabled
	public static GC_Utility.DetailedResponse insertNewKCP(string kCPPlanId, string activityName, string sequence){
		GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
		try{
			Integer activitySequenceValue = Integer.ValueOf(sequence);
			List<Plan_Activities__c> subsiquentPlans = [select Id, Activity_Sequence__c 
														from Plan_Activities__c 
														where Activity_Sequence__c >=: activitySequenceValue
														and KCP_Activity_Plan__c =: kCPPlanId];
			if(!subsiquentPlans.isEmpty()){
				for(Plan_Activities__c p: subsiquentPlans){
					p.Activity_Sequence__c = p.Activity_Sequence__c + 1;
				}
				update subsiquentPlans;
			}
			
			Plan_Activities__c activityToInsert = new Plan_Activities__c();
			activityToInsert.KCP_Activity_Plan__c = kCPPlanId;
			activityToInsert.Activity_Name__c = activityName;
			activityToInsert.Name = activityToInsert.Activity_Name__c;
			activityToInsert.Activity_Sequence__c = activitySequenceValue;
			insert activityToInsert;

			response.message = activityToInsert.Id;
			response.isSuccess = true;
		}
		catch(Exception ex){
			response.message = ex.getMessage();
			response.isSuccess = false;
		}
		return response;
	}


	/*a wrapper class to represent field labels used in the lighting component.*/
  	public class FieldLabels implements GC_Aattributeable
  	{	
  		@Auraenabled
	    public String activityName {get; set;}
	    @Auraenabled
	    public string activitySequence {get; set;}
	       
  	}
  	/*method populates all labesl used in the lighting component by using a field describe call on each of them.*/
  	@Auraenabled
	public static FieldLabels getFieldLabels(){
		FieldLabels labels = new FieldLabels();

		labels.activityName = Schema.Plan_Activities__c.fields.Activity_Name__c.getDescribe().getLabel();
		labels.activitySequence = Schema.Plan_Activities__c.fields.Activity_Sequence__c.getDescribe().getLabel();
		return labels;
	}
}