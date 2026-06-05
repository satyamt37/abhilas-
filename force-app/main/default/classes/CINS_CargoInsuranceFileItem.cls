public class CINS_CargoInsuranceFileItem {
    //CINS_CargoInsuranceFileItem

    
    @auraenabled public String pdfRequest;
    @auraenabled public String docName;
    @auraenabled public String docDescription;
    @auraenabled public String errorCode;
    @auraenabled public String errorDescription;
    @auraenabled public String displayMessage;
    @auraenabled public string cargoFileID;
    @auraenabled public string cargoInvoiceFileID;
    
   
    
    public CINS_CargoInsuranceFileItem(String pdfRequest,String docName,String docDescription,String errorCode,String errorDescription,String displayMessage){
        this.pdfRequest = pdfRequest;
        this.docName = docName;
        this.docDescription = docDescription;
        this.errorCode = errorCode;
        this.errorDescription = errorDescription;
        this.displayMessage = displayMessage;
        
    }
        
    
}