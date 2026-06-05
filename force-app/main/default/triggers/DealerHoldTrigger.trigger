trigger DealerHoldTrigger on Dealer_Hold__c (before insert) {
    new DealerHoldHandler().run();
}