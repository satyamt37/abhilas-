import { LightningElement,api } from 'lwc';
import rewardsBalance from '@salesforce/label/c.GC_CA_RewardsBalance';
import messageForFOAccount from '@salesforce/label/c.GC_CA_MessageForFOAccount';
export default class Gc_RR_RewardsFoAccount extends LightningElement {
@api rewardsBalValue=0;
label = { rewardsBalance, messageForFOAccount}
}