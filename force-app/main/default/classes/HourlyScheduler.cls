/*This scheduler must remain running for VisionLink actions to function properly.
It also does any other hourly functions that are needed
To kick this scheduler off initially, run this command as an anonymous block:
	HourlyScheduler.start();
*/


global class HourlyScheduler  implements Schedulable{
	global HourlyScheduler (){}
        
    public static void start(){
        if (Test.isRunningTest()){
        	System.schedule('HourlySchedulerTest (VisionLink)', AdminUtility.hourlyCron, New HourlyScheduler ());
        }
        else{
        	//Seconds Minutes Hours Day_of_month Month Day_of_week optional_year        
        	System.schedule('HourlyScheduler (VisionLink)', AdminUtility.hourlyCron, New HourlyScheduler ());	
        }   
    }
    
    global void execute(SchedulableContext ctx){
    	VL_ScheduledTasks vlTasks = new VL_ScheduledTasks();
    	vlTasks.runVisionLinkTasks();
    }
}