/**
 * Transaction Field Configuration
 * Defines all fields for repeatable transaction forms
 * Based on screenshot fields for Cat Credits POS Transaction
 */

export const TRANSACTION_FIELDS = {
    LEFT_COLUMN: [
        {
            name: 'invoiceNumber',
            label: 'GC_CPC_invoice_number',
            type: 'text',
            required: true,
            placeholder: 'GC_CPC_invoice_number'
        },
        {
            name: 'invoiceType',
            label: 'GC_CPC_invoice_type',
            type: 'combobox',
            required: true,
            placeholder: 'Select_One'
        },
        {
            name: 'purchaseOrderNumber',
            label: 'GC_CPC_work_order_number',
            type: 'text',
            required: false,
            placeholder: 'GC_CPC_work_order_number'
        },
        {
            name: 'financingOffer',
            label: 'GC_CPC_financing_offer',
            type: 'combobox',
            required: false,
            placeholder: 'Select_Offer'
        }
    ],
    RIGHT_COLUMN: [
        {
            name: 'invoiceTotal',
            label: 'GC_CPC_invoice_amount',
            type: 'currency',
            required: true,
            placeholder: 'GC_CPC_invoice_amount'
        },
        {
            name: 'catCreditsAmount',
            label: 'Cat_Credits_Amount_to_Apply_Label',
            type: 'currency',
            required: false,
            placeholder: 'Cat_Credits_Amount_to_Apply_Label',
            helperText: 'Credit Available: USD $9,000'
        },
        {
            name: 'catCommercialAccountAmount',
            label: 'Cat_Commercial_Account_Amount',
            type: 'currency',
            required: false,
            placeholder: 'Cat_Commercial_Account_Amount',
            helperText: 'Remaining Credit Available: USD $86,000'
        }
    ]
};

/**
 * Returns a new transaction object with default values
 * @param {number} transactionNumber - The transaction number (1, 2, 3, etc.)
 * @returns {object} Transaction object with default field values
 */
export const getTransactionTemplate = (transactionNumber) => ({
    id: `transaction-${transactionNumber}`,
    number: transactionNumber,
    label: `Transaction ${transactionNumber}`,
    
    // Field values
    invoiceNumber: '',
    invoiceType: '',
    purchaseOrderNumber: '',
    financingOffer: '',
    invoiceTotal: '',
    catCreditsAmount: '',
    catCommercialAccountAmount: '',
    
    // Validation states
    showInvoiceNumberError: false,
    showInvoiceTypeError: false,
    showInvoiceTotalError: false,
    
    // Interaction tracking
    invoiceNumberInteracted: false,
    invoiceTypeInteracted: false,
    invoiceTotalInteracted: false,
    catCreditsAmountInteracted: false,
    
    // CSS classes
    invoiceNumberClasses: 'slds-input',
    invoiceTypeClasses: '',
    invoiceTotalClasses: 'slds-input',
    catCreditsAmountClasses: 'slds-input',
    catCommercialAccountAmountClasses: 'slds-input',
    
    // Calculated fields
    totalCost: 0,
    remainingBalance: 0
});

/**
 * Invoice Type picklist options
 */
export const INVOICE_TYPE_OPTIONS = [
    { label: 'Parts Only', value: 'PARTS ONLY' },
    { label: 'Service Only', value: 'SERVICE ONLY' },
    { label: 'Parts and Service', value: 'PARTS AND SERVICE' }
];

/**
 * Financing Offer picklist options (placeholder - update with actual values)
 */
export const FINANCING_OFFER_OPTIONS = [
    { label: 'Select Offer', value: '' },
    { label: 'No Financing', value: 'NO_FINANCING' },
    { label: '0% APR for 12 months', value: 'APR_0_12' },
    { label: '0% APR for 24 months', value: 'APR_0_24' },
    { label: 'Standard Terms', value: 'STANDARD' }
];