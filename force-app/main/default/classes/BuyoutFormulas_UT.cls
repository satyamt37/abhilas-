/*****************************************************************************************************
 *  Description: Test code coverage for BuyoutFormulas
 *  Created By: Ankit Gupta  03/12/2014  
 *  Revision Log:
 *  Date            Modified by     Modification Details
 *  03/12/2014      Ankit Gupta     Test class created
 ******************************************************************************************************/
@IsTest
public class BuyoutFormulas_UT{

    //  Variables declaration.
    static User user1 ;
    static UserRole userRole1 ;
    static UserRole userRole2 ;
    static contract_c__c newContract;
    static map<string, id> recTypeMap = new map<string, id>();
    static list<Buyout__c> lstBO = new list<Buyout__c>();

    /*  
     *  Main Test method.
     *  This method makes call to test data creation method to create/update test data.
     *  Execute APEX testing.
     */
    public static testMethod void BuyoutFormulas_UT(){

        //  Call method to insert test data.     
        insertTestData();

        //Execute test as Admin user.                              
        System.runAs(user1){
            Test.startTest();   

            newContract = utilTestCRMService.createContract('Test Contract', 'USD');  //Create Contract. All Buyouts will be attached to this contract.

            generateBuyout(recTypeMap.get('Manual_Buyout'));    //Create Buyouts of record type 'Manual_Buyout'
            generateBuyout(recTypeMap.get('Tax_Lease_Buyout'));     //Create Buyouts of record type 'Tax_Lease_Buyout'
            generateBuyout(recTypeMap.get('SA_Manual_Buyout'));     //Create Buyouts of record type 'SA_Manual_Buyout'
            generateBuyout(recTypeMap.get('SA_Tax_Lease_Buyout'));      //Create Buyouts of record type 'SA_Tax_Lease_Buyout'

            insert lstBO;       //Insert bulk Buyouts list.
            for(Buyout__c rec: lstBO){
                BuyoutFormulas.calculateBuyout(rec.ID);
            }
           Buyout__c b =[select BO_Man_Perdiem_Interest__c from Buyout__c where id=:lstBO.get(0).id limit 1];
           system.debug('Test'+b.BO_Man_Perdiem_Interest__c );
           System.assertEquals('0.00347',String.ValueOf(b.BO_Man_Perdiem_Interest__c).subString(0,7) );

           Test.stopTest();
        }
    }

    //Supporting method for test method. This creates bulk Buyouts of different record types.
    static void generateBuyout(Id recTypeId){
            Buyout__c newBuyout = new Buyout__c( 
                    RecordTypeId = recTypeId, 
                    Contract__c = newContract.Id,
                    BO_Man_Net_Present__c = 12.5, 
                    BO_Man_Interest_Rate__c = 10.00, 
                    BO_Man_Additional_Days_Interest__c = 5, 
                    Number_of_Current_Past_Due_Payments__c = 4, 
                    Payment_Amount__c = 1000.00, 
                    Partial_Payment__c = 12.5,
                    Net_Investment__c = 10.15,
                    Additional_Taxes__c = 10,
                    Late_Charges_Due__c = 1290.48,
                    Misc_Charges_Due__c = 288.29,
                    Buyout_Fee__c = 29,
                    Over_Payment__c = 20.00,
                    Suspended_Cash__c = 30.00,
                    CAT_Insurance_BO__c = 10,
                    Pre_Pay_premium__c = 10,
                    BO_Tax_Casualty_Value__c = 2,
                    BO_Tax_Casualty_Value_Percent__c = 10,
                    BO_Tax_Gross_Contract_Amount__c = 10,
                    BO_Tax_Fair_Market_Value__c = 10,
                    Sales_Tax_OR_GST_HST_Rate__c = 10,
                    PST_Rate__c = 10,
                    BO_Tax_Include_Sales_Tax_on_PPT__c = 'Yes',
                    BO_Tax_PPT_Actual__c = 10,
                    BO_Tax_PPT_Estimated__c = 10,
                    CSA_Tax_Amount__c = 10,
                    SA_Man_Principal_Balance_Remaining__c = 10,
                    SA_Man_Interest_Rate__c = 10,
                    SA_Man_Number_of_days_Pre_Sale_Per_Diem__c = 10,
                    SA_Man_Number_of_days_Post_Sale_Per_Diem__c = 10,
                    Asset_Recovery_and_Transport_Fee__c = 10,
                    Repairs_and_Storage__c = 10,
                    Legal__c = 10,
                    Sale_Net__c = 10,
                    SA_Tax_Casualty_Value__c = 10,
                    SA_Tax_Unpaid_Rentals__c = 10,
                    SA_Tax_Property_Tax__c = 10,
                    SA_Tax_Estimated_Property_Tax__c = 10,
                    SA_Tax_SMM_TERP_TAX__c = 10,
                    SA_Last_Full_Payment_Made__c = date.today() - 10,
                    Proceeds_Date__c = date.today()+1               
                    );
            lstBO.add(newBuyout);
    }

    // Test data creation method.
    static void insertTestData(){
        userRole1 = utilTestCRMService.createRole('Manager All', null);
        userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
        user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
        list<RecordType> recTypes = [Select r.SobjectType, r.Name, r.Id, r.DeveloperName From RecordType r Where sobjecttype = 'Buyout__c'];
        for(RecordType rt: recTypes){
            recTypeMap.put(rt.DeveloperName, rt.Id);
        }
    }  
}