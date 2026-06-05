public class LEX_CalculateBuyout {
    
    public LEX_CalculateBuyout() {
        
    }
    
	@AuraEnabled
    public static String calculateBuyout(Id recordId) {
        return BuyoutFormulas.calculateBuyout(recordId);
    }
    
}