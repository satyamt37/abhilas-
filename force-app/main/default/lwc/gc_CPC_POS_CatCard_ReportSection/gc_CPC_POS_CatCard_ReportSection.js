import { LightningElement, api } from 'lwc';

export default class Gc_CPC_POS_CatCard_ReportSection extends LightningElement {
    @api reportId;
    @api imgSRC;
    @api imgAlt;
    @api title;
    @api subTitle;
    @api buttonLabel;
    @api buttonIcon;
    @api error;
    @api amount;
    @api failure;
    @api transactionCurrency;
    @api noDataLabel;
    @api labelForCurrentData;
    @api date;

    exportReport(){
        const exportReportEvent = new CustomEvent('exportreport', {
            detail: this.reportId
        });

        this.dispatchEvent(exportReportEvent);
    }
}