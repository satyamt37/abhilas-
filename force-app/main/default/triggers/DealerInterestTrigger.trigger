trigger DealerInterestTrigger on Dealer_Interest__c (before insert) {
    new DealerInterestHandler().run();
}