import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getAlerts from '@salesforce/apex/UCV_Alerts_Controller.getAlerts';
import logUCVAccess from '@salesforce/apex/UCV_Alerts_Controller.logUCVAccess';

/**
 * @description LWC component displaying Alerts and Actions table on Account pages.
 *              Shows up to 4 alert types: Asset Service, Nearing Term, Past Due, and Upcoming Due.
 */
export default class UcvAlertsTable extends NavigationMixin(LightningElement) {
    @api recordId;
    
    alerts = [];
    error = null;
    isLoading = true;
    
    // Icon mapping for alert types
    alertIcons = {
        'Asset_Service': 'utility:custom_apps',
        'Nearing_Term': 'utility:clock',
        'Past_Due': 'utility:reminder',
        'Upcoming_Due': 'utility:date_input'
    };

    connectedCallback() {
        // Log usage for adoption tracking (fire-and-forget)
        if (this.recordId) {
            logUCVAccess({ accountId: this.recordId }).catch(() => {});
        }
    }
    
    @wire(getAlerts, { accountId: '$recordId' })
    wiredAlerts({ error, data }) {
        this.isLoading = false;
        if (data) {
            this.alerts = data;
            this.error = null;
        } else if (error) {
            this.error = error;
            this.alerts = [];
            console.error('Error loading alerts:', error);
        }
    }
    
    get hasAlerts() {
        return this.alerts && this.alerts.length > 0;
    }
    
    get hasError() {
        return this.error !== null;
    }
    
    get errorMessage() {
        if (!this.error) return '';
        if (this.error.body && this.error.body.message) {
            return this.error.body.message;
        }
        if (this.error.message) {
            return this.error.message;
        }
        return 'An error occurred loading alerts.';
    }
    
    /**
     * @description Transforms alert data for template rendering
     */
    get alertRows() {
        if (!this.alerts || this.alerts.length === 0) {
            return [];
        }
        
        return this.alerts.map(alert => {
            const iconName = this.alertIcons[alert.alertType] || 'utility:warning';
            const recordGroups = this.groupRecords(alert.records || []);
            const hasGroups = recordGroups.length > 0 && recordGroups.some(g => g.hasLabel);
            
            const flatRecords = (alert.records || []).map((rec, index) => ({
                ...rec,
                isFirst: index === 0
            }));
            
            return {
                alertType: alert.alertType,
                alertLabel: alert.alertLabel,
                iconName: iconName,
                message: alert.message,
                hasGroups: hasGroups,
                recordGroups: recordGroups,
                records: flatRecords
            };
        });
    }
    
    /**
     * @description Groups records by their groupLabel property
     * @param {Array} records - Array of record objects with groupLabel property
     * @returns {Array} Array of group objects with label and records
     */
    groupRecords(records) {
        if (!records || records.length === 0) {
            return [];
        }
        
        const groupMap = new Map();
        const ungroupedRecords = [];
        
        // First pass: separate grouped and ungrouped records
        records.forEach(record => {
            if (record.groupLabel) {
                if (!groupMap.has(record.groupLabel)) {
                    groupMap.set(record.groupLabel, []);
                }
                groupMap.get(record.groupLabel).push(record);
            } else {
                ungroupedRecords.push(record);
            }
        });
        
        // If no groups exist, return empty (will use flat records)
        if (groupMap.size === 0) {
            return [];
        }
        
        // Build group array
        const groups = [];
        let groupIndex = 0;
        
        // Add grouped records
        groupMap.forEach((groupRecords, label) => {
            const recordsWithFirst = groupRecords.map((rec, index) => ({
                ...rec,
                isFirst: index === 0
            }));
            
            groups.push({
                label: label,
                hasLabel: true,
                records: recordsWithFirst,
                isFirst: groupIndex === 0
            });
            groupIndex++;
        });
        
        // Add ungrouped records as a separate group if any
        if (ungroupedRecords.length > 0) {
            const recordsWithFirst = ungroupedRecords.map((rec, index) => ({
                ...rec,
                isFirst: index === 0
            }));
            
            groups.push({
                label: '',
                hasLabel: false,
                records: recordsWithFirst,
                isFirst: groupIndex === 0
            });
        }
        
        return groups;
    }
    
    /**
     * @description Handles click on record link - navigates to record page
     * @param {Event} event - Click event
     */
    handleRecordClick(event) {
        event.preventDefault();
        const recordId = event.currentTarget.dataset.recordId;
        
        if (recordId) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: recordId,
                    actionName: 'view'
                }
            });
        }
    }
}