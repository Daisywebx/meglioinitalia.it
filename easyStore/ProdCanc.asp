<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2
TitoloPagina = "Cancella dettagli prodotto"

Dim SchedaID
Dim ProdottoID, ProdottoNome, ProdNonScontabile
Dim bolConfirm
Dim SQL, rs, SQL2
Dim ParamBack
Dim Tabsel
Dim newlist
Dim i

TabSel = 2
azione = "verificaDB"

SchedaID = FixNumInt(Request("SchedaID"),0) 
ProdottoID = FixNumInt(Request("ProdottoID"),0)
bolConfirm = Request("confirm")
ParamBack = ParamPagina(Request.QueryString, "ProdottoID")
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "")

BackPage = "/easyStore/ProdMod.asp?SchedaID="& SchedaID &  ParamBack
If bolConfirm="True" OR bolConfirm="1" Then
	bolConfirm = True
Else
	bolConfirm = False
End If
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
      <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
        <div class="tab-content">
<%  
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

SQL = "SELECT SchedaID, ProdNome"& LangAreaPred &" FROM CatProdotti WHERE ProdottoID=" & ProdottoID
rs.Open SQL, Connection
If rs.EOF Then
	azione = "verifica"
	errorform "Non è stato trovato il prodotto indicato", backpage
Else
	ProdottoNome = rs("ProdNome" & LangAreaPred)
End If
rs.Close

If errore>0 Then
	errorform "Non  stato trovato il prodotto indicato", backpage
Else
	If bolConfirm = True Then
		SQL = "DELETE "& strCanc &" FROM CatProdotti WHERE ProdottoID=" & ProdottoID
		rs.Open SQL, Connection
		
		''*** Aggiorno List
		SQL = "SELECT ProdottoID FROM CatProdotti WHERE SchedaID=" & SchedaID 
		SQL = SQL & " ORDER BY ProdList"
		rs.Open SQL, Connection
		newlist = 0
		Do While Not rs.EOF
			newlist = newlist +1
			SQL2 = "UPDATE CatProdotti SET ProdList=" & newlist
			SQL2 = SQL2 & " WHERE ProdottoID=" & rs("ProdottoID")
			''Response.Write(SQL2 & "<br />")
			Connection.Execute SQL2
			rs.MoveNext
		Loop
		rs.close
		If SchedaID>0 Then CalcolaValoriScheda SchedaID
	  Else	
	  %>
          <form class="card mb-3" action="/easyStore/ProdCanc.asp" method="post" name="form1" id="FrmProdCanc">
            <div class="card-body text-center">
              <p><%= msgAvvisoCanc %> <strong><%= ProdottoNome %></strong><br>
               <%= msgOperazioneIrreversibile %></strong>
            </div>
            <div class="text-center">
              <input name="confirm" type="hidden" value="True" />
              <input name="ParamBack" type="hidden" value="<%= ParamBack %>" />
              <input name="ProdottoID" type="hidden" value="<%= ProdottoID %>" />
              <input name="SchedaID" type="hidden" value="<%= SchedaID %>" />
              <button class="btn btn-secondary" onClick="goToURL('parent','<%= backpage %>');return false" type="button"><%= BtnBack %></button>
              <button class="btn btn-danger" type="submit"><%= BtnCancella %></button>
            </div>
          </form>
          <%
	End If
End If
Set rs = Nothing
ConnectionChiudi()
%>
          <div class="clear"></div>
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> 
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
<% 
If bolConfirm = True AND errore=0 Then
	'If errore=0 Then Server.Execute "/easyStore/batch/batch_AggiornaCatschedeDatiProdotti.asp"
	Response.Redirect backpage
End If
%>