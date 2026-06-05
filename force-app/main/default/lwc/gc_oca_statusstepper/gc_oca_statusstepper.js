import { LightningElement, api } from 'lwc';

export default class GcCcProgressStepper extends LightningElement {
    @api currentStep = 'In';
    @api progressTitle;
    @api progressPercentage = 100;
    @api progressStepper = [];
    @api progressStatus;
    @api showContactUs = false;
    @api ocamobile;

    connectedCallback() {
        this.init();
        this.showContactUs = true;
        this.progressPercentage = 100;
    }

    get notDone() {
        return this.progressStatus !== 'done';
    }

    get notOcaMobileYes() {
        return this.ocamobile !== 'yes';
    }

    get ocaMobileYes() {
        return this.ocamobile === 'yes';
    }

    get progressBarStyle() {
        return "width: "+ this.progressPercentage + "%";
             //return 'width: ${this.progressPercentage}%';
    }

    init() {
        const device = this.isMobile();
        this.ocamobile = device ? 'yes' : 'no';
    }

    isMobile() {
        // Assuming $A.get("$Browser.formFactor") can be replaced with a custom utility or logic
        // to detect if the form factor is mobile in LWC.
        return window.innerWidth <= 768; // Basic mobile detection logic
    }

    jumpToStep(event) {
        const stepIndexToJumpTo = event.currentTarget.dataset.index;
        //console.log('stepIndexToJumpTo:', stepIndexToJumpTo);
        this.jumpToSection(stepIndexToJumpTo);
    }

    jumpToStepMobile() {
        const stepIndexToJumpTo = this.template.querySelector('progressStepperMobileMenu').value;
        this.jumpToSection(stepIndexToJumpTo);
    }

    jumpToSection(stepIndexToJumpTo) {
        const jumpToSectionEvent = new CustomEvent('jumptosection', { detail: stepIndexToJumpTo });
        this.dispatchEvent(jumpToSectionEvent);
    }
}