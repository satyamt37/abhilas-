@isTest
public without sharing class DnB_Batch_UT {
    private class Mock implements HttpCalloutMock {
        String leadId;
        string jobType;
        public HTTPResponse respond(HTTPRequest req) {
            if (req.getEndpoint().contains('DnBJobStatus')) {
                HTTPResponse res = new HTTPResponse();
                res.setBody('{ "transactionDetail": { "transactionID": "rrt-05f1a3b5d50371dc4-b-ea-55073-26787073-15", "transactionTimestamp": "2025-05-29T16:03:22.569Z" }, "requestDetail": {"jobID": "da2d1436-0d25-4ec5-9881-64e0ad48b9c1"}, "information": { "code": "60104", "message": "Processed" }, "jobID": "da2d1436-0d25-4ec5-9881-64e0ad48b9c1", "outputDetail": { "contentURL": "https://dp-prod-multi-request.s3.amazonaws.com/multi-request-uploads-1-21-1/1-24-16/264869541/response/da2d1436-0d25-4ec5-9881-64e0ad48b9c1/Test5.csv?X-Amz-Security-Token=IQoJb3JpZ2luX2VjEOD%2F%2F%2F%2F%2F%2F%2F%2F%2F%2FwEaCXVzLWVhc3QtMSJIMEYCIQDLRRR%2BqghQ0IXSOUW49b9vSBVFztv0U10YG0TcUYhAhQIhAIaNWmv0iT1zAdG7LU1CAd7PsV%2F%2BRO3SMYCJpKdHUGwcKrwFCJn%2F%2F%2F%2F%2F%2F%2F%2F%2F%2FwEQBBoMOTk5NDE4MzQ0NDg3IgxsxD1swa88yN8MBNQqkAVfJmQmFKYnDO2YvkPw2bscUdtNW70jrDQs0XPI2wOUWROysYhl0%2Fp%2BOhCM59hRANaXg17HwXNeoQZC%2FrrbU1FeTmMYhKsrJIoVNRlvuuTYdflU01iF4X8Cna5BK%2BgnVA0sI%2BzQoSi0ccmu%2BctK4qD1S%2F4i%2FsTsNHnXoj5wsuT%2B4NiJ0aFqAzWwTRzAxLujYi0ZRDXMZuZ00v75GLKLc9N4msAzpurVX%2FDuPOJKkVIfh%2BGpX22Z0%2B5YIUd8v3zypn7YfrsKvBEAH%2FCy6Tq0N70HKOcAsi3lrZy%2BdvMulHjUkm%2FeQwyqwOszQuvQdgab4jPJl0yaMKKBC1aa%2F7L7zG5LJNYKpkUWGNGqw9qvQoRLmC7yFOAlHjcOZj%2BdxGCANIECysbbanKBnj%2BCLG8HUUExOIHM1ei1s7fy8FqBV8EfxowHzTncy41zchWt0GzB1QTB1a6vJ%2Be6UTtsv8nfzHppcX3E2ngTINVbS6Bw5Z0Gu4D7tgPvOuwWpTfsuQWiAxeAdOYy63TvaQ20Aqr3fQKHL3Voko3rTjEDsCPNdCAdfJ0lUGWDFFHrKSRpu1OmjfJpxWXu2JbEExSF6e0QEBz73FsmEGqlj8QCnjoYYxMHs%2BLFXCYL8LtJr6SyQ76RVKVARBC54eQe6XE8OD4xazNOPJlmu0dEz6JzmQEQ3V%2FsMSt6QntKp1Kn6fmagnfk4Vv4M9qFU49ZFVfhxzQtB14xYcvt4A9WxrrgoF9BxsSUNcQ6B89j1NVahb6CDTBLxwZovNiAstKPXXtMtM4Z%2BU1LUSSs0sQfnkndzV0gScNQjw9YX0pqZottgI5QfI63jm8k6DymJ0ePUHPlPxnRaaAd9X4p6rSZS2UVSKbjxoHl4DD0%2F67BBjqwAValcVS6bO7YLY4%2BBvEKam%2BF0%2B6Vy1zY0Ax1%2BJ82FmQ1e7elneIUA1GTFHlzUiiUf8o9sbAm47TRiQOhREMFZhf%2Btx8c3LooK4hdXFlLkGVdYRcSQrmmbVqdjFKV0bnZCNE6bXNWJhF3CxaIEJrpFPbGkZfAHCEIcjU%2BO6FACe6xEYNZwo9blq2zFQTu2RkwQWnGSdKrCs5IB0matGaBo1fbwEmC0CkNG9r8GRm37aQj&X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Date=20250520T002603Z&X-Amz-SignedHeaders=host%3Bx-amz-server-side-encryption-customer-algorithm%3Bx-amz-server-side-encryption-customer-key%3Bx-amz-server-side-encryption-customer-key-md5&X-Amz-Expires=86400&X-Amz-Credential=ASIA6RMPZWQTYON7QYYX%2F20250520%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Signature=66b581cf99aca312c7f8cb56c6553db47a87fcb15214f9b02822e5f88390372f", "urlMethod": "GET", "urlExpirationTimestamp": "2025-05-21T00:26:04.000Z" } }');
                res.setStatusCode(200);
                return res;
            } else if (req.getEndpoint().contains('DnBJobSubmit')) {
                HTTPResponse res = new HTTPResponse();
                res.setBody('{ "transactionDetail": { "transactionID": "rrt-0aac4f02d964a6461-d-ea-55619-33382989-66", "transactionTimestamp": "2025-06-02T16:32:47.977Z" }, "information": { "code": "60100", "message": "Multi process job accepted. Please check status and proceed", "url": "https://plus.dnb.com/v2/multiprocess/jobStatus/e5a2abb0-15c1-4d1a-9ebb-ddd4938fc431", "method": "GET" }, "jobID": "e5a2abb0-15c1-4d1a-9ebb-ddd4938fc431", "jobSubmissionDetail": { "contentURL": "https://dp-prod-multi-request.s3.amazonaws.com/multi-request-uploads-1-21-1/1-24-16/264869541/request/e5a2abb0-15c1-4d1a-9ebb-ddd4938fc431/Test5.csv?X-Amz-Security-Token=IQoJb3JpZ2luX2VjECgaCXVzLWVhc3QtMSJIMEYCIQDvEJ5kU9wTHtxKajEiMurYVeDUnNiHOl17K9ABaHJklwIhAPi69%2Bvhowl8lMlW4y%2F8U91CubTL%2FC5toAAFa4efDDFwKrwFCPH%2F%2F%2F%2F%2F%2F%2F%2F%2F%2FwEQBBoMOTk5NDE4MzQ0NDg3Igy9UkNboWn1P%2Fz53KMqkAWqA2nQIsS8A2dKIMrhYDk3ESt%2BIqmWqPk4kQFKUmk00j1ayVrRj9tztx6gm9FE5qJwo5vf5J58F3K1wIhQzBV3ZmxxB%2FFCejGK1RUyl%2FdAWJS3LtsC0jBBNG%2B%2F3D2mrVnaRNAAurotYVbxD8yW03ulKzF4EAo%2FBW7FTemqZINnkpt3yww747M0WlpFS05K6u5lUxVwRn7IM08YH%2FfDIKv2xMhWejUQdaJW4popfJwXLzfhqgrw8vgftZYxwZVccL%2BXnzv%2F1GIzRVhgEpHNyDFoh4OINRkbuB9e1UY7LnOwwyiDkLtp9XS99DRRt1mHk9sBw%2BHL0QIHtBQd5LYHgyq0P52g%2BVG%2F6aUhTo1mP%2BqKsBCkRIkoc8trLvUaPd6uZAlnvzxL%2BZp1GjS6WxNu%2BBUxu4z7kvJtw%2Bvs8hxeoMwVmU2vlic99K4Dbuc57gh4jDuPNbZYFnBSoBr2W7p%2BRsdNcyq%2F1Z6q95%2Bsrbn4zMuwSjcXTTBc6Eez4Svl9DnucOdHo%2BHKSzmbLrM02GQm4pi2SYzNx4FA%2BLdsdSTeCV%2Fh52zz%2BG%2FSlgnBdMMU2u9FN4Ni6suHqDsYoq6J01jWeR1%2BC6QFC8%2B9SxY3AjwoLC1NWRTBkNHSc2Q5lFBFYaJHus4Y05aUTZlyb5qP3Cu2uZrEy3eMtSUlYite5%2BMcJ%2FHo4vbx%2FzqBcc6YvjFDCFdvQfg%2BA9%2FEdV6q3Yj707Wrt6L2YuLm%2FYsZ4pfImjs5dk51nMSDC2jzx860YMkH2YKoNX5HO3myBNTjtmQI%2Fcuix9%2FAN%2FbZm%2BudL665VVbzFZWkQ3lg1BxK2yT6%2BRJTF%2FK8%2F1a2RVlspD867MqEQ9HHRBQIjkNmcT6FWyvFl1veWyCAUTCpg%2FfBBjqwAeM%2BLEi2lqr8mLJUOnSsW9FYaU8UxHx4%2BqEEnZ41hyBsZR3eTkIpQV3cE%2B8h3wCHioInd53vJkaEUMy3U37w%2FaOnNuI0E4GLwTXQG5N6v%2FDxQwcowC24azjGUXXb9PEb0bTldXHkMXynpegoMe8J5DANxSPL6hxLMuu1prlmTBZJSn6ZeXq05FqGIHqQC6hTfNpqUnTtHrd%2BGqr0hP%2Bcb3k1YvagrEtCK%2Bilj0ShDIq%2B&X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Date=20250602T163248Z&X-Amz-SignedHeaders=host%3Bx-amz-server-side-encryption-customer-algorithm%3Bx-amz-server-side-encryption-customer-key%3Bx-amz-server-side-encryption-customer-key-md5&X-Amz-Expires=86400&X-Amz-Credential=ASIA6RMPZWQTSNVHUZFC%2F20250602%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Signature=04956426d96b830ecb889521b0ab57aaf5cdafacf5dc76819ecfe58047fc982a", "urlMethod": "PUT", "urlExpirationTimestamp": "2025-06-03T16:32:48.008Z" }, "requestDetail": { "processVersion": "v1", "inputFileName": "Test5.csv", "jobParameters": {"confidenceLowerLevelThresholdValue": 7}, "processId": "extmatch", "productId": "aasgbr", "versionId": "v1" } }');
                res.setStatusCode(200);
                return res;
            } else if (req.getEndpoint().contains('multi-request-uploads')){
                HTTPResponse res = new HTTPResponse();
                if(jobType == 'gbr') 
                    res.setBody(leadId+',200,{"transactionDetail":{"transactionID":"rrt-0cbd463a9eccc316d-c-ea-55581-30241998-363","transactionTimestamp":"2025-06-02T17:57:23.128Z","inLanguage":"en-US","serviceVersion":"1"},"inquiryDetail":{"name":"Gardens of Prestige Ltd","address":{"countryISOAlpha2Code":"CA","addressLocality":"New Lowell","addressRegion":"ON","postalCode":"","streetAddressLine":{"line1":"Sunnidale Concession 2 Rd"}},"telephoneNumber":"7057252387","email":"tim@gardensofprestige.ca","productID":"aasgbr","productVersion":"v1"},"candidatesMatchedQuantity":1,"matchDataCriteria":"Name and Address Lookup","matchCandidates":[{"displaySequence":1,"organization":{"duns":"200372618","websiteAddress":[],"dunsControlStatus":{"operatingStatus":{"description":"Active","dnbCode":9074},"isMailUndeliverable":false},"primaryName":"Gardens Of Prestige Ltd","tradeStyleNames":[],"telephone":[{"telephoneNumber":"7054244202","isUnreachable":false}],"primaryAddress":{"addressCountry":{"isoAlpha2Code":"CA","name":"Canada"},"addressLocality":{},"addressRegion":{"name":null,"abbreviatedName":"ON"},"postalCode":null,"postalCodeExtension":null,"streetAddress":{}},"mailingAddress":{"addressCountry":{"isoAlpha2Code":"CA","name":"Canada"},"addressLocality":{"name":"NEW LOWELL"},"addressRegion":{"name":null,"abbreviatedName":"ON"},"postalCode":"L0M 1N0","postalCodeExtension":null,"streetAddress":{}},"registrationNumbers":[],"mostSeniorPrincipals":[{"fullName":"TIM  MEIJS"}],"isStandalone":true,"corporateLinkage":{}},"matchQualityInformation":{"confidenceCode":8,"matchGrade":"AZZAAZFZZAA","matchGradeComponentsCount":11,"matchGradeComponents":[{"componentType":"Name","componentRating":"A"},{"componentType":"Street Number","componentRating":"Z"},{"componentType":"Street Name","componentRating":"Z"},{"componentType":"City","componentRating":"A"},{"componentType":"State","componentRating":"A"},{"componentType":"PO Box","componentRating":"Z"},{"componentType":"Phone","componentRating":"F"},{"componentType":"Postal Code","componentRating":"Z"},{"componentType":"Density","componentRating":"Z"},{"componentType":"Uniqueness","componentRating":"A"},{"componentType":"Sic","componentRating":"A"}],"matchDataProfile":"0096980400960099000098009998","matchDataProfileComponentsCount":14,"matchDataProfileComponents":[{"componentType":"Name","componentValue":"00"},{"componentType":"Street Number","componentValue":"96"},{"componentType":"Street Name","componentValue":"98"},{"componentType":"City","componentValue":"04"},{"componentType":"State","componentValue":"00"},{"componentType":"PO Box","componentValue":"96"},{"componentType":"Phone","componentValue":"00"},{"componentType":"Postal Code","componentValue":"99"},{"componentType":"DUNS","componentValue":"00"},{"componentType":"SIC","componentValue":"00"},{"componentType":"Density","componentValue":"98"},{"componentType":"Uniqueness","componentValue":"00"},{"componentType":"National ID","componentValue":"99"},{"componentType":"URL","componentValue":"98"}],"nameMatchScore":100.0}}],"cleanseAndStandardizeInformation":{},"embeddedProduct":{"productVersion":"1","productID":"aasgbr","organization":{"dunsControlStatus":{"operatingStatus":{"description":"Active","dnbCode":9074}},"duns":"200372618","dnbAssessment":{"globalBusinessRanking":{"scoreDate":"2025-05-14","rawScore":1299.0,"predictiveSegment":{"segment":15},"dataDepth":{"indicator":"G","assessment":{"description":"Thick Trade Only","dnbCode":32480}},"scoreCommentary":[{"description":"Limited business activity signals reported in the past 12 months","dnbCode":26165},{"description":"Absence of information on ownership of facilities","dnbCode":26159},{"description":"Limited or no payment references reported in the last 3-6 months","dnbCode":28748}]}},"corporateLinkage":{},"primaryAddress":{"language":{},"addressCountry":{"name":"Canada","isoAlpha2Code":"CA"},"continentalRegion":{"name":"North America"},"addressLocality":{},"minorTownName":null,"addressRegion":{},"addressCounty":{},"postalCode":null,"postalCodePosition":{},"streetNumber":null,"streetName":null,"streetAddress":{},"postOfficeBox":{}},"primaryName":"Gardens Of Prestige Ltd","isStandalone":true},"inLanguage":"en-US"}}');
                else
                    res.setBody(leadId+',200,{"transactionDetail":{"transactionID":"rrt-0cbd463a9eccc316d-c-ea-55581-30259731-349","transactionTimestamp":"2025-06-02T18:07:23.908Z","inLanguage":"en-US","serviceVersion":"1"},"inquiryDetail":{"duns":"97852595","productID":"cmpelf","productVersion":"v1"},"candidatesMatchedQuantity":1,"matchDataCriteria":"DUNS Number Lookup","matchCandidates":[{"displaySequence":1,"organization":{"duns":"097852595","websiteAddress":[],"dunsControlStatus":{"operatingStatus":{"description":"Active","dnbCode":9074},"isMailUndeliverable":false},"primaryName":"The Klean Team","tradeStyleNames":[],"telephone":[{"telephoneNumber":"7575931446","isUnreachable":false}],"primaryAddress":{"addressCountry":{"isoAlpha2Code":"US","name":"United States"},"addressLocality":{"name":"Newport News"},"addressRegion":{"name":null,"abbreviatedName":"VA"},"postalCode":"23608","postalCodeExtension":"3919","streetAddress":{"line1":"498 Crescent Way APT 194","line2":null}},"mailingAddress":{"addressCountry":{"isoAlpha2Code":"US","name":"United States"},"addressLocality":{"name":"NEWPORT NEWS"},"addressRegion":{"name":null,"abbreviatedName":"VA"},"postalCode":"23612","postalCodeExtension":null,"streetAddress":{"line1":"PO BOX 120296","line2":null}},"registrationNumbers":[],"mostSeniorPrincipals":[{"fullName":"TIFFANY  SPENCERJORDAN"}],"isStandalone":true,"corporateLinkage":{}},"matchQualityInformation":{"confidenceCode":10,"matchGrade":"AAAAAAAAAAA","matchGradeComponentsCount":11,"matchGradeComponents":[{"componentType":"Name","componentRating":"A"},{"componentType":"Street Number","componentRating":"A"},{"componentType":"Street Name","componentRating":"A"},{"componentType":"City","componentRating":"A"},{"componentType":"State","componentRating":"A"},{"componentType":"PO Box","componentRating":"A"},{"componentType":"Phone","componentRating":"A"},{"componentType":"Postal Code","componentRating":"A"},{"componentType":"Density","componentRating":"A"},{"componentType":"Uniqueness","componentRating":"A"},{"componentType":"Sic","componentRating":"A"}],"matchDataProfile":null,"matchDataProfileComponentsCount":null,"matchDataProfileComponents":[],"nameMatchScore":0.0}}],"cleanseAndStandardizeInformation":{},"embeddedProduct":{"productVersion":"1","productID":"cmpelf","organization":{"businessEntityType":{"description":"Corporation","dnbCode":451},"duns":"097852595","incorporatedDate":null,"activities":[{"description":"Building maintenance services","language":{"description":"US English","dnbCode":331}}],"controlOwnershipType":{},"primaryName":"The Klean Team","defaultCurrency":"USD","startDate":"2018","formerPrimaryNames":[],"registrationNumbers":[{"registrationNumber":"S7361563","typeDescription":"Business Registration Number (US)","typeDnBCode":12444}],"summary":[],"controlOwnershipDate":"2018","isStandalone":true,"legalForm":{"registrationLocation":{"addressRegion":"VA"}},"telephone":[{"telephoneNumber":"7575931446","isdCode":"1","isUnreachable":false}],"dunsControlStatus":{"operatingStatus":{"description":"Active","dnbCode":9074},"isMarketable":true,"isMailUndeliverable":false,"isTelephoneDisconnected":false,"isDelisted":false,"subjectHandlingDetails":[],"fullReportDate":"2023-10-26"},"socioEconomicInformation":{"isMinorityOwned":null,"minorityOwnedCertifiedDate":null,"isSmallBusiness":true,"smallBusinessOwnedCertifiedDate":null,"isFemaleOwned":null,"femaleOwnedCertifiedDate":null,"isLabourSurplusArea":null,"labourSurplusAreaCertifiedDate":null,"is8AFirm":null,"8AFirmCertifiedDate":null,"isDisadvantagedBusiness":null,"ownershipEthnicityType":[],"isDisabledOwned":null,"isVeteranOwned":null,"isVietnamVeteranOwned":null},"fax":[],"franchiseOperationType":{"description":"Franchisee owned","dnbCode":10888},"corporateLinkage":{},"isAgent":null,"thirdPartyFinancials":{},"thirdPartyAssessment":[],"isImporter":null,"banks":[],"isExporter":null,"mostSeniorPrincipals":[{"givenName":"TIFFANY","middleName":"SPENCER","familyName":"JORDAN","fullName":"TIFFANY SPENCER JORDAN","namePrefix":null,"nameSuffix":null,"identificationNumber":null,"gender":{},"jobTitles":[{"title":"Principal"}],"positions":[],"managementResponsibilities":[{"description":"Principal","mrcCode":"B1R2"}]}],"currentPrincipals":[],"dnbAssessment":{"marketingRiskClass":{"description":"Moderate","dnbCode":10926},"historyRating":{},"marketingSegmentationCluster":12},"financials":[{"financialStatementToDate":"2024-09-26","financialStatementDuration":null,"informationScopeDescription":"Consolidated","informationScopeDnBCode":9067,"reliabilityDescription":"Modelled","reliabilityDnBCode":9094,"unitCode":"SingleUnits","accountantName":null,"yearlyRevenue":[{"value":61654.0,"currency":"USD","trend":[]}],"netProfitLoss":[],"netWorth":[]}],"stockExchanges":[],"operations":[{"description":"Provides building cleaning or maintenance services."}],"mailingAddress":{"language":{"description":"US English","dnbCode":331},"addressCountry":{"name":"United States","isoAlpha2Code":"US"},"continentalRegion":{"name":"North America"},"addressLocality":{"name":"NEWPORT NEWS"},"minorTownName":null,"addressRegion":{"name":"Virginia","abbreviatedName":"VA"},"addressCounty":{},"postalCode":"23612","postalCodePosition":{"description":"Postal Code presented after Territory name","dnbCode":33741},"postalRoute":"C037","streetNumber":null,"streetName":null,"streetAddress":{"line1":"PO Box 120296","line2":null},"postOfficeBox":{"postOfficeBoxNumber":"120296","typeDescription":"Post Office Box (Supplied by public Post Office authority.)","typeDnBCode":120}},"tradeStyleNames":[],"numberOfEmployees":[{"value":2,"minimumValue":null,"maximumValue":null,"employeeFiguresDate":"2024-09-26","informationScopeDescription":"Consolidated","informationScopeDnBCode":9067,"reliabilityDescription":"Modelled","reliabilityDnBCode":9094,"employeeCategories":[],"trend":[]},{"value":2,"minimumValue":null,"maximumValue":null,"employeeFiguresDate":"2024-09-26","informationScopeDescription":"Individual","informationScopeDnBCode":9066,"reliabilityDescription":"Modelled","reliabilityDnBCode":9094,"employeeCategories":[]}],"websiteAddress":[],"registeredAddress":{},"numberOfEmployeesHistory":[],"capitalDetails":[],"primaryAddress":{"language":{},"addressCountry":{"name":"United States","isoAlpha2Code":"US","fipsCode":"US"},"continentalRegion":{"name":"North America"},"addressLocality":{"name":"Newport News"},"minorTownName":null,"addressRegion":{"name":"Virginia","abbreviatedName":"VA","fipsCode":"51"},"addressCounty":{"name":"Newport News City","fipsCode":"700"},"postalCode":"23608-3919","postalCodePosition":{},"streetNumber":null,"streetName":null,"streetAddress":{"line1":"498 Crescent Way APT 194","line2":null},"postOfficeBox":{},"latitude":37.132454,"longitude":-76.527532,"geographicalPrecision":{"description":"Street Address Centroid","dnbCode":30257},"isRegisteredAddress":false,"isResidentialAddress":true,"statisticalArea":{"cbsaName":"Virginia Beach-Norfolk-Newport News VA-NC","cbsaCode":"47260","economicAreaOfInfluenceCode":"173","populationRank":{"rankNumber":"7","rankDnBCode":10959,"rankDescription":"100,000 to 249,999"}},"locationOwnership":{"description":"Occupies","dnbCode":3921},"premisesArea":{"measurement":2207.0,"unitDescription":"Square Feet","unitDnBCode":3848,"reliabilityDescription":"Modelled","reliabilityDnBCode":9094},"isManufacturingLocation":null,"congressionalDistricts":[{"district":"03"}]},"competitors":[],"industryCodes":[{"code":"561720","description":"Janitorial Services","typeDescription":"North American Industry Classification System 2022","typeDnBCode":37788,"priority":1},{"code":"21","description":"Building and Dwelling Services","typeDescription":"D&B Hoovers Industry Classification","typeDnBCode":35912,"priority":1},{"code":"7349","description":"Building maintenance services","typeDescription":"US Standard Industry Code 1987 - 4 digit","typeDnBCode":399,"priority":1},{"code":"73490000","description":"Building maintenance services, nec","typeDescription":"D&B Standard Industry Code","typeDnBCode":3599,"priority":1},{"code":"I","description":"Services","typeDescription":"D&B Standard Major Industry Code","typeDnBCode":24657,"priority":1},{"code":"8110","description":"Combined facilities support activities","typeDescription":"NACE Revision 2","typeDnBCode":29104,"priority":1}]},"inLanguage":"en-US"}}');
                res.setStatusCode(200);
                return res;
            } else if(req.getEndpoint().contains('cmpelf')){
                HTTPResponse res = new HTTPResponse();
                res.setBody('{"transactionDetail":{"transactionID":"rrt-0d75fb0affb47e759-c-ea-18805-419330827-3_1569","transactionTimestamp":"2021-04-07T13:08:31.560Z","inLanguage":"en-US","productID":"cmpelf","productVersion":"1"},"inquiryDetail":{"productVersion":"v1","productID":"cmpelf","duns":"755769184"},"organization":{"duns":"755769184","dunsControlStatus":{"operatingStatus":{"description":"Active","dnbCode":9074},"isMarketable":true,"isMailUndeliverable":false,"isTelephoneDisconnected":false,"isDelisted":false,"subjectHandlingDetails":[],"fullReportDate":"2021-03-05"},"primaryName":"AMIT METALS PTY. LTD.","summary":[],"tradeStyleNames":[],"formerPrimaryNames":[],"defaultCurrency":"AUD","websiteAddress":[{"url":"www.lhi-re.com.au","domainName":"lhi-re.com.au"}],"telephone":[{"telephoneNumber":"387722440","isdCode":"61","isUnreachable":false}],"fax":[],"primaryAddress":{"language":{"description":"English","dnbCode":39},"addressCountry":{"name":"Australia","isoAlpha2Code":"AU","fipsCode":"AS"},"continentalRegion":{"name":"Asia Pacific"},"addressLocality":{"name":"DOVETON"},"minorTownName":null,"addressRegion":{"name":"VICTORIA","abbreviatedName":"VIC","fipsCode":null},"addressCounty":{},"postalCode":"3177","postalCodePosition":{},"streetNumber":null,"streetName":null,"streetAddress":{"line1":"33 GREEN ST","line2":null},"postOfficeBox":{},"latitude":-37.81667,"longitude":145.06667,"geographicalPrecision":{"description":"Town Centroid","dnbCode":30252},"isRegisteredAddress":false,"isResidentialAddress":null,"statisticalArea":{},"locationOwnership":{},"premisesArea":{},"isManufacturingLocation":null,"congressionalDistricts":[]},"registeredAddress":{"language":{"description":"English","dnbCode":39},"addressCountry":{"name":"Australia","isoAlpha2Code":"AU"},"addressLocality":{"name":"CARLTON"},"minorTownName":null,"addressRegion":{"name":"VICTORIA","abbreviatedName":"VIC"},"addressCounty":{},"postalCode":"3053","postalCodePosition":{},"streetNumber":null,"streetName":null,"streetAddress":{"line1":"208 ELGIN STREET","line2":null,"line3":null,"line4":null},"postOfficeBox":{}},"mailingAddress":{},"stockExchanges":[],"thirdPartyAssessment":[],"registrationNumbers":[{"registrationNumber":"58124577653","typeDescription":"Business Number (AU)","typeDnBCode":17891},{"registrationNumber":"124577653","typeDescription":"Company Number (AU)","typeDnBCode":1335}],"industryCodes":[{"code":"423930","description":"Recyclable Material Merchant Wholesalers","typeDescription":"North American Industry Classification System 2017","typeDnBCode":30832,"priority":1},{"code":"1964","description":"Recyclable Material Wholesalers","typeDescription":"D&B Hoovers Industry Code","typeDnBCode":25838,"priority":1},{"code":"5093","description":"Whol scrap/waste material","typeDescription":"US Standard Industry Code 1987 - 4 digit","typeDnBCode":399,"priority":1},{"code":"50930000","description":"Scrap and waste materials","typeDescription":"D&B Standard Industry Code","typeDnBCode":3599,"priority":1},{"code":"F","description":"Wholesale Trade","typeDescription":"D&B Standard Major Industry Code","typeDnBCode":24657,"priority":1},{"code":"4677","description":"Wholesale of waste and scrap","typeDescription":"NACE Revision 2","typeDnBCode":29104,"priority":1}],"activities":[{"description":"WHOLESALE SCRAP METAL","language":{"description":"English","dnbCode":39}}],"startDate":"2007-03-23","incorporatedDate":"2007-03-23","businessEntityType":{"description":"Corporation","dnbCode":451},"legalForm":{},"controlOwnershipDate":null,"controlOwnershipType":{"description":"Privately owned","dnbCode":9058},"operations":[],"isAgent":false,"isImporter":null,"isExporter":null,"numberOfEmployees":[{"value":2,"minimumValue":null,"maximumValue":null,"employeeFiguresDate":"2020","informationScopeDescription":"Individual","informationScopeDnBCode":9066,"reliabilityDescription":"Estimated","reliabilityDnBCode":9093,"employeeCategories":[]}],"numberOfEmployeesHistory":[],"financials":[{"financialStatementToDate":"2015","financialStatementDuration":null,"informationScopeDescription":"Individual","informationScopeDnBCode":9066,"reliabilityDescription":"Modelled","reliabilityDnBCode":9094,"unitCode":"Single Units","accountantName":null,"yearlyRevenue":[{"value":1.5E12,"currency":"AUD","trend":[]},{"value":1308150.0,"currency":"USD"}],"netProfitLoss":[],"netWorth":[]}],"thirdPartyFinancials":{},"banks":[],"mostSeniorPrincipals":[{"givenName":null,"middleName":null,"familyName":null,"fullName":"AMIT PURDHANI","namePrefix":null,"nameSuffix":null,"identificationNumber":null,"gender":{},"jobTitles":[],"positions":[],"managementResponsibilities":[]}],"currentPrincipals":[{"givenName":"AMIT","middleName":null,"familyName":"PURDHANI","fullName":"AMIT PURDHANI","namePrefix":null,"nameSuffix":null,"identificationNumber":null,"gender":{},"jobTitles":[{"title":"Director"}],"positions":[{"description":"Director","dnbCode":88}],"managementResponsibilities":[{"description":"Director","mrcCode":"Z699"}]},{"givenName":"AMIT","middleName":null,"familyName":"PURDHANI","fullName":"AMIT PURDHANI","namePrefix":null,"nameSuffix":null,"gender":{},"jobTitles":[{"title":"Secretary"}],"positions":[{"description":"Secretary","dnbCode":6047}],"managementResponsibilities":[{"description":"Secretary","mrcCode":"A1B2"}]}],"socioEconomicInformation":{},"isStandalone":true,"corporateLinkage":{},"competitors":[],"franchiseOperationType":{},"capitalDetails":[{"capitalType":{"description":"Paid Up","dnbCode":1018},"startDate":null,"capitalAmount":{"value":10.0,"currency":"AUD"}}],"dnbAssessment":{"marketingRiskClass":{},"historyRating":{"description":"Clear","dnbCode":9078},"marketingSegmentationCluster":null}}}');
                res.setStatusCode(200);
                return res;
            }else if(req.getEndpoint().contains('token')){
                HTTPResponse res = new HTTPResponse();
                res.setBody('{"access_token":"0Unoes7bMI66Rb41096a2T751v93","expiresIn":86400}');
                res.setStatusCode(200);
                return res;
            }else {
                System.debug('~~~ endpoint test class: '+req.getEndpoint());
                //System.assert(false, 'unexpected endpoint ' + req.getEndpoint());
                return null;
            }
        }
    }
   /* @TestSetup
    static void setupLeads(){
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('Marketing Automation Lead').getRecordTypeId();
        list<lead> leads = new list<lead>();
        TA_Country__c us = new TA_Country__c();
        TA_Country__c au = new TA_Country__c();
        us.name = 'US';
        us.country_code__c = 'US';
        au.name = 'Australia';
        au.country_code__c = 'AU';
        list<TA_Country__c> countrylist = new list<TA_Country__c>();
        countryList.add(us);
        countryList.add(au);
        insert countryList;
        State_or_Territory__c pa = new State_or_Territory__c();
        pa.name = 'Pennsylvania';
        pa.Abbreviation__c = 'PA';
        pa.country__c = us.id;
        State_or_Territory__c nsw = new State_or_Territory__c();
        nsw.name = 'New South Wales';
        nsw.Abbreviation__c = 'NSW';
        nsw.country__c = au.id;
        list<State_or_Territory__c> stateList = new list<State_or_Territory__c>();
        stateList.add(nsw);
        stateList.add(pa);
        insert stateList;
        Lead newlead = new lead();
        //newlead.name = 'test'+i;
        
        newlead.country = 'AU';
        newlead.state = 'NSW';
        
        newlead.country = 'USA';
        newlead.state = 'PA';
        
        newlead.company = 'test company';
        newlead.lastname = 'last';
        newlead.firstname = 'first';
        newlead.division__c = 'BCP';
        newlead.street = 'street';
        newlead.city = 'city';
        newlead.phone = '12345';
        newlead.email = 'test@test.com';
        
        newlead.postalCode = 'postal';
        newlead.RecordTypeId = leadRecordTypeId;
        Enable_Triggers__c setting = new Enable_Triggers__c(
            Name = 'LeadTrigger',
            Disable__c = true
        );
        //insert setting;
        //insert newlead;
    }*/
    static testmethod void testBatch() {
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('Marketing Automation Lead').getRecordTypeId();
        list<lead> leads = new list<lead>();
        TA_Country__c us = new TA_Country__c();
        TA_Country__c au = new TA_Country__c();
        us.name = 'US';
        us.country_code__c = 'US';
        au.name = 'Australia';
        au.country_code__c = 'AU';
        list<TA_Country__c> countrylist = new list<TA_Country__c>();
        countryList.add(us);
        countryList.add(au);
        insert countryList;
        State_or_Territory__c pa = new State_or_Territory__c();
        pa.name = 'Pennsylvania';
        pa.Abbreviation__c = 'PA';
        pa.country__c = us.id;
        State_or_Territory__c nsw = new State_or_Territory__c();
        nsw.name = 'New South Wales';
        nsw.Abbreviation__c = 'NSW';
        nsw.country__c = au.id;
        list<State_or_Territory__c> stateList = new list<State_or_Territory__c>();
        stateList.add(nsw);
        stateList.add(pa);
        insert stateList;
        for (integer i = 0; i <25; i++){
            Lead newlead = new lead();
            //newlead.name = 'test'+i;
            if(i<12){
                newlead.country = 'AU';
                newlead.state = 'NSW';
            }else{
                newlead.country = 'USA';
                newlead.state = 'PA';
            }
            newlead.company = 'test company'+i;
            newlead.lastname = 'last'+i;
            newlead.firstname = 'first'+i;
            newlead.division__c = 'BCP';
            newlead.street = 'street';
            newlead.city = 'city';
            newlead.phone = '12345';
            newlead.email = 'test@test.com';
            
            newlead.postalCode = 'postal';
            newlead.RecordTypeId = leadRecordTypeId;
            leads.add(newlead);
        }
        Enable_Triggers__c setting = new Enable_Triggers__c(
            Name = 'LeadTrigger',
            Disable__c = true
        );
        insert setting;

        Test.setMock(HttpCalloutMock.class, new Mock());
        test.starttest();
            insert (leads);
            DnB_MultiProcess_API callout = new DnB_MultiProcess_API(leads);
            database.executebatch(callout, 25);
        test.stoptest();
        system.debug('test result = ' + leads[0].dnb_error__c);
        system.assertequals(leads[0].dnb_error__c, null);

    }
    
    static testmethod void testSecondBatch() {
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('Marketing Automation Lead').getRecordTypeId();
        
        list<lead> leads = new list<lead>();
        TA_Country__c us = new TA_Country__c();
        TA_Country__c au = new TA_Country__c();
        us.name = 'US';
        us.country_code__c = 'US';
        au.name = 'Australia';
        au.country_code__c = 'AU';
        list<TA_Country__c> countrylist = new list<TA_Country__c>();
        countryList.add(us);
        countryList.add(au);
        insert countryList;
        State_or_Territory__c pa = new State_or_Territory__c();
        pa.name = 'Pennsylvania';
        pa.Abbreviation__c = 'PA';
        pa.country__c = us.id;
        State_or_Territory__c nsw = new State_or_Territory__c();
        nsw.name = 'New South Wales';
        nsw.Abbreviation__c = 'NSW';
        nsw.country__c = au.id;
        list<State_or_Territory__c> stateList = new list<State_or_Territory__c>();
        stateList.add(nsw);
        stateList.add(pa);
        insert stateList;
        Lead newlead = new lead();
        //newlead.name = 'test'+i;
        
        newlead.country = 'AU';
        newlead.state = 'NSW';
        
        newlead.country = 'USA';
        newlead.state = 'PA';
        
        newlead.company = 'test company';
        newlead.lastname = 'last';
        newlead.firstname = 'first';
        newlead.division__c = 'BCP';
        newlead.street = 'street';
        newlead.city = 'city';
        newlead.phone = '12345';
        newlead.email = 'test@test.com';
        
        newlead.postalCode = 'postal';
        newlead.RecordTypeId = leadRecordTypeId;
        Enable_Triggers__c setting = new Enable_Triggers__c(
            Name = 'LeadTrigger',
            Disable__c = true
        );
        insert setting;
        insert newlead;
        DnB_Callout__c DnBCallout = new DnB_Callout__c(Job_Type__c = 'aasgbr',Job_Status__c='Processing',Job_Id__c='1234');
        insert DnBCallout;
		Mock m = new Mock();
       	m.leadId = newlead.Id;
        m.jobType = 'gbr';
        Test.setMock(HttpCalloutMock.class, m);
        test.starttest();
            DnB_MultiProcess_Schedule callout = new DnB_MultiProcess_Schedule();
            database.executebatch(callout, 1);
        test.stoptest();

    }
        static testmethod void testSecondBatchcmp() {
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('Marketing Automation Lead').getRecordTypeId();
        
        list<lead> leads = new list<lead>();
        TA_Country__c us = new TA_Country__c();
        TA_Country__c au = new TA_Country__c();
        us.name = 'US';
        us.country_code__c = 'US';
        au.name = 'Australia';
        au.country_code__c = 'AU';
        list<TA_Country__c> countrylist = new list<TA_Country__c>();
        countryList.add(us);
        countryList.add(au);
        insert countryList;
        State_or_Territory__c pa = new State_or_Territory__c();
        pa.name = 'Pennsylvania';
        pa.Abbreviation__c = 'PA';
        pa.country__c = us.id;
        State_or_Territory__c nsw = new State_or_Territory__c();
        nsw.name = 'New South Wales';
        nsw.Abbreviation__c = 'NSW';
        nsw.country__c = au.id;
        list<State_or_Territory__c> stateList = new list<State_or_Territory__c>();
        stateList.add(nsw);
        stateList.add(pa);
        insert stateList;
        Lead newlead = new lead();
        //newlead.name = 'test'+i;
        
        newlead.country = 'AU';
        newlead.state = 'NSW';
        
        newlead.country = 'USA';
        newlead.state = 'PA';
        
        newlead.company = 'test company';
        newlead.lastname = 'last';
        newlead.firstname = 'first';
        newlead.division__c = 'BCP';
        newlead.street = 'street';
        newlead.city = 'city';
        newlead.phone = '12345';
        newlead.email = 'test@test.com';
        
        newlead.postalCode = 'postal';
        newlead.RecordTypeId = leadRecordTypeId;
        Enable_Triggers__c setting = new Enable_Triggers__c(
            Name = 'LeadTrigger',
            Disable__c = true
        );
        insert setting;
        insert newlead;
        DnB_Callout__c DnBCallout = new DnB_Callout__c(Job_Type__c = 'cmpelf',Job_Status__c='Processing',Job_Id__c='1234');
        insert DnBCallout;
		Mock m = new Mock();
       	m.leadId = newlead.Id;
        m.jobType = 'cmpelf';
        Test.setMock(HttpCalloutMock.class, m);
        test.starttest();
            DnB_MultiProcess_Schedule callout = new DnB_MultiProcess_Schedule();
            database.executebatch(callout, 1);
        test.stoptest();

    }

    static testmethod void testTrigger() {
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('Marketing Automation Lead').getRecordTypeId();
        list<lead> leads = new list<lead>();
        TA_Country__c us = new TA_Country__c();
        TA_Country__c au = new TA_Country__c();
        us.name = 'US';
        us.country_code__c = 'US';
        au.name = 'Australia';
        au.country_code__c = 'AU';
        list<TA_Country__c> countrylist = new list<TA_Country__c>();
        countryList.add(us);
        countryList.add(au);
        insert countryList;
        State_or_Territory__c pa = new State_or_Territory__c();
        pa.name = 'Pennsylvania';
        pa.Abbreviation__c = 'PA';
        pa.country__c = us.id;
        State_or_Territory__c nsw = new State_or_Territory__c();
        nsw.name = 'New South Wales';
        nsw.Abbreviation__c = 'NSW';
        nsw.country__c = au.id;
        list<State_or_Territory__c> stateList = new list<State_or_Territory__c>();
        stateList.add(nsw);
        stateList.add(pa);
        insert stateList;
        for (integer i = 0; i <12; i++){
            Lead newlead = new lead();
            //newlead.name = 'test'+i;
            if(i<6){
                newlead.country = 'AU';
                newlead.state = 'NSW';
                newlead.division__c = 'BCP';
            }else{
                newlead.country = 'US';
                newlead.state = 'PA';
                newlead.division__c = 'PSE';
                newlead.Total_Opportunity_Amount__c = 1355000;
            }
            newlead.company = 'test company'+i;
            newlead.lastname = 'last'+i;
            newlead.firstname = 'first'+i;
            //newlead.division__c = 'BCP';
            newlead.street = 'street';
            newlead.city = 'city';
            
            newlead.postalCode = 'postal';
            newlead.RecordTypeId = leadRecordTypeId;
            leads.add(newlead);
        }

        Test.setMock(HttpCalloutMock.class, new Mock());
        test.starttest();
            insert (leads);
            //DnB_API_Callout callout = new DnB_API_Callout(leads);
            //database.executebatch(callout, 25);
        test.stoptest();
        list<AsyncApexJob> jobs = [select id, MethodName from AsyncApexJob];
        system.debug('scheduled job = ' + jobs);
        system.assertnotequals(jobs.size(), 0);
        //system.debug('test result = ' + leads[0].dnb_error__c);
        //system.assertequals(leads[0].dnb_error__c, null);

    }
    /*static testmethod void testScheduler() {
        Id leadRecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByName().get('Marketing Automation Lead').getRecordTypeId();
        list<lead> leads = new list<lead>();
        TA_Country__c us = new TA_Country__c();
        TA_Country__c au = new TA_Country__c();
        us.name = 'US';
        us.country_code__c = 'US';
        au.name = 'Australia';
        au.country_code__c = 'AU';
        list<TA_Country__c> countrylist = new list<TA_Country__c>();
        countryList.add(us);
        countryList.add(au);
        insert countryList;
        State_or_Territory__c pa = new State_or_Territory__c();
        pa.name = 'Pennsylvania';
        pa.Abbreviation__c = 'PA';
        pa.country__c = us.id;
        State_or_Territory__c nsw = new State_or_Territory__c();
        nsw.name = 'New South Wales';
        nsw.Abbreviation__c = 'NSW';
        nsw.country__c = au.id;
        list<State_or_Territory__c> stateList = new list<State_or_Territory__c>();
        stateList.add(nsw);
        stateList.add(pa);
        insert stateList;
        for (integer i = 0; i <25; i++){
            Lead newlead = new lead();
            //newlead.name = 'test'+i;
            if(i<12){
                newlead.country = 'AU';
                newlead.state = 'NSW';
            }else{
                newlead.country = 'USA';
                newlead.state = 'PA';
            }
            newlead.company = 'test company'+i;
            newlead.lastname = 'last'+i;
            newlead.firstname = 'first'+i;
            newlead.division__c = 'BCP';
            newlead.street = 'street';
            newlead.city = 'city';
            newlead.retry_flag__c = true;
            newlead.postalCode = 'postal';
            newlead.RecordTypeId = leadRecordTypeId;
            leads.add(newlead);
        }
        Enable_Triggers__c setting = new Enable_Triggers__c(
            Name = 'LeadTrigger',
            Disable__c = true
        );
        insert setting;
        insert (leads);
        Test.setMock(HttpCalloutMock.class, new Mock());
        test.starttest();           
            DnB_Scheduled_Callout callout = new DnB_Scheduled_Callout();  
            String cronExpr = '0 0 0 15 * ? *';   
           // String jobId = System.schedule('testJob', cronExpr, callout);
            //callout.execute(null);       
        test.stoptest();

        Integer executedJobs = [
            SELECT count() FROM AsyncApexJob
            WHERE JobType = 'BatchApex'
            AND ApexClass.Name = 'DnB_API_Callout'
        ];
        system.debug('executed job = ' + executedJobs);
        //system.assertnotequals (executedJobs, 0);
    }*/
}