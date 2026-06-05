/**
 * @author  dbacher, salesforce.com
 * @date    7/24/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 7/24/18     dbacher
 */
({
	// TODO: add custom labels here -- will not work otherwise
	/* hints to ensure labels are preloaded
	 * https://developer.salesforce.com/docs/atlas.en-us.lightning.meta/lightning/labels_dynamic.htm
	 * $Label.c.GP_HomeLink
	 * $Label.c.GC_LoggedOut_Tile1_Button
	 * $Label.c.GC_LoggedOut_Tile1_Tagline
	 * $Label.c.GC_LoggedOut_Tile1_Title
	 * $Label.c.GC_LoggedOut_Tile2_Button
	 * $Label.c.GC_LoggedOut_Tile2_Tagline
	 * $Label.c.GC_LoggedOut_Tile2_Title
	 * $Label.c.GC_LoggedOut_Tile3_Button
	 * $Label.c.GC_LoggedOut_Tile3_Tagline
	 * $Label.c.GC_LoggedOut_Tile3_Title
	 * $Label.c.GC_LoggedOut_Tile4_Button
	 * $Label.c.GC_LoggedOut_Tile4_Tagline
	 * $Label.c.GC_LoggedOut_Tile4_Title
	 */

	createTileData: function (component, helper, currentSettings) {
		var tileList = [];

		if(currentSettings.Tile_1_Button_Label__c || currentSettings.Tile_1_SLDS_Icon__c || currentSettings.Tile_1_Tagline_Label__c || currentSettings.Tile_1_Title_Label__c){
			tileList.push(helper.createTileObject(
				component,
				currentSettings.Tile_1_SLDS_Icon__c,
				currentSettings.Tile_1_Title_Label__c,
				currentSettings.Tile_1_Tagline_Label__c,
				currentSettings.Tile_1_Button_Label__c,
				currentSettings.Tile_1_Button_URL__c
			));
		}

		if(currentSettings.Tile_2_Button_Label__c || currentSettings.Tile_2_SLDS_Icon__c || currentSettings.Tile_2_Tagline_Label__c || currentSettings.Tile_2_Title_Label__c){
			tileList.push(helper.createTileObject(
				component,
				currentSettings.Tile_2_SLDS_Icon__c,
				currentSettings.Tile_2_Title_Label__c,
				currentSettings.Tile_2_Tagline_Label__c,
				currentSettings.Tile_2_Button_Label__c,
				currentSettings.Tile_2_Button_URL__c
			));
		}

		if(currentSettings.Tile_3_Button_Label__c || currentSettings.Tile_3_SLDS_Icon__c || currentSettings.Tile_3_Tagline_Label__c || currentSettings.Tile_3_Title_Label__c){
			tileList.push(helper.createTileObject(
				component,
				currentSettings.Tile_3_SLDS_Icon__c,
				currentSettings.Tile_3_Title_Label__c,
				currentSettings.Tile_3_Tagline_Label__c,
				currentSettings.Tile_3_Button_Label__c,
				currentSettings.Tile_3_Button_URL__c
			));
		}

		if(currentSettings.Tile_4_Button_Label__c || currentSettings.Tile_4_SLDS_Icon__c || currentSettings.Tile_4_Tagline_Label__c || currentSettings.Tile_4_Title_Label__c){
			tileList.push(helper.createTileObject(
				component,
				currentSettings.Tile_4_SLDS_Icon__c,
				currentSettings.Tile_4_Title_Label__c,
				currentSettings.Tile_4_Tagline_Label__c,
				currentSettings.Tile_4_Button_Label__c,
				currentSettings.Tile_4_Button_URL__c
			));
		}

		return tileList;
	},

	createTileObject: function(component, svgIcon, title, tagline, buttonText, buttonURL){
		var titleLabel;
		var tagLabel;
		var buttonLabel;

		// get the label value
		// https://developer.salesforce.com/docs/atlas.en-us.lightning.meta/lightning/labels_dynamic.htm
		if(title){
			var lblRef = $A.getReference("$Label.c." + title);
			component.set("v.tempTitleLabel", lblRef);
			titleLabel = component.get("v.tempTitleLabel");
		}

		if(tagline){
			var lblRef = $A.getReference("$Label.c." + tagline);
			component.set("v.tempTagLabel", lblRef);
			tagLabel = component.get("v.tempTagLabel");
		}

		if(buttonText){
			var lblRef = $A.getReference("$Label.c." + buttonText);
			component.set("v.tempButtonLabel", lblRef);
			buttonLabel = component.get("v.tempButtonLabel");
		}

		var tile = {
			svgIcon: svgIcon,
			title: titleLabel,
			tagline: tagLabel,
			buttonLabel: buttonLabel,
			buttonUrl: buttonURL
		};

		return tile;
	}
})