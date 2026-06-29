<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 
ModuloID = 1

TitoloPagina = "Tipo animazione"

Dim AnagraficaID
Dim PageGallery, GalleryPosiz
Dim SQL, rs
Dim i
Dim ParamBack

errore = 0

PageID = FixNumInt(Request("PageID"),0)
AnagraficaID = FixNumInt(Request("AnagraficaID"),IDUtente)
PageGallery = FixNumInt(Request("PageGallery"),PageGalleryPred)
GalleryPosiz = FixNumInt(Request("GalleryPosiz"),1) 
ParamBack = Request("ParamBack")

backpage = "/easyPages/Foto/FotoMod.asp?pageid=" & PageID &  ParamBack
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
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
<%
'***Verifica dati
If PageID=0 Then 
	errorform "Errore tecnico. Per favore torna indietro e prova a ripetere l'invio dei dati", backpage
End If

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "UPDATE Pages SET DataMod= Curdate() , PageGallery=" & PageGallery &", GalleryPosiz=" & GalleryPosiz
SQL = SQL & " WHERE Pages.PageID=" & PageID
If cint(tipoutente)<Redazione  Then
	SQL = SQL & " AND Pages.AnagraficaID=" & AnagraficaID
End If
'Response.Write(SQL)
rs.Open SQL, Connection
Set rs = Nothing 
ConnectionChiudi()

If errore = 0 Then
	Response.Redirect backpage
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
