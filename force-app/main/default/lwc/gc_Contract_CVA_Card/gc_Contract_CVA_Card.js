import {
	LightningElement,
	api,track
} from 'lwc';
import cardImage from '@salesforce/resourceUrl/GC_CVACardImage';
import getAssets from '@salesforce/apex/GC_ContractCVAController.getAssetsForContract';

import cvaLabel from "@salesforce/label/c.GC_CVA_Label";
import cvaStatus from "@salesforce/label/c.GC_CVA_Status";
import cvaQueOne from "@salesforce/label/c.GC_CVA_Question1";
import nextFulfillment from "@salesforce/label/c.GC_CVA_NextFulfillment";
import cvaQueTwo from "@salesforce/label/c.GC_CVA_Question2";
import cvaSchedule from "@salesforce/label/c.GC_CVA_Schedule";
import cvaLink from "@salesforce/label/c.GC_CVA_Link";
import cvaCompleteLink from "@salesforce/label/c.GC_CVA_Complete_Link";
import cvaNotice from "@salesforce/label/c.GC_CVA_Notice";
import cvaHoursLabel from "@salesforce/label/c.GC_CVA_Hours";
import all_completed from "@salesforce/label/c.GP_All_Completed";
import { NavigationMixin } from "lightning/navigation";
import {
	loadStyle
} from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

export default class Gc_Contract_CVA_Card extends NavigationMixin(LightningElement) {
	cvaCardImage = cardImage;
	@api contractId;
	@track fulfillmentPage = '/gc-cva-fulfillment?show=gc-cva-fulfillment';
	assetList = [];

	cvaLabel = cvaLabel;
	status = cvaStatus;
	queOne = cvaQueOne;
	nextFulfillment = nextFulfillment;
	queTwo = cvaQueTwo;
	schedule = cvaSchedule;
	link = cvaLink;
	linkCompleted = cvaCompleteLink;
	notice = cvaNotice;
	fulfilmentHours;
	cvaHours = cvaHoursLabel;
	all_completed = all_completed;

	connectedCallback() {
		loadStyle(this, gC_Ca_Css + "/contractCVAcard.css");
		this.getAssetsInfo()
	}

	/*get gc_cva_link() {
	return 'https://www.cat.com/content/catdotcom/en_US/support/financing-protection/resources/cva-contract-information.html';
	}*/
    //US 27733 CHANGE START
	gc_cva_link(event) {
		var assetId = event.currentTarget.dataset.id;
		this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: this.fulfillmentPage +"&Id="+assetId
            }
        });
	}
   //US 27733 CHANGE END
	getAssetsInfo() {
		getAssets({
			contractId: this.contractId
		})
		.then((result) => {
			console.log('getAssetsInfo::result:',result);
			this.assetList = result;
		}).catch((error) => {
			console.log("In getAssets error ");
			console.log(error);
		});
	}
}