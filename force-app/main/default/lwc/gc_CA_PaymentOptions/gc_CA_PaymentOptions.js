import { LightningElement, track, api} from 'lwc';
import GC_CA_PaymentOptions from "@salesforce/label/c.GC_CA_PaymentOptions";
import GC_CA_PaymentInstructions from "@salesforce/label/c.GC_CA_PaymentInstructions";
import GC_CA_PaymentOptionsText1 from "@salesforce/label/c.GC_CA_PaymentOptionsText1";
import GC_CA_PaymentOptionsText2 from "@salesforce/label/c.GC_CA_PaymentOptionsText2";
import GC_RR_Reward_Contact_Chart_here from "@salesforce/label/c.GC_RR_Reward_Contact_Chart_here";



import btnLabel from "@salesforce/label/c.GC_CA_AllCard";
import getAccountData from "@salesforce/apex/GC_CA_PaymentOptionsController.getAccountData";
import getCatCardWireInstructions from "@salesforce/apex/GC_CA_PaymentOptionsController.getCatCardWireInstructions";
import { NavigationMixin } from "lightning/navigation";//65839
import Money_Send_Image from "@salesforce/resourceUrl/Money_Send_Image";

// Start, added for 70893 - Kevin 
import success_check_green from "@salesforce/resourceUrl/success_check_green";
import EnhancePayment from "@salesforce/label/c.GC_CA_EnhancePayment";
import EnhancePayment2 from "@salesforce/label/c.GC_CA_EnhancePayment2";
import YoureEnrolled from "@salesforce/label/c.GC_CA_YoureEnrolled";
import YoureEnrolled2 from "@salesforce/label/c.GC_CA_YoureEnrolled2";
import gc_ca_manage from "@salesforce/label/c.GC_CA_Manage";

// end 70893

export default class Gc_CA_PaymentOptions extends NavigationMixin(LightningElement) {

    @api catCardListUrl = "gc-ca-list-cca";
    @track isSpinner = false;
    accNumber;
    accName;
    accountId;
    accountDetails;
    catCardWireInstructions;
    redirectUrl;
    manageEnrollIndicator=false;
    manageAutoPayPage = "gc-autopay-ccasummary";//65839
    parameters = {};
    Money_Send_Image_Url= Money_Send_Image;
    success_check_green_URL = success_check_green;
    directDebit=false;
    label = {
        GC_CA_PaymentOptions,
        btnLabel,
        GC_CA_PaymentInstructions,
        GC_CA_PaymentOptionsText1,
        GC_CA_PaymentOptionsText2,
        GC_RR_Reward_Contact_Chart_here,
         
        EnhancePayment,
        EnhancePayment2,
        YoureEnrolled,
        YoureEnrolled2,
        gc_ca_manage,
      }

      connectedCallback() {
        this.parameters = this.getQueryParameters();
        this.redirectToManageAutoPayPage();//65839
        if(this.parameters) {
          if(this.parameters.id) {
            this.accountId = this.parameters.id;
          } 
        }       

        if (this.accountId != undefined) {
          this.getAccData();  
        }
        if (this.parameters.accNo) {
            this.accNumber = this.parameters.accNo;
          }
      }
      //Method to get the account number.
      getQueryParameters() {
          var params = {};
          var search = encodeURI(location.search.substring(1));
          if (search) {
              params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
                  return key === "" ? value : decodeURIComponent(value)
              });
          }
          return params;
      }
      //Method to get account info.
      getAccData() {
        getAccountData({accId: this.accountId})
          .then((result) => {
            if (result != undefined && result != null) {
              this.accountDetails=result[0];
              this.accName=result[0].Name; 
              this.directDebit=result[0].Direct_Debit__c;
              //console.log('directDebit:: '+this.directDebit);
              this.getWireInstructions();
            } 
            this.isSpinner = true;
          })
          .catch((error) => {
           // console.log(error);
            this.isSpinner = true;
          });
    }
      //Method to get the catcard wireinstructions    
      getWireInstructions(){
        var accSourceDb = this.accountDetails.SOURCE__c;
        
        // console.log('accountSource:: '+accSourceDb);
        getCatCardWireInstructions({accSourceDb: accSourceDb}).then(result => {
          this.catCardWireInstructions = result[0].finalInstructions;
          this.manageEnrollIndicator= result[0].enrollIndicator;
          //console.log('log:: '+ this.catCardWireInstructions+ result[0].enrollIndicator);
        }).catch(error => {
          // console.log(error);
        });

      }
      //65839
      redirectToManageAutoPayPage() {
        this[NavigationMixin.GenerateUrl]({
            type: "comm__namedPage",
            attributes: {
              pageName: this.manageAutoPayPage
            },
            state: { show: 'GC_AutoPay_CCASummary' }
        }).then((url) => {
            this.redirectUrl = url;
        });
      }     
}