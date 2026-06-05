import { LightningElement, track, api } from "lwc";

import year_lable from "@salesforce/label/c.Year";
import month_label from "@salesforce/label/c.Month";
import year_placeholder from "@salesforce/label/c.GP_None";
import month_placeholder from "@salesforce/label/c.GP_None";

import january from "@salesforce/label/c.GP_January";
import february from "@salesforce/label/c.GP_February";
import march from "@salesforce/label/c.GP_March";
import april from "@salesforce/label/c.GP_April";

import may from "@salesforce/label/c.GP_May";
import june from "@salesforce/label/c.GP_June";
import july from "@salesforce/label/c.GP_July";
import august from "@salesforce/label/c.GP_August";

import september from "@salesforce/label/c.GP_September";
import october from "@salesforce/label/c.GP_October";
import november from "@salesforce/label/c.GP_November";
import december from "@salesforce/label/c.GP_December";

export default class Gc_CA_YearMonthPicker extends LightningElement {
  yearMonthLables = {
    year_lable,
    month_label,
    year_placeholder,
    month_placeholder
  };
  monthPicker = {
    january,
    february,
    march,
    april,
    may,
    june,
    july,
    august,
    september,
    october,
    november,
    december
  };
  @track year_options = [];
  @track months_options = [];
  @api startYear = "2000";
  @api endYear = "2020";
  @api selectedYear;
  @api selectedMonth;
  connectedCallback() {
    this.months_options = [
      { label: january, value: "1" },
      { label: february, value: "2" },
      { label: march, value: "3" },
      { label: april, value: "4" },
      { label: may, value: "5" },
      { label: june, value: "6" },
      { label: july, value: "7" },
      { label: august, value: "8" },
      { label: september, value: "9" },
      { label: october, value: "10" },
      { label: november, value: "11" },
      { label: december, value: "12" }
    ];
    for (var year = this.endYear; year >= this.startYear; year--) {
      this.year_options.push({ label: year, value: String(year) });
    }
  }

  //Get selected Year and Month
  handleChange(event) {
    var itemName = event.target.name;
    var itemvalue = event.target.value;
    if (itemName == year_lable) {
      this.selectedYear = itemvalue;
      //console.log(this.selectedYear);
    } else if (itemName == month_label) {
      this.selectedMonth = itemvalue;
      //console.log(this.selectedMonth);
    } else {
     // console.log("Not Found Mactch for Year and Month");
    }
    
  }

  //Check weather value of year and month is missing or not
  @api
  checkYearMonthMissing() {
    var isYearMonthMissing = false;
    var yearCheck = this.template.querySelector(".year");
    var monthCheck = this.template.querySelector(".month");
    
    // Check for Contract Number
    if (this.selectedYear === "" || this.selectedYear==null || this.selectedYear==undefined) {
        isYearMonthMissing = true;
        yearCheck.showHelpMessageIfInvalid();
    } 
    // Check for Serial Number
    if (this.selectedMonth === "" || this.selectedMonth==null || this.selectedMonth==undefined) {
        isYearMonthMissing = true;
        monthCheck.showHelpMessageIfInvalid();
  }
  return isYearMonthMissing;
  }
  @api
  getYearMonthValue(){
    var yearMonthValue = {
        year: this.selectedYear,
        month: this.selectedMonth,
    };
      return yearMonthValue
  }
}