import { LightningElement, wire } from 'lwc';
import btnLabel from "@salesforce/label/c.GP_View_All";
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import getContractInfo from '@salesforce/apex/GC_PortfolioBalanceController.getContract';
import contractName from "@salesforce/label/c.GP_Contract";
import accountName from "@salesforce/label/c.GP_Account_Name";
import Year from  "@salesforce/label/c.Year";
import Month from  "@salesforce/label/c.Month";
import GP_None from "@salesforce/label/c.GP_None";
import Loading from "@salesforce/label/c.Loading";
import GP_Generate_Letter from "@salesforce/label/c.GP_Generate_Letter";
import GC_PortfolioBalanceConfirmation from "@salesforce/label/c.GC_PortfolioBalanceConfirmation";
import GC_Portfolio_balance_description from "@salesforce/label/c.GC_Portfolio_balance_description";
import GP_Select_a_month_and_year from "@salesforce/label/c.GP_Select_a_month_and_year";
import GC_select_a_month_and_year_description from "@salesforce/label/c.GC_select_a_month_and_year_description";
import GC_Portfolio_Balance_Conf_Letter from "@salesforce/label/c.GC_Portfolio_Balance_Conf_Letter";
import Tax_latter_description from "@salesforce/label/c.Tax_latter_description";
import GP_Tax_Letter from "@salesforce/label/c.GP_Tax_Letter";
import GP_January from '@salesforce/label/c.GP_January';
import GP_February from '@salesforce/label/c.GP_February';
import GP_March from '@salesforce/label/c.GP_March';
import GP_April from '@salesforce/label/c.GP_April';
import GP_May from '@salesforce/label/c.GP_May';
import GP_June from '@salesforce/label/c.GP_June';
import GP_July from '@salesforce/label/c.GP_July';
import GP_August from '@salesforce/label/c.GP_August';
import GP_September from '@salesforce/label/c.GP_September';
import GP_October from '@salesforce/label/c.GP_October';
import GP_November from '@salesforce/label/c.GP_November';
import GP_December from '@salesforce/label/c.GP_December';
import Please_select_month_and_year from '@salesforce/label/c.Please_select_month_and_year';
import GC_No_Data_Found from '@salesforce/label/c.GC_No_Data_Found';
import GC_Error_Generating_Letter from '@salesforce/label/c.GC_Error_Generating_Letter';
import getPortfolioBalance from '@salesforce/apex/GC_PortfolioBalanceController.getPortfolioBalance';
export default class Gc_PortfolioBalanceConfirmation extends LightningElement {
    contractId;
    accName;
    accNumber;
    selectedYear;
    selectedMonth;
    isLoading = false;      
    generatingLetter = false;
    //disableGenerateButton = false;
    letterGenerated = false; // set to true for UI testing purpose
    pdfurl = ' '

    label = {
        GC_PortfolioBalanceConfirmation,
        btnLabel,
        contractName,
        accountName,
        GP_Select_a_month_and_year,
        Year,
        Month,
        GP_None,
        Loading,
        GP_Generate_Letter,
        Tax_latter_description,
        GC_select_a_month_and_year_description,
        GC_Portfolio_balance_description,
        GC_Portfolio_Balance_Conf_Letter,
        GP_Tax_Letter,
        Please_select_month_and_year,
        GC_No_Data_Found,
        GC_Error_Generating_Letter
    };
    monthOptions = [
        { label: GP_January, value: '1' },
        { label: GP_February, value: '2' },
        { label: GP_March, value: '3' },
        { label: GP_April, value: '4' },
        { label: GP_May, value: '5' },
        { label: GP_June, value: '6' },
        { label: GP_July, value: '7' },
        { label: GP_August, value: '8' },
        { label: GP_September, value: '9' },
        { label: GP_October, value: '10' },
        { label: GP_November, value: '11' },
        { label: GP_December, value: '12' }
    ];

    endYear = new Date().getFullYear(); 
    yearOptions = [];

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.contractId = currentPageReference.state?.contractId;
        }
    }

    @wire(getContractInfo, { contractId: '$contractId' })
    wiredContract({ error, data }) {
        if (data) {
            this.accName = data.Account__r?.Name;
            this.accNumber = data.Name;
            this.isLoading = false;
        } else if (error) {
            console.error('Error fetching contract info:', error);
            this.isLoading = false;
        }
    }

    connectedCallback() {
        loadStyle(this, gC_Ca_Css + "/generateLetter.css"); 
        this.generateYearOptions();
     }

     generateYearOptions() {
        const options = [];
        //We only want current year and previous year
        for (let year = this.endYear; year >= this.endYear-1; year--) {
            options.push({ label: year.toString(), value: year.toString() });
        }
        this.yearOptions = options;
    }
    get disableGenerateButton() {
    return !(this.selectedYear && this.selectedMonth);
}
    handleChange(event) {
        const fieldName = event.target.name;
        if (fieldName === 'year') {
            this.selectedYear = event.detail.value;
        } else if (fieldName === 'month') {
            this.selectedMonth = event.detail.value;
        }
    }
     async generateLetter() {
        const selectedDate = new Date(this.selectedYear, parseInt(this.selectedMonth) - 1);
        const now = new Date();

        if (now < selectedDate) {
            this.showToast('Error', this.label.Please_select_month_and_year, 'error');
            return;
        }

        this.generatingLetter = true;
        this.pdfurl = null;

        try {
            const asOfDateIso = selectedDate.toISOString().split('T')[0];
            const base64pdf = await getPortfolioBalance({ 
            contractId: this.contractId,
            asofDate: asOfDateIso });
            
            if (base64pdf) {
                this.pdfurl = base64pdf;
                this.letterGenerated = true;
                //this.showToast('Success', 'Letter generated successfully', 'success');
            } else {
                this.showToast('Error', this.label.GC_No_Data_Found, 'error');
            }
        } catch (error) {
            this.showToast('Error', error.body?.message || this.label.GC_Error_Generating_Letter, 'error');
        } finally {
            this.generatingLetter = false;
        }
    }

    openLetter() {
        if (!this.pdfurl) return;

        try {
            const byteCharacters = atob(this.pdfurl);
            const byteNumbers = new Array(byteCharacters.length);
            for (let i = 0; i < byteCharacters.length; i++) {
                byteNumbers[i] = byteCharacters.charCodeAt(i);
            }
            const byteArray = new Uint8Array(byteNumbers);
            const blob = new Blob([byteArray], { type: 'application/pdf' });
            const fileURL = URL.createObjectURL(blob);

            const link = document.createElement('a');
            link.href = fileURL;
            link.target = '_blank';
            document.body.appendChild(link);
            link.click();
            
            setTimeout(() => {
                document.body.removeChild(link);
                URL.revokeObjectURL(fileURL);
            }, 100);
        } catch (e) {
            this.showToast('Error', 'Failed to render PDF', 'error');
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}