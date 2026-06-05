import locale from '@salesforce/i18n/locale';
const DEFAULT_CURRENCY_CODE = 'USD';
const DEFAULT_CURRENCY_DISPLAY = 'narrowSymbol';

// currencyDisplay values :
// symbol : displays localized currency symbol (and country code if locale and currency code don't match)
//			(e.g. 'US $34.23' if locales don't match or '$34.23' if they do)
// narrowSymbol : shows just the symbol if locale and currency code don't match (e.g. '$34.23' instead of 'US $34.23')
// code : displays the currency code (e.g. 'USD 34.23')
// name : displays the localized currency name (e.g. '34.23 US dollars')

export function toCurrency(value, userLocale, currencyCode, currencyDisplay, amountOnly){
	if(!userLocale){
		userLocale = locale;
	}
	userLocale = userLocale.replace(/_/g, '-'); // convert en_US to en-US
	if(!currencyCode){
		currencyCode = DEFAULT_CURRENCY_CODE;
	}
	if(!currencyDisplay){
		currencyDisplay = (amountOnly) ? 'code' : DEFAULT_CURRENCY_DISPLAY;
	}
	const options = {
		style : 'currency',
		currency : currencyCode,
		currencyDisplay : currencyDisplay
	};
	const myFormatter = new Intl.NumberFormat(userLocale, options);
	let result = myFormatter.format(value);
	if(amountOnly){
		result = result.replace(currencyCode, '').trim();
	}
	return result;
}