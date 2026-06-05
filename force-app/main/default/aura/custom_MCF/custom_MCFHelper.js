({
	removeStyling: function(component, event, helper)  {
		// MCF UI: princmr - Finding all active elements on page
        let activeDivs = document.querySelectorAll("li.active .active");
        let activeLiDivs = document.querySelectorAll("li.active");
        let activeClass = document.querySelectorAll(".active"); 
        //console.log("removeStyling Styling");
        //console.log("removeStyling Styling--"+JSON.stringify(activeDivs));
        // MCF UI: princmr - If it exists, remove it.
       // if(activeDivs != null && activeDivs.length > 0){ 
        if(activeDivs  && activeDivs.length > 0){
          
            activeDivs[0].classList.remove("active");
            
        } 
        if (activeLiDivs && activeLiDivs.length > 0){ 
            activeLiDivs[0].classList.remove("active");
           
        }
        
        if (activeClass && activeClass.length > 0){ 
            activeClass[0].classList.remove("active");
          
        }
        //console.log('inside 112');
	},
    
    addStyling: function(component, event, helper)  {
        //console.log("Add Styling");
        // MCF UI: princmr - add active styling to header icons
        var elementUnderline = document.getElementById("cmpQuestionIcon");
		elementUnderline.classList.add("active");
    },
    
    addStylingUser: function(component, event, helper)  {
        // MCF UI: princmr - add active styling to header icons
        var elementUser = document.getElementById("userIcon");
		elementUser.classList.add("active");
    },
    
     addStylingBell: function(component, event, helper)  {
        //console.log("Add Styling");
        // MCF UI: princmr - add active styling to header icons
        var elementUnderline = document.getElementById("notificationIcon");
		elementUnderline.classList.add("active");
    },

    updateFooterVisibilityExact: function(component) {
        var pathName = (window.location.pathname || '').toLowerCase();
        var isPrivacyNoticePage = pathName.indexOf('/s/gc-privacynotice') !== -1;
        component.set('v.hideFooterOnPrivacyNotice', isPrivacyNoticePage);
    }
    
})