//CPC System Import
  import { LightningElement, wire, api, track } from 'lwc';
  import { loadScript } from 'lightning/platformResourceLoader';
  import { loadStyle } from "lightning/platformResourceLoader";
  import { refreshApex } from '@salesforce/apex';
  import getOrdersExport from '@salesforce/apex/GC_CPC_NewOrderTableController.getOrdersExport';
  import isUserFromIntCountry from '@salesforce/apex/GC_CPC_NewOrderTableController.isUserFromIntCountry'
  import sheetjs from '@salesforce/resourceUrl/sheetjs';
  import contractLinkCss from "@salesforce/resourceUrl/GC_CPC_CSS";
  //Import column names
  import gc_CPC_OrderField_amountIssued from '@salesforce/label/c.gc_CPC_OrderField_amountIssued';
  import gc_CPC_OrderField_amountPerSNModel from '@salesforce/label/c.gc_CPC_OrderField_amountPerSNModel';
  import gc_CPC_OrderField_branch from '@salesforce/label/c.gc_CPC_OrderField_branch';
  import gc_CPC_OrderField_city from '@salesforce/label/c.gc_CPC_OrderField_city';
  import gc_CPC_OrderField_companyName from '@salesforce/label/c.gc_CPC_OrderField_companyName';
  import gc_CPC_OrderField_firstName from '@salesforce/label/c.gc_CPC_OrderField_firstName';
  import gc_CPC_OrderField_lastName from '@salesforce/label/c.gc_CPC_OrderField_lastName';
  import gc_CPC_OrderField_email from '@salesforce/label/c.gc_CPC_OrderField_email';
  import gc_CPC_OrderField_effectiveStartDate from '@salesforce/label/c.gc_CPC_OrderField_effectiveStartDate';
  import gc_CPC_OrderField_ExpirationDate from '@salesforce/label/c.gc_CPC_OrderField_ExpirationDate';
  import gc_CPC_OrderField_language from '@salesforce/label/c.gc_CPC_OrderField_language';
  import gc_CPC_OrderField_country from '@salesforce/label/c.gc_CPC_OrderField_country';
  import gc_CPC_OrderField_dealerName from '@salesforce/label/c.gc_CPC_OrderField_dealerName';
  import gc_CPC_OrderField_dealerCode from '@salesforce/label/c.gc_CPC_OrderField_dealerCode';
  import gc_CPC_OrderField_dealerSalesRep from '@salesforce/label/c.gc_CPC_OrderField_dealerSalesRep';
  import gc_CPC_Product_Group from '@salesforce/label/c.gc_CPC_Product_Group';
  import gc_CPC_Reference_Label_Field from '@salesforce/label/c.gc_CPC_Reference_Label_Field';
  import gc_CPC_OrderField_model from '@salesforce/label/c.gc_CPC_OrderField_model';
  import gc_CPC_OrderField_serialNumber from '@salesforce/label/c.gc_CPC_OrderField_serialNumber';
  import gc_CPC_OrderField_streetAddress from '@salesforce/label/c.gc_CPC_OrderField_streetAddress';
  import gc_CPC_OrderField_stateProvince from '@salesforce/label/c.gc_CPC_OrderField_stateProvince';
  import gc_CPC_OrderField_zipPostalCode from '@salesforce/label/c.gc_CPC_OrderField_zipPostalCode';
  import gc_CPC_OrderField_id from '@salesforce/label/c.gc_CPC_OrderField_id';
  import gc_CPC_OrderField_programName from '@salesforce/label/c.gc_CPC_OrderField_programName';
  import gc_CPC_OrderFieldCreate_Currency from '@salesforce/label/c.gc_CPC_OrderFieldCreate_Currency';
  import gc_CPC_OrderFieldCreate_phoneNumber2 from '@salesforce/label/c.gc_CPC_OrderFieldCreate_phoneNumber2';
  import gc_CPC_OrderFieldCreate_phoneNumber from '@salesforce/label/c.gc_CPC_OrderFieldCreate_phoneNumber';
  // VAN Fields
    import Split_Party_1_Issued_Amts from '@salesforce/label/c.gc_CPC_Split_Party_1_Issued_Amts';
     import Split_Party_2_Issued_Amts from '@salesforce/label/c.gc_CPC_Split_Party_2_Issued_Amts';
   
    import Dealer_Eligible_Invoice_Date from '@salesforce/label/c.gc_CPC_Dealer_Eligible_Invoice_Date';
    import Dealer_Eligible_Invoice_Number from '@salesforce/label/c.gc_CPC_Dealer_Eligible_Invoice_Number';
    import Customer_Number from '@salesforce/label/c.gc_CPC_Customer_Number';
    import Business_Entity from '@salesforce/label/c.gc_CPC_OrderFieldBusinessEntity';
    import Account_Rep from '@salesforce/label/c.gc_CPC_Account_Rep';
    import Cell_phone from '@salesforce/label/c.gc_CPC_Cell_phone';
    import Primary_Language from '@salesforce/label/c.GC_CPC_Primary_Language';
    import gc_CPC_OrderFieldCreate_email from '@salesforce/label/c.gc_CPC_OrderFieldCreate_email';
    import gc_CPC_OrderFieldCreate_streetAddress from '@salesforce/label/c.gc_CPC_OrderFieldCreate_streetAddress';

  //Import label for button
  import gc_CPC_ExportToSpreadsheet from '@salesforce/label/c.gc_CPC_ExportToSpreadsheet';
  
  export default class Gc_CPC_NewOrderDownload extends LightningElement {

    @track loadIntPage = false;

    label = {
      gc_CPC_ExportToSpreadsheet
    };
      @track isRefreshing = false;
      @api programsData = [];
      @api newActionsParentId;
      aoa; // will hold data for export
      programName; // will hold the selected program name
      fileName; // will hold the full file name format
      wiredData; // used to refresh the apex class
      @wire(getOrdersExport, {program: '$newActionsParentId'})
      listInfo(wireResult) {
        const { error, data } = wireResult;
        this.wiredData = wireResult;
        if (data) {
          for (let i = 0; i < this.programsData.length; i++) {
            if (this.newActionsParentId == this.programsData[i].Id) {
              this.programName = this.programsData[i].Name;
            }          
          }
          this.fileName = this.programName + "_" + (new Date().getMonth() + 1) + "_" + new Date().getDate() + "_" + new Date().getFullYear() + ".xlsx";
          //gc_CPC_OrderField_id

          if(!this.loadIntPage){
            var headers = [gc_CPC_OrderField_companyName, gc_CPC_OrderField_firstName, gc_CPC_OrderField_lastName, gc_CPC_OrderField_email, 
              gc_CPC_OrderField_amountIssued, Split_Party_1_Issued_Amts,Split_Party_2_Issued_Amts, 
              gc_CPC_OrderField_ExpirationDate, 
              gc_CPC_OrderField_dealerName, gc_CPC_OrderField_dealerCode, gc_CPC_Reference_Label_Field,Account_Rep,
              // gc_CPC_OrderField_branch, 
              // gc_CPC_OrderField_dealerSalesRep, 
              gc_CPC_OrderField_model, gc_CPC_OrderField_serialNumber, gc_CPC_Product_Group, Cell_phone,gc_CPC_OrderFieldCreate_phoneNumber2,
              gc_CPC_OrderField_streetAddress, gc_CPC_OrderField_city, gc_CPC_OrderField_stateProvince, gc_CPC_OrderField_zipPostalCode, 
              gc_CPC_OrderField_country, gc_CPC_OrderFieldCreate_Currency, gc_CPC_OrderField_language 
              ,Dealer_Eligible_Invoice_Date, Dealer_Eligible_Invoice_Number, Customer_Number];
              // create AOA and assign to 'aoa' property
              this.aoa = [headers].concat(data.map(record => [
              // record.Id,
              record.Company_Name,
              record.First_Name,
              record.Last_Name,
              record.Email,
              record.Amount_Issued,
              record.sp1IssuedAmt,
              record.sp2IssuedAmt,
              record.Expiration_Date,
              record.Dealer,
              record.Dealer_Code,
              record.Reference,
              record.Dealer_Sales_Rep,

              // record.Branch,
              // record.Dealer_Sales_Rep,
              record.Model,
              record.Serial_Number,
              record.Product_Group,
              record.Phone_Number,
              record.PhoneNumber2,
              record.Street_Address,
              record.City,
              record.State_Province,
              record.Zip_Postal_Code,
              record.Country,
              record.CurrencyIsoCode,
              record.Primary_Language,
              record.dealerInvoiceDate,
              record.dealerInvoiceNumber,
              record.ccid
              // record.cellPhone
              ]));
          }
          else{
            var headers = ['*'+gc_CPC_OrderField_companyName, '*'+gc_CPC_OrderField_firstName, '*'+gc_CPC_OrderField_lastName, '*'+gc_CPC_OrderFieldCreate_email, 
              '*'+gc_CPC_OrderField_amountIssued, Split_Party_1_Issued_Amts,Split_Party_2_Issued_Amts, 
              '*'+gc_CPC_OrderField_ExpirationDate, 
              gc_CPC_OrderField_dealerName, gc_CPC_OrderField_dealerCode, gc_CPC_Reference_Label_Field,Account_Rep,
              // gc_CPC_OrderField_branch, 
              // gc_CPC_OrderField_dealerSalesRep, 
              gc_CPC_OrderField_model, gc_CPC_OrderField_serialNumber, gc_CPC_Product_Group, Cell_phone,gc_CPC_OrderFieldCreate_phoneNumber2,
              gc_CPC_OrderFieldCreate_streetAddress, gc_CPC_OrderField_city, '*'+gc_CPC_OrderField_stateProvince, gc_CPC_OrderField_zipPostalCode, 
              gc_CPC_OrderField_country, 
              // gc_CPC_OrderFieldCreate_Currency, gc_CPC_OrderField_language,
              '*'+Primary_Language
              ,Dealer_Eligible_Invoice_Date, Dealer_Eligible_Invoice_Number, Customer_Number, Business_Entity];
            // create AOA and assign to 'aoa' property
            this.aoa = [headers].concat(data.map(record => [
            // record.Id,
            record.Company_Name,
            record.First_Name,
            record.Last_Name,
            record.Email,
            record.Amount_Issued,
            record.sp1IssuedAmt,
            record.sp2IssuedAmt,
            record.Expiration_Date,
            record.Dealer,
            record.Dealer_Code,
            record.Reference,
            record.Dealer_Sales_Rep,

            // record.Branch,
            // record.Dealer_Sales_Rep,
            record.Model,
            record.Serial_Number,
            record.Product_Group,
            record.Phone_Number,
            record.PhoneNumber2,
            record.Street_Address,
            record.City,
            record.State_Province,
            record.Zip_Postal_Code,
            record.Country,
            // record.CurrencyIsoCode,
            // record.Primary_Language,
            record.Primary_Language,
            record.dealerInvoiceDate,
            record.dealerInvoiceNumber,
            record.ccid,
            record.businessEntity
            // record.cellPhone
            ]));
          }
         
        }
      };

      @api async download() {
        await this.handleExportSpreadsheet();
        await loadScript(this, sheetjs); // load the library
        // create workbook
        var wb = XLSX.utils.book_new();
        var ws = XLSX.utils.aoa_to_sheet(this.aoa);
        XLSX.utils.book_append_sheet(wb, ws, "Data");
        // export
        XLSX.writeFile(wb, this.fileName);
      };

      connectedCallback(){
        isUserFromIntCountry().then((res)=>{
            this.loadIntPage = res;
        }).catch(()=>{

        })
        loadStyle(this, contractLinkCss);
      }
      
      handleExportSpreadsheet() {
        this.isRefreshing = true;
        return refreshApex(this.wiredData);
      }
  }