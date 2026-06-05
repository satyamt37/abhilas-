import { LightningElement } from 'lwc';
import isContractLink from "@salesforce/apex/GC_CA_LinkCatCardController.isContractLink";
export default class Gc_CA_RefreshContractAfterLink extends LightningElement {
    connectedCallback() {
        isContractLink()
          .then((result) => {
           // console.log("result");
          //  console.log(result);
           
            if (result != null && result != "") {   
    
              if(result==true){
                location.reload();

              }
            } 
            else {
             // console.log("No Link Contract Found");
            }
           
          })
          .catch((error) => {
           // console.log("Error in isContractLink");
           // console.log(error);
            this.isLoaded = true;
          });
      }

}