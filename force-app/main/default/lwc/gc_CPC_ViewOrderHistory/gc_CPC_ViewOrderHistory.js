import { LightningElement , track} from 'lwc';
import gc_CPC_OrderHistory from '@salesforce/label/c.gc_CPC_OrderHistory';

export default class Gc_CPC_ViewOrderHistory extends LightningElement {
    label = {
       
        gc_CPC_OrderHistory,
        
    };
    isBigHeaderRequired = true;
}