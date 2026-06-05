import { LightningElement,api,track } from 'lwc';
import CVALabel from '@salesforce/label/c.GC_CVA_TrademarkHeader';
import AccountNotFound from '@salesforce/label/c.GC_CVA_Account_Not_Found';
import AccountNotFoundText from '@salesforce/label/c.GC_CVA_Account_Not_Font_Text';
import WantToLearn from '@salesforce/label/c.GC_CVA_Want_To_Learn';
import ClickHere from '@salesforce/label/c.GC_CVA_Click_Here';
import ClickHereURL from '@salesforce/label/c.GC_CVA_Click_Here_URL';
import GC_CVA_Prev from "@salesforce/resourceUrl/GC_CVA_Preventive_Main";
import getAccountDetails from "@salesforce/apex/GC_CVA_Account_Summary_Contoller.getAccountDetails";

export default class Gc_CVA_Account_Summary_Main extends LightningElement {
    CVAHeader = CVALabel;
    CVAAccountNF = AccountNotFound;
    CVAAccountNFT = AccountNotFoundText;
    CVAAWantToLearn = WantToLearn;
    CVAClickHere = ClickHere;
    CVAClickHereURL = ClickHereURL;
    CVAPrevImg = GC_CVA_Prev;
    singleAccount = false;
    noAccount = false;
    accountName;
    @api accid;
    @track customerNumb;
    connectedCallback() {
        getAccountDetails()
		.then(result => {
			let formattedResult = result;
            if(formattedResult.length == 1){
				this.singleAccount = true;
				this.accountName = formattedResult[0].accountname;
			}else if(formattedResult.length == 0){
				this.noAccount = true;
            }else{
                this.singleAccount = false;
				this.accountName = formattedResult;
            }
            if(formattedResult && formattedResult.length > 0){
                this.accid = formattedResult[0].accountid;
            }
            
		})
		.catch(error => {
           
		})
    }

    getSelectedAccount(event) {
        this.accid = '';
        this.accid = event.target.value;
    }
        
}