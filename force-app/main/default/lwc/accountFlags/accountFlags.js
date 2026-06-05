import { LightningElement, api, wire } from 'lwc';
import getAccountFlags from '@salesforce/apex/UCV_Gen2_AccountFlags_LWC_Controller.getAccountFlags';

/*  ──────────────────────────────────────────────────────────
    Flag configuration — structured for easy future migration
    to Custom Metadata Type (Account_Flag_Config__mdt).
    Sort order within each section matches business priority
    (left-to-right, top-to-bottom in the grid).
    ────────────────────────────────────────────────────────── */
const FLAG_CONFIG = [
    // ── Retail ──────────────────────────────────────────────
    { key: 'PastDueRetail',      label: 'Past Due',              section: 'Retail', sortOrder: 1,  helpText: 'Indicates the retail account has a past due balance greater than zero.' },
    { key: 'DirectDebitRetail',   label: 'AutoPay',              section: 'Retail', sortOrder: 2,  helpText: 'Indicates the retail account is enrolled in automatic payment (direct debit).' },
    { key: 'DefaultRetail',      label: 'Default',               section: 'Retail', sortOrder: 3,  helpText: 'Indicates the retail account has been flagged as in default.' },
    { key: 'MCFRetail',          label: 'MCF',                   section: 'Retail', sortOrder: 4,  helpText: 'Indicates the retail account has My Cat Financial (MCF) access enabled.' },
    { key: 'LegalRetail',        label: 'Legal',                 section: 'Retail', sortOrder: 5,  helpText: 'Indicates the retail account has an active legal flag.' },
    { key: 'ModificationRetail', label: 'Modification',          section: 'Retail', sortOrder: 6,  helpText: 'Indicates the retail account has an active contract modification.' },
    { key: 'BankruptcyRetail',   label: 'Bankruptcy',            section: 'Retail', sortOrder: 7,  helpText: 'Indicates the retail account has an open bankruptcy case.' },
    { key: 'OpenCasesRetail',    label: 'Open Case',             section: 'Retail', sortOrder: 8,  helpText: 'Indicates there is at least one open case on the retail account.' },
    { key: 'FraudRetail',        label: 'Fraud',                 section: 'Retail', sortOrder: 9,  helpText: 'Indicates the retail account has been flagged for fraud.' },
    { key: 'UnappliedSuspense',  label: 'Suspense',              section: 'Retail', sortOrder: 10, helpText: 'Indicates the retail account has unapplied suspense funds.' },
    { key: 'Repo',               label: 'Repo',                  section: 'Retail', sortOrder: 11, helpText: 'Indicates the retail account has a repossession flag.' },
    { key: 'NonCompliance',      label: 'Non-Compliance',        section: 'Retail', sortOrder: 12, helpText: 'Indicates the retail account is flagged for non-compliance.' },
    { key: 'Visionlink',         label: 'Visionlink',            section: 'Retail', sortOrder: 13, helpText: 'Indicates an asset on the retail account has moved more than 150 miles from install location.' },
    { key: 'PCCRetail',          label: 'PCC',                   section: 'Retail', sortOrder: 14, helpText: 'Indicates the customer has active PCC insurance coverage.' },
    { key: 'ProductLinkDisabled', label: 'Product Link Disabled', section: 'Retail', sortOrder: 15, helpText: 'Indicates a managed asset has not reported a Product Link status in over 2 days.' },
    { key: 'CatCentralRetail',   label: 'Cat Central',           section: 'Retail', sortOrder: 16, helpText: 'Indicates the customer has an active Cat Central insurance policy.' },

    // ── Commercial Account ──────────────────────────────────
    { key: 'PastDueCatCard',         label: 'Past Due',              section: 'Commercial Account', sortOrder: 1,  helpText: 'Indicates the commercial account has a past due flag.' },
    { key: 'DirectDebitCatCard',     label: 'AutoPay',               section: 'Commercial Account', sortOrder: 2,  helpText: 'Indicates the commercial account is enrolled in automatic payment (direct debit).' },
    { key: 'DefaultCatCard',         label: 'Default',               section: 'Commercial Account', sortOrder: 3,  helpText: 'Indicates the commercial account has been flagged as in default.' },
    { key: 'MCFCatCard',             label: 'MCF',                   section: 'Commercial Account', sortOrder: 4,  helpText: 'Indicates the commercial account has My Cat Financial (MCF) access enabled.' },
    { key: 'LegalCatCard',           label: 'Legal',                 section: 'Commercial Account', sortOrder: 5,  helpText: 'Indicates the commercial account has an active legal flag (Data Cloud sourced).' },
    { key: 'ModificationCatCard',    label: 'Modification',          section: 'Commercial Account', sortOrder: 6,  helpText: 'Indicates the commercial account has an active contract modification.' },
    { key: 'BankruptcyCatCard',      label: 'Bankruptcy',            section: 'Commercial Account', sortOrder: 7,  helpText: 'Indicates the commercial account has an open bankruptcy case.' },
    { key: 'OpenCasesCatCard',       label: 'Open Cases',            section: 'Commercial Account', sortOrder: 8,  helpText: 'Indicates there is at least one open case on the commercial account.' },
    { key: 'FraudCatCard',           label: 'Fraud',                 section: 'Commercial Account', sortOrder: 9,  helpText: 'Indicates the commercial account has been flagged for fraud.' },
    { key: 'DisputeOpen',            label: 'Dispute Open',          section: 'Commercial Account', sortOrder: 10, helpText: 'Indicates the commercial account has an open dispute case.' },
    { key: 'OutsideAgency',          label: 'Outside Agency',        section: 'Commercial Account', sortOrder: 11, helpText: 'Indicates the commercial account has been referred to an outside collection agency.' },
    { key: 'Chargeoff',              label: 'Chargeoff',             section: 'Commercial Account', sortOrder: 12, helpText: 'Indicates the commercial account has been charged off.' },
    { key: 'CollectionWatch',        label: 'Collection Watch',      section: 'Commercial Account', sortOrder: 13, helpText: 'Indicates the commercial account is on collection watch.' },
    { key: 'CreditWatch',            label: 'Credit Watch',          section: 'Commercial Account', sortOrder: 14, helpText: 'Indicates the commercial account is on credit watch.' },
    { key: 'CustomerServiceWatch',   label: 'Customer Service Watch', section: 'Commercial Account', sortOrder: 15, helpText: 'Indicates the commercial account is on customer service watch.' },
    { key: 'OtherWatch',             label: 'Other Watch',           section: 'Commercial Account', sortOrder: 16, helpText: 'Indicates the commercial account is on another watch list.' },
    { key: 'CreditRevoked',          label: 'Credit Revoked',        section: 'Commercial Account', sortOrder: 17, helpText: 'Indicates credit has been revoked on the commercial account.' },
    { key: 'AccountClosed',          label: 'Closed Account',        section: 'Commercial Account', sortOrder: 18, helpText: 'Indicates the commercial account has been closed.' },

    // ── Other ───────────────────────────────────────────────
    { key: 'CVAOther',  label: 'CVA', section: 'Other', sortOrder: 1, helpText: 'Indicates an asset on the account has a Customer Value Agreement (CVA).' },
    { key: 'EPPOther',  label: 'EPP', section: 'Other', sortOrder: 2, helpText: 'Indicates the customer has active Equipment Protection Plan (EPP) insurance.' }
];

/* Section definitions — controls rendering order */
const SECTIONS = [
    { name: 'Retail',              label: 'Retail' },
    { name: 'Commercial Account',  label: 'Commercial Account' },
    { name: 'Other',               label: 'Other' }
];

export default class AccountFlags extends LightningElement {
    @api recordId;

    flagData;
    error;
    isLoading = true;

    /* All sections open by default */
    activeSections = SECTIONS.map(s => s.name);

    @wire(getAccountFlags, { accountId: '$recordId' })
    wiredFlags({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.flagData = data;
            this.error = undefined;
        } else if (error) {
            this.error = this.reduceErrors(error);
            this.flagData = undefined;
        }
    }

    /*  Build the section → flags structure consumed by the template.
        Each section contains its sorted flags with checked state. */
    get sections() {
        if (!this.flagData) {
            return [];
        }

        return SECTIONS.map(section => {
            const flags = FLAG_CONFIG
                .filter(f => f.section === section.name)
                .sort((a, b) => a.sortOrder - b.sortOrder)
                .map(f => ({
                    key: f.key,
                    label: f.label,
                    helpText: f.helpText,
                    checked: !!this.flagData[f.key]
                }));

            return {
                name: section.name,
                label: section.label,
                flags
            };
        });
    }

    get hasData() {
        return this.flagData !== undefined && this.flagData !== null;
    }

    get hasError() {
        return this.error !== undefined && this.error !== null;
    }

    /* Extract a user-friendly error message from the wire error shape */
    reduceErrors(error) {
        if (!error) return 'Unknown error';
        if (typeof error === 'string') return error;
        if (error.body) {
            if (typeof error.body.message === 'string') return error.body.message;
            if (Array.isArray(error.body)) {
                return error.body.map(e => e.message).join(', ');
            }
        }
        if (error.message) return error.message;
        return JSON.stringify(error);
    }
}