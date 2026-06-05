import { api, LightningElement, wire, track } from 'lwc';
import pageTitle from "@salesforce/label/c.GC_PaymentOptions";
import btnLabel from "@salesforce/label/c.GP_View_All";
import contractData from "@salesforce/apex/GC_PaymentOptionsController.getContract";
import getCountryData from "@salesforce/apex/GC_PaymentOptionsController.getCountrySettings";
import getUserData from "@salesforce/apex/GC_PaymentOptionsController.getUserInfo";
import contractName from "@salesforce/label/c.GP_Contract";
import accountName from "@salesforce/label/c.GP_Account_Name";
import { loadStyle } from "lightning/platformResourceLoader";
import FONT_AWESOME from '@salesforce/resourceUrl/fontawesome';
import TOOLTIP_CSS from '@salesforce/resourceUrl/CEAcountrytooltip';
import { CurrentPageReference } from 'lightning/navigation';
export default class Gc_paymentOptions extends LightningElement {
  label = {
    pageTitle,
    btnLabel,
    contractName,
    accountName
  };
  @api catCardListUrl = "gc-contracts";
  @track accName;
  @track recordId;
  @api accNumber;
  @track countrySettings;
  @track contract;
  productName;
  sharingCPF;
  sharingCMF;
  paymentMethod;
  productName;
  countryProductName;
  @track isLoaded = false;
  @track isSpinner = false;
  currentPageReference = null; 
  urlStateParameters = null;
  isCssLoaded = false;
  async connectedCallback() {
    await this.getCountryInfo();
    await this.getPaymentOptionsResp();
    await this.getUserInfo();
    this.isLoaded = true;
  }
  renderedCallback() {
    if (this.isCssLoaded) return;
    this.isCssLoaded = true;

    loadStyle(this, FONT_AWESOME + '/Font-Awesome/css/all.min.css');
    loadStyle(this, TOOLTIP_CSS + '/CEAcountryTooltip/CEAcountryTooltip.css');
}
  @wire(CurrentPageReference)
  getStateParameters(currentPageReference) {
     if (currentPageReference) {
        this.urlStateParameters = currentPageReference.state;
        this.setParametersBasedOnUrl();
     }
  }
setParametersBasedOnUrl() {
    var contractId = this.urlStateParameters.contractId || null;
    this.recordId =  decodeURIComponent(contractId);
  }
  async getCountryInfo(){
    await getCountryData()
    .then((result) => {
      //console.log("Result retruned from controller is" + JSON.stringify(result));
      if (result != undefined && result != null && result != 0) {
        this.countrySettings = result;
        this.countryProductName = result.Product_Name__c;
      }
    })
    .catch((error) => {
      console.log("In PaymentOptions Controller ");
      console.log(error);
    });
  }
  async getPaymentOptionsResp() {
    await contractData({ contractId: this.recordId })
      .then((result) => {
        //console.log("Result retruned from controller is" + JSON.stringify(result));
        if (result != undefined && result != null && result != 0) {
          this.contract = result;
          this.accName = result.Name;
          this.accNumber = result.Account__r.Name;
          this.productName = result.Product_Name__c;
          this.sharingCPF = result.SHARING_CPF__c;
          this.sharingCMF = result.SHARING_CMF__c;
          this.paymentMethod = result.Payment_Method__c;
          this.productName = result.Product_Name__c;
          
          document.dispatchEvent(new CustomEvent
                                    ("fireAccountDetails", 
                                        { "detail" : 
                                            { event: "accountDetails", 
                                                templateName: 'MCF_PayOptions', 
                                                customerID: result.Account__r.RR_CCID__c, 
                                                companyName: result.Account__r.Name
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
        }
        this.isSpinner=true;
      })
      .catch((error) => {
        console.log("In PaymentOptions Controller ");
        console.log(error);
        this.isSpinner=true;
      });
  }
  async getUserInfo() {
    await getUserData()
      .then((result) => {
        if (result != undefined && result != null) {
          document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_PayOptions_Dealer', 
                                                dealerCustomerId: result.dealerCustomerId, 
                                                dealerCode: result.dealerCode,
                                                dealerName: result.dealerName
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
        }
        this.isSpinner=true;
      })
      .catch((error) => {
        console.log("In get dealer data ");
        console.log(error);
      });
  }
}