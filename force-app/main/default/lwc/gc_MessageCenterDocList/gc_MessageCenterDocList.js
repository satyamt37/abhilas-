import { LightningElement, track, wire, api } from 'lwc';
import { loadStyle } from "lightning/platformResourceLoader";
import attachements  from "@salesforce/label/c.GC_Attachements";
import FORM_FACTOR from "@salesforce/client/formFactor";
import {NavigationMixin} from 'lightning/navigation';

export default class Gc_MessageCenterDocList extends NavigationMixin(LightningElement) {
    @track currentDocList = [];
    @track hasDocList = false;
    @track isMobile = false;
    labels = {attachements};
    
    @api get docList(){
        return this.currentDocList;
    }
    set docList(value){
        this.currentDocList = value;
    }
    connectedCallback(){
        if(FORM_FACTOR != 'Large'){
            this.isMobile = true;
        }
        if (this.currentDocList != null && this.currentDocList.length > 0){
            this.hasDocList = true;
        }
    }
   
    handleDownloadDocument(event) {
        const link = document.createElement('a');
        link.href = event.target.dataset.id;
        link.target = '_self';
        link.style.display = 'none';
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    }
}