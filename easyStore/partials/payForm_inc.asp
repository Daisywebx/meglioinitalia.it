<script>
    function onSubmit(token) { // invocata da g-recaptcha
        document.getElementById("FrmAcquista").submit();
        //alert('Grazie ' + document.getElementById('cognome').value);
    }
    function validate(event) {
        event.preventDefault();
        
        var form = document.FrmAcquista;
        var cognome = form.cognome;
        var email = form.email;
        var email_reg_exp = /^([a-zA-Z0-9_\.\-])+\@(([a-zA-Z0-9\-]{2,})+\.)+([a-zA-Z0-9]{2,})+$/;
        var tel1 = form.tel1;
        var privacy = form.PresaVisione;
        var condizionivendita = form.condizionivendita;
        
        if ((cognome.value == "") || (cognome.value == "undefined")) {
        alert("<%= MsgCampoObbligatorio(Lcognome) %>");
        cognome.focus();
        }	
        else if ((tel1.value == "") || (tel1.value == "undefined")) {
        alert("<%= MsgCampoObbligatorio(LTel1) %>");
        tel1.focus();
        }	
        else if ((email.value == "") || (email.value == "undefined")) {
        alert("<%= MsgCampoObbligatorio(LEmail) %>");
        email.focus();
        }		
        else if (!email_reg_exp.test(email.value) || (email.value == "") || (email.value == "undefined")) {
        alert("<%= MsgCampoVerifica(LEmail) %>");
        email.select();
        }
        else if (!condizionivendita.checked) {
        alert("<%= MsgCampoObbligatorio(eticondizionivendita) %>");
        privacy.focus();
        }
        else if (!privacy.checked) {
        alert("<%= MsgCampoObbligatorio(etiPrivacyPolicy) %>");
        privacy.focus();
        }
        else {
        grecaptcha.execute();
        form.submit();
        }
    }
    function onload() { //non rimuovere: indispensabile per recaptcha??
        var element = document.getElementById('btnsubmit');
        element.onclick = validate;
    }
 </script>
<p class="text-justify"> Si prega di compilare accuratamente il modulo per consentire la rapida esecuzione dell'ordine.</p>
<p class="evidword">I campi segnalati con l'asterisco sono obbligatori. </p>
<div class="row">
<div class="<%= SizeColImages %>"><img src="/easyUp/store/min/<%= SchedaIco %>" class="img-fluid"></div>
<div class="<%= SizeColDescr %>">
<form action="<%= ThisPage() %>" method="post" name="FrmAcquista" id="FrmAcquista">
<%
RigaForm "Opera", "opers" , "static", SchedaTitolo & " - " & ProdottoNome 
RigaForm etiPrezzo, "prezzo" , "static", euro(ProdPrezzo) & " Euro"
'RigaForm "N. Copie", "copie" , "numeric", 1
%>
<% If TipoUtente=999 Then %>
<tr>
<th valign="top" ><%= etiPagamento %> &nbsp;&nbsp;&nbsp;
<div style="float:right; margin:-10px;width:20px; height:20px;position:relative;"><span class="required-message"><i class="fa fa-asterisk"></i></span></div>
</th>
<td colspan="3"><select class="form-select" name="Pagamento">
    <option value="0" selected="selected">- Scegli -</option>
    <option value="6">Bonifico bancario</option>
    <option value="7">Paypal</option>
</select></td>
</tr>
<tr>
<th valign="top" >Spese di spedizione (Italia)</th>
<td colspan="3">&nbsp;<%= SpedCosto %> Euro</td>
</tr>
<% End If %>
<div class="row">
    <div class="col-sm-6">
    <% RigaForm LNome, "nome" , "text", request("nome")  %>
    </div>
    <div class="col-sm-6">
    <%  RigaForm LCognome, "cognome" , "text", request("cognome") %>
    </div>
    <div class="col-sm-12">
    <% RigaForm LCodFisc, "codfisc" , "text", request("codfisc") %>
    </div>
    <div class="col-sm-12">
    <% RigaForm LIndirizzo, "indirizzo" , "text",FixDatiInput(request("indirizzo")) %>
    </div>
    <div class="col-sm-4">
    <% RigaForm LCitta, "citta" , "text",FixDatiInput(request("citta")) %>
    </div>
    <div class="col-sm-4">
    <% RigaForm LCAP, "CAP" , "text", FixDatiInput(request("cap")	) %>
    </div>
    <div class="col-sm-4">
    <% RigaForm Lprov, "prov" , "select",FixDatiInput(request("prov")	)	 %>
    </div>
    <div class="col-sm-12">
    <% RigaForm LNazione, "nazione" , "static", "Italia" %>
    </div>
    <div class="col-sm-6">
    <% RigaForm LTel1, "tel1" , "tel", FixDatiInput(request("tel1")) %>
    </div>
    <div class="col-sm-6">
    <% RigaForm LTel2, "tel2" , "tel",FixDatiInput(request("tel2")) %>
    </div>
</div>
<%
RigaForm LEmail, "email" , "email", email
RigaForm LMessaggio, "messaggio" , "textarea", FrmMessaggioTxt
If recaptcha_public_key<>"" Then
    RigaForm "", "recaptcha" , "Recaptcha",""		'niente etichetta (recaptcha invisible)
Else
    RigaForm etiSecurityCode, "" , "WebWizCaptcha",""
End If

%>
 <div class="row form-group ">
  <label class="<%= FrmColLabel %> control-label" for="CondizioniVendita">
  <%= etiCondizioniVendita %>
  <div class="required-message" title="" data-bs-toggle="tooltip" data-original-title="Campo obbligatorio"><span class="fas fa-asterisk"></span></div>
  </label>
  <div class="<%= FrmColInput %>">
    <label class="checkbox-cont  help-text">
    <input name="condizionivendita" <%= checked("True",request("condizionivendita")) %> id="condizionivendita"  type="checkbox" value="True" >
    <span class="checkmark"></span> <%= MsgPresaVisione %>
    </label>
    <%
    RigaPrivacy() 
    %>
</div>

    <hr />  
    <div class="text-center mb-5">
        <input name="conferma" type="hidden" value="True" />
        <input name="SchedaID" type="hidden" id="SchedaID" value="<%= SchedaID %>" />
        <input name="ProdottoID" type="hidden" id="ProdottoID" value="<%= ProdottoID %>" />
        <button class="btn btn-lg btn-primary" id="btnsubmit" type="button"><%= lcompra %></button>
        <script>onload();</script> 
    </div>
</form>