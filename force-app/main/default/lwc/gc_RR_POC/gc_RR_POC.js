import { LightningElement, track } from 'lwc';

export default class Gc_RR_POC extends LightningElement {
    @track step = 1;
    step_1 = true;
    step_2;
    step_3;
    step_4;
    step_5;
    handleStepValueChange(event){
        this.step = event.detail;
        this.checkCurrentStep = 'step_'+this.step;

        this.step_1 = false;
        this.step_2 = false;
        this.step_3 = false;
        this.step_4 = false;
        this.step_5 = false;

        if(this.checkCurrentStep == 'step_1'){
            this.step_1 = true;
        }
        if(this.checkCurrentStep == 'step_2'){
            this.step_2 = true;
        }
        if(this.checkCurrentStep == 'step_3'){
            this.step_3 = true;
        }
        if(this.checkCurrentStep == 'step_4'){
            this.step_4 = true;
        }
        if(this.checkCurrentStep == 'step_5'){
            this.step_5 = true;
        }
    }
    handleBack(){
        this.template.querySelector('c-gc_-r-r_-progress_-stepper').handleBack();
    }
    handleNext(){
        this.template.querySelector('c-gc_-r-r_-progress_-stepper').handleNext();
    }
}