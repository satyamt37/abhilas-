import { LightningElement,api,track } from 'lwc';
import { NavigationMixin  } from 'lightning/navigation';
import getContractPromotionalUrl from "@salesforce/apex/GC_CA_ContractPromotionalController.getContractPromotionalUrl";
import contractsPromoFirstMainHeading from "@salesforce/label/c.GC_CA_ContractsPromoFirstMainHeading";
import contractsPromoFirstSubHeading from "@salesforce/label/c.GC_CA_ContractsPromoFirstSubHeading";
import contractsPromoSecondMainHeading from "@salesforce/label/c.GC_CA_ContractsPromoSecondMainHeading";
import contractsPromoSecondSubHeading1 from "@salesforce/label/c.GC_CA_ContractsPromoSecondSubHeading1";
import contractsPromoSecondSubHeading2 from "@salesforce/label/c.GC_CA_ContractsPromoSecondSubHeading2";
import contractsPromoButtonLinkYourAccount from "@salesforce/label/c.GC_CA_ContractsPromoButtonLinkYourAccount";
import contractsPromoButtonViewYourOptions from "@salesforce/label/c.GC_CA_ContractsPromoButtonViewYourOptions";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
export default class Gc_CA_ContractPromotional extends NavigationMixin(LightningElement) {
    @api catCardUrl = 'gc-validate-contract';
    @track contractLinkPageUrl='gc-validate-contract';
    @track viewYourOptionBtnUrl;
    contractUrl="gc-contracts";
    isLoaded=false;
    labels = {
        contractsPromoFirstMainHeading,
        contractsPromoFirstSubHeading,
        contractsPromoSecondMainHeading,
        contractsPromoSecondSubHeading1,
        contractsPromoSecondSubHeading2,
        contractsPromoButtonLinkYourAccount,
        contractsPromoButtonViewYourOptions
      };
    //On load Call apex controller and set url on button click
  connectedCallback() {
    loadStyle(this, gC_Ca_Css + "/contractPromotional.css");
    getContractPromotionalUrl()
      .then((result) => {
        //console.log("In Result");
        //console.log(result);
        var urlLinkData=result.urlLinkData;
        if (urlLinkData[0] != undefined && urlLinkData[0] != null && urlLinkData[0] != "") {   
          this.viewYourOptionBtnUrl = urlLinkData[0].Contract_PromoURL__c;
          if(result.isContractLink){
            this.gotoContractListPage();
          
          }else{
            this.isLoaded = true;
          }
          
        } 
        else {
          //console.log("No Contract Data Found");
          this.isLoaded = true;
        }
      
      })
      .catch((error) => {
        //console.log("Error in Contracts Promotional");
        //console.log(error);
        this.isLoaded = true;
      });
  }

    redirectToAddAccountsPage(event) {
          this[NavigationMixin.Navigate]({
           type: 'comm__namedPage',
           attributes: {
               pageName: this.contractLinkPageUrl
           }
           // , state: {'para': ''}
       });
       }

       gotoContractListPage() {
           this[NavigationMixin.Navigate]({
           type: 'comm__namedPage',
           attributes: {
               pageName: this.contractUrl
           }
       });
     }
     redirectpage() {
      window.open( 
        this.viewYourOptionBtnUrl, "_blank");
     }
}