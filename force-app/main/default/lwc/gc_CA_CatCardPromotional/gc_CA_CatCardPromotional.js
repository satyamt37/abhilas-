import { LightningElement, wire, track, api } from "lwc";
import CATCARD from "@salesforce/resourceUrl/GC_CA_CatCardPromotionalImage";

import promotionalHeading from "@salesforce/label/c.GC_CA_CatCardPromotionalHeading";
import promotionalSubHeading from "@salesforce/label/c.GC_CA_CatCardPromotionalSubHeading";
//import revolvingAccountCatCardName from "@salesforce/label/c.GC_CA_RevolvingAccountCatCardName";
//import invoiceCatCardName from "@salesforce/label/c.GC_CA_InvoiceCatCardName";
//import revolvingAccountCatCardLabel from "@salesforce/label/c.GC_CA_RevolvingAccountCatCardLabel";
//import invoiceCatCardLabel from "@salesforce/label/c.GC_CA_InvoiceCatCardLabel";
//import revolvingAccountCardDescription from "@salesforce/label/c.GC_CA_RevolvingAccountCardDescription";
//import invoiceCardDescription from "@salesforce/label/c.GC_CA_InvoiceCardDescription";
import catCardPromotionalButtonLabel from "@salesforce/label/c.GC_CA_CatCardPromotionalButtonLabel";
import applyForCreditButtonLabel from "@salesforce/label/c.GC_OCA_ApplyForCreditButtonLabel";
//import catCardFooterLine from "@salesforce/label/c.GC_CA_CatCardFooterLine";
import catCardDescription from "@salesforce/label/c.GC_CA_CatCardDescription";
import learnMoreCatCardLinkTitle from "@salesforce/label/c.GC_CA_CatCardLearnMoreTitle";
import learnMoreCatCardLinkTitleDesc from "@salesforce/label/c.GC_CA_CatCardLearnMoreLinkDesc";
import getCatCardPromotionalUrl from "@salesforce/apex/GC_CA_CatCardPromotionalController.getCatCardPromotionalUrl";
import isGuestUser from "@salesforce/apex/GC_CA_CatCardPromotionalController.isGuestUser";
import { NavigationMixin  } from 'lightning/navigation';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
/** US:71151 Starts */
import GC_CatCardWireFrame from "@salesforce/resourceUrl/GC_CatCardWireFrame";
import GC_ManWithGlasses from "@salesforce/resourceUrl/GC_ManWithGlasses";
import CatCardPromoContent from "@salesforce/label/c.GC_CatCardPromoContent";
import CatCardPromoTitle from "@salesforce/label/c.GC_CatCardPromoTitle"; 
import CatCardPromoSubTitle from "@salesforce/label/c.GC_CatCardPromoSubTitle";
import CatCardPromoExclusiveOffers from "@salesforce/label/c.GC_CatCardPromoExclusiveOffers";
import CatCardPromoApplyNow from "@salesforce/label/c.GC_CatCardPromoApplyNow";
import CatCardPromoAlreadyLinked from "@salesforce/label/c.GC_CatCardPromoAlreadyLinked";
import CatCardPromoLinkAccount from "@salesforce/label/c.GC_CatCardPromoLinkAccount";
import CatCardPromoLinkAccountEndPart from "@salesforce/label/c.GC_CatCardPromoLinkAccountEndPart";
import CatCardPromoCard from "@salesforce/label/c.GC_CatCardPromoCard";
import CatCardPromoCat from "@salesforce/label/c.GC_CatCardPromoCat";
import getCatCardPromoView from "@salesforce/apex/GC_CA_CatCardPromotionalController.getCatCardPromoView";
/** US:71151 Ends */
export default class Gc_CA_CatCardPromotional extends NavigationMixin(LightningElement) {
  @track catCardblack = CATCARD + "/ccmxpromopage.png"; //"/cardblack.png";
 // @track catCardgrey = CATCARD + "/cardgrey.png";
  @track PromoURL_RevolvingCard = "";
  @track PromoURL_Invoicing = "";
  @track errorInGetCatCardPromotionalUrl = "";
  @track isLoaded = false;
  @api catCardUrl = 'gc-validate-contract'; // Added by SM for redirection //?catcard=true
  @api ocaLandingPageUrl = 'gc-oca-tab'; // Added by Ankita for redirection // userstory-8296
  @api ocaLandingPageUrl_UnauthenticateLogin = 'apply'; // for US-11269
  /** US:71151 Starts */
  LogInUserCountryCheckingUS = false;
  LogInUserCountryCheckingCA=false;
  LogInUserCountryCheckingMX=false;
  NewPromotionalPage;
  formatLabel='';
  /** US:71151 Ends */

 @wire (isGuestUser) 
 guestUser;
  
  listCatCardUrl='gc-ca-list-cca';
  static delegatesFocus = true;
  /** US:71151 Starts */
  catCardWireImage ;
  catCardmanImage;
  /** US:71151 Starts */
  catCardLabels = {
    promotionalHeading,
    promotionalSubHeading,
    catCardPromotionalButtonLabel,
    catCardDescription,
    learnMoreCatCardLinkTitle,
    learnMoreCatCardLinkTitleDesc,
    applyForCreditButtonLabel,
    CatCardPromoContent,CatCardPromoTitle,
    CatCardPromoSubTitle,CatCardPromoExclusiveOffers,
    CatCardPromoApplyNow,CatCardPromoAlreadyLinked,
    CatCardPromoLinkAccount,CatCardPromoLinkAccountEndPart,
    CatCardPromoCard,CatCardPromoCat
  };
  //On load Call apex controller and set url for both the card
  connectedCallback() {
    /** US:71151 Starts */
    this.GetPromoView();
    this.catCardWireImage=GC_CatCardWireFrame;
    this.catCardmanImage=GC_ManWithGlasses;
    /** US:71151 Ends */
    loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
    loadStyle(this, gC_Ca_Css + "/accountsummarycatcard.css");
    getCatCardPromotionalUrl()
      .then((result) => {
        //console.log("result");
        //console.log(result);
        //console.log("In Result Block");
        var urlLinkData=result.urlLinkData;
     
        if (urlLinkData[0] != urlLinkData && urlLinkData[0] != null && urlLinkData[0] != "") {   

         // this.PromoURL_Invoicing = urlLinkData[0].PromoURL_Invoicing__c;
          this.PromoURL_RevolvingCard = urlLinkData[0].PromoURL_Revolving__c;
          if(result.isCatCardLink){
            this.gotoCatCardListPage();
          }else{
            this.isLoaded = true;
          }
        } 
        else {
         // console.log("No Cat Card Data Found");
          this.isLoaded = true;
        }
       
      })
      .catch((error) => {
       // console.log("Error in Cat Card Promotional");
       // console.log(error);
        this.isLoaded = true;
      });
  }
  redirectpage(event) {
    this[NavigationMixin.Navigate]({
        type: 'comm__namedPage',
        attributes: {
            pageName: this.catCardUrl
        }
        // , state: {'catcard': 'true'}
    });
  }
  gotoCatCardListPage() {
      //console.log('listCatCardUrl: '+this.listCatCardUrl);
         this[NavigationMixin.Navigate]({
         type: 'comm__namedPage',
         attributes: {
             pageName: this.listCatCardUrl
         }
     });
   }
   
 openLink(event){
   
   if (event.keyCode === 13) {
  window.open(this.PromoURL_RevolvingCard);
   }
 }
 
  redirectToOcaLandingPage(event) {
    if (this.guestUser.data) {
      this[NavigationMixin.Navigate]({
        type: 'comm__namedPage',
        attributes: {
          pageName: this.ocaLandingPageUrl_UnauthenticateLogin
        }

      });
    }
    else {
      this[NavigationMixin.Navigate]({
        type: 'comm__namedPage',
        attributes: {
          pageName: this.ocaLandingPageUrl
        }

      });
    }
  }
  /** US:71151 Starts */
   GetPromoView()
  {
    getCatCardPromoView({})
        .then((result) => {
          // console.log('log in country '+result);
          if (result == true) {
            this.NewPromotionalPage = true;

          }
        })
        .catch((error) => {
      //console.log(error);
    });
  }

   redirectLinkCatCardPage(event) {
    // console.log('promo page '+this.catCardUrl);
     this[NavigationMixin.GenerateUrl]({
            type: 'comm__namedPage',
            attributes: {
                pageName: this.catCardUrl
            },
        }).then(url => {
           event.preventDefault();
          // console.log('url cat card '+url);
          window.open(url, '_blank');
      });
    }
    /** US:71151 Ends */
}