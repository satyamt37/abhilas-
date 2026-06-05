global inherited sharing class GC_CVA_EBS_CreateParty_Models {

    /* request models */
    global inherited sharing class PartyRequest{
        global String OPERATING_UNIT{get;set;}
        global String XML_ID{get;set;}
        global String XML_PURPOSE{get;set;}
        global List<Party> Party{get;set;}
    }
    
    global inherited sharing class Party{
        global String STAGING_ID{get;set;}
        global String ENV{get;set;}
		global String CS_ID{get;set;}
        global String OLFM_ID{get;set;}
        global String PARTY_TYPE{get;set;}
        global String LEGAL_NAME{get;set;}
        global String DBA_NAME{get;set;}
        global String CUSTOMER_LEGAL_NAME{get;set;}
        global String PHONETIC_NAME{get;set;}
        global String TRANSALATED_NAME{get;set;}
        global String COMPANY_REG_NUMBER{get;set;}
        global String CUSTOMER_CATEGORY{get;set;}
        global String CUSTOMER_CLASS_CODE{get;set;}
        global String BUSINES_TYPE{get;set;}
        global String YEAR_ESTABLISHED{get;set;}
        global String COUNTRY_OF_INCORPORATION{get;set;}
        global String CIC_CODE{get;set;}
        global String RISK_CODE{get;set;}
        global String MOODY_1_YEAR{get;set;}
        global String MOODY_5_YEAR{get;set;}
        global String VIRTUAL_ACCT_NUMBER{get;set;}
        global String TAX_EXEMPT_NUMBER{get;set;}
        global String TAX_EXEMPT_STATUS{get;set;}
        global String RECEIPT_METHOD_NAME{get;set;}
        global String PARTY_EMAIL_ADDRESS{get;set;}
        global String PARTY_EMAIL_PURPOSE{get;set;}
        global String PARTY_EMAIL_FORMAT{get;set;}
        global String CREDIT_REVIEW_DATE{get;set;}
        global String TAXPAYERID{get;set;}
        global String SIC_CODE{get;set;}
        global AdditionalInfo AdditionalInfo{get;set;}
        global PhoneInfo PhoneInfo{get;set;}
        global List<Address> Address{get;set;}
        global List<Bank> Bank{get;set;}
        global List<RelatedParty> RelatedParty{get;set;}
        global CustomerAdditionalInfo CustomerAdditionalInfo{get;set;}
    }
    
    global inherited sharing class AdditionalInfo{
        global String ATTRIBUTE1{get;set;}
        global String ATTRIBUTE2{get;set;}
        global String ATTRIBUTE3{get;set;}
        global String ATTRIBUTE4{get;set;}
        global String ATTRIBUTE5{get;set;}
        global String ATTRIBUTE6{get;set;}
        global String ATTRIBUTE7{get;set;}
        global String ATTRIBUTE8{get;set;}
        global String ATTRIBUTE9{get;set;}
        global String ATTRIBUTE10{get;set;}
        global String ATTRIBUTE11{get;set;}
        global String ATTRIBUTE12{get;set;}
        global String ATTRIBUTE13{get;set;}
        global String ATTRIBUTE14{get;set;}
        global String ATTRIBUTE15{get;set;}
        global String ATTRIBUTE16{get;set;}
        global String ATTRIBUTE17{get;set;}
        global String ATTRIBUTE18{get;set;}
        global String ATTRIBUTE19{get;set;}
        global String ATTRIBUTE20{get;set;}
        global String ATTRIBUTE21{get;set;}
        global String ATTRIBUTE22{get;set;}
        global String ATTRIBUTE23{get;set;}
        global String ATTRIBUTE24{get;set;}
    }
    
    global inherited sharing class PhoneInfo{
        global String Phone{get;set;}
    }
    
    global inherited sharing class Address{
        global String CS_ADDRESS_ID{get;set;}
        global String IDENTIFYING_FLAG{get;set;}
        global String OLFM_SITE_USE_ID{get;set;}
        global String SITE_USE{get;set;}
        global String PRIMARY_SITE_USE{get;set;}
        global String ADDRESS_LINE_1{get;set;}
        global String ADDRESS_LINE_2{get;set;}
        global String ADDRESS_LINE_3{get;set;}
        global String ADDRESS_LINE_4{get;set;}
        global String CITY{get;set;}
        global String STATE{get;set;}
        global String COUNTY{get;set;}
        global String PROVINCE{get;set;}
        global String COUNTRY{get;set;}
        global String POSTAL_CODE{get;set;}
        global List<ContactInfo> ContactInfo{get;set;}
    }
    
    global inherited sharing class ContactInfo{
        global String ADD_CONTACTS{get;set;}
        global String PRIMARY_CONTACT{get;set;}
        global String CONTACT_SALUTATION{get;set;}
        global String CONTACT_FIRST_NAME{get;set;}
        global String CONTACT_MIDDLE_NAME{get;set;}
        global String CONTACT_LAST_NAME{get;set;}
        global String CONTACT_NAME_SUFFIX{get;set;}
        global String CONTACT_ROLE{get;set;}
        global String CONTACT_EMAIL_ADDRESS{get;set;}
        global String CONTACT_EMAIL_PURPOSE{get;set;}
        global String CONTACT_EMAIL_FORMAT{get;set;}
        global String CONTACT_GENDER{get;set;}
        global String CONTACT_DATE_OF_BIRTH{get;set;}
        global List<ContactPhoneInfo> ContactPhoneInfo{get;set;}
    }
    
    global inherited sharing class ContactPhoneInfo{
        global String CONTACT_PHONES{get;set;}
        global String PHONE_TYPE1{get;set;}
        global String PHONE_NUMBER1{get;set;}
    }
    
    global inherited sharing class Bank{
        global String CS_ADDRESS_ID{get;set;}
        global String PRIMARY_BANK{get;set;}
        global String BANK_NAME{get;set;}
        global String ALTERNATE_BANK_NAME{get;set;}
        global String BANK_NUMBER{get;set;}
        global String BANK_RELATIONSHIP_START{get;set;}
        global String BRANCH_NAME{get;set;}
        global String ALTERNATE_BRANCH_NAME{get;set;}
        global String BRANCH_NUMBER{get;set;}
        global String BRANCH_TYPE{get;set;}
        global String ACCOUNT_NAME{get;set;}
        global String ACCOUNT_NUMBER{get;set;}
        global String ACCOUNT_CURRENCY{get;set;}
        global String ACCOUNT_TYPE{get;set;}
        global String ACCOUNT_DESCRIPTION{get;set;}
        global String ACCOUNT_START_DATE{get;set;}
        global String AUTH_REFERENCE_ID{get;set;}
        global String IBAN{get;set;}
        global String BIC{get;set;}
        global List<AccountOwner> AccountOwners{get;set;}
    }
    
    global inherited sharing class AccountOwner{
        global String OWNER_ID{get;set;}
    }
    
    global inherited sharing class RelatedParty{
        global String REL_PARTY_ID{get;set;}
        global String RELATIONSHIP_TYPE{get;set;}
        global String REGISTRY_ID{get;set;}
        global String COMMENTS{get;set;}
    }
    
    global inherited sharing class CustomerAdditionalInfo{
        global String CAT_ATTRIBUTE_7{get;set;}
        global String CAT_ATTRIBUTE_26{get;set;}
        global String CAT_ATTRIBUTE_27{get;set;}
        global String CAT_ATTRIBUTE_32{get;set;}
    }
    
    /* response models */
    global inherited sharing class PartyResponseWrapper{
        global List<PartyResponse> PartyResponse{get;set;}
    }
    global inherited sharing class PartyResponse{
        global String STAGING_ID;
    	global String PARTY_ID;
        global String PARTY_NUMBER;
        global String PARTY_NAME;
        global String CUSTOMER_NUMBER;
        global String BILL_TO_SITE_USE_ID;
        global String SHIP_TO_SITE_USE_ID;
        global String INSTALL_AT_SITE_USE_ID;
        global String CODE;
        global String MESSAGE;
        global String SEVERITY;
    }
}