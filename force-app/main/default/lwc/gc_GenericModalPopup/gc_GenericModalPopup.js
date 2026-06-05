import { LightningElement, api, track } from 'lwc';

export default class Gc_GenericModalPopup extends LightningElement {
    @api modalDataVisible;
    @api loadMoreInfo;
    @api modalHeader;
    @api modalTableColumns;
    @api _modalTableData;
    @api modalPopupDetails;
    @api isBigHeaderRequired;
    @api ispageSizeVisible;
    @api ispeginationVisible;
    @api loadSpinners;

    hideDatatableHeader = true;
    @api perpage;
	@api defaultPage;

    // Watch for changes in modalTableData
    @api
    get modalTableData() {
        return this._modalTableData;
    }
 
    set modalTableData(value) {
        this._modalTableData = value || [];
        this.updatePageSettings(); // Update perpage and defaultPage when modalTableData changes
    }

    // Dynamically set perpage and defaultPage based on the modalTableData length
    updatePageSettings() {
        const totalRecords = this._modalTableData.length;
        
        // Set perpage as total records (for displaying all records on a single page if needed)
        this.perpage = totalRecords;

        // Set defaultPage based on some logic (e.g., default to page 1)
        this.defaultPage = 1; 
    }

    closeModal(){
        this.modalDataVisible = false;
    
        const closeEvent = new CustomEvent("closevalue", {
            detail: this.modalDataVisible
        });
        // Dispatch Event
        this.dispatchEvent(closeEvent);
     }
}