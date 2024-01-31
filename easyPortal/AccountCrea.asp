<!--#include virtual="/easyAdmin/ASPheader.asp"--> 
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"--> 
<!--#include virtual="/easyAdmin/function/fncForm.asp"--> 
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<% 
ModuloID = 3
FrmMostraEti = False
If FrmMostraEti = False Then FrmStile = " form-nolabel"
TipoRegistrazione = "portale"
ImpostaCampiRegistrazione(TipoRegistrazione)

Dim AnagraficaID, PortaleID
Dim email, password, PoAzienda
Dim SQL, rs

pb_step = 1		'Progress bar

If TipoUtente>=50 Then
	AnagraficaID = FixNumInt(request("AnagraficaID"),0)
Else
	AnagraficaID = IDUtente
End If

msgPrivacy = "Entra in "& CDSN &" gratuitamente, il Portale delle Eccellenze Italiane.<br>Cliccando su ACCEDI accetti le condizioni della privacy"

ConnectionApri()
If AnagraficaID>0 Then
	'***Verifica PortaleID
	SQL = "SELECT PortaleID, PoAzienda FROM Portale WHERE AnagraficaID=" & AnagraficaID 
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If rs.EOF Then
		PortaleID = 0
	Else
		PortaleID = rs("PortaleID")
		PoAzienda = rs("PoAzienda")
	End If
	rs.close
	Set rs = Nothing
End If
ConnectionChiudi()
%>
<script>
function onSubmit(token) { // invocata da g-recaptcha
	document.getElementById("FrmDatiUtente").submit();
	}

  function validate(event) {
	event.preventDefault();
	
	var form = document.FrmDatiUtente;
	var PoAzienda = form.PoAzienda;
	var password = form.password;
	var email = form.email;
	var email_reg_exp = /^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;
	var password_reg_exp = /^[A-Za-z0-9]\w{4,20}$/;
	var email_txt = email.value.trim();
//	var strongRegex = new RegExp("^(?=.*[a-z])(?=.*[A-Z])(?=.*[0-9])(?=.*[!@#\$%\^&\*])(?=.{8,})");
//    var mediumRegex = new RegExp("^(((?=.*[a-z])(?=.*[A-Z]))|((?=.*[a-z])(?=.*[0-9]))|((?=.*[A-Z])(?=.*[0-9])))(?=.{6,})");

	var privacy = form.PresaVisione;
	<% 
	If recaptcha_public_key<>"" Then
	  Response.Write("var checkcode = document.getElementById(""g-recaptcha-response"");") & vbcrlf
	Else
	  Response.Write("var checkcode = document.getElementById(""recaptcha_response_field"");") & vbcrlf
	End If
	%>
	if ((email_txt == "") || (email_txt == "undefined")) {
		 alert("inserisci la tua EMAIL");
		 email.focus();
		 return false;
	  }		
	 else if (!email_reg_exp.test(email_txt) || (email_txt == "") || (email_txt == "undefined")) {
	   alert("L'indirizzo email inserito non sembra corretto.");
	   email.select();
	   return false;
	}
	else if ((PoAzienda.value == "") || (PoAzienda.value == "undefined")) {
	   alert("inserisci il nome della vetrina");
	   PoAzienda.focus();
	   return false;
	}	
	else if ((password.value == "") || (password.value == "undefined")) {
	   alert("inserisci la PASSWORD");
	   password.focus();
	   return false;
	}	
	 else if (!password_reg_exp.test(password.value) ) {
	   alert("<%= RemoveHtmlTag(msgCheckPassword) %>");
	   password.select();
	   return false;
	}
	<% If recaptcha_public_key="" Then  %>
	else if (checkcode.value == "" || checkcode.value == "undefined") {
	  alert("Per proseguire è necessario inserire il codice di sicurezza");
	  checkcode.focus();
	  return false;
	}
	<% End If %>

	else if (!privacy.checked) {
	  alert("Per proseguire è necessario acconsentire all\'utilizzo dei dati personali per i fini previsti dall\'informativa.");
	  privacy.focus();
	  return false;
	}
	
	 //INVIA IL MODULO
	  else {
	 <% If recaptcha_public_key<>"" Then %>
		grecaptcha.execute();
	  <% Else %>
		form.submit();
	  <% End If %>
	  }
  }
  
 function onload() { //non rimuovere: indispensabile per recaptcha??
	var element = document.getElementById('btnsubmit');
	element.onclick = validate;
  }

</script>
<form action="/easyPortal/AccountCreaAgg.asp" method="post" role="form" name="FrmDatiUtente" id="FrmDatiUtente" accept-charset="UTF-8" class="form-sm<%= FrmStile %>">
  <fieldset>
    <%
  RigaForm "Scrivi il nome della tua "& etiPortaleAzienda, "PoAzienda" , "text", PoAzienda
   
  RigaForm LEmail, "email" , "text", email
  RigaForm lpsw, "password" , "password", password
    %>
    <div class="form-group clearcont">
      <div class="col-sm-12 hidden">
        <label for="show-hide">
          <input type="checkbox" id="show-hide" name="show-hide" value="" />
          &nbsp;&nbsp;&nbsp;&nbsp;
          Mostra password</label>
      </div>
    </div>
  </fieldset>
  <%
	  If recaptcha_public_key<>"" Then
		 RigaForm "", "recaptcha" , "Recaptcha",""	
	  Else
		  RigaForm etiSecurityCode, "" , "WebWizCaptcha",""
	  End If
	  RigaPrivacy()
	  
 
	  %>
  <div class="text-center">

    <% If AnagraficaID>0 Then %>
    <input name="AnagraficaID" type="hidden" id="AnagraficaID" value="<%= AnagraficaID %>" />
    <% End If %>
    <% If PageID>0 Then %>
    <input name="PageID" type="hidden" value="<%= PageID %>">
    <% End If %>
    <input name="ModuloID" type="hidden" value="<%= ModuloID %>">
    <input type="hidden" name="TitoloModulo" value="<%= TitoloPagina %>" />
    <input type="hidden" name="TipoRegistrazione" value="<%= TipoRegistrazione %>" />
    <% If TipoUtente=30 Then %>
    <div class="msgwarning">
      <p class="">Risulti già registrato su <%= cdsn %>: se hai dimenticato i dati di accesso <a href="/easyUsers/PswLost.asp">clicca qui</a><br></p>
    </div>
    <button class="btn btn-lg btn-default disabled" id="btnsubmit" type="button">Accedi</button>
    <% Else %><br>
    <button class="btn btn-lg btn-primary" id="btnsubmit" type="button" onclick="validate">Accedi</button>
    <script>onload();</script>
    <% End If 'PortaleID %>
  </div>
</form><br>

<!--<div class="row margin-bottom-20">
  <div class="col-sm-4">
    <h4 class="text-center">Sarai raggiungibile <br>
sempre e dovunque</h4>
    <p class="grande text-center">24h 7/7 la tua pagina è sempre attiva e consultabile</p>
  </div>
  <div class="col-sm-4">
    <h4 class="text-center">Un indirizzo<br>facile da ricordare</h4>
    <p class="grande text-center">Chiunque potrà trovarti con facilità anche con il nome che sceglierai.</p>
  </div>
  <div class="col-sm-4">
    <h4 class="text-center">Il contatto sarà <br>
immediato</h4>
    <p class="grande text-center">Da cellulare o da PC, i tuoi clienti ti raggiungeranno senza bisogno di muoversi da casa.</p>
  </div>
</div>-->
<script>
(function() {
	
	var PasswordToggler = function( element, field ) {
		this.element = element;
		this.field = field;
		
		this.toggle();	
	};
	
	PasswordToggler.prototype = {
		toggle: function() {
			var self = this;
			self.element.addEventListener( "change", function() {
				if( self.element.checked ) {
					self.field.setAttribute( "type", "text" );
				} else {
					self.field.setAttribute( "type", "password" );	
				}
            }, false);
		}
	};
	
	document.addEventListener( "DOMContentLoaded", function() {
		var checkbox = document.querySelector( "#show-hide" ),
			pwd = document.querySelector( "#password" ),
			form = document.querySelector( "#FrmDatiUtente" );
			
			form.addEventListener( "submit", function( e ) {
				e.preventDefault();
			}, false);
			
			var toggler = new PasswordToggler( checkbox, pwd );
		
	});
	
})();
</script>