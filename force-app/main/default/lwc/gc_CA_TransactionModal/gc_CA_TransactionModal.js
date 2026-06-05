import { LightningElement, api, track} from 'lwc';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

import invoice_type_label from '@salesforce/label/c.GC_CA_InvoiceTypeTransModel';
import po_label from "@salesforce/label/c.GC_CA_POTransModel";
import delear_name_label from "@salesforce/label/c.GC_CA_DealerNameTransModel";
import transaction_details_label from "@salesforce/label/c.GC_CA_TransactionDetailsTransModel";

/*
import misc_amount from "@salesforce/label/c.GC_MiscellaneousAmount";
import parts_amount from "@salesforce/label/c.GC_PartsAmount";
import line_total from "@salesforce/label/c.GC_CA_LineTotalTransModel";
*/
import amount from "@salesforce/label/c.GC_CA_AmountLabel";
import invoice_date from "@salesforce/label/c.GC_InvoiceDate";
import invoice_number from "@salesforce/label/c.GP_Invoice_Number";
import dealer_customer_number from "@salesforce/label/c.GC_DealerCustomerNumber";


import parts_details from "@salesforce/label/c.GC_PartsDetails";
import close from "@salesforce/label/c.GC_CA_CloseLabel"; 
import qty from "@salesforce/label/c.GC_QTY";
import part_number from "@salesforce/label/c.GC_CA_Part_Number";
import description from "@salesforce/label/c.GP_Description";
import unit_price from "@salesforce/label/c.GC_UnitPrice";
import seg from "@salesforce/label/c.GC_SEG";
import labour from "@salesforce/label/c.GC_CA_LaborTransModel";
import parts from "@salesforce/label/c.GC_CA_Parts";
import seg_total from "@salesforce/label/c.GC_SegTotal";
import misc from "@salesforce/label/c.GC_CA_MiscTransModel"; 

import make from "@salesforce/label/c.GC_Make";
import model from "@salesforce/label/c.GP_Model";
import serial_number from "@salesforce/label/c.GP_Serial_Number";
import po_number from "@salesforce/label/c.GC_CA_POTransModel"; 
import segment_details from "@salesforce/label/c.GC_SegmentDetails"; 
import no_records_found from "@salesforce/label/c.GC_CA_No_Data_Available"; 

import from_label from "@salesforce/label/c.GC_CA_FromTransModel"; 
import thru_label from "@salesforce/label/c.GC_CA_ThruTransModel"; 

import CATCARD from "@salesforce/resourceUrl/GC_CA_CatCardPromotionalImage";
import export_to_spreadsheet from "@salesforce/label/c.GC_CA_ExportToSpreadsheet";

const modelPopUpPartsColumn = [
   
  {
    label: qty,
    fieldName: "quantity",
    type: "text",
    wrapText: true,
    sortable: false,
    cellAttributes: {
      alignment: "left"
    }
  },
  
  {
    label: part_number,    
    fieldName: "partNumber",
    type: "text",
    wrapText: true,
    sortable: false,
    cellAttributes: {
      alignment: "left"
    }
  }, 
  {
    label: description,    
    fieldName: "description",
    type: "text",
    wrapText: true,
    sortable: false,
    cellAttributes: {
      alignment: "left"
    }
  }, 
  {
    label: unit_price,
    fieldName: "unitSale",
    type: "currency",
    sortable: false,
    wrapText: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "CurrencyIsoCode"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "left"
    }
  }
];
const modelPopUpSegmentsColumn = [
   
  {
    label: seg,
    fieldName: "segmentNumber",
    type: "text",
    wrapText: true,
    sortable: false,
    cellAttributes: {
      alignment: "left"
    }
  },
  
  {
    label: description,    
    fieldName: "segmentDescription",
    type: "text",
    wrapText: true,
    sortable: false,
    cellAttributes: {
      alignment: "left",
      wrapText: true
    }
  }, 
  {
    label: labour,
    fieldName: "laborTotal",
    type: "currency",
    sortable: false,
    wrapText: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "CurrencyIsoCode"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: parts,
    fieldName: "partsTotal",
    type: "currency",
    sortable: false,
    wrapText: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "CurrencyIsoCode"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: misc,
    fieldName: "miscellaneousTotal",
    type: "currency",
    sortable: false,
    wrapText: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "CurrencyIsoCode"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: seg_total,
    fieldName: "segmentTotal",
    type: "currency",
    sortable: false,
    wrapText: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "CurrencyIsoCode"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "left"
    }
  }
];
const modelPopUpServiceColumn = [
   
  {
    label: qty,
    fieldName: "quantity",
    type: "text",
    wrapText: true,
    sortable: false,
    cellAttributes: {
      alignment: "left"
    }
  },
  
  {
    label: part_number,    
    fieldName: "partNumber",
    type: "text",
    wrapText: true,
    sortable: false,
    cellAttributes: {
      alignment: "left"
    }
  }, 
  {
    label: description,    
    fieldName: "description",
    type: "text",
    wrapText: true,
    sortable: false,
    cellAttributes: {
      alignment: "left"
    }
  }, 
  {
    label: amount,
    fieldName: "unitSale",
    type: "currency",
    sortable: false,
    wrapText: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "CurrencyIsoCode"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "left"
    }
  }
];
const modelPopUpSegmentsColumnForRentals = [
   
  {
    label: seg,
    fieldName: "segmentNumber",
    type: "text",
    wrapText: true,
    sortable: false,
    cellAttributes: {
      alignment: "left"
    }
  },
  
  {
    label: description,    
    fieldName: "segmentDescription",
    type: "text",
    wrapText: true,
    sortable: false,
    cellAttributes: {
      alignment: "left",
      wrapText: true
    }
  }, 
  {
    label: from_label,
    fieldName: "invoiceDate",
    type: "date",
    sortable: true,
    wrapText: true,
    typeAttributes: {
      timeZone: "GMT"
    },
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: thru_label,
    fieldName: "invoiceDate",
    type: "date",
    sortable: true,
    wrapText: true,
    typeAttributes: {
      timeZone: "GMT"
    },
    cellAttributes: {
      alignment: "left"
    }
  },
  
];  

export default class Gc_CA_TransactionModelPopUp extends LightningElement {


@api modalLoadSpinners=false ;
     isRentalModelOpen=false; 
@api modelTransTableData=[];
@api modelTransTableWholeData=[];
@api modalRentalData=[];
@api rowDetails;
searchPlaceholderLabel="";
loadSpinners=true;
isSearch=false;
isBlankDataFound=true;
setFlag=false;
pageSizeVisible=false;
peginationVisible=false;
type;

partsColumn ;
segmentColumn = modelPopUpSegmentsColumn;
rentalsSegmentColumn = modelPopUpSegmentsColumnForRentals;
@track dataTablePerPageLen = 3000;
@track partsDetailsData=[];
nodatafoundicon=CATCARD + "/norecordsfound.png";
 transRecordLen;
@track hrefdata; 
@track exportFileName = 'Test';
@track isInvoice;
modelLabels={
    invoice_type_label,
    po_label,
    delear_name_label,
    transaction_details_label,
    amount,
    invoice_date,
    invoice_number,
    dealer_customer_number,
    parts_details,
    close,
    qty,
    part_number,
    description,
    unit_price,
    seg,
    labour,
    parts,
    seg_total,
    misc,
    make,
    model,
    serial_number,
    po_number,
    segment_details,
    no_records_found,
    from_label,
    thru_label,
    export_to_spreadsheet
};

constantOfTransType={
    RENTALS:"Rental",
    SALES:"Sales",
    SERVICE:"Service",
    PARTS:"Parts",
    REBUILD:"Rebuild"
};

    connectedCallback(){
        
        this.type=this.rowDetails.creditTransTypeDesc;
          
        this.transRecordLen=this.modelTransTableData.length;

        this.exportFileName = "TXN DETAILS"+" "+this.rowDetails.Invoice+".csv";
        
      if(this.constantOfTransType.PARTS == this.rowDetails.creditTransTypeDesc){
        this.partsColumn = modelPopUpPartsColumn;
      }
      else if(this.constantOfTransType.SERVICE == this.rowDetails.creditTransTypeDesc){
        this.partsColumn = modelPopUpServiceColumn;
      }
       
    }
    closeModal(){
        //this.isRentalModelOpen=false;
        const selectedEvent = new CustomEvent("closemodelpopup", {
            
          });
            this.dispatchEvent(selectedEvent);

    } 

    get getIsItPartsOrSales()
    {
     return  (this.constantOfTransType.PARTS == this.rowDetails.creditTransTypeDesc || this.constantOfTransType.SALES == this.rowDetails.creditTransTypeDesc );
    }

    get getIsItServiceOrRebuild()
    {
     return  (this.constantOfTransType.SERVICE == this.rowDetails.creditTransTypeDesc || this.constantOfTransType.REBUILD == this.rowDetails.creditTransTypeDesc);
    }

    get getIsItRentals()
    {
     return  (this.constantOfTransType.RENTALS == this.rowDetails.creditTransTypeDesc);
    }

    get getIsPopUpDataPresent(){
      return (this.modelTransTableData!=undefined && this.modelTransTableData!=null && this.modelTransTableData!="")? true:false; 
    }


    exportToExcel(event){
      let dealerCustomerNumber = this.modelTransTableWholeData.dealerCustomerNumber;
      let poNumber = this.modelTransTableWholeData.poNumber;
      let columnHeader=[];
      let jsonKeys=[];
      let columnHeaderP=[];
      let jsonKeysP=[];
      let columnHeaderTD=[];
      let jsonKeysTD=[];
      let columnHeaderTransType=[];
      let jsonKeysTransType=[];
      let poNum = po_label;
      let PO = poNum.replace("#", ".");

      let currencyType = this.rowDetails.currencyCode;
      let transType = this.rowDetails.creditTransTypeDesc;
      
      
      columnHeaderTD = [delear_name_label, invoice_number, invoice_date, invoice_type_label, amount];  // This array holds the Column headers for transaction details to be displayd
      jsonKeysTD = [this.rowDetails.payments,this.rowDetails.Invoice,this.rowDetails.transactionDate,this.rowDetails.creditTransTypeDesc,currencyType+" "+this.rowDetails.amount,]; // This array holds the keys for transaction details in the json data
      
      columnHeader = [seg, description, labour, parts, misc, seg_total];  // This array holds the Column headers for segment to be displayd
      jsonKeys = ["segmentNumber","segmentDescription","laborTotal","partsTotal","miscellaneousTotal","segmentTotal",]; // This array holds the keys for segment in the json data 
      
      if(transType == 'Service'){
        columnHeaderTransType = [make, model, serial_number, PO];  // This array holds the Column headers for transaction details Service to be displayd
        jsonKeysTransType = ["","","",poNumber,]; // This array holds the keys for transaction details Service in the json data

        columnHeaderP = [qty, part_number,description, amount];  // This array holds the Column headers for part detail to be displayd
        jsonKeysP = ["quantity","partNumber","description","unitSale",]; // This array holds the keys for part detail in the json data
      }else if(transType == 'Parts'){
        columnHeaderTransType = [dealer_customer_number, PO];  // This array holds the Column headers for transaction details Parts to be displayd
        jsonKeysTransType = [dealerCustomerNumber,poNumber,]; // This array holds the keys for transaction details Parts in the json data  

        columnHeaderP = [qty, part_number,description, unit_price];  // This array holds the Column headers for part detail to be displayd
        jsonKeysP = ["quantity","partNumber","description","unitSale",]; // This array holds the keys for part detail in the json data
      }else{
        columnHeaderP = [qty, part_number,description, amount];  // This array holds the Column headers for part detail to be displayd
        jsonKeysP = ["quantity","partNumber","description","unitSale",]; // This array holds the keys for part detail in the json data
      }
      
     /* level3 segment section start*/
      var jsonRecordsData = this.modelTransTableData;
      let csvIterativeData;  
      let csvSeperator  
      let newLineCharacter;

      csvSeperator = ",";  
      newLineCharacter = "\n";  
      csvIterativeData = "";
      csvIterativeData += newLineCharacter;

      csvIterativeData += transaction_details_label;
      csvIterativeData += newLineCharacter;
      csvIterativeData += newLineCharacter;
      
      /* Transaction Detail section start*/
      csvIterativeData += columnHeaderTD.join(csvSeperator);
      csvIterativeData += newLineCharacter;
      csvIterativeData += jsonKeysTD.join(csvSeperator); 
      csvIterativeData += newLineCharacter;
      csvIterativeData += newLineCharacter;
      
      csvIterativeData += columnHeaderTransType.join(csvSeperator);
      csvIterativeData += newLineCharacter;
      csvIterativeData += jsonKeysTransType.join(csvSeperator);
      csvIterativeData += newLineCharacter;
      csvIterativeData += newLineCharacter;

      /* Transaction Detail section end*/

      /* Segment loop start */
      for (let i = 0; i < jsonRecordsData.length; i++) {  
        csvIterativeData += columnHeader.join(csvSeperator);
        csvIterativeData += newLineCharacter;
        let counter = 0;  
        for (let iteratorObj in jsonKeys) {  
          let dataKey = jsonKeys[iteratorObj];  
          if (counter > 0) {  csvIterativeData += csvSeperator;  }  
          if (  jsonRecordsData[i][dataKey] !== null &&  
            jsonRecordsData[i][dataKey] !== undefined  
          ) {
            
              if(dataKey==="amount"){
                let amt=this.currencyFormat(parseFloat(jsonRecordsData[i][dataKey]));
                if(isNaN(amt)){
                  
                  csvIterativeData += '"' +currencyType+ this.currencyFormat(parseFloat("0")) + '"'; 
                }
                else{
                  csvIterativeData += '"' +currencyType+" "+ amt + '"'; 
                }
              }
              else if(dataKey==="MaskAccountNumber"){
               
                csvIterativeData += '"' +jsonRecordsData[i]["MaskAccountNumber"]+" "+ "\t" + '"'; 
              
            }
              else if(dataKey==="OriginalAmount"){
                let amt=this.currencyFormat(parseFloat(jsonRecordsData[i][dataKey]));
                if(isNaN(amt)){
                  
                  csvIterativeData += '"' +currencyType+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
                }
                else{
                  csvIterativeData += '"' +currencyType+" "+ amt + '"'; 
                }
              }
              else if(dataKey==="OpenAmount"){
                let amt=this.currencyFormat(parseFloat(jsonRecordsData[i][dataKey]));
                if(isNaN(amt)){
                  
                  csvIterativeData += '"' +currencyType+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
                }
                else{
                  csvIterativeData += '"' +currencyType+" "+ amt + '"'; 
                }
              }
              else if(dataKey==="laborTotal"){
                let amt=this.currencyFormat(parseFloat(jsonRecordsData[i][dataKey]));
                if(isNaN(amt)){
                  
                  csvIterativeData += '"' +currencyType+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
                }
                else{
                  csvIterativeData += '"' +currencyType+" "+ amt + '"'; 
                }
              }
              else if(dataKey==="partsTotal"){
                let amt=this.currencyFormat(parseFloat(jsonRecordsData[i][dataKey]));
                if(isNaN(amt)){
                  
                  csvIterativeData += '"' +currencyType+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
                }
                else{
                  csvIterativeData += '"' +currencyType+" "+ amt + '"'; 
                }
              }
              else if(dataKey==="miscellaneousTotal"){
                let amt=this.currencyFormat(parseFloat(jsonRecordsData[i][dataKey]));
                if(isNaN(amt)){
                  
                  csvIterativeData += '"' +currencyType+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
                }
                else{
                  csvIterativeData += '"' +currencyType+" "+ amt + '"'; 
                }
              }
              else if(dataKey==="segmentTotal"){
                let amt=this.currencyFormat(parseFloat(jsonRecordsData[i][dataKey]));
                if(isNaN(amt)){
                  
                  csvIterativeData += '"' +currencyType+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
                }
                else{
                  csvIterativeData += '"' +currencyType+" "+ amt + '"'; 
                }
              }
              else{
                  csvIterativeData += '"' + jsonRecordsData[i][dataKey] + '"'; 
              }
                 
  
          } else {  csvIterativeData += '""';  
          }  
          counter++;  
        }
                        /* level3 parts section */
                          var jsonRecordsDataParts = this.modelTransTableData[i].partsDetails;
                          csvIterativeData += newLineCharacter;
                          csvIterativeData += columnHeaderP.join(csvSeperator);
                          csvIterativeData += newLineCharacter;
                          
                        /* parts loop start */
                        for (let i = 0; i < jsonRecordsDataParts.length; i++) { 
                          let counter = 0;
                          for (let iteratorObj in jsonKeysP) {  
                            let dataKey = jsonKeysP[iteratorObj];  
                            if (counter > 0) {  csvIterativeData += csvSeperator;  }  
                            if (  jsonRecordsDataParts[i][dataKey] !== null &&  
                              jsonRecordsDataParts[i][dataKey] !== undefined  
                            ) {
                                if(dataKey==="amount"){
                                  let amt=this.currencyFormat(parseFloat(jsonRecordsDataParts[i][dataKey]));
                                  if(isNaN(amt)){
                                    
                                    csvIterativeData += '"' +currencyType+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
                                  }
                                  else{
                                    csvIterativeData += '"' +currencyType+" "+ amt + '"'; 
                                  }
                                }
                                else if(dataKey==="MaskAccountNumber"){
                                 
                                  csvIterativeData += '"' +jsonRecordsDataParts[i]["MaskAccountNumber"]+" "+ "\t" + '"'; 
                                
                              }
                                else if(dataKey==="OriginalAmount"){
                                  let amt=this.currencyFormat(parseFloat(jsonRecordsDataParts[i][dataKey]));
                                  if(isNaN(amt)){
                                    
                                    csvIterativeData += '"' +currencyType+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
                                  }
                                  else{
                                    csvIterativeData += '"' +currencyType+" "+ amt + '"'; 
                                  }
                                }
                                else if(dataKey==="OpenAmount"){
                                  let amt=this.currencyFormat(parseFloat(jsonRecordsDataParts[i][dataKey]));
                                  if(isNaN(amt)){
                                    
                                    csvIterativeData += '"' +currencyType+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
                                  }
                                  else{
                                    csvIterativeData += '"' +currencyType+" "+ amt + '"'; 
                                  }
                                }
                                else if(dataKey==="unitSale"){
                                  let amt=this.currencyFormat(parseFloat(jsonRecordsDataParts[i][dataKey]));
                                  if(isNaN(amt)){
                                    csvIterativeData += '"' +currencyType+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
                                  }
                                  else{
                                    csvIterativeData += '"' +currencyType+" "+ amt + '"'; 
                                  }
                                }
                                else{
                                    csvIterativeData += '"' + jsonRecordsDataParts[i][dataKey] + '"'; 
                                }
                                   
                    
                            } else {  csvIterativeData += '""';  
                            }  
                            counter++;  
                          }  
                          csvIterativeData += newLineCharacter;
                          
                        }
                        /* parts loop end */  
                        csvIterativeData += newLineCharacter;
                        /* segment loop end */
      }
      /* level3 segment section end*/
      
      this.hrefdata = "data:text/csv;charset=utf-8," + encodeURI(csvIterativeData);
    
    }
    currencyFormat(num) {
      return num.toFixed(2).replace(/(\d)(?=(\d{9})+(?!\d))/g, "$1,");
    }


}