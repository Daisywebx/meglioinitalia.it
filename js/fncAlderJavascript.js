function apriFinestra(theURL,winName,features) {
  window.open(theURL,winName,features);
  window.focus();
}

function alderJumpMenu(targ,selObj,restore){ //v3.0
  eval(targ+".location='"+selObj.options[selObj.selectedIndex].value+"'");
  if (restore) selObj.selectedIndex=0;
}
function goToURL() { //v3.0
  var i, args=goToURL.arguments; document.MM_returnValue = false;
  for (i=0; i<(args.length-1); i+=2) eval(args[i]+".location='"+args[i+1]+"'");
}
function CheckLunghezzaTesto(campo, limitemax) {
	var sTesto = eval("document.getElementById('"+campo+"').value");
	var MsgText = document.getElementById("info_"+campo).innerHTML;
	var MsgLength = MsgText.length //per ragioni ignote restituisce 6 quando vuoto???
	var nMaxChar = limitemax;

	//if (MsgLength>10){ //svuota il campo
//		document.getElementById("info_"+campo).innerHTML = ''
//	}
//	else{
	
	  if (sTesto.length<=nMaxChar){
		  document.getElementById("info_"+campo).innerHTML = '<p class="bg-info"> <strong>' + (nMaxChar-sTesto.length) + '</strong> caratteri ancora disponibili</p>';
		  }
	  else{
		  document.getElementById("info_"+campo).innerHTML='<p class="bg-warning"><strong>ATTENTO!</strong> Hai inserito ' + (sTesto.length-nMaxChar) + ' caratteri di troppo</p>';
	  }
	//}
}
function refreshParent() {
  window.opener.location.href = window.opener.location.href;
  if (window.opener.progressWindow) 
    window.opener.progressWindow.close();
  window.close();
}
function clearForm(oForm) {
  var elements = oForm.elements; 
  oForm.reset();
  for(i=0; i<elements.length; i++) {    
	field_type = elements[i].type.toLowerCase();
	switch(field_type) {
		case "text": 
		case "password": 
		case "textarea":
	    //case "hidden":	ATTENZIONE!! Non voglio resettare campi hidden!!!!			
			elements[i].value = ""; 
			break;      
		case "radio":
		case "checkbox":
  			if (elements[i].checked) {
   				elements[i].checked = false; 
			}
			break;
		case "select-one":
		case "select-multi":
			  //elements[i].selectedIndex = -1;
			  elements[i].selectedIndex = 0;
			break;
		default: 
			break;
	}
    }
}

//JAVASCRIPT verifica email- http://emailregex.com/
///^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/
// HTML5
///^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*$/