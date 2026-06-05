import { LightningElement, api } from 'lwc';

export default class Gc_RR_Progress_Stepper extends LightningElement {
    /* This is test DATA! */
    steps = [
        { label: 'Step-1', value: 'step-1',index: 1 },
        { label: 'Step-2', value: 'step-2',index: 2 },
        { label: 'Step-3', value: 'step-3',index: 3 },
        { label: 'Step-4', value: 'step-4',index: 4 },
        { label: 'Step-5', value: 'step-5',index: 5 },
    ];
    @api stepIndexToJumpTo;
    
    connectedCallback(){
        this.handleDefaultSteps();
    }

    /* This method is to IDENTIFY step! */
    jumpToStep(event){
        if(event.currentTarget.dataset.index != undefined){
            this.stepIndexToJumpTo = event.currentTarget.dataset.index;
        }else{
            this.stepIndexToJumpTo = 1;
        }
        
        this.handleSteps();
    }

    /* This method will identify ACTIVE, COMPLETED, and NON-SELECTED steps! */
    handleSteps(){
        let stepsCopy = this.steps.map(item => {
            
            if (item.index == this.stepIndexToJumpTo) {
                item.isActive = "slds-progress__item slds-is-active";
                item.isLink = "color: #1991eb;cursor: pointer;font-weight:bold;";
            }
            if(item.index <= this.stepIndexToJumpTo){
                item.isActive = "slds-progress__item slds-is-completed";
                if(item.index != this.stepIndexToJumpTo){
                    item.isLink = "color: #1991eb;cursor: pointer;";
                }
            }
            else {
                item.isActive = "slds-progress__item";
                item.isLink = "color: #1991eb;cursor: pointer;";
            }
        });
        this.handleStepChange();
    }
    
    /* This method will set DEFAULT step to 1, when page is loaded! */
    async handleDefaultSteps(){
        this.stepIndexToJumpTo = 1;
        let stepsCopy = this.steps.map(item => {
            if (item.index == this.stepIndexToJumpTo) {
                item.isActive = "slds-progress__item  slds-is-active";
                item.isLink = "color: #1991eb;cursor: pointer;font-weight:bold;";
            }else {
                item.isActive = "slds-progress__item";
                item.isLink = "color: #1991eb;cursor: pointer;";
            }
        });
    }

    /* This method is to handle BACK steps! */
    @api
    async handleBack(){
        if(this.stepIndexToJumpTo > 1){
            this.stepIndexToJumpTo = Number(this.stepIndexToJumpTo)-1;
            this.handleSteps();
        }else{

        }
    }

    /* This method is to handle NEXT steps! */
    @api
    async handleNext(){
        if(this.stepIndexToJumpTo < this.steps.length){
            this.stepIndexToJumpTo =  Number(this.stepIndexToJumpTo)+1;
            this.handleSteps();
        }else{

        }
        
    }

    handleStepChange(){
        const selectedEvent = new CustomEvent("stepvaluechange", {
            detail: this.stepIndexToJumpTo
          });
          this.dispatchEvent(selectedEvent);
    }
}