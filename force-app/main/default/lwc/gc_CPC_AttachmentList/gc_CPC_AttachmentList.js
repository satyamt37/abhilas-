//CPC Project
import { LightningElement, api, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';

import getData from '@salesforce/apex/GC_CPC_AttachmentListController.getData';
// security vulnerabilities--> end
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
// security vulnerabilities--> end
import gc_CPC_ProgramTerms from '@salesforce/label/c.gc_CPC_ProgramTerms';

export default class GC_CPC_AttachmentList extends NavigationMixin(LightningElement) {

    labels = {
        gc_CPC_ProgramTerms
    }

    @api accountId
    @api attachmentsData = {};
    @track recordInformation;

    @wire(CurrentPageReference)
    getPageReferenceParameters(currentPageReference) {
        if (currentPageReference) {
            this.urlStateParameters = currentPageReference.state;
            this.setParametersBasedOnUrl();
        }
    }

    setParametersBasedOnUrl() {
        this.accountId = this.urlStateParameters.id || null;
    }

    connectedCallback(){
        const accountId ={
            accountId:this.accountId
        };
        getsignedEncryption({
          token:btoa(JSON.stringify(accountId))
        }).then((result)=>{
            getData({token:result}).then(result =>{
                this.attachmentsData = result;
            });
        }).catch(error =>{

        })
        
    }
}