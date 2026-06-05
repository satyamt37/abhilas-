function showDiv() {
   if( document.getElementById('showblock').style.display == "none"){
       document.getElementById('showblock').style.display = "block";
       document.getElementById('hide1').style.display = "none";
       document.getElementById('showcontent').style.display = "none";
   }
   else if( document.getElementById('showblock').style.display == "block"){
       document.getElementById('showblock').style.display = "none";
       document.getElementById('hide1').style.display = "block";
       document.getElementById('showcontent').style.display = "none";
   }
}