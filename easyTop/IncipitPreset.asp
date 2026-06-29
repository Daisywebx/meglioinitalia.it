<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<%
If TipoUtente<Redazione Then 
	Response.Redirect "/entra"
End If
'on error resume next

ModuloID = 100
bcLiv2 = etiKeywords
TitoloPagina = "Gestione INCIPIT"

Dim PresetID, CriterioID
Dim PresetIDsel, PresetNome, PresetLang
Dim TotIncipit, TotIncipitDefault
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
		
	If PresetLang<>"" Then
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
JoinSQL = " FROM SEO_Preset LEFT JOIN SEO_Incipit ON SEO_Preset.PresetID=SEO_Incipit.PresetID"

'**** Conta
SQL = "SELECT COUNT(PresetID) as conta FROM SEO_Preset"
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
conta  = clng(rs("conta"))
rs.close

'**** Conta incipit default
SQL = "SELECT COUNT(IncipitID) as conta FROM SEO_incipit WHERE PresetID=0"
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
TotIncipitDefault  = clng(rs("conta"))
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
      N.B. per creare una nuova serie di INCIPIT devi dapprima creare un <a href="/easyTop/PresetElenco.asp">NUOVO ARCHIVIO SEO</a><br><br><br>
        <%   
	If conta = 0 Then 
        Response.Write("<p><i class=""bi bi-search"" aria-hidden=""true""></i></span>&nbsp;&nbsp;" & MsgNoRecords& "</p>")
    Else
        Response.Write("<p><i class=""bi bi-search"" aria-hidden=""true""></i></span>&nbsp;&nbsp;" & MsgNRecords & "<strong>" & conta + 1 & "</strong></p>")
        'If Lang= 1 Then ' italiano
'        	Response.Write("<p>Questi sono i <strong>criteri SEO memorizzati nel database</strong>.&nbsp;&nbsp;Li potrai inserire in easyPAGES, easySTORE, ecc. </p>")
'        Else
'        	Response.Write("<p>These are the <strong>SEO criteria stored in the database</strong>.&nbsp;&nbsp; You can use them in easyPAGES, easySTORE, etc.</p>")
'        End If
        %>
        <div class="table-responsive">
          <div class="h_title3"><%= etiElenco %> INCIPIT </div>
          <table class="table table-striped">
            <tr>
              <th width="30">ID</th>
              <th width="80%"><%= FncIcoOrdina("PresetNome",etiordina, "t") %></th>
              <% If cnfSEOPresetLang=True AND ModMultiLingua=True Then %>
              <th><%= etiLang %></th>
              <% End If %>
              <th class="text-right" width="100" nowrap="nowrap"> Incipit</th>
              <th colspan="3" class="text-center"><%= etiAzioni %></th>
            </tr>
            <tr <%= bg %>>
              <td class="text-right">0</td>
              <td>Default</td>
              <% If cnfSEOPresetLang=True AND ModMultiLingua=True Then %>
              <td>&nbsp;</td>
              <% End If %>
              <td class="text-right"><%= TotIncipitDefault %></td>
              <td width="30" class="text-center"><a title="<%= lVedi %>&nbsp;Incipit" data-bs-toggle="tooltip" class="btn btn-primary" href="/easyTop/IncipitElenco.asp?PresetID=0"><i class="bi bi-card-list" aria-hidden="true"></i></a></td>
              <td width="30" class="text-center"><a class="btn btn-success" title="<%= etiDuplica %>&nbsp;<%= PresetNome %>" data-bs-toggle="tooltip" href="/easyTop/IncipitDuplica.asp?PresetID=0"><i class="fas fa-clone" aria-hidden="true"></i></a></td>
              <td><a class="btn btn-secondary" title="Cancellazione disabilitata" data-bs-toggle="tooltip" href="#"><i class="bi bi-trash"></i></a></td>
            </tr>
            <% 

		
		SQL = "SELECT SEO_Preset.`PresetID`, `PresetNome`, `PresetList`, PresetLang, SEO_Preset.`AnagraficaID`, count(SEO_Incipit.IncipitID) as TotIncipit" & JoinSQL & " GROUP BY SEO_Preset.PresetID "
SQL = SQL & OrdinaSQL
'Response.Write(SQL)
		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 	
		Do while not rs.Eof 
			PresetID = rs("PresetID")
			TotIncipit = FixNumInt(rs("TotIncipit"),0)
			PresetNome = rs("PresetNome")
			If PresetID = PresetIDsel Then 
				bg = "class=""bg-success text-dark bg-opacity-10"""
			Else
				bg = ""
			End If

	%>
            <tr <%= bg %>>
              <td class="text-right"><%= PresetID %></td>
              <td><%= rs("PresetNome") %></td>
              <% If cnfSEOPresetLang=True AND ModMultiLingua=True Then %>
              <td><%= ltxt(rs("PresetLang")) %></td>
              <% End If %>
              <td class="text-right"><%= TotIncipit %></td>
              <!--<td width="30" class="text-center"><input type="hidden" name="PresetID" value="<%= PresetID%>" />
                  <button class="btn btn-warning" type="submit" title="<%= EtiAggiornaRiga %>&nbsp;<%= PresetNome %>" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise"></i></button></td>-->
              <td width="30" class="text-center"><a title="<%= lVedi %>&nbsp;INCIPIT" data-bs-toggle="tooltip" class="btn btn-primary" href="/easyTop/IncipitElenco.asp?PresetID=<%= PresetID %>"><i class="bi bi-card-list" aria-hidden="true"></i></a></td>
              <td width="30" class="text-center"><a class="btn btn-success" title="<%= etiDuplica %>&nbsp;<%= PresetNome %>" data-bs-toggle="tooltip" href="/easyTop/IncipitDuplica.asp?PresetID=<%= PresetID %>"><i class="fas fa-clone" aria-hidden="true"></i></a></td>
              <td><a class="btn btn-danger" title="<%= etiCancella %> tutti gli INCIPIT" data-bs-toggle="tooltip" href="/easyTop/IncipitCanc.asp?PresetID=<%= PresetID %>&canc=1"><i class="fas fa-trash-alt bianco"></i></a></td>


            </tr>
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
