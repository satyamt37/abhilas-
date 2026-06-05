/*This scheduler must remain running for Commercial Account portal invoice notification to function properly.
To kick this scheduler off initially, run this command as an anonymous block:
	DailyScheduler.start();
*/

global class DailyScheduler  implements Schedulable{
	global DailyScheduler (){}
        
    public static void start(){
        if (Test.isRunningTest()){
        	System.schedule('DailySchedulerTest (Portal)', AdminUtility.dailyCron, New DailyScheduler ());
        }
        else{
        	//Seconds Minutes Hours Day_of_month Month Day_of_week optional_year        
        	System.schedule('DailyScheduler (Portal)', AdminUtility.dailyCron, New DailyScheduler ());	
        }
    }
    
    global void execute(SchedulableContext ctx){
    	//CP_CA_Notification notify = new CP_CA_Notification();
    	//notify.sendCAInvoiceNotifications();	- Commercial account removal - SM
    }
}