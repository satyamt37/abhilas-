import { LightningElement, wire, api, track } from 'lwc';
import getColumnConfig from '@salesforce/apex/UCV_Gen2_Tabs_Controller.getColumnConfig';
import getPaginatedRecords from '@salesforce/apex/UCV_Gen2_Tabs_Controller.getPaginatedRecords';
import getNoDataMessage from '@salesforce/apex/UCV_Gen2_Tabs_Controller.getNoDataMessage';

export default class UcvGen2DataTable extends LightningElement {
    @api recordId;
    @api ucvGen2Config;
    @api pageSize = 20;

    @track noDataMessage = '';
    @track sortedBy = 'CreatedDate';
    @track sortedDirection = 'asc';
    @track columns = [];
    @track data = [];
    @track loading = false;
    @track totalCount = 0;

    pageNumber = 0;
    userHasSorted = false;

    connectedCallback() {
        this.loadColumnConfig();
        this.loadData();
    }

    // Load the "no data" message from metadata
    @wire(getNoDataMessage, { ucvGen2Config: '$ucvGen2Config' })
    wiredNoDataMessage({ error, data }) {
        if (data) this.noDataMessage = data;
        else if (error) console.error('Error loading no-data message:', error);
    }

    // Load column metadata from Apex
    async loadColumnConfig() {
        try {
            const columnsFromApex = await getColumnConfig({ ucvGen2Config: this.ucvGen2Config });
            
            // Convert currency columns to text type since Apex formats them
            // Add wrapText for text columns to allow word wrapping
            this.columns = columnsFromApex.map(col => {
                // Add wrapText for text columns (especially Comments)
                if (col.type === 'text') {
                    return {
                        ...col,
                        wrapText: true
                    };
                }
                
                if (col.type === 'currency') {
                    return {
                        ...col,
                        type: 'text',
                        typeAttributes: undefined,
                        wrapText: true
                    };
                }
                return col;
            });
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
                ucvGen2Config: this.ucvGen2Config,
                pageSize: this.pageSize,
                pageNumber: this.pageNumber
            };

            if (this.userHasSorted) {
                params.sortBy = this.sortedBy;
                params.sortDirection = this.sortedDirection;
            }

            const result = await getPaginatedRecords(params);

            // Flatten each row's fieldValues (currency already formatted in Apex)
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
            console.error('Error loading paginated records:', error);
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
}