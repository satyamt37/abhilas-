public with sharing class CRMAdminController {
        
    public boolean hourlyRunning {get; set;}
    public boolean dailyRunning {get; set;}    
    
    public CRMAdminController(){
            checkRunning();
    }
    
    public void checkRunning(){
	    hourlyRunning = false;
	    dailyRunning = false;
	    list<crontrigger> hourlyCron = AdminUtility.getHourlyScheduler();
	    list<crontrigger> dailyCron = AdminUtility.getDailyScheduler();
	    system.debug('Hourly Cron size: ' + hourlyCron + ' Daily Cron size: ' + dailyCron);
	    if (hourlyCron.size() > 0){
	        hourlyRunning = true;
	    }
	    
	    if (dailyCron.size() > 0){
	        dailyRunning = true;
	    }
	}
    
    public PageReference startHourlyScheduler(){
        hourlyScheduler.start();
        checkRunning();
        return ApexPages.currentPage();         
    }
    
    public PageReference startDailyScheduler(){
        dailyScheduler.start();
        checkRunning();
        return ApexPages.currentPage();         
    }
    
  /*  public PageReference sendCANotify(){
        CP_CA_Notification notify = new CP_CA_Notification();
        notify.sendCAInvoiceNotifications();
        return ApexPages.currentPage();
    } */
    
    public boolean getIsSandboxRefreshed(){
    	string env = AdminUtility.getEnvironmentByUser();
    	string envSetting = AdminUtility.getEnvironmentByCustomSetting();
    	
    	if (env != 'PROD' && env != envSetting){return true;}
    	else{return false;}
    }
    
    public PageReference resetSandboxRefresh(){
        AdminUtility.resetRefresh();        
        return ApexPages.currentPage();
    }
    
    public boolean getIsProd(){
    	return AdminUtility.isProd();
    }
    
    

}