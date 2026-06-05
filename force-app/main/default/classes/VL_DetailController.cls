/*Author: Brian Beaird
Extension controller for VisionLinkDetail and VisionLinkDetailMobile pages
Uses Asset__c standard controller
*/

global with sharing class VL_DetailController{
        
    ApexPages.StandardController controller;
    public Asset__c asst = new Asset__c();    
    public VL_Api vlApi = new VL_Api();
    transient Visionlink_History__c vlHistory = new Visionlink_History__c();
    
    //Page Constructor
    public VL_DetailController(ApexPages.StandardController stdController){ 
        controller = stdController;
        asst= (Asset__c)controller.getRecord();
        vlApi.objAsset = asst;
    }    
    
    public void updateStatus(){
        system.debug('api test code: ' + vlApi.testResCode);        

        //Get most recent values from the database. This stops unsaved selections
        // from being inadvertantly saved by a simple status update
        Asset__c asstRefresh = [select start_mode__c, tamper_level__c, schedule_command__c 
                from Asset__c where id = :asst.id];

        asst.Start_Mode__c = asstRefresh.Start_Mode__c;
        asst.Tamper_Level__c = asstRefresh.Tamper_Level__c;
        asst.Schedule_Command__c = asstRefresh.Schedule_Command__c;
        
        vlApi.objAsset = asst;
        //system.debug('Initial lat is: ' + asst.latitude__c);
        string result = vlApi.getMachineStatus();
        //system.debug('After update, hours are: ' + asst.latitude__c);
        
        //Transfer the update values to this controller's Asset__c object then update
        asst = vlApi.objAsset;
        //system.debug('After update2, hours are: ' + asst.latitude__c);
        if (result =='0')
        {
                update asst;                   
        }
        else if (result == '403'){
            ApexPages.Message infoMessage = new ApexPages.Message(ApexPages.Severity.ERROR,'Error: Bad VL Credentials');
            ApexPages.addMessage(infoMessage);
        }
        else if (result == '404'){
            ApexPages.Message infoMessage = new ApexPages.Message(ApexPages.Severity.ERROR,'Error:  VL Asset__c Not Found');
            ApexPages.addMessage(infoMessage);                  
        }
        else{
            ApexPages.Message infoMessage = new ApexPages.Message(ApexPages.Severity.ERROR, result);
            ApexPages.addMessage(infoMessage);
        }
    }
    
        
    @RemoteAction
    global static Asset__c getLocation(string id) {
            Asset__c a = [SELECT ID, Name, serialNumber__c, Location__c from Asset__c where id = :id];
            return a;
    }
    
    
    public void setStartMode(){
        vlApi.objAsset.Start_Mode__c = asst.Start_Mode__c;      
        string result = vlApi.setStartMode();
        asst = vlApi.objAsset;
        if (result == '0'){             
            update asst;            
            vlHistory = vlApi.prepareHistory('StartMode');
            insert vlHistory;
        }
        else{
                ApexPages.Message infoMessage = new ApexPages.Message(ApexPages.Severity.ERROR, result);
            ApexPages.addMessage(infoMessage);
        }
    }
    
    public void setTamperLevel(){
        vlApi.objAsset.Tamper_Level__c = asst.Tamper_Level__c;
        string result = vlApi.setTamperLevel();
        asst = vlApi.objAsset;
        if (result == '0'){                             
            update asst;
            vlHistory = vlApi.prepareHistory('TamperLevel');
                insert vlHistory;
                //asst.Pending_Tamper_Level_Status__c = 'Pending';            
        }
        else{
            ApexPages.Message infoMessage = new ApexPages.Message(ApexPages.Severity.ERROR, result);
            ApexPages.addMessage(infoMessage);
        }        
    }    
    
    //For invidivual machine scheduling
    public Void setSchedule(){
        
        //Do not allow changing start mode if Tamper Level is Off
        if (asst.Current_Tamper_Level__c == null || asst.Current_Tamper_Level__c == 'Off'){
                ApexPages.Message infoMessage = new ApexPages.Message(ApexPages.Severity.ERROR,
                        'Error: Cannot set start mode if Tamper Level is Off.');
            ApexPages.addMessage(infoMessage);
        }
        else{
                System.Debug('Command set to be scheduled');        
                asst.Pending_Start_Mode_Status__c = 'Scheduled';
                
                //Round time
                asst.Schedule_Command__c = VL_Utility.roundScheduleTimes(datetime.now(), asst.Schedule_Command__c);
                
                update asst;
                
                
                //Insert history entry                 
                vlApi.vlSettingText = asst.Start_Mode__c;
                vlApi.objAsset.Pending_Start_Mode_Status__c = 'Scheduled';
                vlApi.objAsset.Schedule_Command__c = asst.Schedule_Command__c;
                
                vlHistory = vlApi.prepareHistory('StartMode');
                vlHistory.Scheduled__c = true;  //Mark for a scheduled command
                vlHistory.Disable_Schedule_DateTime__c = asst.Schedule_Command__c;
                insert vlHistory;
        }
    }
        
    public Void cancelSchedule(){
        asst.Schedule_Command__c = null;
        asst.Pending_Start_Mode_Status__c = null;
        asst.Start_Mode__c = null;                
        update asst;
        
        //Insert history entry
        vlHistory = vlApi.prepareHistory('StartMode');
        vlHistory.Command_Value__c = 'Schedule cancelled';        
        insert vlHistory;             
    }
    
    
    //Methods for the mobile page; interface buttons are slightly different
    public void disableMachine()
    {
        asst.Start_Mode__c = 'Disabled';
        setStartMode();        
    }
    
    public void derateMachine()
    {
        asst.Start_Mode__c = 'Derated';
        setStartMode();        
    }
    
    public void enableMachine()
    {
        asst.Start_Mode__c = 'NormalOperation';        
        setStartMode();        
    }
    
}