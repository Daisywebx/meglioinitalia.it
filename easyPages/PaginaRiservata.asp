<!--#include virtual="/easyAdmin/ASPheader.asp"--> 
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"--> 
<!--#include virtual="/easyAdmin/function/fncForm.asp"--> 
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<% 
Dim arrRicordami(1,0)

arrRicordami(0,0) = "True"
arrRicordami(1,0) = EtiRicordaPsw

TipoRegistrazione = "pagineriservate"
ImpostaCampiRegistrazione(TipoRegistrazione)

ConnectionApri()
%>
<!doctype html>
<html lang="en">

<head>
  <title>Title</title>
  <!-- Required meta tags -->
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">

	<!-- Bootstrap CSS v5.2.1 -->
	<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.2.1/dist/css/bootstrap.min.css" rel="stylesheet"
	integrity="sha384-iYQeCzEYFbKjA/T2uDLTpkwGzCiq6soy8tYaI1GyVh/UjpbCx/TYkiZhlZB6+fzT" crossorigin="anonymous">
	<link rel="stylesheet" type="text/css" href="/pagine/css/stile.css">
</head>

<body>
<div class="row">
  <div class="col-sm-6">
    <h2>Pagina ad accesso riservato</h2>
    <% If opzUsersOpenRegistraz = True Then %>
    
   	 <% If CDSN="aldersoft.com" Then %>
    <p>Questa pagina &egrave; riservata ai <b>clienti </b> di <strong><%= st_ragsoc %></strong>. <br />
      Contatta lo staff di <strong>Aldersoft</strong> per richiedere la password.<br>
      Dal <strong>lunedì</strong> al <strong>venerdì</strong>: al mattino dalle <strong>08:00</strong> alle <strong>13:00</strong> - al pomeriggio dalle <strong>14:30</strong> alle <strong>19:00</strong><br>
      tel. <strong>010 3732423 / 010 391493 / 010 394503</strong><br>
      oppure scrivi a <a href="mailto:supporto@aldersoft.com">supporto@aldersoft.com</a>
      <% Else 'non aldersoft %>
    <p>Questa pagina &egrave; riservata ai <b>clienti </b> di <strong><%= st_ragsoc %></strong>. <br />
      Se non disponi delle credenziali di accesso <a href="<%= UrlRegistraz %>"> <b><%= etiregistrati %></b></a> gratuitamente nel sito.
      <% End If %>
    </p>
    <% Else 'opzUsersOpenRegistraz = False %>
    <p>Questa pagina &egrave; riservata ai clienti di <%= st_ragsoc %>. Se non disponi delle credenziali di accesso <a href="mailto:<%= AdminMail %>">richiedile alla nostra Assistenza Clienti.</a> </p>
    <% End If 'opzUsersOpenRegistraz %>
    <p>&nbsp;</p>
    <form role="form" action="/easyAdmin/login.asp" method="post" name="frmlogin" id="frmlogin" class="form-default">
      <fieldset>
        <%
	  '*** ESEMPIO : RigaForm(strEti, strInput, strInputTipo, strInputVal)
	  '*** strEti = Etichetta riga; strInput = nome campo; strInputTipo= tipo campo; strInputVal= valore campo 
		If eNUtenteRis>8 Then
		If opzLogin="login" Then
			RigaForm llogin, "login" , "text",""
		Else
			RigaForm lEmail, "email" , "text",""
		End If
		End If
		RigaForm lpsw, "password" , "password",""
		RigaForm "", "ricordami" , "checkbox",""
	  %>
        <div class="text-center">
          <input type="hidden" name="PageID" value="<%= PageID %>">
          <input name="ModuloID" type="hidden" value="<%= ModuloID %>">
          <input type="hidden" name="TipoRegistrazione" value="<%= TipoRegistrazione %>" />
          <button type="submit" rel="nofollow" class="btn btn-primary"><%= BtnSubmit %></button>
        </div>
      </fieldset>
    </form>
  </div>
  <!--col-sm-6-->
  <div class="col-sm-6">
    <% 
	'***ATTENZIONE!! TipoUtenteModificaDati limita opzUsersOpenRegistraz ai soli profili autorizzati 
	If opzUsersOpenRegistraz = True AND TipoUtenteModificaDati=bolTrue Then 
		Response.Write("<h2>"&LRegistraz&"</h2>")
   %>
    <script>
 function InviaModulo() {
	var form = document.FrmDatiUtente;
	var cognome = form.cognome;
	var email = form.email;
	var email_reg_exp = /^([a-zA-Z0-9_\.\-])+\@(([a-zA-Z0-9\-]{2,})+\.)+([a-zA-Z0-9]{2,})+$/;
	var privacy = form.PresaVisione;
	<% 
	If opzIndirizzo = True Then Response.Write("var citta = form.citta;") & vbcrlf
	If opzIndirizzo = True Then Response.Write("var prov = form.prov;") & vbcrlf
	If bolAttivaCaptcha = True Then 
		If recaptcha_public_key<>"" Then
		  Response.Write("var checkcode = document.getElementById(""g-recaptcha-response"");") & vbcrlf
		Else
		  Response.Write("var checkcode = document.getElementById(""recaptcha_response_field"");") & vbcrlf
		End If
	End If	'bolAttivaCaptcha
	%>
	if ((email.value == "") || (email.value == "undefined")) {
		 alert("Per proseguire, digita la tua e-mail.");
		 email.focus();
		 return false;
	  }		
	   else if (!email_reg_exp.test(email.value) || (email.value == "") || (email.value == "undefined")) {
		 alert("L'indirizzo email inserito non sembra corretto.");
		 email.select();
		 return false;
	  }
	<% If bolRequired("cognome")=True Then %>
	if ((cognome.value == "") || (cognome.value == "undefined")) {
	   alert("Per proseguire, digita il tuo nome completo.");
	   cognome.focus();
	   return false;
	}	
	<% End If %>

	<% If bolRequired("citta")=True Then %>
	else if ((citta.value == "") || (citta.value == "undefined")) {
	   alert("Il campo Comune è obbligatorio.");
	   citta.focus();
	   return false;
	} 
	<% End If %>

	<% If bolAttivaCaptcha = True AND azione="inserisci" Then %>
	else if (checkcode.value == "") {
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
		 form.submit();
	  }
  }

</script>
    <form action="/easyUsers/UtenteAgg.asp" method="post" role="form" name="FrmDatiUtente" id="FrmDatiUtente" accept-charset="UTF-8" class="form-default">
      <fieldset>
        <!--#include virtual="/easyUsers/UtenteMod_inc.asp"-->
        <% ConnectionChiudi()%>
        <div class="<%= UsersCol2Size %>">
          <%
	  If bolAttivaCaptcha = True Then 
		  If recaptcha_public_key<>"" Then
			  RigaForm "", "" , "Recaptcha",""
		  Else
			  RigaForm etiSecurityCode, "" , "WebWizCaptcha",""
		  End If
	  End If 'bolAttivaCaptcha 
	  RigaPrivacy()
	  %>
          <div class="text-center">
            <% If AnagraficaID<>"" Then %>
            <input name="AnagraficaID" type="hidden" id="AnagraficaID" value="<%= AnagraficaID %>" />
            <% End If %>
            <% If PageID>0 Then %>
            <input name="PageID" type="hidden" value="<%= PageID %>">
            <% End If %>
            <input name="ModuloID" type="hidden" value="<%= ModuloID %>">
			<input name="GoBack" type="hidden" value="<%= GoBack %>">
            <input type="hidden" name="TitoloModulo" value="<%= TitoloPagina %>" />
            <input type="hidden" name="TipoRegistrazione" value="<%= TipoRegistrazione %>" />
            <button class="btn btn-primary" onclick="InviaModulo()" type="button"><%= BtnSubmit %></button>
          </div>
        </div>
        <!--text-center + UsersCol2Size-->
      </fieldset>
    </form>
    
    
    <%	
		
	End If 'opzUsersOpenRegistraz = True
		%>
  </div>
  <!--col-sm-6--> 
</div>
<!--row-->
<script src="/js/jquery/jquery.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.2.1/dist/js/bootstrap.min.js"
integrity="sha384-7VPbUDkoPSGFnVtYi0QogXtr74QeVeeIs99Qfg5YCF+TidwNdjvaKZX19NZ/e6oz" crossorigin="anonymous">
</script>
<script>
$(".toggle-password").click(function() {

  $(this).toggleClass("fa-eye fa-eye-slash");
  var input = $($(this).attr("toggle"));
  if (input.attr("type") == "password") {
    input.attr("type", "text");
  } else {
    input.attr("type", "password");
  }
});
</script>
</body>

</html>