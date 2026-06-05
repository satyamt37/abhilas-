public class GC_CA_TreeStructureWrapper {
@AuraEnabled public String label;
    @AuraEnabled public String name;
    @AuraEnabled public String metatext;
    @AuraEnabled public String accNumber;
    @AuraEnabled public Boolean expanded;
    @AuraEnabled public String href;
    @AuraEnabled public Boolean disabled;
    @AuraEnabled public Boolean isCloseAccount;
    @AuraEnabled public List<GC_CA_TreeStructureWrapper> items;
    public GC_CA_TreeStructureWrapper(String label,String accNumber, String name,String metatext, Boolean expanded,Boolean disabled,Boolean isCloseAccount, List<GC_CA_TreeStructureWrapper> items){
        this.label = label;
        this.name = name;
        this.metatext=metatext;
        this.expanded = expanded;
        this.disabled = disabled;
        this.accNumber = accNumber;
        this.isCloseAccount=isCloseAccount;
        if(isCloseAccount != null && isCloseAccount == true) {
          //  this.href='https://www.google.com';
            this.disabled = true;
        } else {
            this.href='';
        }
        if(items != null && items.size() > 0){
            this.items = items;
        }else{
            this.items = new List<GC_CA_TreeStructureWrapper>();
        }
    }
}