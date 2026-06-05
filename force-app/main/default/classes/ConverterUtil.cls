public with sharing class ConverterUtil {
    
    public static String toString(Decimal value){
        String result = '';
        System.debug('The value of currency before convert '+ value );          
        if(value != null)// && userLocale == 'nl_NL'){                                          
            result = value.toPlainString();
        system.debug('The value of currency converted  '+ result);
        return result;
    }
    
    public static String toString(boolean value){
        String result = '';
        System.debug('The value of boolean before convert '+ value );          
        if(value != null && value == true){                                             
            result = 'true';
        }
        else if(value != null && value == false){
            result = 'false';
        }
        system.debug('The value of boolean converted  '+ result);
        return result;
    }
    
    public static String toString(String street, String city, String state, string country, string zip){
        String result = '';
        if (street != '' && street != null)
            result = street + ', ';
        if (city != '' && city != null)	
            result = result + city + ', ';
        if (state != '' && state != null)	
            result = result + state + ', ';
        if (country != '' && country != null)	
            result = result + country + ', ';
        if (zip != '' && zip != null)	
            result = result + zip;
        system.debug ('converted address = ' + result);
        return result;
    }
    
    public static String toString(Date value,String format) {
        String result = '';
        if(format == null){
            format = 'MM/dd/yyyy';
        }
        if(value != null && format != null){
            Datetime dTime = Datetime.newInstance(value.year(), value.month(), value.day());
            result = dTime.format(format);
        }
        return result;
    }
    //Added by Shravya Channamadhavuni for US_77009 START
    public static String toString(String value,String format) {
        String result = '';
        if(format == null){
            format = 'MM/dd/yyyy';
        }
        if(value != null && format != null){
            
            List<String> dateParts = value.split('/');
            Integer month = Integer.valueOf(dateParts[0]);
            Integer day = Integer.valueOf(dateParts[1]);
            Integer year = Integer.valueOf(dateParts[2]);           
            Date myDate = Date.newInstance(year, month, day);
            Datetime dTime = Datetime.newInstance(myDate.year(), myDate.month(), myDate.day());
            result = dTime.format(format);
        }
        return result;
    }
     //Added by Shravya Channamadhavuni for US_77009 END
    public static String toString(Datetime value,String format){
        String result = '';
        if(format == null){
            format = 'MM/dd/yyyy';
        }
        if(value != null && format != null){
            result = value.format(format);
        }
        return result;
    }
}