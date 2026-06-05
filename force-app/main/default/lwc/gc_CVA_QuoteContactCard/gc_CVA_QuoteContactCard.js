import { LightningElement, api, track } from 'lwc';

//custom labels
import lastName from "@salesforce/label/c.GC_CVA_Last_Name";
import firstName from "@salesforce/label/c.GC_CVA_First_Name";
import emailAddress from "@salesforce/label/c.GC_CVA_Email_Address";
import mobileNumber from "@salesforce/label/c.GC_CVA_Mobile_Number";
import contractSigner from "@salesforce/label/c.GC_CVA_Contract_Signer";
import contactTitle from "@salesforce/label/c.GC_CVA_Contact";
import phoneCode from "@salesforce/label/c.GC_CVA_Code";
import contactType from "@salesforce/label/c.GC_CVA_Contact_Type";
import selectAnOption from "@salesforce/label/c.GC_CVA_Select_an_Option";

export default class Gc_CVA_QuoteContactCard extends LightningElement {
    contactUpdated = false;
    isContactCodeDisabled = false;
    phoneFieldReady = true;
    @api contactId;
    @api firstName;
    @api lastName;
    @api mobile;
    @api email;
    @api contactType;
    @api signor = false;
    @api contactIndex;
    @api contactPicklistValues = [];
    @api contactMap = {};
    @api hasContacts;

    get phone() {
        return this.mobile?.replaceAll('+', '');
    }

    get contactNumber() {
        return this.contactIndex + 1;
    }
    
    contactTypeOptions = [
        {
            label: "CVA Contact",
            value: "CVA Contact"
        },
        {
            label: "CVA Maintenance Contact",
            value: "CVA Maintenance Contact"
        }
    ];

    labels = {
        firstName,
        lastName,
        emailAddress,
        mobileNumber,
        contractSigner,
        contactTitle,
        phoneCode,
        contactType,
        selectAnOption
    }

    renderedCallback() {
        this.handleLabelChange('all');
    }

    handleContactSelect(event) {
        let id = event.target.value;
        if (id && this.contactMap.hasOwnProperty(id)) {
            const selectedContact = this.contactMap[id];
            // populate the first name, last name, email, and mobile fields with the values from the contact record
            if (selectedContact) {
                this.contactId = selectedContact.Id;
                this.firstName = selectedContact.FirstName;
                this.lastName = selectedContact.LastName;
                let selectedPhone = selectedContact.MobilePhone ? selectedContact.MobilePhone : selectedContact.Phone;
                if(selectedPhone.startsWith('+')) {
                    this.mobile = selectedPhone.slice(1);
                } else {
                    this.mobile = selectedPhone;
                }
                this.email = selectedContact.Email;
                this.contactType = selectedContact.Contact_Type__c;
                this.signor = false;
            }
        } else {
            this.contactId = null;
            this.firstName = "";
            this.lastName = "";
            this.phone = "";
            this.mobile = "";
            this.email = "";
            this.contactType = "";
            this.signor = false;
        }
        this.contactUpdated = true;
        let contact = {
            contactId: this.contactId,
            firstName: this.firstName,
            lastName: this.lastName,
            mobile: this.mobile,
            email: this.email,
            contactType: this.contactType,
            signor: this.signor
        }
        const updateContactDetails = new CustomEvent("contactupdate", {
            detail: {
              contactDetail: contact,
              index: this.contactIndex
            }
        });
        this.dispatchEvent(updateContactDetails);
        this.handleLabelChange('all');
    }

    handleContactUpdate(event) {
        let name = event.target.name;
        let value = event.detail.value;
        this[name] = value;
        let contact = {
            [name]: value
        }
        const updateContactDetails = new CustomEvent("contactupdate", {
            detail: {
              contactDetail: contact,
              index: this.contactIndex
            }
        });
        this.dispatchEvent(updateContactDetails);
        this.handleLabelChange(event);
    }

    handleLabelChange(event) {
        if(event == 'all') {
            this.template.querySelectorAll("lightning-input").forEach((child) => {
                if(!child.classList.contains("checkbox")) {
                    let inputVal = child.value;
                    if(inputVal == null || inputVal == "" || inputVal == "undefined") {
                        child.classList.add("quoteInfo");
                        if(!child.classList.contains("not-required-data")) {
                            child.classList.add("required-data");
                        }
                    } else {
                        child.classList.remove("quoteInfo");
                        child.classList.remove("required-data");
                    }
                }
            });
            this.template.querySelectorAll("lightning-combobox").forEach((child) => {
                let inputVal = child.value;
                if(inputVal == null || inputVal == "" || inputVal == "undefined") {
                    child.classList.add("quoteOptionInfo");
                    child.classList.add("required-data");
                } else {
                    child.classList.remove("quoteOptionInfo");
                    child.classList.remove("required-data");
                }
            });
        } else {
            const inputVal = event.currentTarget.value;
            const inputName = event.target.name;
            if(inputVal == null || inputVal == "" || inputVal == "undefined") {
                event.target.classList.add("quoteInfo");
                if(!event.target.classList.contains("not-required-data")) {
                    event.target.classList.add("required-data");
                }
            } else if(inputName == 'contactType') {
                event.target.classList.remove("quoteOptionInfo");
            } else {
                event.target.classList.remove("quoteInfo");
                event.target.classList.remove("required-data");
            }
        }
    }

    handleContactDelete(event) {
        const deleteContactDetails = new CustomEvent("contactdelete", {
            detail: {
                index: this.contactIndex
            }
        });
        this.dispatchEvent(deleteContactDetails);
    }

    handleSignor(event) {
        this.signor = event.detail.checked;
        const signorUpdated = new CustomEvent("signorupdate", {
            detail: {
                index: this.contactIndex,
                value: this.signor
            }
        });
        this.dispatchEvent(signorUpdated);
    }

    getPhoneFlag(event) {
        if (event.detail.phoneFlagValue) {
            let mobileCode = event.detail.mobileCode;
            let mobileNumber = event.detail.mobileNumber;
            if(mobileNumber != '' && mobileNumber != null) {
                if (mobileCode && !mobileNumber.startsWith('+') && !mobileNumber.startsWith(mobileCode)) {
                    mobileNumber = "+" + mobileCode + " " + mobileNumber;
                } else if (mobileCode && !mobileNumber.startsWith('+')) {
                    mobileNumber = "+" + mobileNumber;
                }
            }
            this.mobile = mobileNumber;
        }
        else {
            this.mobile = '';
        }
        let contact = {
            contactId: this.contactId,
            firstName: this.firstName,
            lastName: this.lastName,
            mobile: this.mobile,
            email: this.email,
            contactType: this.contactType,
            signor: this.signor
        }
        const updateContactDetails = new CustomEvent("contactupdate", {
            detail: {
              contactDetail: contact,
              index: this.contactIndex
            }
        });
        this.dispatchEvent(updateContactDetails);
    }
}