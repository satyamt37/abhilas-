import { LightningElement, api } from 'lwc';
import start_date from "@salesforce/label/c.GC_CA_StartDate";
import end_date from "@salesforce/label/c.GC_CA_EndDate";
import cancel_label from '@salesforce/label/c.GC_CA_CancelBtn';
import apply_label from '@salesforce/label/c.CPC_POS_Apply';
import complete_field_error_label from '@salesforce/label/c.GC_CA_Complete_Field_Error';
import start_date_invalid_error_label from '@salesforce/label/c.CPC_POS_Start_Date_Before_End_Date';
import date_range_invalid_error_label from '@salesforce/label/c.GC_CA_Custom_Date_Range_One_Year_Error';
import FORM_FACTOR from "@salesforce/client/formFactor";

export default class Gc_CA_CustomDateSelection extends LightningElement {
    label = {
        start_date,
        end_date,
        cancel_label,
        apply_label,
        complete_field_error_label,
        start_date_invalid_error_label,
        date_range_invalid_error_label
    };
    @api startDate;
    @api endDate;
    //Set the two values below to true if you need to handle the event in a component higher than the component that contains it
    @api bubbles = false; 
    @api composed = false;
    startDateEmpty = false;
    endDateEmpty = false;
    startDateInvalid = false;
    endDateInvalid = false;
    displayDesktopDateFields;
    displayMobileDateFields;
    datesAreValid = false;

    connectedCallback() {
        if(FORM_FACTOR === "Small") {
            this.displayDesktopDateFields = false;
            this.displayMobileDateFields = true;
        } else {
            this.displayDesktopDateFields = true;
            this.displayMobileDateFields = false;
        }
    }

    /*hideStartDatePlaceholder() {
        const element = this.template.querySelector('.custom-placeholder.date-input.start-date-placeholder');
        element.style.display = 'none';
    }
    hideEndDatePlaceholder() {
        const element = this.template.querySelector('.custom-placeholder.date-input.end-date-placeholder');
        element.style.display = 'none';
    }*/
    resetValidationErros() {
        this.startDateEmpty = false;
        this.startDateInvalid = false;

        this.endDateEmpty = false;
        this.endDateInvalid = false;

        this.datesAreValid = false;
    }
    onStartDateChange(event) {
        this.startDate = event.target.value;
        /*this.template.querySelector('.date-input.start-date-field').style.color = 'black';*/
        //this.resetValidationErros();
        this.checkStartDate();
        this.validateDates();
    }
    checkStartDate() {
        if (this.isStartDateBlank()) {
            this.startDateEmpty = true;
        } else {
            this.startDateEmpty = false;
        }
    }
    onEndDateChange(event) {
        this.endDate = event.target.value;
        /*this.template.querySelector('.date-input.end-date-field').style.color = 'black';*/
        //this.resetValidationErros();
        this.checkEndDate();
        this.validateDates();
    }
    checkEndDate() {
        if (this.isEndDateBlank()) {
            this.endDateEmpty = true;
        } else {
            this.endDateEmpty = false;
        }
    }
    validateDates() {
        this.datesAreValid = false;
        this.startDateInvalid = false;
        this.endDateInvalid = false;

        if(!this.isStartDateBlank() && !this.isEndDateBlank()) {
            if (Date.parse(this.endDate) <= Date.parse(this.startDate)) {
                this.startDateInvalid = true;
            } else if(this.isMoreThanAYear()) {
                this.endDateInvalid = true;
            } else {
                this.datesAreValid = true;
            }
        }
    }
    isStartDateBlank() {
        return (
            this.startDate == null ||
            this.startDate == undefined ||
            this.startDate == ""
        );
    }
    isEndDateBlank() {
        return (
            this.endDate == null ||
            this.endDate == undefined ||
            this.endDate == ""
        );
    }
    applyFilter() {
        this.checkStartDate();
        this.checkEndDate();
        this.validateDates();
        if(this.datesAreValid) {
            const selectEvent = new CustomEvent('applycustomdateselection', {
                detail: { start_date: this.startDate, end_date: this.endDate },
                bubbles: this.bubbles,
                composed: this.composed
            });
            this.dispatchEvent(selectEvent);
        }
    }
    displayDateFilterOptions() {
        const selectEvent = new CustomEvent('cancelcustomdateselection', {
            detail: "Cancelled",
            bubbles: this.bubbles,
            composed: this.composed
        });
        this.dispatchEvent(selectEvent);
    }
    isMoreThanAYear() {
        const startDateObj = new Date(this.startDate);
        const endDateObj = new Date(this.endDate);
        // Calculate the difference in milliseconds
        const timeDiff = endDateObj.getTime() - startDateObj.getTime();
        // Convert milliseconds to years (approximation)
        const yearDiff = timeDiff / (1000 * 60 * 60 * 24 * 365);
        return yearDiff > 1;
    }
}