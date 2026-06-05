import { LightningElement,api,wire,track } from 'lwc';
import { NavigationMixin  } from 'lightning/navigation';
import { getRecord, getFieldValue  } from 'lightning/uiRecordApi';
import pageTitle from '@salesforce/label/c.GC_Documents';
import buttonTitle from '@salesforce/label/c.GP_View_All';
import contractLabel from '@salesforce/label/c.GP_Contract';
import accountName from '@salesforce/label/c.GP_Account_Name';
import { CurrentPageReference } from "lightning/navigation";
import contractNumber from '@salesforce/schema/Contract_Document__c.Contract__r.Name';
import AccountName from '@salesforce/schema/Contract_Document__c.Contract__r.Account__r.Name';

export default class Gc_DS_Document_Title extends NavigationMixin(LightningElement) {
    @track pageTitle;
    @track buttonTitle;
    @api recordId;
    @track contractNumber;
    @track accountName;
    label = {
        pageTitle: pageTitle,
        buttonTitle: buttonTitle,
        contractLabel: contractLabel,
        accountName: accountName
    };
    @wire(CurrentPageReference)
    getPageReferenceParameters(currentPageReference) {
        var urlStateParameters = currentPageReference;
        this.recordId = urlStateParameters.attributes.recordId || null;
    }

    @wire(getRecord, {
      recordId: '$recordId',
      fields: [contractNumber, AccountName]
    })
    wiredRecord({ error, data }) {
        if (data) {
            this.contractNumber = getFieldValue(data, contractNumber);
            this.accountName = getFieldValue(data, AccountName);
        }
    }
    redirectpage(event){
        const pageLink = event.currentTarget.getAttribute("data-menu-item-link");
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: pageLink
            }
        });
    }
        
}