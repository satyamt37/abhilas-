import { LightningElement,track } from 'lwc';
import auto_redeem from "@salesforce/label/c.GC_CA_AutoRedemption";
export default class Gc_CA_RewardsAutoRedeem extends LightningElement {
    label={
       auto_redeem
    };
}