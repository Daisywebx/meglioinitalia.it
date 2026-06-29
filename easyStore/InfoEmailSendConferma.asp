<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncMail.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2
bcLiv2= "Invia mail"

Dim SchedaID, SchCod
Dim SchedaIco, SchNome, LinkScheda, SchDescr
Dim TitoloMessaggio, email
Dim fromWho, toWho, toBcc, Subject, Body 
Dim blnMail
Dim VarNome
Dim TipoUtenteSel
Dim Sql, rs
Dim Messaggio, ParamBack
Dim TotUtenti, arrUtenti
Dim i

SettoreNome = Trim(Request("SettoreNome"))
CategoriaNome = Trim(Request("CategoriaNome"))
SubcatNome= Trim(Request("SubcatNome"))
VarNome = Trim(Request("VarNome"))
CategoriaID = Trim(Request("CategoriaID"))
SchNome = Trim(Request("SchNome"))
SchedaID = Trim(Request("SchedaID"))
SchCod = Trim(Request("SchCod"))
SchPrezzo = Trim(Request("SchPrezzo"))
SchSconto = Trim(Request("SchSconto"))
SchDescr = Trim(Request("SchDescr"))
SchedaIco = Trim(Request.Form("SchedaIco"))
email = Trim(Request.Form("Email"))
TipoUtenteSel = Trim(Request.Form("TipoUtenteSel"))
TitoloMessaggio = Trim(Request.Form("oggetto"))
Messaggio = Trim(Request.Form("Messaggio"))
If Messaggio<>"" AND Not IsNull(Messaggio) Then Messaggio = FixTesto(Messaggio)
ParamBack = Request.Form("ParamBack")

If TipoUtenteSel="" OR IsNull(TipoUtenteSel) Then TipoUtenteSel = 999
If email<>"" AND Not IsNull(email) Then TipoUtenteSel = 999
If TitoloMessaggio = "" OR IsNull(TitoloMessaggio) Then TitoloMessaggio = Trim(SchCod & " " & SchNome)
NomeCategoriaFull = SettoreNome & " - " & CategoriaNome
If SubcatNome<>"" AND Not IsNull(SubcatNome) Then NomeCategoriaFull = NomeCategoriaFull & " - " & SubcatNome
If ModURLRewrite = True Then
	LinkScheda = CreaLinkStore( NomeCategoriaFull, CategoriaID, 1, SchNome, SchedaID, lang ) 
Else
	LinkScheda = "/easyStore/SchedeVedi.asp?SchedaID=" & SchedaID & Paramback
End If 'ModURLRewrite
LinkScheda = "https://www." & CDSN & LinkScheda
backpage = "/easyStore/InfoEmailSend.asp?SchedaID=" & SchedaID

If TipoUtenteSel<>999 Then
	SQL = "SELECT AnagraficaID, Email From Anagrafica"
	SQL = SQL & " Where TipoUtente=" & TipoUtenteSel
	SQL = SQL & " AND Email<>''"
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If not rs.EOF Then
		arrUtenti = rs.GetRows()
		TotUtenti = UBOUND(arrUtenti,2)
		TotUtenti = cint(TotUtenti)
	Else
		TotUtenti = -1
	End If
	rs.Close
	Set rs = Nothing
	ConnectionChiudi()
End If

TitoloPagina = "<em>"& bcLiv2 &"  </em> " & SchNome
pageMetaTitle = CDSN & " " & etiPDC & ": " & bcLiv2
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
      <%
		If (Email="" OR IsNull(Email)) AND (TipoUtenteSel=0) Then 
			errorform "[ <strong>EMAIL oppure LISTA UTENTI</strong> ] " & RequiredMsgStr , backpage
		End If
        '*** Altre verifiche
		If TipoUtenteSel=0 Then
			blnMail = FixBoolean(CheckMail(email))
			If blnMail=False Then
				errorform "[ <strong>Email</strong> ] " & RequiredMsgStr , backpage
			End If
        End If
		'Response.Write("AAA" & TipoUtenteSel & "**" & email & "---" & errore)
        If errore=0 Then
            subject = TitoloMessaggio
			'Response.Write("subject " & subject)
            '*** Invio mail al cliente
			fromWho = AdminMail 'controllo SPAM
            toWho = email
            If lcase(email)="test@aldersoft.com" Then toWho = "test@aldersoft.com" 
            toBcc = ""	'sviluppo@aldersoft.com
			
            'Body = lcase(LData) & ": <strong>" & Now() & "</strong> "  
			Body = "<strong>" & st_ragsoc & "</strong> <br />"  
			Body = Body & "<strong>" & st_telfax & "</strong> <a href=""mailto:"""& AdminMail &""""">" & AdminMail&"</a><br /><br />"  
			
			If Messaggio<>"" AND IsNull(Messaggio)=False Then 
				 Body = Body & "<br />" & Messaggio & " <br /><br />"
			End If
			
			Body = Body & " <h2>" & etiNoteRiga & " " & EtiSchede & "</h2>"
			Body = Body & NomeCategoriaFull & " - " & SchNome &"<br />"
			If SchCod<>"" AND Not IsNull(SchCod) THEN 
				Body = Body & etiCodice & ": <strong>" & SchCod &"</strong><br />"
			End If
			If SchPrezzo<>""  Then
				 Body = Body & "<br />" & etiPrezzo & ": <strong>" & SchPrezzo & " &#8364;</strong> <br />"
			End If
			If SchSconto<>""  Then
				 Body = Body & "<br />" & etiSconto & ": <strong>" & SchSconto & " &#8364;</strong> <br />"
			End If
			If VarNome<>"" AND Not IsNull(VarNome) THEN 
				Body = Body & EtiVariante & ": <strong>" & VarNome &"</strong><br />"
			End If  
			If SchedaIco<>"" AND IsNull(SchedaIco)=False Then 
               Body = Body & "<img src=""http://www." & CDSN & SchedaIco & """ border=""0"" align=""absmiddle"" /> <br /><br />"
            End If
			If SchDescr<>"" AND IsNull(SchDescr)=False Then 
				 Body = Body & "<br />" & SchDescr & " <br /><br />"
			End If
			
			Body = Body & "Per maggiori dettagli &nbsp;<strong><a href=""" & LinkScheda & """>clicca quì</a></strong>"
            Body = Body & "<br /><br />"
            EmailApplicaCSS = 1 	'0 - rimuove la formattazione CSS
			
'			Response.Write("<br>fromWho " & fromWho)
'			Response.Write("<br>toWho " & toWho)
'			Response.Write("<br>Subject " & Subject)
'			Response.Write("<br>Body " & Body)
'			Response.Write("<br>TipoUtenteSel " & TipoUtenteSel)
			If TipoUtenteSel<>999 Then
				For i=0 To TotUtenti
					toWho = arrUtenti(1,i)
					InviaMail fromWho, toWho, toBcc, Subject, Body
					'Response.Write("<br>" & toWho)
					
				Next
			End If
			If email<>"" Then 
            	InviaMail fromWho, toWho, toBcc, Subject, Body
				'Response.Write("<br>" & toWho)
			End If
         End If 
		 
		 If errore=0 Then
		 	Response.Redirect(backpage & "&conferma=true")
		 End If  
		 %>
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>