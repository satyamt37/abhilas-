import { LightningElement, api, track, wire} from 'lwc';
import btnLabel from "@salesforce/label/c.GP_View_All";
import { CurrentPageReference } from 'lightning/navigation';
import contractName from "@salesforce/label/c.GP_Contract";
import accountName from "@salesforce/label/c.GP_Account_Name";
import GP_Tax_Letter from "@salesforce/label/c.GP_Tax_Letter";
import GP_Important from "@salesforce/label/c.GP_Important";
import getContractData from "@salesforce/apex/GC_BR_TaxletterController.getContract";
import getPathPrefix from "@salesforce/apex/GC_BR_TaxletterController.getPathPrefix";
import GC_BR_TaxLetter_Instruction1 from "@salesforce/label/c.GC_BR_TaxLetter_Instruction1";
import GC_BR_TaxLetter_Instruction2 from "@salesforce/label/c.GC_BR_TaxLetter_Instruction2";
import GC_BR_TaxLetter_Instruction3 from "@salesforce/label/c.GC_BR_TaxLetter_Instruction3";
import GC_BR_TaxLetter_Instruction4 from "@salesforce/label/c.GC_BR_TaxLetter_Instruction4";
export default class Gc_BR_TaxLetter extends LightningElement {
@api contractListUrl = "gc-contracts";
@track isSpinner = false;
@track recordId;
@track contractName;
accName;
accNumber;
accountId;
sourceDB;
accno;
contractId;
pdfurl;
TaxLetterPDF = null;
    
    label = {
        btnLabel,
        contractName,
        accountName,
        GP_Tax_Letter,
        GP_Important,
        GC_BR_TaxLetter_Instruction1,
        GC_BR_TaxLetter_Instruction2,
        GC_BR_TaxLetter_Instruction3,
        GC_BR_TaxLetter_Instruction4
    };
    @wire(CurrentPageReference)
        getStateParameters(currentPageReference) {
           if (currentPageReference) { 
              this.recordId = currentPageReference.state?.contractId;
              this.contractId = this.recordId;
              this.getContractInfo();
           }
        }
    connectedCallback() {

    }
    getContractInfo(){
            getContractData({ contractId: this.recordId })
            .then((result) => {
              if (result != undefined && result != null && result != 0) {
                this.accName = result.Name;
                this.accNumber = result.Account__r.Name;
                this.contractName=result.Name;
                this.accountId=result.Account__c;
                this.sourceDB = result.SOURCE__c;
                this.accno= result.Account__r.CCAN__c;
              }
              this.isSpinner=true;
              this.generateLetter();
            })
            .catch((error) => {             
              this.isSpinner=true;
            });
    
        }
        generateLetter() {
                this.pdfurl = null;
                var pathPrefix;
                getPathPrefix()
                .then((result) => {
                    pathPrefix = result;
                    pathPrefix = pathPrefix.replace('/s','');
                    var pdfURL = encodeURI(pathPrefix + "/GC_BR_TaxLetterPDF?contractId=" + this.contractId);
                    this.pdfurl = pdfURL;
                })
                .catch(error => {
                    this.showError(error?.body?.message || 'Unknown error occurred');
                });             
            }
            openAttachment(){
                window.open(this.pdfurl);
            }
        
            showError(message) {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: 'Letter generation fail',
                        variant: 'error'
                    })
                );
            }
}