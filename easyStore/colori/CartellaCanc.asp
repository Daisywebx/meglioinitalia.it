<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncFileManager.asp"-->
<!--include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

bcLiv2 = etiAvanzate
ModuloID = 2 

Dim cartellaID, CartellaNome
Dim fileimg1, fileimg2, filecanc
Dim fs
Dim PercFile, PercFileMin
Dim arrRecord, TotRecord
Dim SQL, rs
Dim conf, i
Dim Paramback
Dim Tabsel

TabSel = 5

azione = "verificaDB"
backpage = "/easyStore/colori/CartelleColori.asp"

cartellaID  = FixNumInt(request("cartellaID"),0)
conf = Request("confirm")
If conf="True" Then
	conf = True
Else
	conf = False
	errore=1
End If

TitoloPagina = etiCancella &"&nbsp;" &etiCartellaColori
bcLiv2 = etiCartellaColori
pageMetaTitle = CDSN & " "& etiPDC&": " & EtiEditor
%>
<!doctype html>
<html lang="<%= strLang %>">
<!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- InstanceBeginEditable name="head" -->
<!-- InstanceEndEditable -->
</head>
<body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
 <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxAdvanced_inc.asp"-->
        <div class="tab-content"> <%
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT * FROM ColoriCartella WHERE ColoriCartellaID=" & cartellaID
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
If rs.EOF Then
	errorform "Non è stata trovata la Cartella Colori indicata", backpage
Else
	CartellaNome = rs("CartellaNome" & LangAreaPred)
	If conf = True Then
		'cancella cartella
		rs.Delete
		rs.Close 
		'cancellazione dei colori e dei file relativi
		SQL = "SELECT ColoriDefID, ColFile, ColAttach FROM ColoriDef WHERE ColoriCartellaID=" & cartellaID & " AND (ColFile<>"" OR ColAttach<>"")"
		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
		If not rs.EOF Then
			arrRecord = rs.GetRows()
			TotRecord = ubound(arrRecord, 2)
		Else
			TotRecord = -1
		End If
		rs.Close
		If TotRecord>=0 Then
		  For i=0 to TotRecord
		  	fileimg1 = ColoreImgPerc & arrRecord(1,i)
		  	fileimg2 = ColoreLargePerc & arrRecord(2,i)
			CancellaFile(fileimg1)
			CancellaFile(fileimg2)
		  Next
		End If
		SQL = "DELETE  FROM ColoriDef WHERE ColoriCartellaID=" & cartellaID
		Connection.Execute SQL
		'Aggiorna Schede relative
		SQL = "UPDATE CatSchede SET CatSchede.ColoriCartellaID=0 WHERE CatSchede.ColoriCartellaID=" & cartellaID
		Connection.Execute SQL
	Else
%>
      <div class="jumbotron">
        <form action="<%= ThisPage %>" method="post" name="ConfermaCanc" id="ConfermaCanc">
          <p class="text-center"><%= msgAvvisoCanc %> <strong><%= CartellaNome %></strong>l (compresi TUTTI i colori presenti in cartella)<br />
            <%= msgOperazioneIrreversibile %> </p>
          <div class="text-center">
            <button onClick="goToURL('parent','<%= backpage %>?cartellaID=<%= cartellaID %>');return false" class="btn btn-light" type="button"><%= btnBack %></button>
            <input name="confirm" type="hidden" value="True" />
            <input name="cartellaID" type="hidden" value="<%= cartellaID %>" />
            <button class="btn btn-danger" type="submit"><%= btnCancella %></button>
          </div>
        </form>
      </div>
      <%
	End If 'conferma
End If	'verifica EOF


Set rs = Nothing 
ConnectionChiudi()


%>  </div>  </div>
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd -->
</html>
<% 
If errore=0 AND conf = True Then
	Response.Redirect backpage
End If
%>