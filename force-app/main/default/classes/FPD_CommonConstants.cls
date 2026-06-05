/**
* FileName 		: FPD_CommonConstants.cls
* Created By	: Someswara RaoVudattula
* Created On	: 23th DEC 2015
* Overview		: This file contains all constants which will can be accesible from other classes.
**/

public with sharing class FPD_CommonConstants {
	
	// Note Type from Public Notes
	public static final String PB_NOTE_TYPE_GENERAL_NOTE = 'General Note';
	public static final String PB_NOTE_TYPE_COLLECTION_CALL = 'Collection Call';
	public static final String PB_NOTE_TYPE_PAYMENT_INFORMATION = 'Payment Information';
	public static final String PB_NOTE_TYPE_PROMISE_TO_PAY = 'Promise To Pay Information';
	public static final String PB_NOTE_TYPE_CASE_NOTE = 'Case Note';
	public static final String PB_NOTE_TYPE_CALL_WRAP_UP_NOTE = 'Call Wrap Up Note';
	public static final String PB_NOTE_TYPE_CALL = 'Call';
	public static final String PB_NOTE_TYPE_TASK_NOTE = 'Task Note';

	// Status from Task
	public static final String TASK_STS_NOT_STARTED = 'Not Started';
	public static final String TASK_STS_IN_PROGRESS = 'In Progress';
	public static final String TASK_STS_COMPLETED = 'Completed';
	public static final String TASK_STS_WAITING_ON_SOMEONE_ELSE = 'Waiting on someone else';
	public static final String TASK_STS_DEFERRED = 'Deferred';
	
	//Subject from Task
	public static final String TASK_SUBJECT_CALL = 'Call';
	public static final String TASK_SUBJECT_CHAT = 'Chat';
	public static final String TASK_SUBJECT_EMAIL = 'Email';
	public static final String TASK_SUBJECT_FAX = 'Fax';
	public static final String TASK_SUBJECT_MAIL = 'Mail';
	public static final String TASK_SUBJECT_MEETING = 'Meeting';
	public static final String TASK_SUBJECT_ONLINE = 'Online';
	public static final String TASK_SUBJECT_OTHER = 'Other';
	public static final String TASK_SUBJECT_SEND_LETTER_QUOTE = 'Send Letter/Quote';
	public static final String TASK_SUBJECT_SYNOPSIS = 'Synopsis';
	
	//Type from Task
	public static final String TASK_TYPE_CALL = 'Call';
	public static final String TASK_TYPE_CUSTOMER_VISIT = 'Customer Visit';
	public static final String TASK_TYPE_DEALER_VISIT = 'Dealer Visit';
	public static final String TASK_TYPE_EMAIL = 'Email';
	public static final String TASK_TYPE_MBD_VISIT = 'MBD Visit';
	public static final String TASK_TYPE_MEETING = 'Meeting';
	public static final String TASK_TYPE_OTHER = 'Other';
	public static final String TASK_TYPE_PREFERRED_CUSTOMER = 'Preferred Customer';
	public static final String TASK_TYPE_PULSE = 'Pulse';
	public static final String TASK_TYPE_SERVICE_RECOVERY = 'Service Recovery';
	public static final String TASK_TYPE_SMS = 'SMS';
	public static final String TASK_TYPE_TERMINATION = 'Termination';
	public static final String TASK_TYPE_USER_SURVEY_ALERTS = 'User Survey (Alerts)';
	public static final String TASK_TYPE_WELCOME = 'Welcome';
	
	
	//Reportable Collection Status
	
	public static final String PAST_DUE_STS 		= 'Past Due';	
	public static final String CURRENT_STS 			= 'Current';
	public static final String LATE_CHARGES_STS 	= 'Late Charges';
	public static final String MISC_PAST_DUE_STS 	= 'Miscellaneous Past Due';
	public static final String PAYMENT_SCHEDULE_STS 	= 'Payment Scheduled';
    
    //Status from Case
    public static final String UNFULFILLED 		= 'Unfulfilled';
    public static final String CANCELLED 		= 'Cancelled';
}