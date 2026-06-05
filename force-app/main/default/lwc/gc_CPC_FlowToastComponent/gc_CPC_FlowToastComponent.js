import { LightningElement, api, track } from 'lwc';
import {FlowAttributeChangeEvent, FlowNavigationNextEvent, FlowNavigationFinishEvent, FlowNavigationBackEvent} from 'lightning/flowSupport';
import gc_CPC_Bundle_Flow_Create_New_Error_Toast from '@salesforce/label/c.gc_CPC_Bundle_Flow_Create_New_Error_Toast';
import gc_CPC_Bundle_Flow_Add_Existing_Bundle_Error from '@salesforce/label/c.gc_CPC_Bundle_Flow_Add_Existing_Bundle_Error'; 
import gc_CPC_Bundle_Flow_Add_Existing_Error_No_Parent from '@salesforce/label/c.gc_CPC_Bundle_Flow_Add_Existing_Error_No_Parent'; 
import gc_CPC_Bundle_Flow_Bundle_Saved from '@salesforce/label/c.gc_CPC_Bundle_Flow_Bundle_Saved'; 
import gc_CPC_Bundle_Flow_No_Parent_Toast_Error from '@salesforce/label/c.gc_CPC_Bundle_Flow_No_Parent_Toast_Error';
import gc_CPC_Bundle_Flow_Default_Label from '@salesforce/label/c.gc_CPC_Bundle_Flow_Default_Label';
import gc_CPC_Approve_Successfully_Toast from '@salesforce/label/c.gc_CPC_Approve_Successfully_Toast';
import gc_CPC_Rejected_Successfully_Toast from '@salesforce/label/c.gc_CPC_Rejected_Successfully_Toast';
import gc_CPC_Bundle_Saved_Successfully_Toast from '@salesforce/label/c.gc_CPC_Bundle_Saved_Successfully_Toast';
import GC_CPC_MasterOrderDiff from '@salesforce/label/c.GC_CPC_MasterOrderDiff';

export default class Gc_CPC_FlowToastComponent extends LightningElement {

  @api message;
  @api variant;
  @track showToastBar = false;
  @api autoCloseTime = 5000;
  @api isFlowAtEnd = false;

  connectedCallback() {
    this.getActualLabel();
    this.showToastBar = true;
    setTimeout(() => {
      this.closeModel();
    }, this.autoCloseTime);

    if(this.isFlowAtEnd) {
      setTimeout(() => {
        const navigateNextEvent = new FlowNavigationFinishEvent();
      this.dispatchEvent(navigateNextEvent);
      }, 1000);  
    }
  }

  getActualLabel() {
    if(this.message === 'gc_CPC_Bundle_Flow_Create_New_Error_Toast') {
      this.message = gc_CPC_Bundle_Flow_Create_New_Error_Toast;
    } else if(this.message === 'gc_CPC_Bundle_Flow_Add_Existing_Bundle_Error') {
      this.message = gc_CPC_Bundle_Flow_Add_Existing_Bundle_Error;
    } else if(this.message === 'gc_CPC_Bundle_Flow_Add_Existing_Error_No_Parent') {
      this.message = gc_CPC_Bundle_Flow_Add_Existing_Error_No_Parent;
    } else if(this.message === 'gc_CPC_Bundle_Flow_Bundle_Saved') {
      this.message = gc_CPC_Bundle_Flow_Bundle_Saved;
    } else if(this.message === 'gc_CPC_Bundle_Flow_No_Parent_Toast_Error') {
      this.message = gc_CPC_Bundle_Flow_No_Parent_Toast_Error;
    } else if(this.message === 'gc_CPC_Bundle_Flow_Default_Label') {
      this.message = gc_CPC_Bundle_Flow_Default_Label;
    } else if(this.message === 'gc_CPC_Approve_Successfully_Toast') {
      this.message = gc_CPC_Approve_Successfully_Toast;
    } else if(this.message === 'gc_CPC_Rejected_Successfully_Toast') {
      this.message = gc_CPC_Rejected_Successfully_Toast;
    } else if(this.message === 'gc_CPC_Bundle_Saved_Successfully_Toast') {
      this.message = gc_CPC_Bundle_Saved_Successfully_Toast;
    }else if(this.message === 'GC_CPC_MasterOrderDiff') {
      this.message = GC_CPC_MasterOrderDiff;
    }
  }

  closeModel() {
    this.showToastBar = false;
  }
  
  get baseType() {
    return this.variant === 'base';
  }

  get successType() {
    return this.variant === 'success';
  }

  get errorType() {
    return this.variant === 'error';
  }

  get warningType() {
    return this.variant === 'warning';
  }


}