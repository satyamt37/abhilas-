/**
 * utility functions that can be imported and used by other LWCs
*/

import { toNorthAmericanPhoneNumber } from './phonify';

export { toNorthAmericanPhoneNumber }

export function booleanValue(value){
	return value===true || value==="true" || value===1 || value==="1";
}

export * as filterUtil from './gc_CVA_FilterUtilities';
export * as openIntervalsUtil from './gc_CVA_OpenIntervalsUtil';
export * as manageContractsUtil from './gc_CVA_ManageContractsUtil';
export {toCurrency} from './currency';