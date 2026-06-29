<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<%
If TipoUtente<Redazione Then 
	Response.Redirect "/entra"
End If
'on error resume next

ModuloID = 100
bcLiv2 = etiKeywords
TitoloPagina = "Gestione Description"

Dim PresetID, IncipitID
Dim IncipitIDsel, IncipitTesto, IncipitLang
Dim PresetLang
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

PresetID = FixNumInt(request("PresetID"),-1)
IncipitIDsel = FixNumInt(request("IncipitID"),0)
IncipitLang = FixNumInt(request("IncipitLang"),0)
pg = FixNumInt(Request( "pg" ),1)
bolCerca = Request("bolCerca")
ordina = Request("o")

'If PresetID=0 AND bolCerca="" Then PresetID = FixNumInt(request.Cookies("Adm-SEOPreset"),0) 
Response.Cookies("Adm-SEOPreset") = PresetID

If bolCerca="1" Then
	strLink = strLink & "&bolCerca=1"
End If

'*** FILTRO
'If PresetIDsel>0 AND bolCerca="1" Then	'attivo solo per la ricerca (altrimenti escludo tutti gli altri risultatiI
'	SelectSQL = " WHERE SEO_Preset.PresetID=" & PresetID
'Else
	If PresetID>=0 Then
	  SelectSQL = SelectSQL & cong & " seo_incipit.PresetID="& PresetID
	  cong = " AND "
	  strLink = strLink & "&PresetID=" & PresetID
	End If
	If IncipitTesto<>"" Then
	  SelectSQL = SelectSQL & cong & " IncipitTesto LIKE '%"& IncipitTesto &"%'"
	  cong = " AND "
	  TitoloPagina = TitoloPagina & " "& etiKeywords & " " & IncipitTesto
	  strLink = strLink & "&IncipitTesto=" & IncipitTesto
	End If
		
	If IncipitLang>0 Then
	 SelectSQL = SelectSQL & cong & " IncipitLang=" & IncipitLang
	  cong = " AND "
	  TitoloPagina = TitoloPagina & " - " & UCASE(l(IncipitLang))
	  strLink = strLink & "&IncipitLang=" & IncipitLang
	End If
'End If

'***ordinamento
If ordina<>"" Then
  OrdinaSQL = " ORDER BY " & ordina
  strLink = strLink & "&o=" & ordina
Else
	OrdinaSQL = " ORDER BY PresetNome, IncipitTesto"	
End If

ConnectionApri()
CreaSEOPresetArr(0)

Set rs = Server.CreateObject("ADODB.Recordset")
JoinSQL = " FROM seo_incipit LEFT JOIN SEO_Preset ON seo_incipit.PresetID=SEO_Preset.PresetID"

'**** Conta
SQL = "SELECT COUNT(IncipitID) as conta FROM seo_incipit" & SelectSQL
'Response.Write(SQL)
'Response.End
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
            <h4 class="panel-title"><%= btnAdd %> &nbsp;Incipit</h4>
          </div>
          <form action="/easyTop/IncipitAgg.asp" method="post" name="NuovoPreset" id="NuovaSettore">
            <div class="table-responsive">
              <table class="table">
                <tr>
                  <td><label>Testo</label></td>
                  <td width="50%"><input class="form-control" type="text" name="IncipitTesto" value="" ></td>
                  <td><select <%= strSelect_onChange %> name="PresetID" class="form-control">
                      <option value="-1" <%= selected("-1",PresetID) %>>-</option>
                      <option value="0" <%= selected("0",PresetID) %>>Default</option>
                      <% For i_preset=0 to totPreset %>
                      <option value="<%= arrPreset(0,i_preset) %>" <%= selected(arrPreset(0,i_preset),PresetID) %>><%= arrPreset(1,i_preset) %></option>
                      <% Next %>
                    </select></td>
                 <% If cnfSEOPresetLang=True AND ModMultiLingua=True Then %><td><select name="IncipitLang">
                     <option value="0" <%= selected(IncipitLang,0) %>>-</option>
                      <% For lang_i=1 to LangMax  
          If eval("lang"& lang_i) Then %>
                      <option value="<%= lang_i %>" <%= selected(IncipitLang,lang_i) %>><%= ltxt(lang_i) %></option>
                      <%
         End If 
      Next
%>
                    </select></td><% End If %>

                  <td ><button type="submit" class="btn btn-primary"><i class="fas fa-plus" aria-hidden="true"></i> <%= BtnAdd %></button></td>
                </tr>
              </table>
            </div>
            <!--//table-responsive-->
          </form>
        </div>
        <!--//panel--> 
        <!--include virtual="/easyTop/inc/SEOcerca_inc.asp"-->
        
        <%   
	If conta = 0 Then 
        Response.Write("<div class=""alert alert-info""><p><i class=""bi bi-search"" aria-hidden=""true""></i>&nbsp;&nbsp;" & MsgNoRecords & "</p></div>")
    Else
        Response.Write("<p><i class=""bi bi-search"" aria-hidden=""true""></i>&nbsp;&nbsp;" & MsgNRecords & "<strong>" & conta & "</strong></p>")
        'If Lang= 1 Then ' italiano
'        	Response.Write("<p>Questi sono i <strong>criteri SEO memorizzati nel database</strong>.&nbsp;&nbsp;Li potrai inserire in easyPAGES, easySTORE, ecc. </p>")
'        Else
'        	Response.Write("<p>These are the <strong>SEO criteria stored in the database</strong>.&nbsp;&nbsp; You can use them in easyPAGES, easySTORE, etc.</p>")
'        End If
         %>
        <div class="table-responsive">
          <div class="h_title3"><%= etiElenco %> Incipit</div>
          <table class="table table-bordered">
            <tr>
              <th width="30">ID</th>
              <th><%= FncIcoOrdina("IncipitTesto","Incipit", "t") %></th>
              <th>Preset</th>
              <% If cnfSEOPresetLang=True AND ModMultiLingua=True Then %><th><%= etiLang %></th><% End If %>

              <th colspan="2"><%= etiAzioni %></th>
            </tr>
            <% 

		
		SQL = "SELECT seo_incipit.`IncipitID`, `IncipitTesto`, IncipitLang, seo_incipit.`AnagraficaID`, seo_incipit.PresetID" & JoinSQL & SelectSQL & OrdinaSQL
		'Response.Write(SQl)
		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 	
		%>
            <div class="text-center">
              <% 
			''CreaPaginazione(nPageSel, nTotRecord, nMaxRecordPage, nMaxPageList, strParamLink)
			'CreaPaginazione pg, conta, AdmPaging, 6, strLink %>
            </div>
            <%
		Do while not rs.Eof 
			IncipitID = rs("IncipitID")
			PresetID = rs("PresetID")
			
			If IncipitID=IncipitIDsel Then 
				bg = "class=""bg-success text-dark bg-opacity-10"""
			Else
				bg = ""
			End If

	%>
            <form action="/easyTop/IncipitAgg.asp" method="post" name="FrmElenco" id="FrmElenco">
              <tr <%= bg %>>
                <td class="text-right"><%= IncipitID %></td>
                <td><input class="form-control" type="text" name="IncipitTesto" value="<%= rs("IncipitTesto") %>" ></td>
                <td><select name="PresetID" class="form-control">
                    <option value="-1" <%= selected("",PresetID) %>>-</option>
                    <option value="0" <%= selected(0,PresetID) %>>Default</option>
                    <% For i_preset=0 to totPreset %>
                    <option value="<%= arrPreset(0,i_preset) %>" <%= selected(arrPreset(0,i_preset),PresetID) %>><%= arrPreset(1,i_preset) %></option>
                    <% Next %>
                  </select></td>
                <% If cnfSEOPresetLang=True AND ModMultiLingua=True Then %>
                <td><select name="IncipitLang">
                    <option value="0" <%= selected(rs("IncipitLang"),0) %>>-</option>
                    <% For lang_i=1 to LangMax  
          If eval("lang"& lang_i) Then %>
                    <option value="<%= lang_i %>" <%= selected(rs("IncipitLang"),lang_i) %>><%= ltxt(lang_i) %></option>
                    <%
         End If 
      Next
%>
                  </select></td>
                <% End If %>
                <td width="30" class="text-center"><input type="hidden" name="IncipitID" value="<%= IncipitID %>" />
                  <button class="btn btn-sm btn-warning" type="submit" title="<%= EtiAggiornaRiga %>" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise fa-lg"></i></button></td>
                <td><a class="btn btn-danger" title="<%= etiCancella %>&nbsp;riga" data-bs-toggle="tooltip" href="/easyTop/IncipitAgg.asp?IncipitID=<%= IncipitID %>&PresetID=<%= PresetID %>&canc=1"><i class="fas fa-trash-alt bianco"></i></a></td>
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
