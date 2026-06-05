import { LightningElement, wire, api, track } from 'lwc';
import getColumnConfig from '@salesforce/apex/UCV_Gen1_Controller.getColumnConfig';
import getPaginatedAccountsByMatchingCCID from '@salesforce/apex/UCV_Gen1_Controller.getPaginatedAccountsByMatchingCCID';
import getCardTitle from '@salesforce/apex/UCV_Gen1_Controller.getCardTitle';
import getNoDataMessage from '@salesforce/apex/UCV_Gen1_Controller.getNoDataMessage';

export default class UCV_Gen1 extends LightningElement {
    @api recordId;
    @api ucvGen1Config;
    @api pageSize = 5;
    @api addHorizontalPadding = false;
    @api includeCurrentAccount = false;
    
    // Collapsible header properties
    @api showCollapsibleHeader = false;
    @api collapsibleTitle = 'Related Account Details'; // DEPRECATED - kept for backward compatibility, not used
    @api startExpanded = false; // Default false in JS, metadata sets it to true

    @track cardTitle = '';
    @track noDataMessage = '';
    @track sortedBy = 'Name';
    @track sortedDirection = 'asc';
    @track columns = [];
    @track data = [];
    @track loading = false;
    @track totalCount = 0;

    pageNumber = 0;
    userHasSorted = false; // tracks whether user has triggered a sort
    
    // Collapsible state
    isExpanded = false; // Will be set to startExpanded value in connectedCallback
    sectionId;

    connectedCallback() {
        this.isExpanded = this.startExpanded;
        // Generate unique ID for accessibility
        this.sectionId = `section-${Math.random().toString(36).substr(2, 9)}`;
        
        this.loadColumnConfig();
        this.loadData();
    }

    // Load the card title from metadata
    @wire(getCardTitle, { ucvGen1Config: '$ucvGen1Config' })
    wiredTitle({ error, data }) {
        if (data) this.cardTitle = data;
        else if (error) console.error('Error loading title:', error);
    }

    // Load the "no data" message from metadata
    @wire(getNoDataMessage, { ucvGen1Config: '$ucvGen1Config' })
    wiredNoDataMessage({ error, data }) {
        if (data) this.noDataMessage = data;
        else if (error) console.error('Error loading no-data message:', error);
    }

    // Load column metadata from Apex
    async loadColumnConfig() {
        try {
            this.columns = await getColumnConfig({ ucvGen1Config: this.ucvGen1Config });
        } catch (error) {
            console.error('Error loading column config:', error);
        }
    }

    // Load data from Apex with pagination and optional sort
    async loadData() {
        this.loading = true;
        try {
            const params = {
                recordId: this.recordId,
                ucvGen1Config: this.ucvGen1Config,
                pageSize: this.pageSize,
                pageNumber: this.pageNumber,
                excludeCurrentAccount: !this.includeCurrentAccount
            };

            if (this.userHasSorted) {
                params.sortBy = this.sortedBy;
                params.sortDirection = this.sortedDirection;
            }

            const result = await getPaginatedAccountsByMatchingCCID(params);

            // Flatten each row's fieldValues and add access flags
            // Currency formatting is now handled in Apex
            this.data = result.records.map(row => {
                const flatRow = { ...row };
                if (row.fieldValues) {
                    Object.entries(row.fieldValues).forEach(([key, value]) => {
                        flatRow[key] = value;
                    });
                }
                flatRow.hasAccess = row.hasAccess;
                return flatRow;
            });

            this.totalCount = result.totalCount;

        } catch (error) {
            console.error('Error loading paginated accounts:', error);
            this.data = [];
            this.totalCount = 0;
        } finally {
            this.loading = false;
        }
    }

    // Handle user sort action
    handleSort(event) {
        this.sortedBy = event.detail.fieldName;
        this.sortedDirection = event.detail.sortDirection;
        this.userHasSorted = true;
        this.pageNumber = 0;
        this.loadData();
    }

    // Pagination controls
    handleNext() {
        this.pageNumber++;
        this.loadData();
    }

    handlePrev() {
        if (this.pageNumber > 0) {
            this.pageNumber--;
            this.loadData();
        }
    }
    
    // Collapsible toggle handler
    handleToggle() {
        this.isExpanded = !this.isExpanded;
        
        // Toggle the slds-is-open class on the section
        const section = this.template.querySelector('.collapsible-section');
        if (section) {
            if (this.isExpanded) {
                section.classList.add('slds-is-open');
            } else {
                section.classList.remove('slds-is-open');
            }
        }
    }

    // Pagination state
    get disablePrev() {
        return this.pageNumber <= 0;
    }

    get disableNext() {
        return (this.pageNumber + 1) * this.pageSize >= this.totalCount;
    }

    // Display helpers
    get showNoDataMessage() {
        return !this.loading && this.data.length === 0 && this.columns.length > 0;
    }

    get showDataTable() {
        return !this.loading && this.data.length > 0 && this.columns.length > 0;
    }

    get currentPage() {
        return this.pageNumber + 1;
    }

    get totalPages() {
        return Math.ceil(this.totalCount / this.pageSize);
    }

    get hasPagination() {
        return this.totalCount && this.totalCount > this.pageSize;
    }

    get hasData() {
        return this.columns?.length > 0 && this.data?.length > 0;
    }

    get containerClass() {
        return this.addHorizontalPadding ? 'slds-var-p-horizontal_small' : '';
    }
    
    get isHidden() {
        return !this.isExpanded;
    }
    
    get sectionClass() {
        return this.isExpanded 
            ? 'slds-section slds-is-open collapsible-section' 
            : 'slds-section collapsible-section';
    }
}