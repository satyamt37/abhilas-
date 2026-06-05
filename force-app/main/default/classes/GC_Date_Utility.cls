/**
 *  Created By      :   Rajesh Meda
 *  Created Date    :   23-JUL-2024
 *  Description     :   1) Date Utility Class With Date related helper methods.
 *                      2) Get Todays date based on Country TimeZone
 * 
 *  Description     :   Initial Implementation.
 *******************************************************************************/
public with sharing class GC_Date_Utility {
    // Add more countries and timezones as needed
    private static Map<String, String> countryToTimezoneNameMap = new Map<String, String>{
        'US' => 'America/Chicago', 
        'CA' => 'America/Toronto',
        'AU' => 'Australia/Brisbane',
        'IN' => 'Asia/Kolkata',
        'MX' => 'America/Mexico_City'
   	};
    
    //Get Todays date based on Country TimeZone
    public static Date getTodaysDateByCountry(String country) {
        // Default to US CST (America/Chicago) if Country is not in the list.
        String countryTimezoneName = countryToTimezoneNameMap.containsKey(country) ? countryToTimezoneNameMap.get(country) : countryToTimezoneNameMap.get('US');
        // Get the Country time zone
        Timezone countryTimeZone = Timezone.getTimeZone(countryTimezoneName);
        
        //Get Current DateTime based on a GMT Timezone.
        DateTime currentDateTimeInGMT = System.now();
        System.debug('Current DateTime In GMT: '+ currentDateTimeInGMT);

        //Country Time Zone Offset value in seconds based on specified date to the GMT time zone.
        Integer countryTimeZoneOffsetInSeconds = countryTimeZone.getOffset(currentDateTimeInGMT)/1000;
        System.debug('Country Time Offset in Seconds Compared to GMT Time: '+ countryTimeZoneOffsetInSeconds);

        //Get Country Current DateTime by adding Country Offset Time in Seconds to Current DateTime in GMT.
        DateTime currentDateTimeInCountry = currentDateTimeInGMT.addSeconds(countryTimeZoneOffsetInSeconds);
        
        System.debug('currentDateTimeInCountry: '+currentDateTimeInCountry);

        //Convert into Country date
        Date countryTodayDate = currentDateTimeInCountry.dateGMT();
        System.debug('Today date in ' + country + ' is:' + countryTodayDate);
        return countryTodayDate;
    }
}