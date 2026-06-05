import { LightningElement, api, wire } from 'lwc';
import getAccountFlags from '@salesforce/apex/UCV_Gen2_AccountFlags_LWC_Controller.getAccountFlags';
import getFlagConfig from '@salesforce/apex/UCV_Gen2_AccountFlags_LWC_Controller.getFlagConfig';

/* Section rendering order — controls which column appears first.
   Add new sections here when introducing a new flag category. */
const SECTION_ORDER = ['Retail', 'Commercial Account', 'Other'];

export default class UcvAccountFlags extends LightningElement {
    @api recordId;
    flagData;
    flagConfig;
    configError;
    error;
    isLoading = true;
    _openSections = new Set();

    /*  ──────────────────────────────────────────────────────────
        Wire 1: Flag display configuration from Custom Metadata
        (UCV_Gen1_Transformation__mdt where Object_API_Name = 'UCV_AccountFlags').
        Globally cached — no per-account parameter.
        ────────────────────────────────────────────────────────── */
    @wire(getFlagConfig)
    wiredConfig({ data, error }) {
        if (data) {
            this.flagConfig = data;
            this.configError = undefined;
            // Default all sections to open on first load
            if (this._openSections.size === 0) {
                const sectionNames = [...new Set(data.map(f => f.section))];
                this._openSections = new Set(sectionNames);
            }
        } else if (error) {
            this.configError = this.reduceErrors(error);
            this.flagConfig = undefined;
        }
    }

    /* Wire 2: Per-account flag Boolean data */
    @wire(getAccountFlags, { accountId: '$recordId' })
    wiredFlags({ data, error }) {
        this.isLoading = false;
        if (data) { this.flagData = data; this.error = undefined; }
        else if (error) { this.error = this.reduceErrors(error); this.flagData = undefined; }
    }

    handleToggleSection(event) {
        const name = event.currentTarget.dataset.section;
        if (this._openSections.has(name)) {
            this._openSections.delete(name);
        } else {
            this._openSections.add(name);
        }
        // Trigger reactivity
        this.flagData = { ...this.flagData };
    }

    /* Return sections in the order defined by SECTION_ORDER.
       Any sections in config not listed in SECTION_ORDER are appended at the end. */
    get sectionNames() {
        if (!this.flagConfig) return [];
        const configSections = new Set(this.flagConfig.map(f => f.section).filter(Boolean));
        const ordered = SECTION_ORDER.filter(s => configSections.has(s));
        // Append any sections from config that aren't in the constant (future-proof)
        for (const s of configSections) {
            if (!ordered.includes(s)) {
                ordered.push(s);
            }
        }
        return ordered;
    }

    get sections() {
        if (!this.flagData || !this.flagConfig) return [];
        return this.sectionNames.map(sectionName => {
            const isOpen = this._openSections.has(sectionName);
            const flags = this.flagConfig
                .filter(f => f.section === sectionName)
                .sort((a, b) => (a.sortOrder ?? 999) - (b.sortOrder ?? 999))
                .map(f => ({
                    key: f.key,
                    label: f.label,
                    helpText: f.helpText,
                    checked: !!this.flagData[f.key],
                    checkboxClass: !!this.flagData[f.key] ? 'custom-checkbox checked' : 'custom-checkbox unchecked',
                    flagItemClass: !!this.flagData[f.key] ? 'flag-item flag-active' : 'flag-item flag-inactive'
                }));
            return {
                name: sectionName,
                label: sectionName,
                isOpen,
                chevronIcon: isOpen ? 'utility:chevrondown' : 'utility:chevronright',
                flags
            };
        });
    }

    get hasData()  { return this.flagData != null && this.flagConfig != null; }
    get hasError() { return this.error != null || this.configError != null; }
    get displayError() { return this.error || this.configError; }

    reduceErrors(error) {
        if (!error) return 'Unknown error';
        if (typeof error === 'string') return error;
        if (error.body) {
            if (typeof error.body.message === 'string') return error.body.message;
            if (Array.isArray(error.body)) return error.body.map(e => e.message).join(', ');
        }
        if (error.message) return error.message;
        return JSON.stringify(error);
    }
}