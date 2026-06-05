global class DealerHoldsApi_NextValidHoldObj {
    private static final Time midnight = Time.newInstance(0, 0, 0, 0);
    private static final Datetime minimumHoldDate = Datetime.newInstance(
        1900, 1, 7, 0, 0, 0
    );

    public Datetime startDate { get; set; }
    public Datetime endDate { get; set; }

    public DealerHoldsApi_NextValidHoldObj(
        Datetime startDate,
        Datetime endDate
    ) {
        this.startDate = startDate;
        this.endDate = endDate;
    }

    public static DealerHoldsApi_NextValidHoldObj getNextValidHold(
        String assetStockNumber
    ) {
        return getNextValidHold([
            SELECT
                Hold_Ends__c,
                Hold_Expires_Date__c
            FROM Dealer_Hold__c
            WHERE Asset__r.Name = :assetStockNumber
            AND (
                Hold_Ends__c >= :Datetime.now()
                OR (
                    Hold_Ends__c = null
                    AND Hold_Expires_Date__c >= TODAY
                )
            )
            AND Send_Sold_Email__c <> true
        ]);
    }

    public static DealerHoldsApi_NextValidHoldObj getNextValidHold(
        List<Dealer_Hold__c> existingHolds
    ) {
        Datetime lastHoldExpiresAt = getLastHoldExpiry(existingHolds);
        Datetime nextValidStart = lastHoldExpiresAt.addMinutes(1);
        if (!isBusinessDay(nextValidStart.date())) {
            nextValidStart = getNextBusinessDay(nextValidStart);
        }

        return new DealerHoldsApi_NextValidHoldObj(
            nextValidStart,
            addBusinessDays(nextValidStart, 2)
        );
    }

    private static Datetime getLastHoldExpiry(List<Dealer_Hold__c> holds) {
        if (holds.isEmpty()) {
            return minimumHoldDate;
        }

        Datetime lastHoldExpiresAt = minimumHoldDate;
        for (Dealer_Hold__c hold : holds) {
            // Default to checking Hold_Ends__c; if it's non-null,
            // ignore Hold_Expires_Date__c entirely
            if (hold.Hold_Ends__c != null) {
                if (hold.Hold_Ends__c > lastHoldExpiresAt) {
                    lastHoldExpiresAt = hold.Hold_Ends__c;
                }

                continue;
            }

            // Only check against Hold_Expires_Date__c if
            // Hold_Ends__c is null
            if (
                hold.Hold_Expires_Date__c != null &&
                toDatetime(hold.Hold_Expires_Date__c) > lastHoldExpiresAt
            ) {
                lastHoldExpiresAt = toDatetime(hold.Hold_Expires_Date__c);
            }
        }

        return lastHoldExpiresAt;
    }

    private static Datetime toDatetime(Date d) {
        return Datetime.newInstance(d, midnight);
    }

    private static Boolean isBusinessDay(Date d) {
        // January 7, 1900 was a Sunday
        Date baseSunday = minimumHoldDate.date();

        // Days of the week rotate every 7 days, so we can
        // derive what day of the week this date represents
        // by finding (number of days between the two) modulus-7
        Integer dayOfWeek = Math.mod(baseSunday.daysBetween(d), 7);

        // We're defining "business days" as Monday-Friday
        return (
            dayOfWeek != 0 && // Not Sunday
            dayOfWeek != 6    // Not Saturday
        );
    }

    private static Datetime addBusinessDays(Datetime dt, Integer days) {
        Date businessDay = dt.date();

        Integer remaining = days;
        while (remaining > 0) {
            businessDay = businessDay.addDays(1);

            if (isBusinessDay(businessDay)) {
                remaining--;
            }
        }

        return Datetime.newInstance(
            businessDay,
            dt.time()
        );
    }

    private static Datetime getNextBusinessDay(Datetime dt) {
        return addBusinessDays(dt, 1);
    }
}