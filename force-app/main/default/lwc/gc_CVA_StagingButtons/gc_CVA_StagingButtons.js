import { LightningElement, api } from "lwc";
import GC_CVA_Previous from "@salesforce/label/c.GC_CVA_Previous";
import GC_CVA_Next from "@salesforce/label/c.GC_CVA_Next";
import GC_CVA_SaveExit from "@salesforce/label/c.GC_CVA_SaveExit";

export default class Gc_CVA_StagingButtons extends LightningElement {
	@api showPrevious = false;
	showPrevious = true;
	@api showNext = false;
	showNext = true;
	@api disableSaveExit;
	labels = {
		GC_CVA_Previous,
		GC_CVA_Next,
		GC_CVA_SaveExit
	}

	handlePrevButton(event){
		const prevButtonClicked = new CustomEvent("previous", {});
      	this.dispatchEvent(prevButtonClicked);
	}

	handleSaveExit(event){
		const saveExitClicked = new CustomEvent("saveexit", {});
      	this.dispatchEvent(saveExitClicked);
	}

	handleNextButton(event){
		const nextButtonClicked = new CustomEvent("next", {});
      	this.dispatchEvent(nextButtonClicked);
	}
}