import { LightningElement, wire} from 'lwc';
import { NavigationMixin, CurrentPageReference } from "lightning/navigation";
import hasInsuranceEquipmentRequests from "@salesforce/apex/gc_InsuranceController.hasInsuranceEquipmentRequests";
import isAcknowledged from '@salesforce/apex/GC_INS_DataPrivacyController.isAcknowledged';
import shouldShowPrivacyModal from '@salesforce/apex/GC_INS_DataPrivacyController.shouldShowPrivacyModal';
import getPrivacyStatementHtml from '@salesforce/apex/GC_INS_DataPrivacyController.getPrivacyStatementHtml';
import acknowledge from '@salesforce/apex/GC_INS_DataPrivacyController.acknowledge';

import Acknowledge from '@salesforce/label/c.GC_INS_Acknowledge';
import Exit from '@salesforce/label/c.GC_INS_Exit';
import DataPrivacy from '@salesforce/label/c.GC_INS_DataPrivacy';
import DataPrivacyInsurance from '@salesforce/label/c.GC_INS_DPInsurance';


export default class Gc_Insurance extends NavigationMixin(LightningElement) {
	currentPageReference;
	requestId;
	clone;
	step;
	showForm = false;
	showDashboard = false;
	privacyModalOpened = false;

	privacyAcked = false;
	pendingRedriect = false;
	isPrivacyModalOpen = false;
	privacyHtml = '';
	ackDisabled =true;

	
    labels = {
        Acknowledge,
        Exit,
        DataPrivacy,
        DataPrivacyInsurance
    };


	@wire(CurrentPageReference)
	getStateParameters(currentPageReference) {
	  if (currentPageReference) {
		this.currentPageReference = currentPageReference;
		this.urlStateParameters = JSON.parse(
		  JSON.stringify(currentPageReference.state)
		);
		this.setParametersBasedOnUrl();
		this.startPrivacyFlow();
		
	  }
	}

	setParametersBasedOnUrl() {
		this.requestId = this.urlStateParameters.reqid;
		this.clone = this.urlStateParameters.clone;
		this.step = this.urlStateParameters.step;
		this.pendingRedriect = true;
		if(this.privacyAcked) {
			this.pendingRedriect = false;
			this.handleRedirect();
		}
		
	}

	handleprivacyAcknowledged() {
		this.privacyAcked = true;

		if (this.pendingRedriect) {
			this.pendingRedriect = false;
			this.handleRedirect();
		}
	}

		

	async startPrivacyFlow() {

	 const canShowModal = await shouldShowPrivacyModal();	

	 if (!canShowModal) {
		this.handleprivacyAcknowledged();
		return;
	 }
    if (this.privacyModalOpened) return;

    this.privacyModalOpened = true;

    try {
        const alreadyAck = await isAcknowledged();

        if (alreadyAck) {
            this.handleprivacyAcknowledged();
            return;
        }

		this.privacyHtml = await getPrivacyStatementHtml();

        this.isPrivacyModalOpen = true;
        this.ackDisabled = true; 
        this.privacyHtml = await getPrivacyStatementHtml();

        setTimeout(() => {
            const el = this.template.querySelector('[data-id="scrollArea"]');
            if (el && el.scrollHeight <= el.clientHeight + 2) {
                this.ackDisabled = false;
            }
        }, 0);

    } catch (e) {
        console.error(e);

        
        this.handlePrivacyExit();
    }
}



	handlePrivacyScroll() {
		const el = this.template.querySelector('[data-id="scrollArea"]');
		if (!el) return;

		const atBottom = el.scrollTop + el.clientHeight >= el.scrollHeight - 2;
		if (atBottom) this.ackDisabled = false;
	}

	handlePrivacyExit() {		

		
		this.isPrivacyModalOpen = false;
		this.privacyModalOpened = false;
		this.privacyAcked = false;
		this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: { name: "Home" }
        });

		
	}

	async handlePrivacyAcknowledge() {
		try {
			await acknowledge();
			this.isPrivacyModalOpen = false;
			window.location.reload();

			this.handleprivacyAcknowledged(); 
		} catch (e) {
			// console.error(e);
		}
	}


	handleRedirect(){
		if(this.requestId){
			if(this.requestId != 'home') {
				this.showForm = true;
			} else {
				this.showDashboard = true;
			}
		} else {
			hasInsuranceEquipmentRequests()
			.then((result)=>{
				if(result){
					this.showDashboard = true;
				} else {
					this.showForm = true;
				}
			}).catch((error) => {
				this.showForm = true;
			})
		}
	}

	get requestIdToPass(){
		let idToPass = null;
		if(this.requestId && this.requestId.toLowerCase()!=='new'){
			idToPass = this.requestId;
		}
		return idToPass;
	}
}