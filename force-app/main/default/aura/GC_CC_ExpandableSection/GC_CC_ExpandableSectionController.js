/**
 * @author  dbacher, salesforce.com
 * @date    6/26/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 6/26/18     dbacher          Initial Creation (US285)
 */
({
	changeState : function (component, helper, event){
		var icon = component.find("articleOne");
		$A.util.toggleClass(icon, "expanded");

		component.set("v.isExpanded",!component.get("v.isExpanded"));
	},

	scrollTop : function (component, helper, event) {
		window.scroll({
			top: 0,
			left: 0,
			behavior: "smooth"
		});
	},
})