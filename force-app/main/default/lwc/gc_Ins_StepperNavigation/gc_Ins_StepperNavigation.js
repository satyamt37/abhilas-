import { LightningElement, track } from 'lwc';

export default class Gc_Ins_StepperNavigation extends LightningElement {
    @track isCustomerInfoStep = true;
    @track isEquipmentCoverageStep = false;
    requestData = {
        requestDetail: {
            accountInfo: {
                shipToAddress: {},
                billingAddress: {}
            },
            contactDetails: {}
        },
        equipment: []
    };

    handleNavigate(event) {
        const step = event.detail.step;
        if (step === 'customer_information') {
            this.isCustomerInfoStep = true;
            this.isEquipmentCoverageStep = false;
        } else if (step === 'gc_Ins_EquipmentCoverage') {
            this.isCustomerInfoStep = false;
            this.isEquipmentCoverageStep = true;
        }
    }

}