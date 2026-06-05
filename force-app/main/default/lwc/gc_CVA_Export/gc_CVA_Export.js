import { LightningElement, api, track } from 'lwc';
import export_to_spreadsheet_label from "@salesforce/label/c.GC_CVA_Export_To_Spreadsheet";
import LOCALE from '@salesforce/i18n/locale';
import TIMEZONE from '@salesforce/i18n/timeZone';
import { toNorthAmericanPhoneNumber } from 'c/gc_CVA_Utilities';
import ExcelDownload from '@salesforce/resourceUrl/ExcelDownload';

export default class Gc_CVA_Export extends LightningElement {
	_tableData;
	_columns;
	_filename = "exportData";
	_accountinfo;
	@track hrefdata;
	exportToSpreadsheet = export_to_spreadsheet_label;
	@api isReport = false;
	ExcelDownload = ExcelDownload;

	@api 
	get filename(){
		return this._filename;
	}
	set filename(value){
		this._filename = value;
	}

	@api exportReport(event){
		if(this.isReport && event.detail){
			this._tableData = event.detail.tableData;
			this.exportData2();
		}
	}

	exportData(){
		if(this.isReport){
			const buttonClicked = new CustomEvent("download", {
				detail: {}
			});
			this.dispatchEvent(buttonClicked);
		} else {
			this.exportData2();
		}
	}

	exportData2(){
		let csvIterativeData;
        let csvData = [];
		let csvSeperator = ",";  
    	let newLineCharacter = "\n";  
		let instance = this;
		let columnHeaders = [];
		if(Array.isArray(this.accountinfo)){
			csvData = [... this.accountinfo];
		}
		this.columns.forEach(element => {            
			columnHeaders.push(instance.getCsvValue(element.label, "text"));           
		});
		csvData.push(columnHeaders.join(csvSeperator));
		// Add the tableData
        this.tableData.forEach(record => {
			let row = [];
			instance.columns.forEach(element => {
				let fieldName = element.fieldName;
				if(element.type==="url" && element.typeAttributes){
					if(element.typeAttributes.label && element.typeAttributes.label.fieldName){
						fieldName = element.typeAttributes.label.fieldName;
					}
				}
				row.push(instance.getCsvValue(record[fieldName], element));
			});
			csvData.push(row.join(csvSeperator));
        });
		
		csvIterativeData = csvData.join(newLineCharacter) + newLineCharacter;
        var element = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csvIterativeData);
        let downloadElement = document.createElement('a');
        downloadElement.href = element;
        downloadElement.target = '_self';
        downloadElement.download = this.filename + '.csv';
        document.body.appendChild(downloadElement);
        downloadElement.click();
    }

	@api
	get tableData(){
		return this._tableData;
	}
	set tableData(value){
		this._tableData = value;
	}

	@api
	get columns(){
		return this._columns;
	}
	set columns(value){
		this._columns = value;
	}

	@api
	get accountinfo(){
		return this._accountinfo;
	}
	set accountinfo(value){
		this._accountinfo = value;
	}

	get hasData(){
		return this.columns && this.columns.length && this.tableData && this.tableData.length;
	}
	 
	getCsvValue(field, element) {
		field = (!field && field!=="0" && field!==0) ? "" : field;
		if(element.type==="currency"){
			field = this.currencyFormat(field);
		} else if(element.type==="date"||element.type==="date-local"){ 
			// for date fields where you want to include the time portion in the export, add an 'exportTime' parameter
			// to the column and set its value to true
			// e.g. {label: open_date_label, fieldName: 'openDate', type: 'date', exportTime: true, sortable: true}
			field = this.dateFormat(field, element.exportTime);
		} else if(element.type==="phone"){
			field = toNorthAmericanPhoneNumber(field);
		}
		if(typeof field==="string"){
			field = field.replace(/"/g, '""'); // double up quotes for CSV output
		}
		if(element.type==="boolean"){
			field = (field!==null && field!==undefined && (field===1||field==="1"||(typeof field==="string" && field.toLowerCase()==="true"))) ? "YES" : "NO"
		}
		return '"' + field + '"';
    }

	currencyFormat(num) {
		if(!isNaN(parseFloat(num))){
			return parseFloat(num).toFixed(2).replace(/(\d)(?=(\d{3})+(?!\d))/g, "$1,");
		}
		return num;
	}

	dateFormat(field, exportTime){
		if(field){
			let hasTime = /^[0-9]{4}\-[0-9]{2}\-[0-9]{2}T?[0-9]{1,2}:[0-9]{2}:[0-9]{2}/.test(field);
			let baseLocales = [LOCALE, 'en-us'];
			let finalLocales = Intl.DateTimeFormat.supportedLocalesOf(baseLocales, { localeMatcher: 'lookup' });
			let options = {
				year: 'numeric', month: 'numeric', day: 'numeric',
				timeZone: TIMEZONE
			}
			if(hasTime && exportTime){
				options.hour = 'numeric';
				options.minute = 'numeric';
				options.second = 'numeric';
				options.hour12 = false;
			} else if(!hasTime) {
				options.timeZone = 'UTC';
			}
			field = Intl.DateTimeFormat(finalLocales[0], options).format(new Date(field));
		}
		return field;
	}
}