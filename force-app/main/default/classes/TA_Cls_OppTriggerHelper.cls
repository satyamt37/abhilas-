public class TA_Cls_OppTriggerHelper {
    
    public static final string OPPORTUNITY_STAGE_OPPORTUNITY = 'Mobile Quote App';//Opportunity ALM 2476
    public static final string OPPORTUNITY_FORECAST_OMITTED = 'Omitted';
    public static final string OPPORTUNITY_FORECAST_PIPELINE = 'Pipeline';
    public static final string STANDARD_OPPORTUNITY_RECORDTYPE_DEVELOPER_NAME  = 'Standard_Opportunity_Record_Type';
    
    Static Set<String> fieldsInContext = new Set<String>{
        'Physical_Damage_Insurance__c', 
            'EPP_ESC__c',
            'Tax_1__c',
            'Tax_2__c',
            'Tax_3__c',
            'Dealer_Specific_Tax1__c',
            'Dealer_Specific_Tax2__c',
            'Dealer_Specific_Tax3__c',
            'Dealer_specific_Additional_Costs__c',
            'Dealer_specific_Additional_Fees__c',
            'Additional_Costs__c',
            'Additional_Fee__c'};
                 //checking owner change -23325
                public Static void updateOppShare(Map<id,Opportunity> oppMap,Map<id,Opportunity> oldOppMap){
                   
                    Set<Id> oppIds = oppMap.keyset();
                    List<OpportunityShare> objAccountShareLst = new List<OpportunityShare>();
                    for(Id o:oppIds){
                        if(String.valueof(oppMap.get(o).get('OwnerId')) != String.valueof(oldOppMap.get(o).get('OwnerId'))){
                            OpportunityShare objAccountShare = new OpportunityShare();
                            objAccountShare.OpportunityAccessLevel = 'Edit';
                            objAccountShare.OpportunityId = o;
                            objAccountShare.RowCause = 'Manual';
                            objAccountShare.UserOrGroupId = String.valueof(oldOppMap.get(o).get('OwnerId'));
                            objAccountShare.OpportunityAccessLevel = 'Read';
                            objAccountShareLst.add(objAccountShare);
                        }
                    }
                    if(!objAccountShareLst.isEmpty() && Schema.SObjectType.OpportunityShare.isCreateable()){
                        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, objAccountShareLst);
                        insert securityDecision.getRecords();
                    }
                } 
    
    
    
    
    
    public Static void updateOppLineItems(Map<id,Opportunity> oppMap,Map<id,Opportunity> oldOppMap){
        
        //Set<Id> oppIds = oppMap.keyset();
        Integer productsPerOpp=0;
        List<OpportunityLineItem> liToUpdate = new  List<OpportunityLineItem> ();
        Map<Id,list<OpportunityLineItem>> opProdMap = new Map<Id,list<OpportunityLineItem>>();
        List<OpportunityLineItem> products =  [SELECT Id, OpportunityId,UnitPrice, Cash_Down_Per_Product__c,TotalPrice, Total_Cash_Down__c,Total_Net_Trade__c,Net_Trade_Per_Product__c
                                               FROM OpportunityLineItem 
                                               WHERE OpportunityId=:oppMap.keyset()];
        System.debug('products '+products);
        //Populating Map opp Id ===> Products
        for(Opportunity op:oppMap.values()){
            List<OpportunityLineItem> prdList = new  List<OpportunityLineItem>();
            for(OpportunityLineItem prd:products){
                if(op.Id == prd.OpportunityId){
                    prdList.add(prd);
                }
            }
            if(prdList.size() >0){
                opProdMap.put(op.id,prdList);  
            }
        }
        //Calculating Downpayment and Fee ratio.
        for(ID key:opProdMap.keySet()){
            Decimal totalFeePercent=0;
            Decimal totalFeeAmount=0;
            Decimal downpayPercentVal=0;
            Decimal tradein=0;
            Boolean isDownPayChanged=false;
            Boolean isTradeInChanged=false;
            Boolean isContextFieldsChanged=isContextFieldsChanged(key,fieldsInContext,oppMap,oldOppMap);
            Boolean isLineItemUpdated=false;//This value is set to true when Amount on the opp is changed which means one of the 
            //Line item Unit price is changed
            if(oppMap.get(key).Amount != null && oppMap.get(key).Amount != oldOppMap.get(key).Amount){
                isLineItemUpdated=true;
            }
            if(String.isNotBlank(oppMap.get(key).Down_Payment__c) && oppMap.get(key).Down_Payment__c != oldOppMap.get(key).Down_Payment__c || isLineItemUpdated){
                System.debug('Down_Payment__c '+oppMap.get(key).Down_Payment__c);
                downpayPercentVal=percentValue(oppMap.get(key).Down_Payment__c,oppMap.get(key).Amount);
                System.debug('downpayPercentVal '+downpayPercentVal);
                isDownPayChanged=true;
            }else if(String.isBlank(oppMap.get(key).Down_Payment__c) && oppMap.get(key).Down_Payment__c != oldOppMap.get(key).Down_Payment__c || isLineItemUpdated){
                downpayPercentVal=percentValue('0',oppMap.get(key).Amount);
                isDownPayChanged=true;
            }
            if(oppMap.get(key).Trade_In__c != null && oppMap.get(key).Trade_In__c != oldOppMap.get(key).Trade_In__c ){
                tradein=percentValue(oppMap.get(key).Trade_In__c,oppMap.get(key).Amount);
                isTradeInChanged=true;
            }
            
            if(isContextFieldsChanged || isLineItemUpdated){
                
                for(String field:fieldsInContext){
                    if(null != oppMap.get(key).get(field)){
                        totalFeeAmount = totalFeeAmount+percentValue(String.valueOf(oppMap.get(key).get(field)),oppMap.get(key).Amount); 
                    }
                    
                } 
                totalFeePercent = totalFeeAmount/oppMap.get(key).Amount;
            }
            for(OpportunityLineItem oli:opProdMap.get(key)){
                if(0!=totalFeePercent){
                    oli.Fees_Taxes__c= oli.UnitPrice * totalFeePercent; 
                }
                if(0!=downpayPercentVal){
                    System.debug('downpayPercentVal not zero '+downpayPercentVal);
                    oli.Cash_Down_Per_Product__c =(oli.UnitPrice * downpayPercentVal/oppMap.get(oli.OpportunityId).Amount).round(System.RoundingMode.HALF_EVEN);
                }
                if (downpayPercentVal == 0){
                    System.debug('downpayPercentVal is zero '+downpayPercentVal);
                    oli.Cash_Down_Per_Product__c =0;
                }
                if(0!=tradein){
                    oli.Net_Trade_Per_Product__c =(oli.UnitPrice * tradein/oppMap.get(oli.OpportunityId).Amount).round(System.RoundingMode.HALF_EVEN);
                }
                if(isDownPayChanged || isLineItemUpdated ||isTradeInChanged || isContextFieldsChanged){
                    liToUpdate.add(oli);
                }
            }
            
        }
        
        if(liToUpdate.size() >0){
            Update liToUpdate;  
        }
        
    }
    public static Decimal percentValue(String value , Decimal compareVal){
        System.debug('value '+value+' compareVal'+compareVal);
        if(null != value){
            if(value.contains('%')){
                return Decimal.valueof(value.removeEnd('%'))*compareVal/100;
            }else{
                return Decimal.valueof(value);
            }
        }else{
            return 0;
        }
        
    }
    public Static Boolean isContextFieldsChanged(ID sObjID,Set<String> fields,Map<id,Opportunity> newMap,Map<id,Opportunity> oldMap){
        Boolean flag=false;
        for(String field:fields){
            if(String.valueof(newMap.get(sObjID).get(field)) != String.valueof(oldMap.get(sObjID).get(field))){
                flag= true;
                break;
            }
        }
        return flag;  
    }
    
    /* This method updates the forecast category on new opportunities that are of standard opportunity record type if they are saved 
with "Omitted" forecast category. The default forecast is set to Omitted for new opportunities lightning and this is a temporary 
fix  until lighting is  updated so that the forecast catagory on new opportunities is populated based on the default stage for the
Opportunity record type.*/
    //ALM 2476
    /*public static void updateForeCastToPipeplineForNewOpportunities(List<Opportunity> newOpps){
try{

Id standardOpportunityRecordTYpeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Opportunity', STANDARD_OPPORTUNITY_RECORDTYPE_DEVELOPER_NAME).Id;

for(Opportunity opp: newOpps){
if(opp.RecordTypeId == standardOpportunityRecordTYpeId
&& OPPORTUNITY_STAGE_OPPORTUNITY.equalsIgnoreCase(opp.StageName) 
&& OPPORTUNITY_FORECAST_OMITTED.equalsIgnoreCase(opp.ForecastCategoryName)){
opp.ForecastCategoryName = OPPORTUNITY_FORECAST_PIPELINE; // Comment for ALM 2476
}
}
}
catch(Exception ex){
System.debug('Faild to update Opportunity ForeCast: ' + ex.getMessage() + ex.getStackTraceString());
}
}*/
}