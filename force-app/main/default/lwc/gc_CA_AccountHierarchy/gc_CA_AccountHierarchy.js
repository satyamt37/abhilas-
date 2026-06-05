import { LightningElement, track, api } from 'lwc';
import getAccounts from '@salesforce/apex/GC_CA_AccountSummaryCatCardController.getAccountHierarchy';
import getAccountCardNumberLastFourDigit from '@salesforce/apex/GC_CA_AccountSummaryCatCardController.getAccountCardNumberLastFourDigit';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import showIcon from '@salesforce/resourceUrl/GC_CA_AccountViewShowIcons';
import hideIcon from '@salesforce/resourceUrl/GC_CA_AccountViewHideIcons';
import newAccViewHierarchy from '@salesforce/apex/GC_CA_AccountSummaryCatCardController.enableNewAccViewHierarchy';
import { NavigationMixin } from "lightning/navigation";
import enableCopyButtonFunctionality from '@salesforce/apex/GC_CA_AccountSummaryCatCardController.enableCopyButtonFunctionality';
import copyButton from "@salesforce/label/c.GC_CA_Copy";
import CopyTitle from "@salesforce/label/c.GC_CA_CopyTitle";
import CopyMessage from "@salesforce/label/c.GC_CA_CopyMessage";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class Gc_CA_AccountHierarchy extends NavigationMixin(LightningElement) {
    @track selectedItemAccID;
    @track accLastFourDigit1;
    @track showLabel = "GC_CA_CCASummary";
    @track accounts = [];
    @track treeData = [];
    @api accountId; //Added for 48220
    @track cardSummaryPage = "gc-ca-ccasummary";
    @api newaccview = false; //Added for 48220
    showIcon = `${showIcon}#show.png`;
    hideIcon = `${hideIcon}#hide.png`;
    newHierarchyView = false;
    childAccountsClasses = "childAccounts";
    childAccountsPadding = '';
    showTree = false;
    showNewFeatureModal = false;

    EnableCopyButton=false;
    customLabels={copyButton,CopyTitle,CopyMessage};

    connectedCallback() {
        this.getAccHierarchyData();
        loadStyle(this, gC_Ca_Css + "/accountsummarycatcard.css");
        this.getAccounts();
        this.EnableCopyFunctionality();
    }

    handleModalRendered(event){
        this.showTree = true; // show the account hierarchy at the same time as the modal
        const modalRendered = event.detail;
        if(modalRendered === true){
            this.childAccountsClasses = "childAccounts bringToFront";
            this.childAccountsPadding = 'slds-p-around_small';
        } else{
            this.childAccountsClasses = "childAccounts";
            this.childAccountsPadding = '';

            // While the modal rendering is controlled in the modal component itself, it's a good idea to remove the modal container
            // in this component from the DOM as well so we don't have an empty DIV tag
            this.showNewFeatureModal === false;
        }
    }

    getAccounts() {
        getAccounts({
            accId: this.accountId
        }).then((result) => {
            if (result != undefined && result != null) {
                this.accounts = result;
                this.treeData = result.map(node => this.addToggleProps(node));
                this.showNewFeatureModal = true;
            }
        }).catch((error) => {
            //console.log("Error in Account Hierarchy");
            //console.log(error);
            this.isSpinner = true;
        });
    }

    getAccLastFourDigit(selectedAccountID) {
        getAccountCardNumberLastFourDigit({
            accId: selectedAccountID
        }).then((result) => {
            //console.log("Calling getAccountCardNumberLastFourDigit");
            if (result != undefined && result != null) {
                this.accLastFourDigit1 = result;
                if (this.newaccview == false) { //Nevigate only when OldAccountDetails page view is enabled, currently for US and CA
                    this[NavigationMixin.Navigate]({
                        type: "comm__namedPage",
                        attributes: {
                            pageName: this.cardSummaryPage
                        },
                        state: {
                            show: this.showLabel,
                            id: this.selectedItemAccID,
                            accNo: this.accLastFourDigit1
                        }
                    });
                }
            }
        }).catch((error) => {
            //console.log("Error in getAccountCardNumberLastFourDigit");
            // console.log(error);
            this.isSpinner = true;
        });
    }

    handleSelect(event) {
        this.selectedItemAccID = event.detail.name;
        this.getAccLastFourDigit(this.selectedItemAccID);
        //console.log('handleSelect >>'+ this.accLastFourDigit1);
    }

    addToggleProps(node) {
        const visible = true;
        return {
            ...node,
            visible,
            iconName: showIcon,
            labelParts: this.splitLabel(node.label, node.accNumber),
            displayLabel: '**** **** ****',
            isCopyButtonVisible: false, 
            rawAccNumber: node.accNumber,
            items: node.items?.map(child => this.addToggleProps(child)) || []
        };
    }

    splitLabel(fullLabel, accNumber) {
        const parts = fullLabel.split(' - ');
        const accNum = accNumber;
        return {
            namePart: parts[0] || '',
            numberPart: parts[1] || '',
            numberPart1: accNum.substring(0, 12),
            numberPart2: accNum.substring(12),
            toggleNumber: accNum.substring(0, 4) + ' ' + accNum.substring(4, 8) + ' ' + accNum.substring(8, 12) + ' ',
        };
    }

    handleToggle(event) {
        const nodeId = event.currentTarget.dataset.id;

        this.treeData.forEach(parent => {
            parent.items?.forEach(child => {
                if (child.name === nodeId) {
                    child.visible = !child.visible;
                    child.iconName = child.visible ? showIcon : hideIcon;
                    child.displayLabel = child.visible ? '**** **** **** ' : child.labelParts.toggleNumber;
                     if (child.visible === false&& this.EnableCopyButton==true) {
                        child.isCopyButtonVisible=true;
                    }else {
                       child.isCopyButtonVisible=false;
                    }
                }
            });
        });

        // Refresh UI
        this.treeData = [...this.treeData];
    }
    EnableCopyFunctionality()
    {
        enableCopyButtonFunctionality({})
        .then((result) => {
            if (result != undefined && result != null) {
                this.EnableCopyButton= result;
            }
        }).catch((error) => {
            //console.log(error);
        });
    }
    handleCopyBtn(event) {
     const copyAccNumber=event.currentTarget.dataset.number;
    if (copyAccNumber) {
        navigator.clipboard.writeText(copyAccNumber)
            .then(() => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: CopyTitle,
                        message: CopyMessage,
                        variant: 'success',
                        mode: 'pester'
                    })
                );
            })
            .catch(err => {
                console.error('Error copying text: ', err);
            });
    }
}


    getAccHierarchyData() {
        newAccViewHierarchy({}).then((result) => {
            if (result != undefined && result != null) {
                this.newHierarchyView = result;
            }
        }).catch((error) => {
            //console.log(error);
        });
    }
}