public class Lex_AccountHierarcyTreeController {
    public static List<ID> CurrentParent = new List<ID>{};
    public static List<AccountHierarcyWrapper> HierarcyWrapper {get; set;}
        
	@AuraEnabled
    public static List<AccountHierarcyWrapper> getHierarcy(String currentId) {
        HierarcyWrapper = generateTree(FindParent(currentId));
        return HierarcyWrapper;
    }
    
    public static String FindParent(String objId) {
        Boolean top = false;
        while (!top) {
            Account a = [Select a.id, a.ParentId From Account a where a.id = :objId LIMIT 1];
            if (a.ParentID != null) {
                objId = a.ParentID;
            } else {
                top = true;
            }
        }
        return objId ;
    }
    
    public static List<AccountHierarcyWrapper> generateTree(String currentId) {
        List<AccountHierarcyWrapper> collection = new List<AccountHierarcyWrapper>();
        List<Account> children = [SELECT a.ParentId, a.RecordType.Name, a.AccountNumber, a.Name, a.Account_Classification_TSYS__c, a.Credit_Limit__c, a.Outstanding_Balance__c, a.Last_Payment_Date_AFI_TSYS__c, a.Id FROM Account a WHERE a.ParentID = :currentId ORDER BY a.Account_Classification_TSYS__c desc, a.Name];

        if (children.size() > 0) {
           	Account parentAcc = [SELECT a.ParentId, a.RecordType.Name, a.AccountNumber, a.Name, a.Account_Classification_TSYS__c, a.Credit_Limit__c, a.Outstanding_Balance__c, a.Last_Payment_Date_AFI_TSYS__c, a.Id FROM Account a WHERE a.id = :currentId ORDER BY a.Account_Classification_TSYS__c, a.Name];
            List <AccountHierarcyWrapper> linkParent = new List <AccountHierarcyWrapper>();
            for (Account child: children) {
                linkParent.addAll(generateTree(child.Id));
            }
            collection.add(generateHierarcy(parentAcc, linkParent)); 
        } else {
           Account a = [SELECT a.ParentId, a.RecordType.Name, a.AccountNumber, a.Name, a.Account_Classification_TSYS__c, a.Credit_Limit__c, a.Outstanding_Balance__c, a.Last_Payment_Date_AFI_TSYS__c, a.Id FROM Account a WHERE a.Id = :currentId ORDER BY a.Account_Classification_TSYS__c, a.Name];
           collection.add(generateHierarcy(a, new List <AccountHierarcyWrapper>()));
        }
        
        return collection;
    }
    
    public static AccountHierarcyWrapper generateHierarcy(Account a, List <AccountHierarcyWrapper> children) {
        String HierarcyLabel = a.Name;
        String HierarcyText = '';
        List <String> HierarcyMetatext = new List<String>();
        
        if (a.AccountNumber != null) {
            HierarcyMetatext.add(a.AccountNumber); 
        }
        
        if (a.Account_Classification_TSYS__c != null) {
            HierarcyMetatext.add(a.Account_Classification_TSYS__c); 
        }
        
        if (a.Last_Payment_Date_AFI_TSYS__c != null) {
            HierarcyMetatext.add(String.valueof(a.Last_Payment_Date_AFI_TSYS__c)); 
        }
        
        if (a.Credit_Limit__c != null) {
            Double Credit = Double.valueOf(a.Credit_Limit__c);
            HierarcyMetatext.add('Credit Limit: '+ Credit.format()); 
        } else {
            HierarcyMetatext.add('Credit Limit: N/A'); 
        }
        
        if (a.Outstanding_Balance__c != null) {
            Double Balance = Double.valueof(a.Outstanding_Balance__c);
            HierarcyMetatext.add('Outstanding Balance: '+ Balance.format()); 
        } else {
            HierarcyMetatext.add('Outstanding Balance: N/A'); 
        }
        
        HierarcyText = String.join(HierarcyMetatext, ', ');
        AccountHierarcyWrapper Hierarcy = new AccountHierarcyWrapper(HierarcyLabel, a.Id, HierarcyText, false, true, children);
        
        return Hierarcy;
    }
    
    
    public class AccountHierarcyWrapper {
		@Auraenabled
		public string label { get; set; }
        @Auraenabled
        public string name { get; set; }
        @Auraenabled
		public boolean disabled { get; set; }
        @Auraenabled
		public boolean expanded { get; set; }
        @Auraenabled
        public string metatext { get; set; }
        @Auraenabled
        public List <AccountHierarcyWrapper> items { get; set; }
        
		public AccountHierarcyWrapper(string HierarcyLabel, string HierarcyName, string HierarcyMetatext, boolean HierarcyDisabled, boolean HierarcyExpanded, List <AccountHierarcyWrapper> HierarcyItems) {
			label = HierarcyLabel;
            name = HierarcyName;
            metatext = HierarcyMetatext;
            disabled = HierarcyDisabled;
            expanded = HierarcyExpanded;
            
            if (!HierarcyItems.isEmpty() || HierarcyItems.size() > 0) {
                items = HierarcyItems;
            }
		}
	} 
}