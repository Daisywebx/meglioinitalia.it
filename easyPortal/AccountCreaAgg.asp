<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"--> 
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"--> 
<!--#include virtual="/easyPortal/setup/cnfPortale.asp"-->
<% 
ModuloID = 3
TitoloPagina = "Nuovo account"
'on error resume next
MostraHeaderMenu = False
ContSize = MenuSxSize + ContSize + MenuDxSize
MenuSxSize = 0
MenuDxSize = 0


SUB VerificaCampiObbligatori(nTipoForm)'nTipoForm: 0 = standard, 1 = multipart-form 
  'Richiede var MsgErrore
  Dim campo, i
  
  ImpostaCampiRegistrazione(TipoRegistrazione)
  
  If isArrayEmpty(arrCampiObbligatori)=False Then
	For i = 0 to Ubound(arrCampiObbligatori,2)
	  If nTipoForm=1 Then
		  campo = objUpload.Value(arrCampiObbligatori(0,i))
	  Else
		  campo = request(arrCampiObbligatori(0,i))
	  End If
	  If campo="" AND arrCampiObbligatori(1,i)<>"" Then
		  MsgErrore = MsgErrore &  arrCampiObbligatori(1,i) & " "
		  errore = errore + 1
		  'Response.Write(errore & " errore<br>")
	  End If
	Next
	If MsgErrore<>"" Then MsgErrore = "I seguenti campi obbligatori non nono stati completati: " & MsgErrore & "<br>"
  End If     'isArrayEmpty(arrCampiObbligatori)=False
End SUB

Dim PortaleID, AnagraficaID, TipoAnagrafica
Dim email, blnMail, password, PoAzienda
Dim device, user_agent
Dim arrRecord, totRecord
Dim AnagraficaIDCheckDB, TipoAnagraficaCheckDB, TipoanagraficaOLD
Dim SQLfound, RSfound, TotFound
Dim SQL, rs
Dim i

TipoAnagrafica = 1
azione = "inserisci"
backPage = "/iscrizione"
device = RilevaDevice()
user_agent = Request.ServerVariables("HTTP_USER_AGENT")

AnagraficaID = FixNumInt(request("AnagraficaID"),0)
email = FixTesto(request("email"))
password = FixTesto(request("password"))
PoAzienda = FixTesto(request("PoAzienda"))
TipoRegistrazione = request("TipoRegistrazione")

''*** verifica campi obbligatori
VerificaCampiObbligatori(0)

ConnectionApri()
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- InstanceBegin template="/Templates/base.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= TitoloPagina %></title>
<!-- InstanceEndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- InstanceBeginEditable name="head" -->
<!-- InstanceEndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= BodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- InstanceBeginEditable name="fullwidth-top" --><!-- InstanceEndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- InstanceBeginEditable name="contenuto" -->
<%
'*** verifica email
blnMail = CBool(CheckMail(email))
If blnMail=False Then
	errorform "Indirizzo <b>Email</b> non valido - <b>Email</b> address is not valid", backpage
End If

If errore = 0 Then
	'***Verifica unicità email
	SQLfound = "SELECT AnagraficaID, email, anagrafica.TipoUtente, ListTipoutente.TipoUtenteAccedePDC FROM anagrafica Left JOIN ListTipoutente ON anagrafica.tipoutente=ListTipoutente.TipoUtenteID WHERE lcase(email)='"& lcase(email) &"' AND TipoUtente>1"
	'Response.Write(SQLfound)
	'Response.End
	set RSfound = GetRecordset(SQLfound,0)
	If not RSfound.EOF Then	'l'email è già presente (possono eeserci più registrazioni)
	  arrRecord = RSfound.GetRows()
	  totRecord = ubound(arrRecord, 2)
	Else				'non ci sono duplicati di email
	  totRecord = -1
	End If
	Set RSfound = Nothing
	
	If totRecord>=0 Then
	  'CASI:
	  'a * email già presente, stesso Tipoutente (iscriz. duplicata)
	  'b * email già presente, da aggiornare TipoUtente
	  'c * email bloccata
	  For i=0 to TotRecord
		'*** Verifica DatiDB
		AnagraficaIDCheckDB = arrRecord(0,i)
		TipoAnagraficaCheckDB = cint(arrRecord(2,i))
		'*** TipoUtente bloccato
		If TipoAnagraficaCheckDB = 30 Then
		    errorform "La LOGIN scelta (il campo email) è già in uso, devi sceglierne un'altra", backpage
		End If		'TipoAnagraficaCheckDB = 30
	  Next
	End If			'totRecord>=0
	
	'*** Verifica unicità POAzienda
	SQLfound="SELECT COUNT(PortaleID) AS Conta FROM portale LEFT JOIN Anagrafica ON portale.AnagraficaID= Anagrafica.AnagraficaID WHERE lcase(PoAzienda)='"&lcase(PoAzienda)&"' AND TipoUtente=30"
	'Response.Write(SQLfound)
	set RSfound = GetRecordset(SQLfound,0)
	TotFound = cdbl(RSfound("Conta"))
	Set RSfound = Nothing
	If TotFound>0 Then
		errorform etiPortaleAzienda & ": il nome è già in uso: siamo spiacenti non è disponibile. Per favore scegline uno diverso", backpage
	End If
	
	If errore = 0 Then
	  '*** Begin A Transaction
	  Connection.BeginTrans
	  Set rs = Server.CreateObject("ADODB.Recordset")
	  
		'*** Crea Account
	  SQL = "INSERT INTO Anagrafica (Azienda, TipoUtente, Login, Password, Email, Bool1, Bool2 ,Bool3, DataIns, Device, USER_AGENT) VALUES ('', " & TipoAnagrafica &", '"& email &"', '" & Password & "', '" & Email & "','1','1','1',  Now(),'" & device &"','"& user_agent & "')" 
	  Connection.Execute SQL
	  
	  SQL = "SELECT LAST_INSERT_ID() as Last"
	  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	  AnagraficaID  = rs("Last")
	  rs.close
	  
	  SQL = "INSERT INTO portale (AnagraficaID, POTipo, PoAzienda, PoEmail1, PoDataIns, POPeriodoProva) VALUES ("& AnagraficaID& ", "& POTipoIscrizione &",'" & PoAzienda &"', '" & Email & "', Now(),'1')"
	  Connection.Execute SQL
	  
	  SQL = "SELECT LAST_INSERT_ID() as Last"
	  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	  PortaleID  = rs("Last")
	  rs.close
	  Set rs = Nothing
	  
	  If err>0 Then
		Connection.RollBackTrans
		errorForm "Si è verificato un errore: la registrazione non è stata completata. Ti preghiamo di segnalare questo errore alla redazione", backpage
	  Else
		Connection.CommitTrans 	
		Session("NuovoAccount") = 1
		Session("IDUtente") = AnagraficaID
		Session("TipoUtente") = TipoAnagrafica
		Session("lang") = lang
		Session("pdc") = 1
		Response.Cookies("NuovoAccount") = 1
		Response.Cookies("NuovoAccount").Expires = Date() + 1
		
		Response.Cookies("user")("ID") = AnagraficaID
		Response.Cookies("user")("tipo") = TipoAnagrafica
		Response.Cookies("tipo") = TipoAnagrafica
		Response.Cookies("user")("TipoUtenteEti") = "Iscrizione temporanea"
		Response.Cookies("user")("lang") = lang
		Response.Cookies("user")("pdc") = 1
	  End If
	End If		'errore = 0
	
End If

If errore>0 Then
	If msgErrore<>"" Then
		RiepilogoErrori()
	Else
		Response.Write(err.description)
	End If
Else
	'Response.Write("Grazie per esserti registrato: riceverai a breve una email di conferma.<br>Ti preghiamo di completare la tua iscrizione  <a class=""btn btn-primary"" href=""/easyPortal/AccountDove.asp?PortaleID="& PortaleID &""">cliccando qui</a>.")
	Response.Redirect "/easyPortal/AccountDove.asp?PortaleID="& PortaleID
End If
%>



<!-- InstanceEndEditable --> </main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menudx_inc.asp" --></nav>
      <% End If %>
    </div>
  </div>
  <!--// rox + cnfStileGriglia --> 
  <!-- InstanceBeginEditable name="fullwidth-bottom" -->&nbsp;<!-- InstanceEndEditable -->
  <div id="page-note"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<% ConnectionChiudi() %>