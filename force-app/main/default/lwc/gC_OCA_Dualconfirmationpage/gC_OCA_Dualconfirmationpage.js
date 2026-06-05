import { LightningElement, api } from 'lwc';

import headerContent from '@salesforce/label/c.GC_OCA_TilesHeader';
//import actionButton from '@salesforce/label/c.GC_OCA_GoToDashboard'; // commented for 89519
import actionButton from '@salesforce/label/c.GC_OCA_Go_to_dashboard_Button'; // Added for 89519
import SERVICE_IMAGES from "@salesforce/resourceUrl/GC_OCA_Images";
import equipFinancingHeader from '@salesforce/label/c.GC_OCA_equipmentFinancingHeader';
import catCardHeader from '@salesforce/label/c.GC_OCA_CatCardHeader';
import equipFinancingContent from '@salesforce/label/c.GC_OCA_equipmentFinancingContent';
import equipFinancingApproved from '@salesforce/label/c.GC_OCA_equipmentfinancingapproved';
import catCardContentPending from '@salesforce/label/c.GC_OCA_CatCardContentPending';
import catCardContent from '@salesforce/label/c.GC_OCA_CatCardContent';
import enableDealerTermAgreement  from '@salesforce/apex/GC_OCALandingController.enableDealerTermAgreement';
/* START 75730: Get the information from OCA Decision obj */
import getOcaDecision  from '@salesforce/apex/GC_OCALandingController.getDecision';
/* END 75730: Get the information from OCA Decision obj */

const tileArray = ['tile1','tile2','tile3'];

export default class GC_OCA_Dualconfirmationpage extends LightningElement {
    serviceImageResourceTile1 = SERVICE_IMAGES+ '/images/credit-card.png';
    serviceImageResourceTile2 = SERVICE_IMAGES+ '/images/machine-tractor.png';
    navigateToUrl = '';
    ocaUrlResult;
    labels = {
        headerContent,
        equipFinancingHeader,
        actionButton,
        catCardHeader,
        equipFinancingContent
    };
    @api ocadetails = 'OCA Dual Record Type';
	@api ocaRec ='';
    @api displaydealertncmodel = false;
    catCardContentStr = '';
    equipFinancingContentStr = '';
    isDealerTermEnabled = false;
    /* START: Added for 75730 */
    ocaDecisionStatus = '';
    isEquipment = false;
    isWorkTools = false;
    isPartsSevices = false;
    floatTile = "slds-m-top--medium wrap-cls";
    delayTimeout;
    statusLookupCount = 0;
    /* END: Added for 75730 */
    
    async connectedCallback() {
        
        /* START 75730: Get the information from OCA Decision obj */
        //console.log('[#] ocaRec <<< ' + JSON.stringify(this.ocaRec));
        //console.log('[#] ocaId <<< ' + this.ocaRec.oca.Id);
        //console.log('[#] RecordType <<< ' + this.ocaRec.oca.RecordType.Name);
        await getOcaDecision({
            ocaId : this.ocaRec.oca.Id
        }).then((result) => {
            //console.log('[#] result <<< ' + JSON.stringify(result));
            this.ocaDecisionStatus = result.Status__c;
            this.isEquipment = result.OCA__r.Equipment__c;
            this.isWorkTools = result.OCA__r.Work_Tools__c;
            this.isPartsSevices = result.OCA__r.Parts_Sevices__c;
        })
        .catch((error) => {
        });
        /* END 75730: Get the information from OCA Decision obj */
        //console.log('[#] this.isEquipment <<< ' + this.isEquipment);
        if(this.ocaRec.oca.OCA_Locale__c.endsWith("_AU")){
            this.catCardContentStr = equipFinancingContent;
            this.equipFinancingContentStr = equipFinancingContent;

            if(this.isEquipment && !this.isWorkTools && !this.isPartsSevices){
                if(this.ocaDecisionStatus == 'Approved' || this.ocaDecisionStatus == 'Approved with Conditions') {
                    this.catCardContentStr = catCardContent;
                    this.equipFinancingContentStr = equipFinancingContent; //equipFinancingApproved;
                }else{
                    this.catCardContentStr = catCardContentPending;
                    this.equipFinancingContentStr = equipFinancingContent;
                }
                this.floatTile = "slds-m-top--medium wrap-cls floatCard";
            }else if(!this.isEquipment && (this.isWorkTools || this.isPartsSevices)){
                //console.log('[#] ocaDecisionStatus <<< ' + this.ocaDecisionStatus);
                if(this.ocaDecisionStatus == 'Approved' || this.ocaDecisionStatus == 'Approved with Conditions') {
                    this.catCardContentStr = catCardContent;
                    this.equipFinancingContentStr = equipFinancingApproved;
                }else{
                    this.catCardContentStr = catCardContentPending;
                    this.equipFinancingContentStr = equipFinancingContent;
                }
                this.floatTile = "slds-m-top--medium wrap-cls floatCard";
            }else if(this.isEquipment && (this.isWorkTools || this.isPartsSevices)){
                //console.log('[#] ocaDecisionStatus <<< ' + this.ocaDecisionStatus);
                if(this.ocaDecisionStatus == 'Approved' || this.ocaDecisionStatus == 'Approved with Conditions') {
                    this.catCardContentStr = catCardContent;
                    this.equipFinancingContentStr = equipFinancingContent; //equipFinancingApproved;
                }else{
                    this.catCardContentStr = catCardContentPending;
                    this.equipFinancingContentStr = equipFinancingContent;
                }
                this.floatTile = "slds-m-top--medium wrap-cls";
            }
        }
        else if(this.ocaRec.oca.Auto_Decision__c == 'Pended for Review' || this.ocaRec.oca.Auto_Decision__c == 'Callout Failed') {
			this.catCardContentStr = catCardContentPending;
		} else if(this.ocaRec.oca.Auto_Decision__c == 'Approved') {
			this.catCardContentStr = catCardContent;
		}
        
        if(!this.ocaRec.oca.OCA_Locale__c.endsWith("_AU")) {
            if(this.ocaRec.oca.Retail_Status__c == 'Approved' || this.ocaRec.oca.Retail_Status__c == 'Approved with Conditions') {
                this.equipFinancingContentStr = equipFinancingApproved;
            } else {
                this.equipFinancingContentStr = equipFinancingContent;
            }
        } 
    }
    /* START 75730: If not approved then checking value again */
    renderedCallback(){
        //console.log('[#] statusLookupCount <<< ' + this.statusLookupCount)
        if(this.ocaRec.oca.OCA_Locale__c.endsWith("_AU") && (!this.isEquipment && (this.isWorkTools || this.isPartsSevices)) && (this.ocaRec.oca.Retail_Status__c != 'Approved' || this.ocaRec.oca.Retail_Status__c != 'Approved with Conditions') && (this.statusLookupCount < 5)){
            // Clear previous timeout to reset the delay
        clearTimeout(this.delayTimeout);
        // Set timeout
        this.delayTimeout = setTimeout(() => {
            this.connectedCallback();
            this.statusLookupCount++;
        }, 30000);
        }
    }
    /* END 75730: If not approved then checking value again */
    //added by ankita to open dealer terms and condition model 
    openModal() {
        this.openModel = true;
        enableDealerTermAgreement({
            ocaRec :JSON.stringify(this.ocaRec.oca)
        })
        .then((result) => {
            //console.log('Modal Opened 49'+result);

            this.isDealerTermEnabled = result; // Set the boolean variable
            if(this.isDealerTermEnabled &&  this.openModel){
                 this.displaydealertncmodel = true; 
                 //console.log('Modal Opened');
            }else{
                //console.log('Modal Did not get Opened');
                this.navigateToApplication();
            }
        })
        .catch((error) => {
        });
    }
    
    get showRetailTile() {
        /* START 88540: Updated logic for AU dual record type */
        if(!this.ocaRec.oca.OCA_Locale__c.endsWith("_AU")) {
            return this.ocadetails == 'OCA Retail Record Type' || this.ocadetails == 'OCA Dual Record Type';
        }
        if(this.ocaRec.oca.OCA_Locale__c.endsWith("_AU")) {
            return this.ocadetails == 'OCA Dual Record Type' && this.isEquipment;
        }
        /* END 88540: Updated logic for AU dual record type */
    }
    
    get shoCatcardTile() {
        /* START 88540: Updated logic for AU dual record type */
        
        if(!this.ocaRec.oca.OCA_Locale__c.endsWith("_AU")) {
            return this.ocadetails == 'Cat Card Record Type' || this.ocadetails == 'OCA Dual Record Type';
        }
        if(this.ocaRec.oca.OCA_Locale__c.endsWith("_AU")) {
            return this.ocadetails == 'OCA Dual Record Type' && this.isWorkTools || this.isPartsSevices;
        }
        /* END 88540: Updated logic for AU dual record type */
    }
    
    serviceSelectionHandler(event) {
        var clickedTile = event.currentTarget.name;
        this.template.querySelector('.'+clickedTile).classList.add('section-active');   
        tileArray.forEach(tile => {
            if(tile != clickedTile) {
                this.template.querySelector('.'+tile).classList.remove('section-active'); 
            }
        });
    }
    
    navigateToApplication() {
        window.open("gc-oca-tab", '_self');
    }
    
    //added by ankita to control close modal
    // handleCloseModal(event) {
    //     this.openModel = event.detail.openModel;  // Set the value received from the child
    //     if(this.openModel == false){
    //         this.displaydealertncmodel = false; 
    //    }
    //    this.navigateToApplication();
    // }
}