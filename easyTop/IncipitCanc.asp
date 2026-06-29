<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<%
If TipoUtente<Redazione Then 
	Response.Redirect "/entra"
End If

ModuloID = 100
bcLiv2 = etiKeywords
TitoloPagina = etiCancella & " Description"

Dim PresetID, PresetNome, PresetLang
Dim SQL, rs
Dim cong, SelectSQL, JoinSQL, HavingSQL, OrdinaSQL
Dim conferma, Paramback
Dim i

backPage = "/easyTop/PresetElenco.asp"

PresetID = FixNumInt(request("PresetID"),0)
conferma = Request("conferma")

backpage = "/easyTop/IncipitPreset.asp?PresetID=" & PresetID
ConnectionApri()
If conferma = "1" Then
	SQL = "DELETE FROM SEO_Incipit WHERE PresetID= " & PresetID
  'Response.Write SQL
	Connection.Execute SQL

  SQL = "DELETE FROM seo_preset WHERE PresetID= " & PresetID
  'Response.Write SQL
	Connection.Execute SQL

  If errore = 0 Then 	Response.Redirect backpage
  Response.End
End If

SQL = "SELECT PresetNome, PresetLang FROM SEO_Preset WHERE PresetID=" & PresetID
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If Not rs.EOF Then
  PresetNome  = rs("PresetNome") 
  PresetLang  = rs("PresetLang")
Else
  errore = errore + 1
End If
rs.close
Set rs = Nothing 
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
    <div class="container">
  
  <%
	If errore>0 Then
	%>
      <div class="text-center mb-3"><p><%= msgNoRecords %></p>
        <a class="btn btn-warning" href="<%= backpage %>"><%= btnBack %></a></div>
      <%
	Else
%>  <div class="jumbotron">
      <form action="<%= ThisPage() %>" method="post" name="FrmCancella" id="FrmCancella">
        <p class="lead text-center" >Stai per cancellare tutte le Description presenti nell'Archivio SEO <hr>
        <div class="text-center"><h2><%= PresetNome %></h2></div><hr>
         <div class="text-center"><%= msgOperazioneIrreversibile %></div></p>
        <div class="text-center">
          <input type="button" class="btn btn-secondary" name="Button" value="<%= BtnBack %>" onClick="window.location.href='<%= backpage %>'" />
          &nbsp;&nbsp;&nbsp;&nbsp;
          <input name="conferma" type="hidden" id="conferma" value="1" />
          <input name="PresetID" type="hidden" id="PresetID" value="<%= PresetID %>" />
          <input class="btn btn-danger" type="submit" value="<%= btnCancella %>" />
        </div>
      </form>
      </div>
      <% 
  End If	'errore    
  ConnectionChiudi()
  %>
</div>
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
