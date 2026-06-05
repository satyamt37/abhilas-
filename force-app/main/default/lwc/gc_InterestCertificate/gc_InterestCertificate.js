import { LightningElement, api, track, wire} from 'lwc';
import btnLabel from "@salesforce/label/c.GP_View_All";
import { CurrentPageReference } from 'lightning/navigation';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import getContractData from "@salesforce/apex/GC_Interest_Certificate_Controller.getContract";
//import getInterestCertificate from '@salesforce/apex/GC_Interest_Certificate_Controller.getInterestCertificate';
import getPathPrefix from "@salesforce/apex/GC_Interest_Certificate_Controller.getPathPrefix";
import GC_InterestCertificateLabel  from "@salesforce/label/c.GC_InterestCertificate";
import contractName from "@salesforce/label/c.GP_Contract";
import accountName from "@salesforce/label/c.GP_Account_Name";
import Year from  "@salesforce/label/c.Year";
import GP_None from "@salesforce/label/c.GP_None";
import Loading from "@salesforce/label/c.Loading";
import GP_Generate_Letter from "@salesforce/label/c.GP_Generate_Letter";
import GP_Select_a_month_and_year from "@salesforce/label/c.GP_Select_a_month_and_year";
import GC_InterestCertificate_Header from "@salesforce/label/c.GC_InterestCertificate_Header";
import GC_Financial_Year from "@salesforce/label/c.GC_Financial_Year";
import GC_Interest_Certificate_Description from "@salesforce/label/c.GC_Interest_Certificate_Description";
import Tax_latter_description from "@salesforce/label/c.Tax_latter_description";
import GC_Select_Financial_Year from "@salesforce/label/c.GC_Select_Financial_Year";
export default class Gc_InterestCertificate extends LightningElement {

label = {
        GC_InterestCertificateLabel,
        btnLabel,
        contractName,
        accountName,
        GP_Select_a_month_and_year,
        GC_InterestCertificate_Header,
        Year,
        GP_None,
        Loading,
        GP_Generate_Letter,
        Tax_latter_description,
        GC_Financial_Year,
        GC_Interest_Certificate_Description,
        GC_Select_Financial_Year
    };
@api contractListUrl = "gc-contracts";
@track isSpinner = false;
@track recordId;
@track contractName;
accName;
accNumber;
accountId;
sourceDB;
accno;
@track generatingLetter = false;
@track disableGenerateButton = true;
yearOptions = [];
@track selectedYear = '';  
@track startDateFrom;
@track endDateTo;
contractId;
pdfurl;

@wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
       if (currentPageReference) { 
          this.recordId = currentPageReference.state?.contractId;
          this.contractId = this.recordId;
          this.getContractInfo();
       }
    }
     connectedCallback() {
        loadStyle(this, gC_Ca_Css + "/generateLetter.css"); 
        this.generateFinancialYearOptions();
     }

    generateFinancialYearOptions() {
        const today = new Date();
        const currentYear = today.getFullYear();
        const currentMonth = today.getMonth(); 
        let fyBaseYear = currentMonth >= 3 ? currentYear : currentYear - 1;
        for (let i = 0; i < 3; i++) {
            const fyStart = fyBaseYear - i;
            const fyEnd = fyStart + 1;
            const label = `${fyStart}-${fyEnd}`;
            const value = `${this.formatDate(fyStart, 3, 1)}_to_${this.formatDate(fyEnd, 2, 31)}`;
            this.yearOptions.push({ label, value });
        }
    }
    
    formatDate(year, monthIndex, day) {
        const date = new Date(year, monthIndex, day);
        const yyyy = date.getFullYear();
        const mm = String(date.getMonth() + 1).padStart(2, '0'); // Month is 0-indexed
        const dd = String(date.getDate()).padStart(2, '0');
        return `${yyyy}-${mm}-${dd}`;
    }
    handleChange(event) {
        this.selectedYear = event.detail.value;
        this.disableGenerateButton = !this.selectedYear;
        const [startDate, endDate] = this.selectedYear.split('_to_');
        this.startDateFrom = startDate;
        this.endDateTo = endDate;
    
    }

    getContractInfo(){
        getContractData({ contractId: this.recordId })
        .then((result) => {
          if (result != undefined && result != null && result != 0) {
            this.accName = result.Name;
            this.accNumber = result.Account__r.Name;
            this.contractName=result.Name;
            this.accountId=result.Account__c;
            this.sourceDB = result.SOURCE__c;
            this.accno= result.Account__r.CCAN__c;
          }
          this.isSpinner=true;
        })
        .catch((error) => {
          
          this.isSpinner=true;
        });

    }
    generateLetter() {
        this.generatingLetter = true;
        this.pdfurl = null;
        var pathPrefix;
        getPathPrefix()
        .then((result) => {
            pathPrefix = result;
            pathPrefix = pathPrefix.replace('/s','');
            var pdfURL = encodeURI(pathPrefix + "/GC_InterestCertificatePDF?contractId=" + this.contractId +'&startDate=' + this.startDateFrom + '&endDate=' + this.endDateTo);
            this.pdfurl = pdfURL;
            this.generatingLetter = false;
        })
        .catch(error => {
            this.generatingLetter = false;
            this.showError(error?.body?.message || 'Unknown error occurred');
        });
    }
    openLetter(){
        window.open(this.pdfurl);
    }

    showError(message) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Error',
                message: 'Letter generation fail',
                variant: 'error'
            })
        );
    }
}