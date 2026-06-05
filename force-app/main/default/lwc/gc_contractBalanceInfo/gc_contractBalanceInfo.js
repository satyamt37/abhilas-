import {
	LightningElement,
	api,
	track
} from 'lwc';
import netInvestmentTooltipTextLabel from "@salesforce/label/c.GC_ContractBalanceNetInvestmentTooltip";
import balanceRemainingTooltipTextLabel from "@salesforce/label/c.GC_ContractBalanceBalanceRemainingTooltip";
import contractBal from "@salesforce/label/c.GP_Contract_Balance";
import getTooltip from '@salesforce/apex/GC_ContractBalanceInfoController.getTooltipText';

export default class Gc_contractBalanceInfo extends LightningElement {

	@track currentContract;
	@track currentCountrySetting;

	@track _isOperatingLease;
    tooltipList = [];
    @track isRecordFound = false;
    @track tooltipText;

	@api get isOperatingLease() {
		return this._isOperatingLease;
	}

	set isOperatingLease(value) {
		this._isOperatingLease = value;
	}

	@api get contract() {
		return this.currentContract;
	}

	set contract(val) {
		this.currentContract = val;
	}

	@api get countrySetting() {
		return this.currentCountrySetting;
	}

	set countrySetting(val) {
		this.currentCountrySetting = val;
	}

	label = {
		['netInvestmentTooltipTextLabel']: netInvestmentTooltipTextLabel,
		['contractBal']: contractBal
	}

	connectedCallback() {
		this.label['balanceRemainingLabel'] = balanceRemainingTooltipTextLabel;
        this.getTooltipInfo()
	}

	get showProgressBar() {
		return this.contract?.Book_Classification__c == 'Loan' && this.countrySetting?.GC_Enable_Payment_Completion_ProgressBar__c;
	}

    getTooltipInfo(){
        getTooltip()
        .then((result) => {
            console.log(':::result::::', result);
            this.tooltipList = result;
            if(this.tooltipList.length != 0){
                this.isRecordFound = true;
                this.tooltipText = this.tooltipList[0].Tooltip_Text__c;
                console.log("tooltipText: "+this.tooltipText);
            }

        }).catch((error) => {
            console.log("In getTooltip error ");
            console.log(error);
        });
    }

	errorCallback(error, stack) {
		console.log('Gc_contractBalanceInfo::ERROR:::', error);
		console.log('Gc_contractBalanceInfo::stack:::', stack);
	}
}