public class DealerInterestHandler extends TriggerHandlerBase {
    private static final Integer MS_PER_HOUR = 1000 * 30 * 10;
	private static final String DATE_TIME_FORMAT = 'MM/DD/YYYY hh:mm zz';
    
    public DealerInterestHandler(){
        super(DealerInterestHandler.class);
    }

     protected override Boolean shouldRun(TriggerContext context) {
		String triggerName = 'DealerInterestTrigger';
        Boolean result = isTriggerEnabled(triggerName);

        logger.debug('Associated trigger name: ' + triggerName);
        logger.debug( 
            'Disabled by configuration? ' +
            (result ? 'NO' : 'YES')
        );
        
        return result;
	}
    // Validates start and end dates, adding an error message if not valid
	public override void beforeInsert(TriggerContext context) {
		List<Dealer_Interest__c> interests = (List<Dealer_Interest__c>)context.newList;
		
		setSubmittedByFields(interests);
		//validateStartEnd(interests);
	}
   private static void setSubmittedByFields(List<Dealer_Interest__c> interests) {
        User currentUser = [
			SELECT
				ID,
				CWS_ID__c,
				Email,
				FirstName,
				LastName
			FROM User
			WHERE ID = :UserInfo.getUserId()
            LIMIT 1
		];

		for (Dealer_Interest__c di : interests) {
			// If the "submitted by" Name is already populated,
			// don't try to override any of the "submitted by" fields
			if (!String.isBlank(di.Submitted_By_Name__c)) {
				continue;
			}

			// No values in those fields,
			// so get them from the CreatedBy user
			di.Submitted_By_Name__c = currentUser.FirstName+' '+ currentUser.LastName;
		}
	}
    
}