import { LightningElement,track,api } from 'lwc';
import messageForVIPAccount from '@salesforce/label/c.GC_CA_MessageForVIPAccount';
import rewardsBalance from '@salesforce/label/c.GC_CA_RewardsBalance';
import noteForVIPAccount from '@salesforce/label/c.GC_CA_NoteForVIPAccount';
import rewardsFixedAmount  from '@salesforce/label/c.GC_CA_RewardsFixedAmount';
export default class Gc_CA_RewardsVIPAccount extends LightningElement {
    @api rewardsBalValue=0;
    @track rewardsFixedAmt=rewardsFixedAmount;
    label = { rewardsBalance, messageForVIPAccount,noteForVIPAccount,rewardsFixedAmount}
}