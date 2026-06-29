<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<%
If TipoUtente<Redazione Then 
	Response.Redirect "/entra"
End If
'on error resume next

ModuloID = 100
bcLiv2 = etiKeywords
TitoloPagina = "Gestione Archivi SEO"

Dim PresetID, CriterioID
Dim PresetIDsel, PresetNome, PresetLang, filtropreset
Dim TotCriteri
Dim SQL, rs
Dim cong, SelectSQL, JoinSQL, HavingSQL, OrdinaSQL
Dim pg, AdmPaging, strLink
Dim ordina, conta
Dim i, rowCount, bg
Dim paramback

cong = " WHERE "
SelectSQL = ""
HavingSQL = ""
strLink = "&VediAdmin=1"
AdmPaging = 100

PresetID = FixNumInt(request("PresetID"),0)
PresetIDsel = FixNumInt(request("PresetID"),0)
PresetLang = FixNumInt(request("PresetLang"),0)
pg = FixNumInt(Request( "pg" ),1)
bolCerca = Request("bolCerca")
ordina = Request("o")

If PresetID=0 AND bolCerca="" Then PresetID = FixNumInt(request.Cookies("Adm-SEOPreset"),0) 

If bolCerca="1" Then
	strLink = strLink & "&bolCerca=1"
	TitoloPagina = TitoloPagina & " - " & lCerca
End If

'*** FILTRO
'If PresetIDsel>0 AND bolCerca="1" Then	'attivo solo per la ricerca (altrimenti escludo tutti gli altri risultatiI
'	SelectSQL = " WHERE SEO_Preset.PresetID=" & PresetID
'Else
	If PresetNome<>"" Then
	 SelectSQL = SelectSQL & cong & " PresetNome LIKE '%"& PresetNome &"%'"
	  cong = " AND "
	  TitoloPagina = TitoloPagina & " "& etiKeywords & " " & PresetNome
	  strLink = strLink & "&PresetNome=" & PresetNome
	End If
		
	If PresetLang>0 Then
	 SelectSQL = SelectSQL & cong & " PresetLang=" & PresetLang
	  cong = " AND "
	  TitoloPagina = TitoloPagina & " - " & UCASE(l(PresetLang))
	  strLink = strLink & "&PresetLang=" & PresetLang
	End If
'End If

'***ordinamento
If ordina<>"" Then
  OrdinaSQL = " ORDER BY " & ordina
  strLink = strLink & "&o=" & ordina
Else
	OrdinaSQL = " ORDER BY PresetList, PresetNome"	
End If

ConnectionApri()

Set rs = Server.CreateObject("ADODB.Recordset")
JoinSQL = " FROM SEO_Preset LEFT JOIN SEO_criteri ON SEO_Preset.PresetID=SEO_criteri.PresetID"

'**** Conta
SQL = "SELECT COUNT(PresetID) as conta FROM SEO_Preset"
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
conta  = clng(rs("conta"))
rs.close

pageMetaTitle = CDSN & " "& etiPDC&": " & TitoloPagina
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- InstanceBeginEditable name="head" -->
<!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <div class="tab-content">
        <div class="panel panel-default">
          <div class="panel-heading bg-arancio">
            <h4 class="panel-title"><%= btnAdd %> &nbsp;un nuovo Archivio SEO</h4>
          </div>
          <form action="/easyTop/PresetAgg.asp" method="post" name="NuovoPreset" id="NuovaSettore">
            <div class="table-responsive">
              <table class="table" style="width:auto; margin: auto;">
                <tr>
                  <td><label>Nome del nuovo Archivio SEO</label></td>
                  <td><input class="form-Control" type="text" name="PresetNome" value="" size="30"/></td>
                  <% If ModMultiLingua=True AND cnfSEOPresetLang = True Then %>
                  <td><select name="PresetLang">
                      <option value="0" <%= selected(PresetLang,0) %>>-</option>
                      <% For lang_i=1 to LangMax  
          If eval("lang"& lang_i) Then %>
                      <option value="<%= lang_i %>" <%= selected(LangPred,lang_i) %>><%= ltxt(lang_i) %></option>
                      <%
         End If 
      Next
%>
                    </select></td>
                  <% End If %>
                  <td ><input name="azione" type="hidden" value="inserisci"><button type="submit" class="btn btn-primary"><i class="fas fa-plus" aria-hidden="true"></i> <%= BtnAdd %></button></td>
                </tr>
              </table>
            </div>
            <!--//table-responsive-->
          </form>
        </div>
        <!--//panel-->
        
        <%   
	If conta = 0 Then 
        Response.Write("<p><i class=""bi bi-search"" aria-hidden=""true""></i></span>&nbsp;&nbsp;" & MsgNoRecords& "</p>")
    Else
        Response.Write("<p><i class=""bi bi-search"" aria-hidden=""true""></i></span>&nbsp;&nbsp;" & MsgNRecords & "<strong>" & conta & "</strong></p>")
        'If Lang= 1 Then ' italiano
'        	Response.Write("<p>Questi sono i <strong>criteri SEO memorizzati nel database</strong>.&nbsp;&nbsp;Li potrai inserire in easyPAGES, easySTORE, ecc. </p>")
'        Else
'        	Response.Write("<p>These are the <strong>SEO criteria stored in the database</strong>.&nbsp;&nbsp; You can use them in easyPAGES, easySTORE, etc.</p>")
'        End If
        %>
        <div class="table-responsive">
          <div class="h_title3"><%= etiElenco %> Archivi SEO</div>
          <table class="table table-striped">
            <tr>
              <th width="3%">ID</th>
              <th width="65%"><%= FncIcoOrdina("PresetNome",etiordina, "t") %></th>
              <% If ModMultiLingua=True AND cnfSEOPresetLang = True Then %>
              <th><%= etiLang %></th>
              <% End If %>
             <th width="5%">filtro</th>
              <th width="5%" class="text-right" nowrap="nowrap">n° criteri</th>
              <th colspan="5" class="text-center"><%= etiAzioni %></th>
            </tr>
            <% 
					
		SQL = "SELECT SEO_Preset.`PresetID`, `PresetNome`, `PresetList`, PresetLang, filtropreset, SEO_Preset.`AnagraficaID`, count(SEO_criteri.CriterioID) as TotCriteri" & JoinSQL & " GROUP BY SEO_Preset.PresetID "
SQL = SQL & OrdinaSQL
		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 	
		%>
            <div class="text-center">
              <% 
			''CreaPaginazione(nPageSel, nTotRecord, nMaxRecordPage, nMaxPageList, strParamLink)
			'CreaPaginazione pg, conta, AdmPaging, 6, strLink %>
            </div>
            <%
		Do while not rs.Eof 
			PresetID = rs("PresetID")
			TotCriteri = FixNumInt(rs("TotCriteri"),0)
			PresetNome = rs("PresetNome")
      filtropreset = rs("filtropreset")
			If cdbl(PresetID) = cdbl(PresetIDsel) Then 
				bg = "class=""table-success"""
			Else
				bg = ""
			End If
     If filtropreset = "0" Then filtropreset = ""
	%>
            <form action="/easyTop/PresetAgg.asp" method="post" name="FrmElenco" id="FrmElenco">
              <tr <%= bg %>>
                <td class="text-center"><%= PresetID %></td>
                <td><input class="form-control" type="text" name="PresetNome" value="<%= rs("PresetNome") %>" size="30"/></td>
                <% If ModMultiLingua=True AND cnfSEOPresetLang = True Then %>
                <td><select name="PresetLang">
                    <option value="0" <%= selected(rs("PresetLang"),0) %>>-</option>
                    <% For lang_i=1 to LangMax  
          If eval("lang"& lang_i) Then %>
                    <option value="<%= lang_i %>" <%= selected(rs("PresetLang"),lang_i) %>><%= ltxt(lang_i) %></option>
                    <%
         End If 
      Next
%>
                  </select></td>
                <% End If %>
                <td><input class="form-control text-center" name="filtropreset" value="<%= filtropreset %>" type="text"></td>
                <td class="text-right"><%= TotCriteri %></td>
                <td width="50" class="text-right"><input type="hidden" name="PresetID" value="<%= PresetID%>" />
                  <button class="btn btn-warning" type="submit" title="<%= EtiAggiornaRiga %>&nbsp;<%= PresetNome %>" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise"></i></button></td>
                <td width="30" class="text-center"><a title="<%= lVedi %>&nbsp;Archivio SEOreset" data-bs-toggle="tooltip" class="btn btn-primary" href="/easyTop/CriteriElenco.asp?PresetID=<%= PresetID %>"><i class="bi bi-card-list" aria-hidden="true"></i></a></td>
                <% If TipoUtente=100 Then %><td width="30" class="text-center"><a class="btn btn-success" title="Duplica&nbsp;<%= PresetNome %> - ALDER" data-bs-toggle="tooltip" href="/easyTop/PresetDuplica.asp?PresetID=<%= PresetID %>"><i class="fas fa-clone" aria-hidden="true"></i></a></td><% End If %>
                <td width="30"><% If TotCriteri=0 Then %>
                  <a class="btn btn-danger" title="<%= etiCancella %>&nbsp;<%= PresetNome %>" data-bs-toggle="tooltip" href="/easyTop/PresetAgg.asp?PresetNome=<%= PresetNome %>&PresetID=<%= PresetID %>&canc=1"><i class="fas fa-trash-alt bianco"></i></a>
                  <% Else %>
                  <i title="<%= etiCancellazDisabilitata %>" data-bs-toggle="tooltip" class="fas fa-trash-alt grigio"></i>
                  <% End If %></td>
                <td width="30"><% If TipoUtente=100 Then %>
                  <a class="btn btn-light" style="background-color:purple;" title="ALDER - <%= etiCancella %>&nbsp;<%= PresetNome %>: Archivi SEO, Description" data-bs-toggle="tooltip" href="/easyTop/PresetAgg.asp?PresetNome=<%= PresetNome %>&PresetID=<%= PresetID %>&canc=9"><i class="fas fa-bomb bianco"></i></a>
                  <% End If %></td>
              </tr>
            </form>
            <% 
	   rs.MoveNext 
	   Loop
	   rs.close
	  %>
          </table>
        </div>
        <!--//table-responsive-->
        <% 
 End If	'conta = 0 
Set rs = Nothing
ConnectionChiudi()
%>
      </div>
      <!--// tab-content--> 
      
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
