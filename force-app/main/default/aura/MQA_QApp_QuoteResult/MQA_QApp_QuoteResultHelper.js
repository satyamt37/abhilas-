({
  decrementSetupCountdown: function (component, event, helper) {
    var setupCountdown = component.get("v.setupCountdown");
    setupCountdown--;
    if (setupCountdown == 0) {
      helper.beginSetup(component, event, helper);
    } else {
      component.set("v.setupCountdown", setupCountdown);
    }
  },

  //Added by Michael Bradshaw for #7195
  handleNext: function (component, event, helper) {
    helper.handleNext1(component, event, helper);
  },

  beginSetup: function (component, event, helper) {
    helper.loadQuoteData(component, event, helper);
    component.set("v.tableIsLoading", false);
  },

  loadQuoteData: function (component, event, helper) {
    var myMap = component.get("v.isTypeVisible");
	var quoteWrapper = component.get("v.quoteWrapper");
    var quoteInputSettings = component.get("v.quoteInputSettings");
    var quoteDetails = component.get("v.quoteDetailsData");
    var quoteSelections = component.get("v.quoteSelections");
    var quoteOutputs = component.get("v.quoteResultOutputs");
    var quoteResultFinancialProducts = component.get(
      "v.quoteResultFinancialProducts"
    );
    var tablesArray = [];
    //var allQuoteRows = [];

    var showVMTMessage =
      quoteInputSettings.VMTFunction != null &&
      quoteInputSettings.VMTFunction.visibleToUser &&
      quoteWrapper.products.some(function (p) {
        return p.ResidualAmount__c == null || p.ResidualAmount__c == 0;
      });
    component.set("v.showVMTMessage", showVMTMessage);
    var rebuildrepairFlag = false;
    var opleaseFlag = false;var fnleaseFlag = false;
    var tableOrdering = [];
      
      
      quoteResultFinancialProducts.forEach(function(fnprod) {
		if (myMap[fnprod.databaseField] == 'N' && fnprod.visibleToUser)
        	myMap[fnprod.databaseField] = 'Y';
		});
      
      quoteResultFinancialProducts.forEach(function (quoteRFP) { 
            if( quoteRFP.databaseField =='OperatingLease' && quoteRFP.visibleToUser)
            {
                 opleaseFlag = true;
            }
            if( quoteRFP.databaseField =='FinanceLease' && quoteRFP.visibleToUser)
            {
                 fnleaseFlag = true;
            }
       });
      
      quoteOutputs.forEach(function (quoteOutput) {
           if(quoteOutput.databaseField =='QuoteNetFinancedAmount'){     
                component.set("v.NetFinAmount", quoteOutput.fieldLabel  ); //Userstory 12255
            }
            if(quoteOutput.databaseField =='QuoteNetFinancedAmount' && quoteOutput.visibleToUser)
            {     
                component.set("v.ShowQuoteNetFinancedAmount", "true");
            }
            else if(quoteOutput.databaseField =='QuoteNetFinancedAmount' && !quoteOutput.visibleToUser)
            {     
                component.set("v.ShowQuoteNetFinancedAmount", "false");
            }
            
        });
    quoteResultFinancialProducts.forEach(function (productType, arrIndex) {
      if (showVMTMessage && productType.databaseField.endsWith("Lease")) {
        //return;
      }
        if((quoteWrapper.products.length ==1  && 
            (quoteWrapper.products[0].Quote_Type__c =='Rebuild') ||quoteWrapper.products[0].Quote_Type__c =='Repair'))//Change label
      	{
          rebuildrepairFlag = true; 
          component.set("v.showVMTMessage", false);
           if(productType.databaseField.endsWith("Lease")){
                return;
           }
      	}

      productType.data = [];
      productType.filteredData = [];
      productType.selectedRows = [];
      productType.paymentTimeFrame = productType.defaultPaymentTimeFrame;

      if (productType.availablePaymentTimeFrame == "Both") {
        productType.aaOptions = [
          { label: $A.get("$Label.c.MQA_QApp_Advance"), value: "Advance" },
          { label: $A.get("$Label.c.MQA_QApp_Arrears"), value: "Arrears" }
        ];
      } else {
          if (productType.defaultPaymentTimeFrame == "Advance") {
              	productType.aaOptions = [{ label: $A.get("$Label.c.MQA_QApp_Advance"), value: "Advance" }];
                  } else {
                      	productType.aaOptions = [{ label: $A.get("$Label.c.MQA_QApp_Arrears"), value: "Arrears" }];
                  	}
      }

      tablesArray.push(productType);
      tableOrdering.push(productType.databaseField);
    });
	
      const sortOrder = ['FinanceLease', 'OperatingLease', 'Loan']; //8237 Michael B, forced ordering of financial products
      const dbSorter = (a, b) => {
   	  	   return sortOrder.indexOf(a.databaseField) - sortOrder.indexOf(b.databaseField);
	  };
      const ordSorter = (a, b) => {
   	  	   return sortOrder.indexOf(a) - sortOrder.indexOf(b);
	  };
      tablesArray.sort(dbSorter); 
      tableOrdering.sort(ordSorter); //End 8237


    var tableIndexesByFieldName = tableOrdering.reduce(function (
      acc,
      next,
      index
    ) {
      acc[next] = index;
      return acc;
    },
    {});

    var prevSelectedRowsMap = {};
    quoteSelections.forEach(function (quoteRow) {
      if (prevSelectedRowsMap[quoteRow.quoteType__c] == null) {
        prevSelectedRowsMap[quoteRow.quoteType__c] = {};
      }
      if (
        prevSelectedRowsMap[quoteRow.quoteType__c][
          quoteRow.quotePymntTimeFrame__c
        ] == null
      ) {
        prevSelectedRowsMap[quoteRow.quoteType__c][
          quoteRow.quotePymntTimeFrame__c
        ] = [];
      }
      prevSelectedRowsMap[quoteRow.quoteType__c][
        quoteRow.quotePymntTimeFrame__c
      ][parseInt(quoteRow.quoteTerm__c)] = quoteRow;
    });
 
    quoteDetails
      .sort(function (a, b) {
        return parseInt(b.quoteTerm__c) - parseInt(a.quoteTerm__c);
      })
      .forEach(function (incomingLine) {
        var dataLine = {
          type: incomingLine.quoteType__c,
          term: parseInt(incomingLine.quoteTerm__c),
          QuoteResidualValue: incomingLine.quoteResidualVal__c,
          quotePymntTimeFrame__c: incomingLine.quotePymntTimeFrame__c,
          isVisible : incomingLine.isVisible__c   
        };
  
          var table = tablesArray[tableIndexesByFieldName[dataLine.type]];
          if (table == null) return;
          var tableVisible = dataLine.isVisible; 
          var lineType = dataLine.type;
          var linePaymentTimeFrame = dataLine.quotePymntTimeFrame__c;
          var lineTerm = dataLine.term;
          if(myMap[lineType] == 'Y'
             && tableVisible == true
            ){
              if(quoteWrapper.termInMonths=='DEFAULT' )
              {
                   table.visibleToUser = true;
                   dataLine.isVisible = true;
              }
              else if(quoteWrapper.termInMonths!='DEFAULT' && quoteWrapper.termInMonths == lineTerm )
              {
              	  table.visibleToUser = true;
                  dataLine.isVisible = true;
              }
              else
              {
                  table.visibleToUser = false;
                  dataLine.isVisible = false;
              }
          }
          else{
              dataLine.isVisible = false;
              table.visibleToUser = false;
          }
              
          if (
          prevSelectedRowsMap[lineType] != null &&
          prevSelectedRowsMap[lineType][linePaymentTimeFrame] != null &&
          prevSelectedRowsMap[lineType][linePaymentTimeFrame][lineTerm] != null
          ) {
          incomingLine =
            prevSelectedRowsMap[lineType][linePaymentTimeFrame][lineTerm];
          dataLine.isSelected = true;
          table.prevSelectedTimeFrame = linePaymentTimeFrame;
        } else {
          dataLine.isSelected = false;
          dataLine.finalQuote = 'No';
        }
 	    if((!fnleaseFlag && !opleaseFlag) || rebuildrepairFlag)
           incomingLine.QuoteNetFinancedAmountLease__c = '';
        
        helper.assignLineValues(incomingLine, dataLine, quoteOutputs);
        table.data.push(dataLine);

        if (table.paymentTimeFrame == linePaymentTimeFrame) {
          dataLine.index = table.filteredData.length;
          table.filteredData.push(dataLine);
        }
        if (dataLine.isSelected) {
          tablesArray[tableIndexesByFieldName[lineType]].selectedRows.push(
            dataLine
          );
        }
      });
 	  tablesArray.forEach(function (table) {
      if (table.prevSelectedTimeFrame == null) return;

      table.paymentTimeFrame = table.prevSelectedTimeFrame;
      table.filteredData = table.data.filter(function (d) {
        return d.quotePymntTimeFrame__c == table.paymentTimeFrame;
      });
    });
 
    var tableArrindex = 0;
    tablesArray.forEach(function (table) {
    table.columns = helper.buildColumnsList(table, component, helper);
       
        var setType = false;
        var newlst = [];
        newlst = table.data;
        
        for (var i = 0; i < newlst.length; i++) {
            if (newlst[i].isVisible == true) {
                setType = true;
            }
        }
        
        table.data.visibleToUser = setType;
        tablesArray[tableArrindex].visibleToUser =setType;
        tableArrindex++;
        
    });

    component.set("v.tablesArray", tablesArray);
    //console.log('tablesArray: ' + JSON.stringify(component.get("v.tablesArray")));
    var tables = component.find("quoteTable");
    for (var i = 0; i < tables.length; i++) {
      tables[i].selectRowItems(function (item) {
        return item.isSelected;
      });
    }
  },

  getLineValue: function (incomingLine, databaseField) {
    var valuesByField = {
      TermNetFinancedAmount: incomingLine.QuoteNetFinancedAmount__c,
      QuoteNetFinancedAmount: incomingLine.QuoteNetFinancedAmount__c,
      QuotePayment: incomingLine.quotePayment__c,
      QuoteWeeklyPayment: incomingLine.quoteWeeklyPymnt__c,
      QuoteAPRUK: incomingLine.quoteAPRUK__c,  //US13879
      QuoteStandardRate: incomingLine.quoteStdRate__c,
      QuoteMerchandisingDiscount: incomingLine.QuoteMerchandisingDiscount__c,
      QuoteDealerDiscount: incomingLine.quoteDealerDiscount__c,
      QuoteCustomerRate: incomingLine.quotecustRate__c,
      NominalAnnualRate: incomingLine.quoteNominalAnnualRate__c,
      RealQuoteCustomerRate: incomingLine.realquotecustRate__c,
      QuoteTotalInterestPaid: incomingLine.quoteTotalinterestPaid__c,
      QuoteBalloonPayment: incomingLine.quoteBalloonPymnt__c,
      QuoteResidualValue: incomingLine.quoteResidualVal__c,
      QuoteOptions: incomingLine.quoteOptions__c,
      PaymentWithCtax: incomingLine.paywithCtax__c,
      TotalInterestPaid: incomingLine.quoteTotalinterestPaid__c,
      QuoteAnnualFlatRate: incomingLine.quoteAnnualFlatRate__c //Michael B 8323
    };

    /*return databaseField in valuesByField
    ? (valuesByField[databaseField] != null?parseFloat(valuesByField[databaseField]):'0')
      : undefined;*/
      
     if(valuesByField[databaseField] != null)
     {
         if(databaseField == 'QuoteAPRUK')
     		return (valuesByField[databaseField]).replace('%',''); 
         else
           return parseFloat(valuesByField[databaseField]);   
     }
     else
         return '0';
      
  },

  assignLineValues: function (incomingLine, dataLine, quoteOutputs) {
    var helper = this;
      /* console.log("in assignLineValues");
      console.log("incomingLine: ", incomingLine);
      console.log("dataLine: ", dataLine);
      console.log("quoteInputs: ", quoteOutputs); */
      
    dataLine.originalData = incomingLine;
    quoteOutputs.forEach(function (quoteOutput) {
        //console.log("quoteOutput: ", quoteOutput);
      dataLine[quoteOutput.databaseField] = helper.getLineValue(
        incomingLine,
        quoteOutput.databaseField
      );
    });
  },

  buildColumn: function (component, fieldLabel, databaseField) {
    var currencyCode = component.get("v.quoteWrapper").quoteCurrency;
    var isDealerUser = component.get("v.isDealerUser");
    var isInternalUser = component.get("v.isInternalUser");
    var quoteOutputs = component.get("v.quoteResultOutputs");
    var isReadOnly = false;  
      
      
    //Bugfix MAB
            quoteOutputs.forEach(function (quoteOutput) {
          if (databaseField == quoteOutput.databaseField) {
                isReadOnly = quoteOutput.isReadOnly;
              	//console.log(databaseField, " is editable ", !isReadOnly);
          }
      }) ; 
      //console.log("isReadOnly: ", isReadOnly);
    var optionsByField = {
        QuoteAnnualFlatRate: { //Change for 8323, MAB
          type: "number", 
          cellAttributes: { class: "percent" },
          typeAttributes: { minimumFractionDigits: 1 }
    	},
        QuoteAPRUK: { //US13879
          type: "number", 
          cellAttributes: { class: "percent" },
          typeAttributes: { minimumFractionDigits: 1 }
    	},
        NominalAnnualRate: { 
          type: "number", 
          cellAttributes: { class: "percent" },
          typeAttributes: { minimumFractionDigits: 1 }
    	},
      TermNetFinancedAmount: {
        //initialWidth: 150px,
 
      },
      QuoteStandardRate: {
        type: "number",
        cellAttributes: { class: "percent" },
        typeAttributes: { minimumFractionDigits: 1 },
        editable: !isReadOnly
      },
      QuoteDealerDiscount: {
        cellAttributes: { class: "editable" },
        editable: !isReadOnly
      },
      QuoteCustomerRate: {
        type: "number",
        cellAttributes: { class: "percent" },
        typeAttributes: { minimumFractionDigits: 1 },
        editable: !isReadOnly
      },
      QuoteResidualValue: {
        //cellAttributes: { class: "editable" },
        //editable: isDealerUser || isInternalUser
      },
      QuoteBalloonPayment: {
        cellAttributes: { class: "editable" },
        editable: !isReadOnly
      },
      QuoteOptions: {
        cellAttributes: { class: "editable" },
        editable: !isReadOnly
      }
    };

    var column = optionsByField[databaseField] || {};
    column.label = fieldLabel;
    column.fieldName = databaseField;
    column.sortable = false;
    column.type = column.type || "currency";
    column.typeAttributes = column.typeAttributes || {
      currencyCode: currencyCode,
      currencyDisplayAs: "code"
    };

      //console.log("column: ", column);

    if (databaseField == 'QuoteDealerDiscount') {
        component.set('v.dealerDiscountColumn', column);
    }
    else if (databaseField == 'QuoteCustomerRate') {
        component.set('v.customerRateColumn', column);
    }
	else if (databaseField == 'TermNetFinancedAmount') {
    	//console.log("netfinanced column: ", column);
	    component.set('v.termNetFinancedColumn', column);
    }
    return column;
  },

  shouldDisplayColumn: function (quoteType, quoteOutput) {
    // Show:
    // - only residuals for operating leases
    // - only options for financing leases
    // - only balloon payments for loans
    var hiddenFieldsByQuoteType = {
      OperatingLease: ["QuoteBalloonPayment", "QuoteOptions","QuoteNetFinancedAmount"],
      FinanceLease: ["QuoteBalloonPayment", "QuoteResidualValue","QuoteNetFinancedAmount"],
      Loan: ["QuoteOptions", "QuoteResidualValue","QuoteNetFinancedAmount"]
    };

    var isApplicableToQuote =
      hiddenFieldsByQuoteType[quoteType].indexOf(quoteOutput.databaseField) ===
      -1;

    return quoteOutput.visibleToUser && isApplicableToQuote;
  },

  setColumnOrder: function (columns) {
    var fieldOrder = [
      "term",
      "QuotePayment",
      "QuoteWeeklyPayment",
      "QuoteHourlyPayment",
      "QuoteDealerDiscount",
      "QuoteCustomerRate",
      "QuoteCISOverPaymentRate",
      "QuoteAPRUK",
      "QuoteBalloonPayment",
      "QuoteOptions",
      "QuoteResidualValue",
      "QuoteTotalInterestPaid",
      "QuoteTotalInterestRate",
      "QuoteStandardRate",
      "QuoteMiddleEastRate",
      "QuoteMerchandisingDiscount",
      "QuoteNetFinancedAmount",
      "QuoteAnnualFlatRate"
    ];

    return columns.sort(function (a, b) {
      var aIndex = fieldOrder.indexOf(a.fieldName);
      var bIndex = fieldOrder.indexOf(b.fieldName);

      if (aIndex < 0) {
        console.warn("Field not found in field ordering: " + a.fieldName);
      }

      if (bIndex < 0) {
        console.warn("Field not found in field ordering: " + b.fieldName);
      }

      return aIndex <= bIndex ? -1 : 1;
    });
  },

  buildColumnsList: function (table, component, helper) {
    var quoteOutputs = component.get("v.quoteResultOutputs");
	//console.log('quoteOutputs --> ' +JSON.stringify(quoteOutputs));
    var columns = [
      {
        label: $A.get("$Label.c.TA_Term"),
        fieldName: "term",
        type: "number"
      }
    ];

    quoteOutputs
      .filter(function (quoteOutput) {
        return helper.shouldDisplayColumn(table.databaseField, quoteOutput);
      })
      .forEach(function (quoteOutput) {
        var column = helper.buildColumn(
          component,
          quoteOutput.fieldLabel,
          quoteOutput.databaseField
        );

        columns.push(column);
      });

    helper.setColumnOrder(columns);

    return columns;
  },

  refreshChart: function (component, event, helper) {
    var tablesArray = component.get("v.tablesArray");

    var ctx = component.find("chart").getElement();

    var labels = [];
    var dataSets = [];

    var backgroundColors = [
      "rgba(255, 203, 0, 1)",
      "rgba(102, 102, 102, 1)",
      "rgba(204, 204, 204, 1)"
    ];

    tablesArray.forEach(function (table, arrIndex) {
      var dataSet = {
        label: table.fieldLabel,
        data: [],
        backgroundColor: backgroundColors[arrIndex],
        borderColor: backgroundColors[arrIndex]
      };
      table.filteredData.forEach(function (dataRow) {
        if (arrIndex == 0) {
          labels.push(dataRow.term);
        }
        dataSet.data.push(dataRow.QuotePayment);
      });
      dataSets.push(dataSet);
    });

    var chartData = {
      labels: labels,
      datasets: dataSets
    };

    var chart = new Chart(ctx, {
      type: "bar",
      data: chartData,
      options: {
        scales: {
          yAxes: [
            {
              ticks: {
                beginAtZero: true
              }
            }
          ]
        }
      }
    });
  },

  beginRecalculation: function (component, event, helper) {
    var tablesArray = component.get("v.tablesArray");
    var table = tablesArray[component.get("v.editedTableIndex")];
    var editedRows = component.get("v.editedRows");
    var quoteResultOutputs = component.get("v.quoteResultOutputs");
      
    //console.log("editedRows: ", editedRows);
     // console.log("quoteResultOutputs: ", quoteResultOutputs);
    var calloutCountdown = editedRows.length;
    editedRows.forEach(function (row) {
      //console.log('before gettin action');
      var action = component.get("c.calculateQuotes");
        //8245 set balloon or options to null for relevant product type
        switch(row.type) {
            case "Loan":
                var balloonParam = row.QuoteBalloonPayment;
                var optionsParam = null;
                break;
            case "FinanceLease":
                var balloonParam = null;
                var optionsParam = row.QuoteOptions;
                break;
            default: //Operating Lease or something went wrong
                var balloonParam = null;
                var optionsParam = null;
                break;
                
        }
       /* console.log("balloonParam: ", balloonParam);
        console.log("optionsParam: ", optionsParam);
        
        console.log("dealerDiscount: ", row.changedFieldName == 'QuoteDealerDiscount'? row.newValue:row.QuoteDealerDiscount);
        console.log("customerRate: ", row.changedFieldName == 'QuoteCustomerRate'? row.newValue:row.QuoteCustomerRate);
        console.log("balloonPayment: ", row.changedFieldName == 'QuoteBalloonPayment'? row.newValue:balloonParam);
        console.log("options: ", row.changedFieldName == 'QuoteOptions'? row.newValue:optionsParam);
        console.log("quotewrapper: ", component.get("v.quoteWrapper"));
        console.log("quoteInputSettings: ", component.get("v.quoteInputSettings"));
        console.log("quoteMerchandisingDiscount: ", row.QuoteMerchandisingDiscount);
        console.log("row.quotePymntTimeFrame__c: ", row.quotePymntTimeFrame__c);
        console.log('row ttttttt --> ' + JSON.stringify(row));
        console.log('row ttttttt --> ' + row.originalData.realQuotecustRate__c); */
          
         // customer rate should not be passed when we edit standard rate
        var passcustomerRate = null;
        if(row.changedFieldName == 'QuoteCustomerRate')
           passcustomerRate = row.newValue;
        else
            passcustomerRate = row.QuoteCustomerRate;
        if(row.changedFieldName == 'QuoteStandardRate')
            passcustomerRate = null;
        
        
          action.setParams({
        quoteWrapper: component.get("v.quoteWrapper"),
        quoteInputSettings: component.get("v.quoteInputSettings"),
        dealerDiscount: row.changedFieldName == 'QuoteDealerDiscount'? row.newValue:null,
        quoteStandardRate: row.changedFieldName == 'QuoteStandardRate'? row.newValue:row.QuoteStandardRate,//standard rate should retained
        customerRate: passcustomerRate, //13618 customer rate should not pass everytime. 
        realCustomerRate: row.originalData.realQuotecustRate__c,
        balloonPayment: row.changedFieldName == 'QuoteBalloonPayment'? row.newValue:balloonParam,
        quoteOptions: row.changedFieldName == 'QuoteOptions'? row.newValue:optionsParam,
        newTransactionState: row.originalData.NewTransactionState__c,
        quoteType: row.originalData.quoteType__c,
        quoteTerm: row.term + "",
        residualAmt: row.changedFieldName == 'QuoteResidualValue'? row.newValue:null,
        paymentTiming: row.quotePymntTimeFrame__c,      //8301 Adding payment timing to supertrump in line edit requests
        quoteMerchandisingDiscount: row.QuoteMerchandisingDiscount //ALM 3142 MIcheal
      });
            
      action.setCallback(this, function (response) {
        var state = response.getState();
        if (state === "SUCCESS") {
          var results = response.getReturnValue();
            //console.log("in success, here are results: ", results);
            //console.log("here is the row: ", row);
          results.forEach(function (result) {
           /* console.log("result.quoteType__c: ", result.quoteType__c);
            console.log("row.originalData.quoteType__c: ", row.originalData.quoteType__c);
            console.log("result.quoteTerm__c: ", result.quoteTerm__c);
            console.log("row.term: ", row.term);
            console.log("result.quotePymntTimeFrame__c: ", result.quotePymntTimeFrame__c);
            console.log("row.quotePymntTimeFrame__c: ", row.quotePymntTimeFrame__c); */
            if (
              result.quoteType__c == row.originalData.quoteType__c &&
              parseInt(result.quoteTerm__c) == row.term &&
              result.quotePymntTimeFrame__c ==
                row.quotePymntTimeFrame__c
            ) {
       /*               console.log("quoteResultOutputs: ", quoteResultOutputs);
      console.log("result: ", result);
                console.log("table: ", table);
                console.log("row.index: ", row.index);
                console.log("table.filteredData[row.index]: ", table.filteredData[row.index] ) */
              helper.assignLineValues(
                result,
                table.filteredData[row.index],
                quoteResultOutputs
              );
            }
          });  
            component.set('v.showSpinnerImage', false);
        } else {
            //console.log("error, did not match, about to show toast");
          component.find("notifLib").showToast({
            message: response
              .getError()
              .reduce(
                (accumulator, currentValue) =>
                  accumulator + currentValue.message
              ),
            variant: "error",
            mode: "dismissable"
          });
            component.set('v.showSpinnerImage', false);
        }
         // console.log("after response");

        calloutCountdown--;
        if (calloutCountdown == 0) {
          component.set("v.tablesArray", tablesArray);
          //component.set("v.savingForm", false);
           component.set('v.showSpinnerImage', false);
        }
      });

      //component.set("v.savingForm", true);
      $A.enqueueAction(action);
        
    });
     
  },

  /*=========================================================  */

  handleNext1: function (component, event, helper) {
    var isNew = component.get("v.quoteWrapper.selectedAccountForm") == "new";
    if (isNew == true) {
      var newAccount = component.get("v.quoteWrapper.account");
      var isComplete = helper.validate(newAccount.Name);
      if (isComplete) {
        newAccount.Customer_Contact_Name__c = component.get(
          "v.quoteWrapper.contactName"
        );
        var action = component.get("c.insertAccount");
        action.setParams({
          acc: newAccount
        });
        action.setCallback(this, function (response) {
          component.set("v.savingForm", false);
          var state = response.getState();
          if (state === "SUCCESS") {
            var results = response.getReturnValue();
            component.set("v.quoteWrapper.account.Id", results);
            helper.sendAccountIdToParent(component, event, helper,true);
          } else {
            helper.showErrorToast(
              component,
              response
                .getError()
                .reduce(
                  (accumulator, currentValue) =>
                    accumulator + currentValue.message
                )
            );
          }
        });
        component.set("v.savingForm", true);
        $A.enqueueAction(action);
      } else {
        helper.showErrorToast(
          component,
          $A.get("$Label.c.Please_enter_in_all_fields")
        );
      }
    } else {
        //SP ALM3184
      if (component.get("v.quoteWrapper.account.Id") == null && component.get("v.quoteWrapper.accountId") == null) {
        helper.showErrorToast(
          component,
          $A.get("$Label.c.MQA_QApp_Please_Select_Account")
        );
      } else {
        helper.sendAccountIdToParent(component, event, helper,false);
      }
    }
  },

  validate: function (value) {
    return value != null && value != "";
  },

  concatAddressFields: function (accounts) {
    accounts.forEach(function (acc) {
      if (acc.BillingAddress != null) {
        acc.address =
          acc.BillingAddress.street +
          ", " +
          acc.BillingAddress.city +
          ", " +
          acc.BillingAddress.state;
      }
    });
    return accounts;
  },

  sendAccountIdToParent: function (component, event, helper,isNew) {
    var accountId = component.get("v.quoteWrapper.account.Id");
    //SP ALM3184
    if (accountId == undefined || accountId == null) {
      accountId = component.get("v.quoteWrapper.accountId")
      ;
    }
    if (accountId == undefined || accountId == null) {
      return;
    }
    var getAccountId = component.getEvent("getAccountId");
    getAccountId.setParams({
      accountId: accountId,
        isNew : isNew
    });
    getAccountId.fire();
  },

  saveTemplate: function (component, event, helper) {
      
     
        var selectedQuotes = component.get('v.selectedQuoteRows');
        var remappedQuotes = [];
        selectedQuotes.forEach(function(quote){
            remappedQuotes.push(quote.originalData);
        });
  
        var getQuoteSelections = component.getEvent('getQuoteSelections');
        getQuoteSelections.setParams({
            selectedRows: remappedQuotes
        });
        getQuoteSelections.fire();
  
    var templateDetails = component.get("v.templateDetails");
    var saveToTemplate = component.getEvent("saveToTemplate");
    saveToTemplate.setParams({
      templateDetails: templateDetails
    });
    saveToTemplate.fire();
  },

  showErrorToast: function (component, message) {
    component.find("notifLib").showToast({
      message: message,
      variant: "error",
      mode: "dismissable"
    });
  },
    
  getControlsById: function(component, controlId) {
    var formInputs = [];
    var allFormInputs = component.find(controlId);
    if (Array.isArray(allFormInputs)) {
      formInputs = allFormInputs;
    } else {
      formInputs.push(allFormInputs);
    }
    return formInputs;
  },
       
 
});