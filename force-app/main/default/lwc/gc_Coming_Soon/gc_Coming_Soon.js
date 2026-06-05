import { LightningElement, wire } from 'lwc';
import Id from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';
import UserNameFld from '@salesforce/schema/User.Name'
import COMING_SOON_SORRY from '@salesforce/label/c.GC_Coming_Soon_Sorry';
import COMING_SOON_MESSAGE from '@salesforce/label/c.GC_Coming_Soon_Message';

export default class Gc_Coming_Soon extends LightningElement {
    userId = Id;
    currentUserName;
    error;
    label={
        COMING_SOON_SORRY,
        COMING_SOON_MESSAGE
    }

    @wire(getRecord, { recordId: Id, fields: [UserNameFld]})
    userDetails({error, data}) {
        if (data) {
            this.currentUserName = data.fields.Name.value;
        } else if (error) {
            this.error = error ;
        }
    }
}