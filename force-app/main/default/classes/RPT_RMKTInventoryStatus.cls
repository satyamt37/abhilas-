public class RPT_RMKTInventoryStatus {
    public List<Asset__c> fpdAssetList{get;set;}
    public void fetchData() {
      fpdAssetList = [SELECT Id, Name,Invoice__c,Inspection__c ,Date_Invoiced__c,Redemption__c,Repair__c,Auction_Date__c,Sales_Date__c,Sales_Rep__c,Sales_Type__c,Sold_Status__c,Sold_to__c,Consigned_Date__c,Date_received__c,Transport__c,Disposition_Code__c,Model__c,Net_Investment__c,Year__c,SerialNumber__c,Customer_Contact_Name__c,Disposition_Date__c,Inventory_Date__c,Inventory_Value__c, 
                       (SELECT Id, Name,Removed_CatUsed__c,Average_Auction__c,Retail_Asking_Price__c,Cat_Used_Expired_Date__c from Remarketing_CAT_Used__r),
                       (SELECT Id,Date_Requested__c,NOS_Sale_Date__c from Notice_of_Sales__r),(SELECT Date_of_Arrival__c,Freight_Requested__c,Inspected_Received__c,Requested_By__c,Inspection_Requested__c,Repairs_Completed__c,Date_Requested__C from Remarketing_Related_Activities__r),
                       (SELECT Id,Name,Inventory_On_Hold_Until__c,end_Date__c,Start_Date__c,Release_Inventory_Hold__c from Remarketing_Holds__r),
                       (SELECT Id,Name,Release_Start__c from Asset_Releases__r),
                       (SELECT WriteDown_Entry_Date__c from Asset_Write_downs__r),
                       (SELECT PAID_DATE__c from Payables__r)
                       from Asset__c ORDER BY Dealer_Name__c,CreatedDate DESC LIMIT 2000 ];      
    }
}