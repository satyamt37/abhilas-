public class GC_OCA_Push_To_TSYS_Handler {

    @AuraEnabled
    public static void pushToTSYS(Id ocaObjectId) {
        try {
            if (ocaObjectId != null) {
                GC_OCA_Utils.performCatCardCalloutAsync(ocaObjectId);
            } 
        } catch (Exception e) {
           
        }
    }
}