<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
If TipoUtente<Redazione Then	'vedi aspheader.asp
	Response.Redirect "/entra"
End If 

bcLiv2 = "Invio Immagini"
TitoloPagina = "Invio Immagini"

Dim IDUpload
Dim titolo, NewsHome
Dim SQL, rs
Dim foto(5)
Dim img, i
Dim maxfoto
Dim percFile
Dim Paramback

TitoloPagina = "Invio " & etiImmagini

IDUpload = Request("ID")
ModuloID = Request("ModuloID")
If ModuloID="" Then
	ModuloID = 1
End If
ParamBack = ParamPagina(Request.QueryString, "ModuloID")
If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "") 'la funzione restituisce il ? iniziale

SELECT CASE ModuloID
	CASE "1"		'NEWS
		If IDUpload="" Then
			maxfoto = 5
		Else
			maxfoto = 1
		End If
	CASE "3"		'PORTALE
		maxfoto = 1
	CASE "5"		'USERS
		maxfoto = 1
	CASE "6"		'EVENTS
		maxfoto = 1	
	CASE "8"		'Maps
		maxfoto = 1	
	CASE ELSE
		maxfoto = 5
END SELECT


If IDUpload<>"" Then 
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	If ModuloID=1 Then 
		Backpage = "/easyPages/PagesElenco.asp?" & Request.QueryString
		SQL = "SELECT titolo" & LangAreaPred &", foto1, evid2 FROM news WHERE PageID ="& IDUpload 
		rs.Open SQL, Connection, adOpenStatic, adLockOptimistic 
		If not rs.EOF Then
			titolo = rs("titolo" & LangAreaPred)
			NewsHome = rs("evid2")
			For i = 1 to maxfoto
				If IsNull(rs("foto"&i))=False Then
					foto(i) = rs("foto"&i)
					If Not(foto(i))="" Then
						If Instr(foto(i),"_m.")=0 Then foto(i) = replace(foto(i), ".","_m.")
						foto(i) = percFile & "min/" & foto(i)
					End If
				Else
					foto(i) = ""
				End If
			Next
		End If
		rs.Close
	End If
	If ModuloID=3 Then 
		Backpage = "/easyPortal/ePElenco.asp?" & Request.QueryString
		SQL = "SELECT POazienda, POfoto1 FROM Portale WHERE PortaleID ="& IDUpload 
		'Response.Write(SQL)
		rs.Open SQL, Connection
		If not rs.EOF Then
			titolo = rs("POazienda")
			foto(1) = rs("POfoto1")
			If IsNull(rs("POfoto1"))=False Then
				If Instr(foto(1),"_m.")=0 Then foto(1) = replace(foto(1), ".","_m.")
				foto(1) = percFile & "min/" & rs("POfoto1")
			End If	''IsNull(rs("POfoto1"))=False
		End If
		rs.Close
	End If		'ModuloID
	
	If ModuloID=5 Then 
		Backpage = "/easyUsers/UtenteElenco.asp?" & Request.QueryString
		SQL = "SELECT nome, cognome, nick, Immagine FROM Anagrafica WHERE AnagraficaID ="& IDUpload 
		'Response.Write(SQL)
		rs.Open SQL, Connection
		If not rs.EOF Then
			titolo = Trim(rs("nome") & " " & rs("cognome"))
			If titolo= "" Then titolo = rs("nick")
			foto(1) = rs("Immagine")
			If IsNull(foto(1))=False Then
				If Instr(foto(1),"_m.")=0 Then foto(1) = replace(foto(1), ".","_m.")
				foto(1) = percFile & "min/" & foto(1)
			End If	''IsNull(rs("POfoto1"))=False
		End If
		rs.Close
	End If		'ModuloID
	
	
	If ModuloID=6 Then 
		Backpage = "/easyEvents/EventiElenco.asp?" & Request.QueryString
		SQL = "SELECT EventiIco, EventiTitolo"& LangAreaPred &" FROM eventi WHERE EventiID ="& IDUpload 
		rs.Open SQL, Connection
		If not rs.EOF Then
			titolo = rs("EventiTitolo" & LangAreaPred)
			foto(1) = rs("EventiIco")
		End If
		If foto(1)<>"" AND IsNull(foto(1))=False Then
			If foto(1)<>"" Then foto(1) = percFile & "min/" & foto(1)
		End If
		rs.Close
	End If		''ModuloID
	
	If ModuloID=8 Then 
		Backpage = "/easyMap/MappaCoordElenco.asp?" & Request.QueryString
		SQL = "SELECT CoordImg, CoordNome FROM MappaCoord WHERE MappaCoordID ="& IDUpload 
		rs.Open SQL, Connection
		If not rs.EOF Then
			titolo = rs("CoordNome")
			foto(1) = rs("CoordImg")
		End If
		If rs("CoordImg")<>"" AND IsNull(rs("CoordImg"))=False Then
			If foto(1)<>"" Then foto(1) = percFile & "min/" & foto(1)
		End If
		rs.Close
	End If		''ModuloID

	Set rs = Nothing
	ConnectionChiudi()
End If


TitoloPagina = TitoloPagina & "<br />" & titolo 
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= TitoloPagina %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head><body class="<%= BodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
      <div class="testo">
        <p>Questo modulo gestisce<strong> l'invio e il ridimensionamento automatico delle immagini</strong>. <br />
          Ricorda che le immagini
          devono essere gi&agrave; pronte adesso sul tuo computer.<br />
          Rispetta le specifiche tecniche sottoindicate, altrimenti
          le immagini non saranno trasmesse nel sito</p>
        <p><%= MsgHelpHover %></p>
      </div>
      <div class="h_title1">Invia nuova immagine</div>
      <form action="/js/jQuery-File-Upload/MultiUpload.asp" method="post" enctype="multipart/form-data" name="InviaImmagini" id="InviaImmagini">
        <table class="table" width="100%" cellspacing="1" cellpadding="1" align="center">
          <tr>
            <th align="center">Foto</th>
            <th >&nbsp;</th>
            <th >&nbsp;</th>
            <th width="30" >&nbsp;</th>
            <th width="200" >&nbsp;</th>
          </tr>
          <% 
	   percFile = modPercFile
	  ' If ModuloID=3 Then
'	   		percFile = percFile & "min/"
'	   End If
	   FOR i=1 TO MaxFoto		%>
          <tr>
            <td align="center"><img src="<%= EsisteImg(percFile & foto(i)) %>" width="100" /></td>
            <td ><% If bolEsisteimg(foto(i))=True Then %>
              <img src="/easyAdmin/common/images/cancella.gif" alt="<%= BtnCancella %>" title="<%= BtnCancella %>" align="middle" width="24" height="24" onClick="goToURL('parent','ImgCanc.asp?ModuloID=<%= ModuloID %>&amp;ID=<%= IDUpload %>');return false" /> <a href="../server/asp/ImgCanc.asp?ModuloID=<%= ModuloID %>&ID=<%= IDUpload %>"></a>
              <% End If %></td>
            <td>Foto <%= i %>:<br />
              <input name="foto<%= i %>" type="file" size="60" />
              &nbsp;<br />
              <input name="NoResize<%= i %>" type="checkbox" id="Noresize<%= i %>" value="1" />
              NON ridimensionare </td>
            <td></td>
            <td>&nbsp;</td>
          </tr>
          <% NEXT %>
          <tr>
            <td colspan="5" align="center"><input type="hidden" name="IDUpload" value="<%= IDUpload %>" />
              <input name="ModuloID" type="hidden" value="1">
              <input name="UploadID" type="hidden" value="0">
              <button class="btn btn-secondary" onClick="goToURL('parent','<%= Backpage %>');return false" type="button">
              <%= BtnBack %>
              </button>
              &nbsp;&nbsp;&nbsp;
              <button type="submit" name="submit" class="btn btn-primary"><%= btnInvia %>&nbsp;</button></td>
          </tr>
        </table>
      </form>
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