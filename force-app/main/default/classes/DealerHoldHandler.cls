public class DealerHoldHandler extends TriggerHandlerBase {
	private static final Integer MS_PER_HOUR = 1000 * 60 * 60;
	private static final String DATE_TIME_FORMAT = 'MM/DD/YYYY hh:mm zz';

	public DealerHoldHandler() {
        super(DealerHoldHandler.class);
    }

    protected override Boolean shouldRun(TriggerContext context) {
		String triggerName = 'DealerHoldTrigger';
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
		List<Dealer_Hold__c> holds = (List<Dealer_Hold__c>)context.newList;
		
		setSubmittedByFields(holds);
		validateStartEnd(holds);
	}

	// Holds created in Salesforce don't automatically set
	// the "Submitted By" fields; those come from API calls.
	// To bridge the gap and make every record uniform,
	// we set those field values here if we need to.
	private static void setSubmittedByFields(List<Dealer_Hold__c> holds) {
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

		for (Dealer_Hold__c dh : holds) {
			// If the "submitted by" username is already populated,
			// don't try to override any of the "submitted by" fields
			if (!String.isBlank(dh.Submitted_By_Username__c)) {
				continue;
			}

			// No values in those fields,
			// so get them from the CreatedBy user
			dh.Submitted_By_Username__c = currentUser.CWS_ID__c;
			dh.Submitted_By_Email__c = currentUser.Email;
			dh.Submitted_By_First_Name__c = currentUser.FirstName;
			dh.Submitted_By_Last_Name__c = currentUser.LastName;
		}
	}

	private static void validateStartEnd(List<Dealer_Hold__c> holds) {
		Set<ID> assetId = new Set<ID>();
		for (Dealer_Hold__c dh : holds) {
			assetId.add(dh.Asset__c);
		}

		List<AggregateResult> assetMaxExpiries = [
			SELECT
				Asset__c,
				MAX(Hold_Ends__c) MaxExpiry
			FROM Dealer_Hold__c
			WHERE Asset__c IN :assetId
			AND Hold_Ends__c > :Datetime.now()
			GROUP BY Asset__c
		];

		Map<ID, Datetime> maxExpiryByAsset = new Map<ID, Datetime>();
		for (AggregateResult dh : assetMaxExpiries) {
			maxExpiryByAsset.put(
                (ID)dh.get('Asset__c'),
                (Datetime)dh.get('MaxExpiry')
            );
		}

		for (Dealer_Hold__c dh : holds) {
			dh.User__c = UserInfo.getUserId();

			Datetime lastHoldExpiresAt = maxExpiryByAsset.get(dh.Asset__c);
			Boolean assetHasExistingHolds = lastHoldExpiresAt != null;

			// If an asset has no existing holds,
			// any new hold must start within an hour of now
			if (
				!assetHasExistingHolds &&
				Math.abs(msecBetween(Datetime.now(), dh.Hold_Starts__c)) > MS_PER_HOUR
			) {
				dh.Hold_Starts__c.addError(Label.Dealer_Hold_Start_Date_Today);
				continue;
			} 

			// From here on, we expect to deal with
			// assets that have existing holds
			if (!assetHasExistingHolds) {
				continue;
			}

			// The next hold must start within an hour of the last one expiring,
			// but not before it expires
			Long msecAfterLastHold = msecBetween(dh.Hold_Starts__c, lastHoldExpiresAt);
			if (
				msecAfterLastHold <= 0 ||
				msecAfterLastHold > MS_PER_HOUR
			) {
				dh.Hold_Starts__c.addError(
					Label.Dealer_Hold_Start_Date_After +
					lastHoldExpiresAt.format()
				);
			}
		}
	}

	private static Long msecBetween(Datetime dt1, Datetime dt2) {
		return dt1.getTime() - dt2.getTime();
	}
}