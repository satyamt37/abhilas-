import { LightningElement, api, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { loadScript, loadStyle } from 'lightning/platformResourceLoader';

/* apex methods */
import getValidMimeTypes from "@salesforce/apex/GC_CVA_BatchReimbursementController.getValidMimeTypes";
import getColumns from "@salesforce/apex/GC_CVA_BatchReimbursementController.getColumns";
import getSampleValues from "@salesforce/apex/GC_CVA_BatchReimbursementController.getSampleValues";
import processRequests from "@salesforce/apex/GC_CVA_BatchReimbursementController.processRequests";
import isFeatureActive from '@salesforce/apex/GC_CVA_Utilities.isFeatureActive';

/* custom labels */
import GC_CVA_Submit from "@salesforce/label/c.GC_CVA_Submit";
import GC_CVA_Cancel from "@salesforce/label/c.GC_CVA_Cancel";
import GC_CVA_File_Upload from "@salesforce/label/c.GC_CVA_File_Upload";
import GC_CVA_Standard_Batch_Reimbursement from "@salesforce/label/c.GC_CVA_Standard_Batch_Reimbursement";
import GC_CVA_Choose_File from "@salesforce/label/c.GC_CVA_Choose_File";
import GC_CVA_Acceptable_File_Types from "@salesforce/label/c.GC_CVA_Acceptable_File_Types";
import GC_CVA_Batch_Reimbursement_Template from "@salesforce/label/c.GC_CVA_Batch_Reimbursement_Template";
import GC_CVA_Invalid_File_Type from "@salesforce/label/c.GC_CVA_Invalid_File_Type";
import GC_CVA_Invalid_Data_Format from "@salesforce/label/c.GC_CVA_Invalid_Data_Format";
import GC_CVA_Invalid_Data_Message from "@salesforce/label/c.GC_CVA_Invalid_Data_Message";
import GC_CVA_No_Rows_Found from "@salesforce/label/c.GC_CVA_No_Rows_Found";
import GC_CVA_Remove from "@salesforce/label/c.GC_CVA_Remove";
import GC_CVA_No_File_Selected from "@salesforce/label/c.GC_CVA_No_File_Selected";
import GC_CVA_No_File_Message from "@salesforce/label/c.GC_CVA_No_File_Message";
import GC_CVA_Records_Accepted from "@salesforce/label/c.GC_CVA_Records_Accepted";
import GC_CVA_Records_Paid_Pending from "@salesforce/label/c.GC_CVA_Records_Paid_Pending";
import GC_CVA_Batch_Rejections from "@salesforce/label/c.GC_CVA_Batch_Rejections";
import GC_CVA_Batch_Reimbursement_Upload_Failure from "@salesforce/label/c.GC_CVA_Batch_Reimbursement_Upload_Failure";
import GC_CVA_Batch_Reimbursement_Succeeded from "@salesforce/label/c.GC_CVA_Batch_Reimbursement_Succeeded";

/* static resources */
import sheetjs_style from '@salesforce/resourceUrl/sheetjs_style'; // a fork of sheetjs that allows formatting like font colors
import batchReimbursementTemplate from '@salesforce/resourceUrl/GC_CVA_Batch_Reimbursement_Template';
import batchReimbursementTemplateNew from '@salesforce/resourceUrl/GC_CVA_Batch_Reimbursement_Template_New';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';

/* global variables */
var XLSX = {};
const SUCCESS_VARIANT = "success";
const ERROR_VARIANT = "error";

export default class Gc_CVA_BatchReimbursement extends LightningElement {
	@api showBatchReimbursementModal = false; // show/hide the entire modal
	@api dealerId = null; // pass in the dealer id from the parent component

	labels = {
		GC_CVA_Submit,
		GC_CVA_Cancel,
		GC_CVA_File_Upload,
		GC_CVA_Standard_Batch_Reimbursement,
		GC_CVA_Choose_File,
		GC_CVA_Acceptable_File_Types,
		GC_CVA_Batch_Reimbursement_Template,
		GC_CVA_Invalid_File_Type,
		GC_CVA_Invalid_Data_Format,
		GC_CVA_Invalid_Data_Message,
		GC_CVA_No_Rows_Found,
		GC_CVA_Remove,
		GC_CVA_No_File_Selected,
		GC_CVA_No_File_Message,
		GC_CVA_Records_Accepted,
		GC_CVA_Records_Paid_Pending,
		GC_CVA_Batch_Rejections,
		GC_CVA_Batch_Reimbursement_Succeeded
	};

	isRendered = false; // load sheetjs_style the first time we render the page 
	showLoader = false; // show the loader animation while we process the upload
	isValidFile = false; // show the validated file the dealer selected
	showUpload = true; // show the file upload features and submit button
	showErrorDownload = false; // show the error file and text

	@track mimeTypes = []; // valid mimetypes for file uploads - stored in GC_CVA_BatchReimbursement_MimeType__mdt
	@track extensions = []; // valid file extensions - stored in the same records
	@track uploadColumns = []; // valid columns for the uploaded file - stored in GC_CVA_BatchReimbursement__mdt
	@track downloadColumns = []; // valid columns for the download (error) file - stored in GC_CVA_BatchReimbursement__mdt

	@track sampleValues = []; // sample 'Service Interval' values from the template that we should ignore

	downloadUrl = ''; // the url for downloading the template - set by getTemplateDoc
	fileName = ''; // the full name of the file the dealer is uploading

	fileData = {}; // data related to the file the dealer is uploading
	errorFile = []; // data returned by processRequests for any rows that couldn't be processed

	validRows = 0; // the number of rows in the uploaded file that pass initial client-side validation
	invalidRows = 0; // the number of rows in the uploaded file that fail initial client-side validation

	timestamp = new Date().toISOString(); // passed to our wired callouts
    productBuilderActive = false;

	/* getters */

	get extensionList(){
		return this.extensions.join(",");
	}

	get truncatedFileName(){
		if(this.fileName.length > 20){
			return this.fileName.substring(0, 20); // we only want to display the first 20 characters of the dealer's uploaded file name
		}
		return this.fileName;
	}

	get articleClass(){
		let className = "slds-card batch-reimbursement";
		if(this.showLoader){
			className += " with-loader"; // hide all of the article's children when the loader is present
		}
		return className;
	}

	get footerClass(){
		let className = "slds-modal__footer";
		if(this.showLoader){
			className += " with-loader"; // hide the footer's action buttons when the loader is present 
		}
		return className;
	}

	get accepted(){
		if(!this.fileData.sheet){
			this.fileData.sheet = [];
		}
		if(!this.errorFile){
			this.errorFile = [];
		}
		return this.fileData.sheet.length - this.errorFile.length; // the number of records passed to processRequests that succeeded
	}

	get total(){
		if(!this.fileData.sheet){
			this.fileData.sheet = [];
		}
		return this.fileData.sheet.length; // the total number of records passed to processRequests
	}
	
	get canSubmit(){
		return this.isValidFile && this.fileData && this.fileData.sheet && this.fileData.sheet.length 
			&& this.validRows && !this.invalidRows;
	}

	get errorFileName(){
		let today = new Date();
		let dateString = (today.getMonth()+1).toString().padStart(2, '0') + '.' + 
						today.getDate().toString().padStart(2, '0') + '.' + today.getFullYear().toString().substr(-2);
		return GC_CVA_Batch_Rejections + ' ' + dateString + '.xlsx';
	}

	/* lifecycle hooks */

	connectedCallback(){
		loadStyle(this, GC_CVA_CSS + '/gcCvaBatchReimbursement.css');
        isFeatureActive({
			featureName: 'ProductBuilderActive'
		})
        .then (result =>{
			if(result){
                this.productBuilderActive = true;
			}
		})
		.catch (error =>{
			this.productBuilderActive = false;
		})
        .finally(()=>{
            this.getTemplateDoc();
        })
	}

	renderedCallback() {
		if (this.isRendered) {
			return;
		} else if(window.XLSX!==undefined){
			XLSX = window.XLSX; // sheet.js is already loaded
			this.isRendered = true;
			return;
		}
		loadScript(this, sheetjs_style).then(()=>{
			XLSX = window.XLSX;
		}).catch((e)=>{
			// console.log("ERROR LOADING SCRIPT ==>" + e);
		});
		this.isRendered = true;
	}

	/* wire calls */

	@wire(getColumns, {timestamp : "$timestamp"})
	setColumns({ error, data }) {
		if(data && data.length){
			const instance = this;
			data.forEach((column)=>{
				if(column.For_Upload__c){
					instance.uploadColumns.push(column); // set our upload column data
				} 
				if(column.For_Download__c){
					instance.downloadColumns.push(column); // set our download column data
				}
			})
		}
	}

	@wire(getValidMimeTypes, {timestamp : "$timestamp"})
	setMimeTypes({ error, data }) {
		if(data) {
			const instance = this;
			data.forEach((rec)=>{
				instance.mimeTypes.push(rec.MIME_Type__c.toLowerCase()); // set our acceptable mimetypes
				instance.extensions.push("." + rec.File_Extension__c.toLowerCase()); // set our acceptable extensions
			});
		}
	}
	
	@wire(getSampleValues, {timestamp : "$timestamp"})
	setSampleValues({error, data}){
		if(data && data.length){
			this.sampleValues = data;
		}
	};

	/* set the download template link */
	getTemplateDoc(){
        let resourceURL = batchReimbursementTemplate;
        if(this.productBuilderActive){
            resourceURL = batchReimbursementTemplateNew;
        }
		this.downloadUrl = encodeURI(window.location.origin + resourceURL); // set the link to download our Excel template
	}

	/* generate and download our error file */
	async download(){
		try{
			var headers = [];
			this.downloadColumns.forEach((column)=>{
				headers.push({
					v: column.MasterLabel,
					t: 's',
					s: {font: {bold: true}}
				});
			});
			const instance = this;
			// create AOA and assign to 'aoa' property
			var aoa = [headers].concat(this.errorFile.map(record =>{
				let r = [];
				instance.downloadColumns.forEach((column, indx)=>{
					if(indx==instance.downloadColumns.length-1){ // make the last column red
						r.push({
							v: record[column.DeveloperName],
							t: 's',
							s: {font: {color: {rgb: "FF0000"}}} // FF0000 = red
						});
					} else {
						r.push(record[column.DeveloperName]);
					}
				})
				return r;
			}));
			var wb = XLSX.utils.book_new();
			var ws = XLSX.utils.aoa_to_sheet(aoa);
			XLSX.utils.book_append_sheet(wb, ws, "Data");
			// export
			XLSX.writeFile(wb, this.errorFileName);
		} catch(error){
			// console.log(error);
		}
		
	}

	/* upload functions */

	clearUpload(){
		//UI Reset
		this.showUpload = true;
		this.showErrorDownload = false;
		this.showLoader = false;
		this.isValidFile = false;
		//File Parsing Reset
		this.fileName = '';
		this.fileData = {};
		this.validRows = 0;
		this.invalidRows = 0;
		//Error File Reset
		this.errorFile = [];
		//File Reset
		const fileField = this.template.querySelector('input[type=file]');
		if(fileField){
			fileField.value = "";
		}
	}

	/* upload handling and validation */

	handleFileChange(event){
		var file = event.target.files[0];
		this.isValidFile = false;
		this.fileData = {
			name : file.name,
			type : file.type,
			size : file.size,
			base64 : null,
			sheet : []
		};
		this.fileName = file.name;
		if(!this.mimeTypes.includes(this.fileData.type.toLowerCase())){ // validate our mimetype
			this.handleInvalidFileType();
			return;
		}
		var reader = new FileReader();
		var readerBase64 = new FileReader();
		var instance = this;
		reader.onload = function(e) {
			var data = e.target.result;
			try {
				var workbook = XLSX.read(data, {
					type: 'binary',
					cellDates: true
				});
				if(workbook && workbook.SheetNames && workbook.SheetNames.length){
					var sheetName = workbook.SheetNames[0];
					var XL_row_object = XLSX.utils.sheet_to_json(workbook.Sheets[sheetName]);
					var XL_rows_html = XLSX.utils.sheet_to_html(workbook.Sheets[sheetName]);
					instance.validRows = 0;
					instance.invalidRows = 0;
					if(XL_row_object && Array.isArray(XL_row_object) && XL_row_object.length){
						let sheet = [];
						let isValidFile = true;
						for(let i = 0; i < XL_row_object.length; i++){
							let rowData = XL_row_object[i];
							let row = {};
							let rowIsValid = true;
							if(instance.sampleValues && instance.sampleValues.length){
								if(rowData.hasOwnProperty('Service Interval') && instance.sampleValues.includes(rowData['Service Interval'])){
									continue;
								}
							}
							for(let j = 0; j < instance.uploadColumns.length; j++){
								let column = instance.uploadColumns[j];
								if(rowData.hasOwnProperty(column.MasterLabel)){
									let value = rowData[column.MasterLabel];
									let cleanValue = instance.cleanValue(column, value); // clean up date values
									let valid = instance.validateColumn(column, cleanValue); // validate our data based on the custom metadata
									if(valid){
										row[column.DeveloperName] = cleanValue;
									} else {
										rowIsValid = false; // the data passed for this column is invalid
										break;
									}
								} else if(!column.Required__c || column.Field_Type__c === 'Integer'){
										row[column.DeveloperName] = null; // allow server-side validation for missing Integer fields
								} else {
									isValidFile = false; // row is missing a required column from the spreadsheet
									break;
								}
							}
							if(isValidFile){
								if(rowIsValid){
									sheet.push(row); // push our valid row
									instance.validRows+=1; // increment our validRows value
								} else {
									instance.invalidRows+=1; // increment our invalidRows value
								}
							} else {
								break;
							}
						}
						if(isValidFile && instance.invalidRows===0){ // only process our file if all rows pass initial validation
							if(sheet.length){
								instance.fileData.sheet = sheet;
								instance.isValidFile = true;
								instance.isLoading = false;
							} else {
								instance.handleNoRowsFound(); // they tried uploading the template or an empty sheet
							}
						} else { // otherwise throw an error (toast message)
							instance.handleInvalidData();
						}
					} else if(XL_row_object && !Array.isArray(XL_row_object)) { 
						instance.handleInvalidData(); // the passed in data is coming through empty
					} else { 
						instance.handleInvalidData(); // the passed in data isn't readable
					}
				} else {
					instance.handleInvalidFileType(); // the passed in data isn't a spreadsheet
				}
			} catch(e){
				// console.log(e);
				instance.handleInvalidFileType(); // the file caused an error
			}
		};
		readerBase64.onload = function(e){
			try{
				instance.fileData.base64 = e.target.result.split(',')[1];
			} catch(e){
				instance.handleInvalidFileType(); // the data isn't readable
			}
		}
		reader.readAsArrayBuffer(file);
		readerBase64.readAsDataURL(file);
	}

	cleanValue(column, value){
		if((typeof value === "function" || typeof value === "object" || typeof value === "undefined") && column.Field_Type__c != 'Date'){
			value = null; // don't allow functions, objects, or undefined values
		}
		
		if(column.Field_Type__c == 'Date'){ // we're not using dates, but I left this in just in case we ever need to
			try{
				value = JSON.stringify(value).replace(/\"/g, "");
			} catch(error){
				value = null;
			}
		}
		if(column.Field_Type__c == 'Integer' && value !== null && value !== undefined){
			if(typeof value === 'string'){
				value = value.replace(/[$,\s]/g, '').trim(); // strip currency symbols, commas, and whitespace
				if(value === ''){
					value = null; // blank after stripping
				} else {
					let numValue = Number(value);
					if(isNaN(numValue)){
						value = null; // alphanumeric or invalid — set to null for server-side rejection
					} else {
						value = numValue;
					}
				}
			}
		}
		return value;
	}

	validateColumn(column, value){
		let isValid = true;
		if((value === '' || value === null) && column.Required__c == true && column.Field_Type__c !== 'Integer'){ // check for required fields that are empty (Integer fields validated server-side)
			isValid = false;
		} else if(column.Field_Type__c === "Text"){ // handle text fields
			if(value===null){
				value = "";
			}
			if(column.Maximum__c && value.length > parseInt(column.Maximum__c)){ // check against maximum length
				isValid = false;
			}
			if(column.Minimum__c && value.length < parseInt(column.Minimum__c)){ // check against minimum length
				isValid = false;
			}
		} else if(column.Field_Type__c === "Integer"){ // handle numeric fields (integers and decimals)
			if(value === null || value === ''){
				// allow null/empty to pass through for server-side row-level rejection
				isValid = true;
			} else {
				let numValue = Number(value);
				isValid = !isNaN(numValue) && isFinite(numValue); // make sure we have a valid number
				if(isValid){
					try{
						if(column.Maximum__c != undefined && numValue > parseFloat(column.Maximum__c)){ // check against maximum value
							isValid = false;
						}
						if(column.Minimum__c != undefined && numValue < parseFloat(column.Minimum__c)){ // check against minimum value
							isValid = false;
						} 
					}catch(e){
						// silence is golden
					}
				}
			}
		}
		
		if(isValid && column.Pattern__c){ // check against regex patterns in the metadata
			const exp = new RegExp(column.Pattern__c);
			isValid = exp.test(value);
		}
		return isValid;
	}

	/* modal footer button functions */

	// close the modal

	handleCancel(event){
		this.clearUpload();
		this.showBatchReimbursementModal = false;
		const closeEvent = new CustomEvent("close", {
			detail : {}
		});
		this.dispatchEvent(closeEvent);
	}

	// submit the data to Salesforce

	handleSubmit(event){
		if(this.canSubmit){
			this.showLoader = true;
			this.errorFile = [];
			processRequests({jsonString : JSON.stringify(this.fileData.sheet), dealerId : this.dealerId})
			.then((data)=>{
				if(data && data.length){
					this.errorFile = data;
					this.showUpload = false;
					this.showErrorDownload = true;
				} else {
					// no failures YAY!!!
					this.handleSuccessfulSubmission();
				}
			})
			.catch((error)=>{
				let msg = GC_CVA_Batch_Reimbursement_Upload_Failure;
				if(error.body.message.indexOf('valid dealer') > -1){
					msg = error.body.message;
				}
				this.showToastMessage(msg, null, ERROR_VARIANT);
				this.clearUpload();
			})
			.finally(()=>{
				this.showLoader = false;
			})
		} else {
			this.showToastMessage(GC_CVA_No_File_Selected, GC_CVA_No_File_Message, ERROR_VARIANT);
		}
	}

	/* toast events */

	showToastMessage(title, message, variant){
		const toastMsg = new ShowToastEvent({
			title: title,
			message: message,
			variant: variant,
			mode: 'dismissible'
		});
		this.dispatchEvent(toastMsg);
	}

	handleInvalidFileType(){
		this.showToastMessage(GC_CVA_Invalid_File_Type, GC_CVA_Acceptable_File_Types, ERROR_VARIANT);
		this.clearUpload();
	}

	handleInvalidData(){
		this.showToastMessage(GC_CVA_Invalid_Data_Format, GC_CVA_Invalid_Data_Message, ERROR_VARIANT);
		this.clearUpload();
	}

	handleNoRowsFound(){
		this.showToastMessage(GC_CVA_No_Rows_Found, null, ERROR_VARIANT);
		this.clearUpload();
	}

	handleSuccessfulSubmission(){
		this.showToastMessage(GC_CVA_Batch_Reimbursement_Succeeded, null, SUCCESS_VARIANT);
		this.handleCancel(); // close the modal
	}
}