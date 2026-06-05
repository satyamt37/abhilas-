import searchByCustomer from "@salesforce/apex/GC_CVA_ManageContractsController.searchByCustomer";
import searchByDealer from "@salesforce/apex/GC_CVA_ManageContractsController.searchByDealer";

import corporate_accounts from "@salesforce/label/c.GC_CVA_Corporate_Accounts";
import national_accounts from "@salesforce/label/c.GC_CVA_National_Accounts";

import GC_CVA_All_PMs from "@salesforce/label/c.GC_CVA_All_PMs";
import parts_kits from "@salesforce/label/c.GC_CVA_Parts_Kits";
import parts_kits_oil_sampling from "@salesforce/label/c.GC_CVA_Parts_Kits_Oil_Sampling";
import parts_kits_inspection from "@salesforce/label/c.GC_CVA_Parts_Kits_Oil_Sampling_Inspection";
import parts_kits_labor_fluids from "@salesforce/label/c.GC_CVA_Parts_Kits_Oil_Sampling_Labor_Fluids";
import parts_kits_tt_m from "@salesforce/label/c.GC_CVA_Parts_Kits_Oil_Sampling_Labor_Fluids_TT_M";

import GC_CVA_All_Time from "@salesforce/label/c.GC_CVA_All_Time";
import GC_CVA_Last_Week from "@salesforce/label/c.GC_CVA_Last_Week";
import GC_CVA_Last_Month from "@salesforce/label/c.GC_CVA_Last_Month";
import GC_CVA_Last_Quarter from "@salesforce/label/c.GC_CVA_Last_Quarter";
import GC_CVA_Last_Year from "@salesforce/label/c.GC_CVA_Last_Year";

export function getMaintOptions() {
	return [
		{label: GC_CVA_All_PMs, value: 'all'},
		{label: parts_kits, value: 'Parts Kits'},
		{label: parts_kits_oil_sampling, value: 'Parts Kits, Oil Sampling'},
		{label: parts_kits_inspection, value: 'Parts Kits, Oil Sampling, Inspection'},
		{label: parts_kits_labor_fluids, value: 'Parts Kits, Oil Sampling, Labor, Fluids'},
		{label: parts_kits_tt_m, value: 'Parts Kits, Oil Sampling, Labor, Fluids, TT&M'}
	];
}

export function getBookingOptions() {
	return [
		{label: GC_CVA_All_Time, value: 'all'},
		{label: GC_CVA_Last_Week, value: 'week'},
		{label: GC_CVA_Last_Month, value: 'month'},
		{label: GC_CVA_Last_Quarter, value: 'quarter'},
		{label: GC_CVA_Last_Year, value: 'year'}
	];
}

export function updateBookingDatesForFilter(event){
	const returnObj = {searchParams:{}};
	let range = event.target.value;
	let calendarBased = event.target.calendarBased; // e.g. week would be last calendar week, etc.
	returnObj.bookingRange = range;
	if(calendarBased){
		// week = last completed calendar week (Sunday - Saturday)
		// month = last completed calendar month
		// quarter = last completed quarter
		// year = last completed calendar year
		let today = new Date();
		let startDate, endDate;
		switch(range) {
			case 'currentMonth':
				startDate = new Date(today);
				startDate.setMonth(today.getMonth());
				startDate.setDate(1);
				endDate = new Date(startDate);
				endDate.setMonth(startDate.getMonth()+1);
				endDate.setDate(0);
				break;
			case 'week':
				startDate = new Date(today);
				startDate.setDate(today.getDate() - today.getDay() - 7);
				endDate = new Date(startDate);
				endDate.setDate(startDate.getDate() + 6);
				break;
			case 'month':
				startDate = new Date(today);
				startDate.setMonth(today.getMonth()-1);
				startDate.setDate(1);
				endDate = new Date(today);
				endDate.setDate(0);
				break;
			case 'quarter':
				const quarter = Math.floor((today.getMonth() / 3));
				startDate  = new Date(today.getFullYear(), quarter * 3 - 3, 1);
				endDate = new Date(startDate.getFullYear(), startDate.getMonth() + 3, 0);
				break;
			case 'year':
				startDate = new Date(today.getFullYear()-1, 1, 1);
				endDate = new Date(startDate.getFullYear(), 12, 31);
				break;
			case 'all':
				startDate = null;
				endDate = null;
				break;
		}
		returnObj.startDate = null;
		returnObj.endDate = null;
		if(startDate){
			returnObj.startDate = startDate.getFullYear() + '-' + String(startDate.getMonth() + 1).padStart(2,'0') + '-' + String(startDate.getDate()).padStart(2, '0');
		}
		if(endDate){
			returnObj.endDate = endDate.getFullYear() + '-' + String(endDate.getMonth() + 1).padStart(2,'0') + '-' + String(endDate.getDate()).padStart(2, '0');
		}
		returnObj.searchParams.startDate = returnObj.startDate;
		returnObj.searchParams.endDate = returnObj.endDate;
	} else {
		switch(range) {
			case 'week':
				let today = new Date();
				let month = String(today.getMonth()+1).padStart(2, '0');
				let day = String(today.getDate()).padStart(2, '0');
				returnObj.endDate = today.getFullYear() + '-' + month + '-' + day;
				returnObj.searchParams.endDate = returnObj.endDate;
				today.setDate(today.getDate()-7);
				month = String(today.getMonth()+1).padStart(2, '0');
				day = String(today.getDate()).padStart(2, '0');
				returnObj.startDate = today.getFullYear() + '-' + month + '-' + day;
				returnObj.searchParams.startDate = returnObj.startDate;
				break;
			case 'month':
				let mToday = new Date();
				let mMonth = String(mToday.getMonth()+1).padStart(2, '0');
				let mDay = String(mToday.getDate()).padStart(2, '0');
				returnObj.endDate = mToday.getFullYear() + '-' + mMonth + '-' + mDay;
				returnObj.searchParams.endDate = returnObj.endDate;
				mToday.setMonth(mToday.getMonth()-1);
				mMonth = String(mToday.getMonth()+1).padStart(2, '0');
				mDay = String(mToday.getDate()).padStart(2, '0');
				returnObj.startDate = mToday.getFullYear() + '-' + mMonth + '-' + mDay;
				returnObj.searchParams.startDate = returnObj.startDate;
				break;
			case 'quarter':
				let qToday = new Date();
				let qMonth = String(qToday.getMonth()+1).padStart(2, '0');
				let qDay = String(qToday.getDate()).padStart(2, '0');
				returnObj.endDate = qToday.getFullYear() + '-' + qMonth + '-' + qDay;
				returnObj.searchParams.endDate = returnObj.endDate;
				qToday.setMonth(qToday.getMonth()-3);
				qMonth = String(qToday.getMonth()+1).padStart(2, '0');
				qDay = String(qToday.getDate()).padStart(2, '0');
				returnObj.startDate = qToday.getFullYear() + '-' + qMonth + '-' + qDay;
				returnObj.searchParams.startDate = returnObj.startDate;
				break;
			case 'year':
				let yToday = new Date();
				let yMonth = String(yToday.getMonth()+1).padStart(2, '0');
				let yDay = String(yToday.getDate()).padStart(2, '0');
				returnObj.endDate = yToday.getFullYear() + '-' + yMonth + '-' + yDay;
				returnObj.searchParams.endDate = returnObj.endDate;
				yToday.setFullYear(yToday.getFullYear()-1);
				yMonth = String(yToday.getMonth()+1).padStart(2, '0');
				yDay = String(yToday.getDate()).padStart(2, '0');
				returnObj.startDate = yToday.getFullYear() + '-' + yMonth + '-' + yDay;
				returnObj.searchParams.startDate = returnObj.startDate;
				break;
			case 'all':
				returnObj.endDate = null;
				returnObj.searchParams.endDate = returnObj.endDate;
				returnObj.startDate = null;
				returnObj.searchParams.startDate = returnObj.startDate;
				break;
		}
	}
	return returnObj;
}

export function handleCustomerSearchForFilter(event){
	let searchString = event.detail.searchString;
	let suggestionMap = {};
	let suggestions = [];
	return new Promise(returnValue =>{
		searchByCustomer({
			searchString : searchString
		})
		.then((result) => {
			if(result && result.length){
				result.forEach(function(suggestion){
					let sugg = {};
					sugg.Id = suggestion.Id;
					sugg.Name = suggestion.Name;
					sugg.Lines = [];
					sugg.Lines.push(suggestion.Name);
					let city = getValue(suggestion.Account_Ship_To_City__c);
					let state = getValue(suggestion.Account_Ship_To_State_Province__c);
					let phone = getValue(suggestion.Phone);
					let s = (""+phone).replace(/\D/g, '');
					let m = s.match(/^(\d{3})(\d{3})(\d{4})$/);
					let formattedPhone = (!m) ? '' : "(" + m[1] + ") " + m[2] + "-" + m[3];	
					let line = city + ', ' + state + ' ' + formattedPhone;
					line = line.trim().replace(/^,/, '');
					if(line !== ""){
						sugg.Lines.push(line);
					}
					suggestionMap[suggestion.Id] = sugg;
				});
				for(let key in suggestionMap){
					suggestions.push(suggestionMap[key]);
				}
				returnValue(suggestions);
			}
		})
		.catch((error) => {
			// console.log(error);
		})
	});
}

export function handleDealerSearchForFilter(event){
	let searchString = event.detail.searchString;
	let suggestionMap = {};
	let suggestions = [];

	let corporate = 'CORPORATE ACCOUNTS';
	if(corporate.includes(searchString.toUpperCase())){
		suggestions.push({
			Id: corporate_accounts, 
			Name: corporate_accounts,
			Lines: [corporate_accounts],
		});
	}
	let national = 'NATIONAL ACCOUNTS';
	if(national.includes(searchString.toUpperCase())){
		suggestions.push({
			Id: national_accounts, 
			Name: national_accounts,
			Lines: [national_accounts],
		});
	}
	return new Promise(returnValue =>{
		searchByDealer({
			searchString : searchString
		})
		.then((result) => {
			if(result && result.length){
				result.forEach(function(suggestion){
					let sugg = {};
					sugg.Id = suggestion.Id;
					sugg.Name = suggestion.Name;
					sugg.Lines = [];
					sugg.Lines.push(sugg.Name);
					let code = getValue(suggestion.Dealer_Code_del__c);
					let city = getValue(suggestion.BillingCity);
					let state = getValue(suggestion.BillingState);	
					let line = city + ', ' + state;
					if(code) {
						line = code + ', ' + line;
					}
					line = line.trim();
					while(/^,/.test(line)){
						line = line.replace(/^,/, '').trim();
					}
					while(/,$/.test(line)){
						line = line.replace(/,$/, '').trim();
					}
					if(line!==""){
						sugg.Lines.push(line);
					}
					suggestionMap[suggestion.Id] = sugg;
				});
				for(let key in suggestionMap){
					suggestions.push(suggestionMap[key]);
				}
			}
			returnValue(suggestions);
		})
		.catch((error) => {
			//console.log(error);
		});
	});
}

function getValue(field) {
	return (field) ? field : '';
}

export function shouldSetCookie(devorgs){
	let setCookie = false;
	if(window.OnetrustActiveGroups){
		setCookie = window.OnetrustActiveGroups.includes("C0003");
	} else if(devorgs && Array.isArray(devorgs) && devorgs.length){
		setCookie = devorgs.some(value => window.location.origin.includes(value)); // set to true for our dev orgs
	}
	return setCookie;
}