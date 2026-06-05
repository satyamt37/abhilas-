public class ExpiringLeasesController {
    String terminationDate;
    String hours;
    String serialNumber;
    String model;
    String assetStockNumber;
    String year;
    String dealerCode;
    String eppExpirationDate;
    String accountName;
    String accountCountry;
    String contractAddress;
    String contractState;
    String contractCity;
    String contractZip;
    String bookClassification;
    String caseStatus;
    String intentStatus;
    String subject;
    Integer hours1;
    String installedCity;
    String installedState;
    String installedCountry;
    String country;
    String installedPostalCode;
    String manufacturer;
    String productFamily;
    String eppInformation;
    
    public String getContracts(List<Contract_c__c> scopeList)
    {
        Map<Id, Contract_c__c> contractMap = new Map<Id, Contract_c__c>();
        for(Contract_c__c cs:scopeList)
        {
            if(!contractMap.containsKey(cs.id)){
                contractMap.put(cs.id, cs);
            }
        }
        Expiring_Leases_Filter__mdt custMeta =[select id, Case_Status__c, Case_Type__c, Contract_Status_Code__c, Dealer_Code__c, Product_Code__c, Product_Description__c, Product_Name__c, Regional_Office__c, Source_Database__c,Confidentiality__c,Regional_Office_1__c, Contract_Status_Code_1__c from Expiring_Leases_Filter__mdt where developername='Filters'];
        String[] contStatusCode = custMeta.Contract_Status_Code__c.split(',');
        Mapping__c assetList = [SELECT Name,Manufacturer_Mapping__c,Product_Family_Mapping__c,Case_SubType_Mapping__c,Dealer_Code_Mapping__c,Country_Code_Mapping__c FROM Mapping__c where Name = 'US'];        
        Map<Id, Asset__c> assetLocationsMap = new Map<Id, Asset__c>([SELECT Id, (SELECT Name,Install_At_Address_1__c,Install_At_City__c,Install_At_State_Province__c,Install_At_Country__c,Install_At_Zip_Postal_Code__c FROM Asset_Locations__r ORDER BY CreatedDate DESC LIMIT 1) FROM Asset__c WHERE Contract_Number__c IN :contractMap.keySet()]);
        Map<string,string> ManufacturerMapping = new Map<string,string>();
        Map<String, String> ProductFamilyMapping = new Map<String,String>();
        Map<String,String> CaseSubtypeMapping = new Map <String,String>();
        Map<String,String> DealerCodeMapping = new Map<String,String>();
        Map<String,String> CountryCodeMapping = new Map<String,String>();
        list<String> ObjectFieldMapping_Lst = assetList.Manufacturer_Mapping__c.split(';');
        list<String> productFieldMapping_Lst = assetList.Product_Family_Mapping__c.split(';');
        list<String> casesubtypefieldMapping_Lst = assetList.Case_SubType_Mapping__c.split(';');
        list<String> dealerCodeFieldMapping_Lst = assetList.Dealer_Code_Mapping__c.split(';');
        list<String> countryCodeFieldMapping_Lst = assetList.Country_Code_Mapping__c.split(';');
        for(string ManufacturerFieldMap:ObjectFieldMapping_Lst){
            ManufacturerMapping.put(ManufacturerFieldMap.substringBefore('=>'),ManufacturerFieldMap.substringAfter('=>'));
        } 
        for(string productFamilyMap : productFieldMapping_Lst)
        {
            ProductFamilyMapping.put(productFamilyMap.substringBefore('=>'),productFamilyMap.substringAfter('=>'));
        }
        for(string caseSubtypeMap : casesubtypefieldMapping_Lst)
        {
            CaseSubtypeMapping.put(caseSubtypeMap.substringBefore('=>'),caseSubtypeMap.substringAfter('=>'));
        }
        for(string dealerCodeMap : dealerCodeFieldMapping_Lst)
        {
            DealerCodeMapping.put(dealerCodeMap.substringBefore('=>'),dealerCodeMap.substringAfter('=>'));
        }
         for(string countryCodeMap : countryCodeFieldMapping_Lst)
        {
            CountryCodeMapping.put(countryCodeMap.substringBefore('=>'),countryCodeMap.substringAfter('=>'));
        }
        XmlStreamWriter w = new XmlStreamWriter();
        w.writeStartDocument('UTF-8','1.0');
        w.writeStartElement(null, 'equipment-import', null);
        w.writeAttribute(null, null, 'division-code', 'Y910');
        w.writeAttribute(null, null, 'complete-inventory', 'true');
        w.writeAttribute(null, null, 'complete-inventory-status', 'Expiring Lease');
        for(Contract_c__c a: contractMap.values())
        {
            for(Asset__c asset: a.Assets2__r)
            {
                for(Asset_Location__c assetLocationmap : assetLocationsMap.get(asset.Id).Asset_Locations__r)
                { 
                    if((a.Contract_Status__c == 'EVERGREEN' || a.Contract_Status__c == '39' || a.Contract_Status__c == '00' || a.Contract_Status__c == 'EXPIRED' || a.Contract_Status__c == 'BOOKED')||(a.Contract_Status__c.contains('EXPIRED') && a.Open_Billables__r.size()>0)){
                        if(a.CaseContracts__r.size() <= 0){
                            if(assetLocationmap.Install_At_City__c == NULL){
                                installedCity = '';
                            }
                            else
                            {
                                installedCity = String.valueOf(assetLocationmap.Install_At_City__c);
                            }
                            if(String.valueOf(assetLocationmap.Install_At_State_Province__c)== NULL){
                                installedState = '';
                            }
                            else
                            {
                                installedState = String.valueOf(assetLocationmap.Install_At_State_Province__c);
                            }
                            if(a.Country_Code__c == NULL){
                                installedCountry = '';
                            }
                            else
                            {
                                installedCountry = String.valueOf(a.Country_Code__c);
                            }
                            if(assetLocationmap.Install_At_Zip_Postal_Code__c == NULL){
                                installedPostalCode = '';
                            }
                            else
                            {
                                installedPostalCode = String.valueOf(assetLocationmap.Install_At_Zip_Postal_Code__c);
                            }
                            
                            if(a.Termination_Date__c == NULL){
                                terminationDate = '';
                            }
                            else
                            {
                                terminationDate = String.valueOf(a.Termination_Date__c);
                            }
                            
                            if(asset.Current_Hours__c == NULL)
                            {
                                hours = '';
                            }
                            else {
                                hours1 = Integer.valueOf(asset.Current_Hours__c); 
                                hours = String.valueOf(hours1);
                            }
                            
                            if(String.valueOf(asset.SerialNumber__c) == NULL)
                            {
                                serialNumber = '';
                            }
                            else {
                                serialNumber = asset.SerialNumber__c; 
                            }
                            
                            if(String.valueOf(asset.Name) == '')
                            {
                                assetStockNumber = '';
                            }
                            else {
                                assetStockNumber = asset.Name; 
                            }
                            
                            if(String.valueOf(asset.Year__c) == NULL)
                            {
                                year = '';
                            }
                            else {
                                year = asset.Year__c; 
                            }
                            
                            if(DealerCodeMapping.containsKey(asset.Dealer_Code_new__c)){
                                dealerCode = DealerCodeMapping.get(asset.Dealer_Code_new__c);
                            }
                            else {
                                dealerCode = asset.Dealer_Code_new__c; 
                            }
                            if(String.valueOf(asset.Dealer_Code_new__c) == NULL)
                            {
                                dealerCode = '';
                            }
                            if(String.valueOf(a.Account__r.Name) == '')
                            {
                                accountName = '';
                            }
                            else {
                                accountName = a.Account__r.Name; 
                            }
                            
                            if(countryCodeMapping.containsKey(assetLocationmap.Install_At_Country__c))
                            {
                                accountCountry = countryCodeMapping.get(assetLocationmap.Install_At_Country__c);
                            }
                            else {
                                accountCountry = String.valueOf(assetLocationmap.Install_At_Country__c); 
                            }
                            
                            if(String.valueOf(assetLocationmap.Install_At_Address_1__c) == NULL)
                            {
                                contractAddress = '';
                            }
                            else {
                                contractAddress = String.valueOf(assetLocationmap.Install_At_Address_1__c); 
                            }
                            
                            if(String.valueOf(assetLocationmap.Install_At_State_Province__c) == NULL)
                            {
                                contractState = '';
                            }
                            else {
                                contractState = String.valueOf(assetLocationmap.Install_At_State_Province__c); 
                            }
                            
                            if(String.valueOf(assetLocationmap.Install_At_City__c) == NULL)
                            {
                                contractCity = '';
                            }
                            else {
                                contractCity = String.valueOf(assetLocationmap.Install_At_City__c); 
                            }
                            
                            if(String.valueOf(assetLocationmap.Install_At_Zip_Postal_Code__c) == NULL)
                            {
                                contractZip = '';
                            }
                            else {
                                contractZip = String.valueOf(assetLocationmap.Install_At_Zip_Postal_Code__c); 
                            }
                            
                            subject = '';
                            intentStatus = '';
                            
                            if(asset.EPP_Expiration_Date__c == NULL)
                            {
                                eppExpirationDate = '';
                            }
                            else
                            {
                                eppExpirationDate = String.valueOf(asset.EPP_Expiration_Date__c);
                            }
                            if(a.Contract_Status__c == 'EVERGREEN')
                            {
                                CaseStatus = 'Asset Return';
                            }
                            else
                            {
                                CaseStatus = '';
                            }
                            if(String.valueOf(a.Book_Classification__c) == NULL)
                            {
                                bookClassification = '';
                            }
                            else
                            {
                                bookClassification = a.Book_Classification__c;
                            }
                            if(ManufacturerMapping.containsKey(asset.Manufacturer__c)){
                                manufacturer = ManufacturerMapping.get(asset.Manufacturer__c);
                            }
                            if(manufacturer == NULL)
                            {
                                manufacturer = '';
                            }
                            if(ProductFamilyMapping.containsKey(asset.ProductFamily__c)){
                                productFamily = ProductFamilyMapping.get(asset.ProductFamily__c);
                            }
                            else
                            {
                                productFamily = String.valueOf(asset.ProductFamily__c);
                            }
                            if(asset.ProductFamily__c == NULL)
                            {
                                productFamily = '';
                            }
                            
                            if(asset.EPP_Information__c == NULL)
                            {
                                eppInformation = '';
                            }
                            else
                            {
                                eppInformation = String.valueOf(asset.EPP_Information__c);
                            }
                            if(asset.Model__c == NULL)
                            {
                                model = '';
                            }
                            else
                            {
                                model = String.valueOf(asset.Model__c);
                            }
                             if(countryCodeMapping.containsKey(assetLocationmap.Install_At_Country__c))
                            {
                                country = countryCodeMapping.get(assetLocationmap.Install_At_Country__c);
                            }
                            else
                            {
                                country = String.valueOf(assetLocationmap.Install_At_Country__c);
                            }
                            
                            w.writeStartElement(null, 'equipment', null);
                            w.writeAttribute(null, null,'serial-number' , serialNumber);
                            w.writeAttribute(null, null,'manufacturer' , manufacturer);
                            w.writeAttribute(null, null,'product-family' , productFamily);
                            w.writeAttribute(null, null,'status' , 'Expiring Lease');
                            w.writeAttribute(null,null,'model',model);
                            w.writeAttribute(null, null,'stock-number', assetStockNumber);
                            w.writeAttribute(null, null,'model-year' , year);
                            w.writeAttribute(null, null,'hours' ,hours);
                            w.writeAttribute(null, null,'active-creation' , 'true');
                            w.writeStartElement(null, 'location', null); 
                            w.writeAttribute(null, null,'country' , country);
                            w.writeAttribute(null, null, 'state', installedState);
                            w.writeAttribute(null, null, 'city', installedCity);
                            w.writeAttribute(null, null,'postal-code' , installedpostalcode);
                            w.writeEndElement();
                            w.writeStartElement(null, 'lease-information', null);
                            w.writeAttribute(null, null,'originating-dealer-code' ,dealerCode);
                            w.writeAttribute(null, null, 'lease-type', bookClassification);
                            w.writeAttribute(null,null,'epp-coverage',eppInformation);
                            w.writeAttribute(null, null,'epp-expiration-date' , eppExpirationDate);
                            w.writeAttribute(null, null,'termination-date' , terminationDate);
                            w.writeStartElement(null, 'customer', null);
                            w.writeAttribute(null, null, 'name', accountName);
                            w.writeAttribute(null, null,'contract-address' , contractAddress);
                            w.writeAttribute(null, null,'country' , accountCountry);
                            w.writeAttribute(null, null, 'state', contractState);
                            w.writeAttribute(null, null,'city' , contractCity);
                            w.writeAttribute(null, null,'postal-code' , contractZip);
                            w.writeAttribute(null, null, 'intent', CaseStatus);  
                            w.writeAttribute(null, null, 'intent-status', intentStatus);
                            w.writeEndElement();
                            w.writeEndElement();
                            w.writeEndElement();
                        }
                        else
                        {
                            for(CaseContract__c con: a.CaseContracts__r)
                            {    
                                if((a.Contract_Status__c == 'EVERGREEN' || a.Contract_Status__c == '39' || a.Contract_Status__c == '00' || a.Contract_Status__c == 'EXPIRED' || a.Contract_Status__c == 'BOOKED')||(a.Contract_Status__c.contains('EXPIRED') && a.Open_Billables__r.size()>0)){
                                    if(assetLocationmap.Install_At_City__c == NULL){
                                        installedCity = '';
                                    }
                                    else
                                    {
                                        installedCity = String.valueOf(assetLocationmap.Install_At_City__c);
                                    }
                                    if(String.valueOf(assetLocationmap.Install_At_State_Province__c)== NULL){
                                        installedState = '';
                                    }
                                    else
                                    {
                                        installedState = String.valueOf(assetLocationmap.Install_At_State_Province__c);
                                    }
                                    if(a.Country_Code__c == NULL){
                                        installedCountry = '';
                                    }
                                    else
                                    {
                                        installedCountry = String.valueOf(a.Country_Code__c);
                                    }
                                    if(assetLocationmap.Install_At_Zip_Postal_Code__c == NULL){
                                        installedPostalCode = '';
                                    }
                                    else
                                    {
                                        installedPostalCode = String.valueOf(assetLocationmap.Install_At_Zip_Postal_Code__c);
                                    }
                                    
                                    if(a.Termination_Date__c == NULL){
                                        terminationDate = '';
                                    }
                                    else
                                    {
                                        terminationDate = String.valueOf(a.Termination_Date__c);
                                    }
                                    
                                    if(asset.Current_Hours__c == NULL)
                                    {
                                        hours = '';
                                    }
                                    else {
                                        hours1 = Integer.valueOf(asset.Current_Hours__c); 
                                        hours = String.valueOf(hours1);
                                    }
                                    
                                    if(String.valueOf(asset.SerialNumber__c) == NULL)
                                    {
                                        serialNumber = '';
                                    }
                                    else {
                                        serialNumber = asset.SerialNumber__c; 
                                    }
                                    
                                    if(String.valueOf(asset.Name) == '')
                                    {
                                        assetStockNumber = '';
                                    }
                                    else {
                                        assetStockNumber = asset.Name; 
                                    }
                                    
                                    if(String.valueOf(asset.Year__c) == NULL)
                                    {
                                        year = '';
                                    }
                                    else {
                                        year = asset.Year__c; 
                                    }
                                    
                                    if(DealerCodeMapping.containsKey(asset.Dealer_Code_new__c)){
                                        dealerCode = DealerCodeMapping.get(asset.Dealer_Code_new__c);
                                    }
                                    else {
                                        dealerCode = asset.Dealer_Code_new__c; 
                                    }
                                    if(String.valueOf(asset.Dealer_Code_new__c) == NULL)
                                    {
                                        dealerCode = '';
                                    }
                                    
                                    if(String.valueOf(a.Account__r.Name) == '')
                                    {
                                        accountName = '';
                                    }
                                    else {
                                        accountName = a.Account__r.Name; 
                                    }
                                    
                                     if(countryCodeMapping.containsKey(assetLocationmap.Install_At_Country__c))
                            {
                                accountCountry = countryCodeMapping.get(assetLocationmap.Install_At_Country__c);
                            }
                                    else {
                                        accountCountry = String.valueOf(assetLocationmap.Install_At_Country__c); 
                                    }
                                    
                                    if(String.valueOf(assetLocationmap.Install_At_Address_1__c) == NULL)
                                    {
                                        contractAddress = '';
                                    }
                                    else {
                                        contractAddress = String.valueOf(assetLocationmap.Install_At_Address_1__c); 
                                    }
                                    
                                    if(String.valueOf(assetLocationmap.Install_At_State_Province__c) == NULL)
                                    {
                                        contractState = '';
                                    }
                                    else {
                                        contractState = String.valueOf(assetLocationmap.Install_At_State_Province__c); 
                                    }
                                    
                                    if(String.valueOf(assetLocationmap.Install_At_City__c) == NULL)
                                    {
                                        contractCity = '';
                                    }
                                    else {
                                        contractCity = String.valueOf(assetLocationmap.Install_At_City__c); 
                                    }
                                    
                                    if(String.valueOf(assetLocationmap.Install_At_Zip_Postal_Code__c) == NULL)
                                    {
                                        contractZip = '';
                                    }
                                    else {
                                        contractZip = String.valueOf(assetLocationmap.Install_At_Zip_Postal_Code__c); 
                                    }
                                    
                                    if(String.valueOf(con.Case__r.Subject)== NULL)
                                    {
                                        subject = '';
                                    }
                                    else
                                    {
                                        subject = con.Case__r.Subject;
                                    } 
                                    if(String.valueOf(con.Case__r.Sub_Type_1__c)== NULL)
                                    {
                                        intentStatus = '';
                                    }
                                    else
                                    {
                                        intentStatus = con.Case__r.Sub_Type_1__c;
                                    }
                                    if(asset.EPP_Expiration_Date__c == NULL)
                                    {
                                        eppExpirationDate = '';
                                    }
                                    else
                                    {
                                        eppExpirationDate = String.valueOf(asset.EPP_Expiration_Date__c);
                                    }
                                    
                                    if(String.valueOf(a.Contract_Status__c).contains('EVERGREEN'))
                                    {
                                        CaseStatus = 'Asset Return';
                                    }
                                    if(String.valueOf(a.Book_Classification__c) == NULL)
                                    {
                                        bookClassification = '';
                                    }
                                    else
                                    {
                                        bookClassification = a.Book_Classification__c;
                                    }
                                    if(CaseSubtypeMapping.containsKey(con.Case__r.Sub_Type__c)){
                                        CaseStatus = CaseSubtypeMapping.get(con.Case__r.Sub_Type__c);
                                    }
                                    else
                                    {
                                        caseStatus = String.valueOf(con.Case__r.Sub_Type__c); 
                                    }
                                    if(con.Case__r.Sub_Type__c == NULL)
                                    {
                                        caseStatus = ''; 
                                    }                             
                                    
                                    if(ManufacturerMapping.containsKey(asset.Manufacturer__c)){
                                        manufacturer = ManufacturerMapping.get(asset.Manufacturer__c);
                                    }
                                    if(manufacturer == NULL)
                                    {
                                        manufacturer = '';
                                    }
                                    if(ProductFamilyMapping.containsKey(asset.ProductFamily__c)){
                                        productFamily = ProductFamilyMapping.get(asset.ProductFamily__c);
                                    }
                                    else
                                    {
                                        productFamily = String.valueOf(asset.ProductFamily__c);
                                    }
                                    if(asset.ProductFamily__c == NULL)
                                    {
                                        productFamily = '';
                                    }
                                    if(asset.EPP_Information__c == NULL)
                                    {
                                        eppInformation = '';
                                    }
                                    else
                                    {
                                        eppInformation = String.valueOf(asset.EPP_Information__c);
                                    }
                                    if(asset.Model__c == NULL)
                                    {
                                        model = '';
                                    }
                                    else
                                    {
                                        model = String.valueOf(asset.Model__c);
                                    }
                                    
                                     if(countryCodeMapping.containsKey(assetLocationmap.Install_At_Country__c))
                            {
                                country = countryCodeMapping.get(assetLocationmap.Install_At_Country__c);
                            }
                                    else
                                    {
                                        country = String.valueOf(assetLocationmap.Install_At_Country__c);
                                    }
                                    
                                    w.writeStartElement(null, 'equipment', null);
                                    w.writeAttribute(null, null,'serial-number' , serialNumber);
                                    w.writeAttribute(null, null,'manufacturer' , manufacturer);
                                    w.writeAttribute(null, null,'product-family' , productFamily);
                                    w.writeAttribute(null, null,'status' , 'Expiring Lease');
                                    w.writeAttribute(null,null,'model',model);
                                    w.writeAttribute(null, null,'stock-number' , assetStockNumber);
                                    w.writeAttribute(null, null,'model-year' , year);
                                    w.writeAttribute(null, null,'hours' ,hours);
                                    w.writeAttribute(null, null,'active-creation' , 'true');
                                    w.writeStartElement(null, 'location', null);
                                    w.writeAttribute(null, null,'country' , country);
                                    w.writeAttribute(null, null, 'state', installedState);
                                    w.writeAttribute(null, null, 'city', installedCity);
                                    w.writeAttribute(null, null,'postal-code' , installedpostalcode);
                                    w.writeEndElement();
                                    w.writeStartElement(null, 'lease-information', null);
                                    w.writeAttribute(null, null,'originating-dealer-code' ,dealerCode);
                                    w.writeAttribute(null, null, 'lease-type', bookClassification);
                                    w.writeAttribute(null,null,'epp-coverage',eppInformation);
                                    w.writeAttribute(null, null,'epp-expiration-date' , eppExpirationDate);
                                    w.writeAttribute(null, null,'termination-date' , terminationDate);
                                    w.writeStartElement(null, 'customer', null);
                                    w.writeAttribute(null, null, 'name', accountName);
                                    w.writeAttribute(null, null,'contract-address' , contractAddress);
                                    w.writeAttribute(null, null,'country' , accountCountry);
                                    w.writeAttribute(null, null, 'state', contractState);
                                    w.writeAttribute(null, null,'city' , contractCity);
                                    w.writeAttribute(null, null,'postal-code' , contractZip);
                                    w.writeAttribute(null, null,'intent' , caseStatus);
                                    w.writeAttribute(null, null,'intent-status' , intentStatus);
                                    w.writeEndElement();
                                    w.writeEndElement();
                                    w.writeEndElement();
                                } 
                            }  
                        }
                    }
                }
            }
        }
        w.writeEndElement();
        w.writeEndDocument();
        String payload = w.getXmlString();
        w.close();
        return payload;
        
    }
    
}