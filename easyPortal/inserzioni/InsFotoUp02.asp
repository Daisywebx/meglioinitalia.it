<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<PortaleinsUtenti Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

TitoloPagina = "Pubblica Foto"
%>
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<!doctype html><html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" --> 
<title><%= TitoloPagina %></title>
<!-- #EndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= BodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- #BeginEditable "fullwidth-top" --><!-- #EndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- #BeginEditable "contenuto" -->
            <p>Sono stati inviati sul Server i seguenti files:</p>
      <table width="100%" border="1" cellspacing="0" cellpadding="2" align="center">
        <tr> 
          <th>N</th>
          <th>Nome originale del file</th>
          <th>Nome sul Server</th>
          <th>Dimens.</th>
        </tr>
<%
On Error Resume Next

Dim IDInserzioni
Dim SQL, rs
Dim newname, nomeperc
Dim leadzero
Dim elencofile, imgfile
Dim foto
Dim intCount
Dim totfile
Dim fs
Dim item, form, value
Dim i

If cint(TipoUtente)>= redazione Then
	nomeperc = Server.MapPath("/easyup/inserzioni")
Else
	nomeperc = Server.MapPath("/easyUp/users/" & IDutente)
End If
Set fs = Server.CreateObject("Scripting.FileSystemObject")
If fs.FolderExists(nomeperc)=False Then 
	fs.CreateFolder (nomeperc)
End If
intCount=0
totfile = 0

Set elencofile = Server.CreateObject("aspSmartUpload.SmartUpload")
elencofile.AllowedFilesList = "jpg, gif, png"
elencofile.MaxFileSize = 30000
elencofile.Upload '  Upload

'*** LEGGO i campi form associati ai file (aggiornamento database)
IDinserzioni = elencofile.Form("IDinserzioni")
backpage = elencofile.Form("backpage")
For each imgfile In elencofile.Files
	totfile = totfile + 1
	newname = fixFile(imgfile.FileName)
	foto = newname
	If not imgfile.IsMissing Then
		'rs(imgfile.Name) = newname
		newname = nomeperc & "\" & newname
		'cancello il file precedente, se esistente
		If fs.FolderExists(nomeperc) Then 
 			If fs.FileExists(newname) Then 
				fs.DeleteFile newname
			End If
 		Else
			fs.CreateFolder nomeperc
			If fs.FileExists(newname) Then 
				fs.DeleteFile newname
			End If
		End If
		Set fs = Nothing
		'fine cancello il file
		imgfile.SaveAs(newname)
		'  Display the properties of the current file
		Response.Write "<tr><td>" & totfile & "</td><td>" & imgfile.FilePathName & "</td><td>" & newname & "</td><td>" & imgfile.Size\1024 & " Kb</td></tr>"
		intCount = intCount + 1
	End If
Next
Set elencofile = Nothing
%>    
      </table>
<%
'*** AGGIORNA DATABASE
If IDInserzioni<>"" AND err=0 Then
	SQL= "SELECT PIfoto FROM Portaleinserzioni WHERE InserzioniID="& IDInserzioni
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic
	If not rs.EOF Then
			rs("PIfoto") = foto
			rs.update
	End If
	rs.Close
	Set rs = Nothing
	%><!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"--><% Else
	Response.Write("Database non aggiornato") & "<br />"
	Response.Write(IDInserzioni) & "<br />"
End If

If Err Then
	Response.Write "<p class='evidenza'><br /><font color='Red'>ATTENZIONE! Si  verificato un errore: " & intCount & " file(s) inviati.</font><br /><br />"
	If Err.Number=-2147220399 OR Err.Number=-2147220494 Then
		Response.Write "Gli errori sono stati causati dal formato dei file inviati: "
		Response.Write "<br />ti ricordiamo che le immagini non devono superare i 50 Kb<br /> "
		Response.Write " e che gli unici formati accettati sono GIF e JPG"
	Else
		Response.Write "<br />Prova a ripetere l'invio partendo da <font color='Red'><a href='"& referer &"'>questa pagina</a></font><br />"
	Response.Write "Se l'errore   persistente, manda il seguende messaggio ad Aldersoft: "
	Response.Write "<br /><font color='Blue'>" & Err.Number & " " & Err.Description &"</font>"
	End If
	Response.Write "<hr>"
Else
	If backpage<>"" Then
		Response.Redirect backpage
	Else
		Response.Redirect "ElencoInserzioni.asp"
	End If	
End If
%>
      <!-- #EndEditable --> </main>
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
  <!-- #BeginEditable "fullwidth-bottom" -->&nbsp;<!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
