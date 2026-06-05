global with sharing class GC_CustomTileMenuController {
    @AuraEnabled
    global static List<Custom_Tile_Menu_Item__mdt> getMenuItems(String locale, String pageName) {
        //String baseURL = GC_Utility.getSiteBaseUrl(GC_Utility.MYCATFINANCIAL_BASE_URL_KEY, GC_Utility.MYCATFINANCIAL_SITE_NAME).removeEnd('/s');
        String baseURL = GP_Properties__c.getInstance('GC_customtile_Base_Url').Long_Value__c;
        List<String> permSetName = new List<String>();
        String menuType =
                GC_Utility.isCustomerPortalUser() ? 'Customer' :
                        GC_Utility.isProspectivePortalUser() ? 'Prospective Customer' :
                                GC_Utility.isDealerPortalUser() ? 'Dealer' :
                                    GC_Utility.isVendorPortalUser() ? 'Vendor' :
                                        GC_Utility.isInternalPortalUser() ? 'Internal' :
                                                GC_Utility.isGuestUser() ? 'Guest' : 'Unknown';
        System.debug('menuType---' + menuType);
        System.debug('pageName---' + pageName);
        // if we didn't get a locale from the Lightning component, grab it from the current user
        if (String.isBlank(locale)) {
            locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            //Permission set check - dealer funding
            System.debug(GC_Utility.currentUser.Id);
            List< PermissionSetAssignment> ps = [SELECT Id,PermissionSet.Name,Assignee.Name from PermissionSetAssignment WHERE AssigneeId = : GC_Utility.currentUser.Id];
            for (PermissionSetAssignment p : ps) {
                System.debug('permSetName --> ' + p.PermissionSet.name);
                permSetName.add(p.PermissionSet.name);
            }
        }

        // get the settings for the current country
        TA_Country__c settings = GC_Utility.getCountrySettings(GC_Utility.getCountryCode(locale));
        List<Custom_Tile_Menu_Item__mdt> menuItems = new List<Custom_Tile_Menu_Item__mdt>();
        Set<String> documentNames = new Set<String>();
        Map<String, Id> documentIdMap = new Map<String, Id>();
        System.debug('menuType --> ' + menuType);
        System.debug('pageName --> ' + pageName);
        for (Custom_Tile_Menu_Item__mdt menuItem : [
                SELECT Id, Label, Image_Title_URL__c, Page_Reference__c, Sort_Order_Number__c,PermissionSet_Api__c, Page_Name__c
                FROM Custom_Tile_Menu_Item__mdt
                WHERE Menu_Type__c = :menuType
                AND Page_Name__c = :pageName WITH USER_MODE
                ORDER BY Sort_Order_Number__c ASC
        ]) {
            System.debug('menuItem label --> ' + menuItem.Label);
            System.debug('menuItem id --> ' + menuItem.Id);
            menuItems.add(menuItem);
            documentNames.add(menuItem.Image_Title_URL__c);
        }
            
        // query the content documents used to display the tile images
        for (ContentVersion cvs : [SELECT Id, Title, ContentDocument.Title FROM ContentVersion WHERE ContentDocument.Title IN :documentNames WITH USER_MODE]) {
            documentIdMap.put(cvs.ContentDocument.Title, cvs.Id);
        }

        // reset the Image_title_url__c to be the full url for the content document
        for (Custom_Tile_Menu_Item__mdt menuItem : menuItems) {
            if (documentIdMap.containsKey(menuItem.Image_title_url__c)) {
                menuItem.Image_title_url__c = baseURL + '/sfc/servlet.shepherd/version/download/' + documentIdMap.get(menuItem.Image_title_url__c);
            }
        }

        // check the settings and remove the appropriate items if not enabled
        Integer i = 0;
        while (i < menuItems.size()) {
            System.debug('menuItems.size() in loop  --> ' + i + ' of ' + + menuItems.size());
            if (i >1) {
                System.debug(' last menuItems label --> ' + menuItems[i-1].Label);
                System.debug(' last menuItems id --> ' + menuItems[i-1].Id);
            }
            
            System.debug('menuItems label --> ' + menuItems[i].Label);
            System.debug('menuItems id --> ' + menuItems[i].Id);
            Custom_Tile_Menu_Item__mdt mi = menuItems[i];

            //Permission set check 
            if (GC_Utility.isDealerPortalUser() || GC_Utility.isInternalPortalUser() || GC_Utility.isVendorPortalUser()) {
                String permset = mi.PermissionSet_Api__c;
                System.debug('permset '+ permset);

                if (permset!= null && permset.contains(',')) {
                    Boolean toRemove = true;
                    for (String permsetNameVar : permset.split(',')) {
                        if (permset!=null && permsetNameVar!= null && permSetName.contains(permsetNameVar)) {
                            toRemove = false;                             
                        }
                    }
                    if (toRemove) {
                        System.debug('Menu items before removed: '+ menuItems);
                        menuItems.remove(i);
                        System.debug('Menu items after removed: '+ menuItems);
                        continue;
                    }
                } else {
                    System.debug('permset contains--> ' + !permSetName.contains(permset));
                    if (permset!=null && !permSetName.contains(permset)) {
                        System.debug('Menu items before removed: '+ menuItems);
                        menuItems.remove(i);
                        System.debug('Menu items after removed: '+ menuItems);
                        continue;
                    }
                }
            }

            // US 27406: Start
            // check that point of sale has been enabled for a country. if not, remove the point-of-sale menu item
            if (!settings.GC_Point_Of_Sale_Enabled__c && mi.Page_Reference__c.containsIgnoreCase('point-of-sale-transactions')) {
                menuItems.remove(i);
                continue;
            }

            // // check that point of sale has been enabled for a country.
            // if (settings.GC_Point_Of_Sale_Enabled__c) {
            //     // if yes,
            //     // 1) remove the 'cat-credits' menu item from 'home' page
            //     if (pageName == 'home' && mi.Page_Reference__c.containsIgnoreCase('cat-credits')) {
            //         menuItems.remove(i);
            //         continue;
            //     } else if (pageName == 'PointOfSale') {
            //         // 2) remove everything except 'process-sale' and 'dealerfundingreport' from 'PointOfSale' page
            //         if (mi.Page_Reference__c.containsIgnoreCase('point-of-sale') || mi.Page_Reference__c.containsIgnoreCase('dealerfundingreport')) {
            //             System.debug('Keeping page \''+ mi.Page_Reference__c + '\' for \'PointOfSale\'');
            //         } else {
            //             menuItems.remove(i);
            //             continue;
            //         }
            //     } else {
            //         // 3) remove the 'dealerfundingreport' menu item from every page except it will be kept at 'PointOfSale' page
            //         if (mi.Page_Reference__c.containsIgnoreCase('dealerfundingreport')) {
            //             menuItems.remove(i);
            //             continue;
            //         }
            //     }
            // }
            // // US 27406: End

            // check that credit application has been enabled for a country, if not, remove the gc-oca-tab menu item
            if (!settings.GC_Credit_Application_Enabled__c && mi.Page_Reference__c.containsIgnoreCase('gc-oca-tab')) {
                menuItems.remove(i);
                continue;
            }

            // check that manage direct pay has been enabled for a country, if not, remove the gc-enroll-direct-debit menu item
            if (!settings.GC_Enroll_Direct_Debit_Pay_Enabled__c && mi.Page_Reference__c.containsIgnoreCase('gc-enroll-direct-debit')) {
                menuItems.remove(i);
                continue;
            }

            // check that manage direct pay has been enabled for a country, if not, remove the gc-enroll-direct-debit menu item
            if (!settings.Manage_preferences__c && mi.Page_Reference__c.containsIgnoreCase('gc-preferencescenter')) {
                menuItems.remove(i);
                continue;
            }
            // check that invoice delivery options has been enabled for a country, if not, remove the gc-invoice-delivery-options menu item
            if (!settings.GP_InvoiceDelivery__c && mi.Page_Reference__c.containsIgnoreCase('gc-invoice-delivery-options')) {
                menuItems.remove(i);
                continue;
            }
            // check to see if user is a dealer and notifications options is disabled for country then remove manage notifications tile
            if (settings.GC_Disable_Dealer_Notifications__c && mi.Page_Reference__c.containsIgnoreCase('gc-preferencescenter') && menuType == 'Dealer') {
                menuItems.remove(i);
                continue;
            }
            // check to see if user is a dealer and fsc insurance is disabled for country then remove fsc insurance tile
            if (!settings.Enable_FSC_Insurance__c && mi.Page_Reference__c.containsIgnoreCase('ins-pd-data-privacy') && menuType == 'Dealer') {
                menuItems.remove(i);
                continue;
            }

            i++;
        }
        System.debug('menuItems -- > ' +  menuItems);
        return menuItems;
    }
}