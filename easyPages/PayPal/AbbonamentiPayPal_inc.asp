<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<% 
Dim prezzo, causale
Dim cartURLErrore

prezzo = 0
cartURLErrore = "www."& CDSN & "/easyPages/PayPal/EsitoKo.asp"
If ModHttpsAttivo=False Then 
	cartURLErrore = "http://" & cartURLErrore
Else
	cartURLErrore = "https://" & cartURLErrore
End If

PageID = FixNumInt(Request.QueryString("PageID"),0)

SELECT CASE PageID
	CASE 46
	causale = "Aiutare i bambini malati e le famiglie"
	
	CASE 47
	causale = "Proseguire la Ricerca contro le Malattie Renali"
END SELECT


%>
<!doctype html>
<html>
<head>
<meta charset="utf-8">
<title><%= causale %></title>
<link rel="stylesheet" type="text/css" href="/js/bootstrap/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="/Pagine/css/stile.css">
<script src="/js/jquery/jquery.min.js"></script>
<script>
function abilitaInput(){
  var index = document.FrmDatiCliente.os0.selectedIndex;
  var valore = document.FrmDatiCliente.os0.options[index].value;
  
  if (valore == "donazione offerta libera"){
  	document.getElementById('bloccopagaltro').style.display='block';
  }
  else{
	document.getElementById('bloccopagaltro').style.display='none';
  }
}
function FormDonaPayPal() {
	var form = document.FrmDatiCliente;
	var option_amount0 = form.option_amount0.value;
	var option_amount1 = form.option_amount1.value;
	var option_amount2 = form.option_amount2.value;
	var option_amount3 = form.option_amount3.value;

	 if(option_amount0 != "" & $.isNumeric(option_amount0)== false) {
         alert("L'importo inserito non è numerico.");
        return false;
    }
	
	 else if(option_amount1 != "" & $.isNumeric(option_amount1)== false) {
         alert("L'importo inserito non è numerico.");
        return false;
    }
	
	
	 else if(option_amount2 != "" & $.isNumeric(option_amount2)== false) {
         alert("L'importo inserito non è numerico.");
        return false;
    }

	 else if(option_amount3 != "" & $.isNumeric(option_amount3)== false) {
         alert("L'importo inserito non è numerico.");
		 form.option_amount3.focus();
        return false;
    }
	
	 else if(option_amount3 != "" & option_amount3<20) {
         alert("Non è possibile donare meno di 20 euro.");
		 form.option_amount3.focus();
        return false;
    }

	 //INVIA IL MODULO
	  else {
		 form.action = "https://www.paypal.com/cgi-bin/webscr";
		 form.submit();
	  }
  }
$(document).ready(function(){
	abilitaInput();
}); 
</script>
</head>
<body>
<div class="paypal-cont">
  <form class="form form-default" method="post" name="FrmDatiCliente" id="FrmDatiCliente">
    <div class="input-group clearfix">
      <label class="<%= FrmColLabel %> control-label" for="os0">Seleziona un importo</label>
      <div class="<%= FrmColCampo %>"><select class="form-select" name="os0" id="os0" onchange="abilitaInput(this.form)" style="max-width:90%; display:inline-block;">
          <option value="donazione €20.00">20.00 €</option>
          <option value="donazione €30.00" >30.00 €</option>
          <option value="donazione €50.00" >50.00 €</option>
          <option value="donazione offerta libera"> offerta libera (superiore a &#8364;50)</option>
        </select>
      </div>
    </div>
    <!--//input-group-->
    
    <div id="bloccopagaltro" style="display:none">
      <div class="input-group clearfix">
        <label for="option_amount3" class="<%= FrmColLabel %> control-label">Offerta libera</label><div class="<%= FrmColCampo %>">
        <input type="text" name="option_amount3" class="form-control" style="max-width:90%; display:inline-block;" id="option_amount3" value="<%= Replace(Trim(Request.Form("option_amount3")), ",", ".") %>">
        <strong>&#8364;</strong>
        <p class="help-text piccolo">Inserire solo valori numerici; es: 120.00</span> </p></div>
      </div>
      <!--//input-group--> 
    </div>
    <!--//bloccopagaltro-->
    <div class="text-center"><br>
      <input type="hidden" name="currency_code" value="EUR">
      <input type="hidden" name="option_select0" value="donazione €20.00">
      <input type="hidden" name="option_amount0" value="20.00">
      <input type="hidden" name="option_select1" value="donazione €30.00">
      <input type="hidden" name="option_amount1" value="30.00">
      <input type="hidden" name="option_select2" value="donazione €50.00">
      <input type="hidden" name="option_amount2" value="50.00">
      <input type="hidden" name="option_select3" value="donazione offerta libera ">
      <input type="hidden" name="option_index" value="0">
      <input type="hidden" name="cancel_return" value="<%= cartURLErrore %>">
      <input type="hidden" name="cmd" value="_xclick">
      <input type="hidden" name="business" value="<%= cnfEmailCommerce %>">
      <input type="hidden" name="lc" value="IT">
      <input type="hidden" name="item_name" value="<%= causale %>">
      <input type="hidden" name="no_note" value="0">
      <input type="hidden" name="currency_code" value="EUR">
      <input type="hidden" name="bn" value="PP-DonationsBF:btn_donateCC_LG.gif:NonHostedGuest">
      <input type="hidden" name="on0" value="<%= causale %>">
      <input type="image" src="https://www.paypalobjects.com/it_IT/IT/i/btn/btn_donateCC_LG.gif" border="0"  onclick="FormDonaPayPal()" alt="PayPal - Il metodo rapido, affidabile e innovativo per pagare e farsi pagare.">
      <img alt="" border="0" src="https://www.paypalobjects.com/en_US/i/scr/pixel.gif" width="1" height="1"></div>
    <!--center-->
  </form>
</div>
<!--paypal-cont-->
</body>
</html>