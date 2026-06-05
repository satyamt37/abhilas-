import { LightningElement,api,track } from 'lwc';
import { NavigationMixin  } from 'lightning/navigation';
import getRewardsSettings from "@salesforce/apex/GC_CA_RewardsPromotionalController.getRewardsSettings";
import rewards_promo from "@salesforce/label/c.GC_CA_RewardsPageTitle";
import btnLabel from '@salesforce/label/c.GC_CA_AllCard';
import rewardsPromoFirstMainHeading from "@salesforce/label/c.GC_CA_rewardsPromoFirstMainHeading";
import rewardsPromoSecondMainHeading from "@salesforce/label/c.GC_CA_rewardsPromoSecondMainHeading";
import rewardsPromoCopy1 from "@salesforce/label/c.GC_CA_rewardsPromoCopy1";
import rewardsPromoCopy2 from "@salesforce/label/c.GC_CA_rewardsPromoCopy2";
import rewardsPromoCopy3 from "@salesforce/label/c.GC_CA_rewardsPromoCopy3";
import rewardsPromoCopy4 from "@salesforce/label/c.GC_CA_rewardsPromoCopy4";
import rewardsLearnMoreAnchor from "@salesforce/label/c.GC_CA_rewardsLearnMoreAnchor";
import contactUsAnchor from "@salesforce/label/c.GC_OCA_Contact_Us";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";



export default class Gc_CA_RewardsPromotional extends NavigationMixin(LightningElement) {
    catCardListUrl = "gc-ca-list-cca";
    @api accNumber;
    @track pageTitle = rewards_promo;
    @track btnLabel = btnLabel;
    @track accName;
    @track accountId;
    //@track contractLinkPageUrl='gc-validate-contract';
    @track viewYourOptionBtnUrl;
    contactsupporturl = 'contactsupport';
    @api getRewardsSettings = getRewardsSettings;
    parameters = {};
    isLoaded = false;
    labels = {
        rewardsPromoFirstMainHeading,
        rewardsPromoSecondMainHeading,
        rewardsPromoCopy1,
        rewardsPromoCopy2,
        rewardsPromoCopy3,
        rewardsPromoCopy4,
        rewardsLearnMoreAnchor,
        contactUsAnchor
      };
     
    //On load Call apex controller and set url on button click
    connectedCallback() {
        this.isLoaded = false;
        loadStyle(this, gC_Ca_Css + "/rewardsPromotional.css");

        this.parameters = this.getQueryParameters();
       // console.log('check param-- '+ JSON.stringify(this.parameters));
        if(this.parameters) {
            if(this.parameters.id) {
                this.accountId = this.parameters.id;
               // console.log('check param 22-- '+ this.parameters.id);
            } 
        }


        getRewardsSettings({
            acctId: this.accountId
          })
        .then((result) => {
            //console.log("In Result");
            //console.log(result);
            if (result.gccaSettings != undefined && result.gccaSettings != null && result.gccaSettings != "") {
                this.rewardsLearnMoreURL = result.gccaSettings.GC_CA_RewardsPromoURL__c; 
                this.accName = result.acctName;
                this.accNumber = result.acctNumLast4;
            } else {
             //   console.log("No Rewards Data Found");
            }
        
        })
        .catch((error) => {
          //  console.log("Error in Rewards Promotional");
          //  console.log(error);
        })
        .finally(() => {
            this.isLoaded = true;
        });
        
    }

    getQueryParameters() {
        var params = {};
        var search = location.search.substring(1);
    
        if (search) {
            params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
                return key === "" ? value : decodeURIComponent(value)
            });
        }
    
        return params;
    }

    gotoContactUsPage() {
        //console.log('contactsupporturl: ' + this.contactsupporturl);
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: this.contactsupporturl
            }
        });
    }

    openLink(event){
        if (event.keyCode === 13) {
            window.open(this.rewardsLearnMoreURL);
        }
    }
}