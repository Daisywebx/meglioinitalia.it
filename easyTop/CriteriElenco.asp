<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<%
If TipoUtente<Redazione Then 
	Response.Redirect "/entra"
End If
'on error resume next

ModuloID = 100
bcLiv2 = etiKeywords
TitoloPagina = "Criteri SEO disponibili"

Dim PresetID, CriterioID
Dim CriterioIDsel, CriterioNome, CriterioLang, PresetNome
Dim SQL, rs
Dim cong, SelectSQL, JoinSQL, HavingSQL, OrdinaSQL
Dim conta
Dim pg, ordina, iniz, AdmPaging
Dim strLink
Dim i, rowCount, bg
Dim paramback

cong = " WHERE " 
SelectSQL = ""
HavingSQL = ""
strLink = "&VediAdmin=1"
AdmPaging = 100

PresetID = FixNumInt(request("PresetID"),0)
CriterioIDsel = FixNumInt(request("CriterioIDsel"),0)
CriterioNome = Fixtesto(request("CriterioNome"))
CriterioLang = 0	'FixNumInt(request("CriterioLang"),langpred)
pg = FixNumInt(Request( "pg" ),1)
bolCerca = Request("bolCerca")
ordina = Request("o")

If PresetID=0 AND bolCerca="" Then PresetID = FixNumInt(request.Cookies("Adm-SEOPreset"),0) 

If bolCerca="1" Then
	strLink = strLink & "&bolCerca=1"
	TitoloPagina = TitoloPagina & " - " & lCerca
End If

'*** FILTRO
If CriterioIDsel>0 AND bolCerca="1" Then	'attivo solo per la ricerca (altrimenti escludo tutti gli altri risultatiI
	SelectSQL = " WHERE CriterioID=" & CriterioIDsel
Else
	If PresetID>0 Then
	  Response.Cookies("Adm-SEOPreset") = PresetID
	  SelectSQL = SelectSQL & cong & " SEO_criteri.PresetID="& PresetID
	  cong = " AND "
	  TitoloPagina = TitoloPagina & " " & PresetNome
	  strLink = strLink & "&PresetID=" & PresetID
	End If
	
	If CriterioNome<>"" Then
	 SelectSQL = SelectSQL & cong & " CriterioNome LIKE '%"& CriterioNome &"%'"
	  cong = " AND "
	  TitoloPagina = TitoloPagina & " "& etiKeywords & " " & CriterioNome
	  strLink = strLink & "&CriterioNome=" & CriterioNome
	End If
	
	
	If CriterioLang>0 Then
	 SelectSQL = SelectSQL & cong & " CriterioLang=" & CriterioLang
	  cong = " AND "
	  TitoloPagina = TitoloPagina & " - " & UCASE(l(CriterioLang))
	  strLink = strLink & "&CriterioLang=" & CriterioLang
	End If
End If

'***ordinamento
If ordina<>"" Then
  OrdinaSQL = " ORDER BY " & ordina
  strLink = strLink & "&o=" & ordina
Else
	OrdinaSQL = " ORDER BY PresetNome, CriterioPeso ASC, CriterioNome"	
End If


ConnectionApri()
CreaSEOPresetArr(0)
If PresetID>0 Then
  For i_preset=0 to totPreset
	If PresetID = arrPreset(0,i_preset) Then 
	  PresetNome = arrPreset(1,i_preset)
	  TitoloPagina = TitoloPagina & ": " & PresetNome
	  Exit FOR
	End If
  Next
End If

Set rs = Server.CreateObject("ADODB.Recordset")
JoinSQL = " FROM SEO_criteri LEFT JOIN SEO_Preset ON SEO_criteri.PresetID=SEO_Preset.PresetID"

SQL = "SELECT COUNT(CriterioID) as conta"
SQL = SQL & JoinSQL & SelectSQL 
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
<script>
<!--
function CancellazMultipla() {
   var form = document.FrmElenco;
   form.action ="/easyTop/MultiCriteriCanc.asp";
   form.submit();
}
//-->
</script>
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
        <div class="h_title2"><%= LCerca %>&nbsp;in</div>
        <form action="<%= ThisPage %>" method="post" name="FrmCerca" target="_self" id="FrmCerca">
          <% strSelect_onChange = " onChange=""document.FrmCerca.submit()""" %>
          <div class="panel-body ">
            <div class="row flex-container">
              <div class="col-sm-2">
                <div class="piccolo"><%= etiSEOArchivio %></div>
                <select <%= strSelect_onChange %> name="PresetID" class="form-control">
                  <option value="" <%= selected("",PresetID) %>>-</option>
                  <% For i_preset=0 to totPreset %>
                  <option value="<%= arrPreset(0,i_preset) %>" <%= selected(arrPreset(0,i_preset),PresetID) %>><%= arrPreset(1,i_preset) %></option>
                  <% Next %>
                </select>
              </div>
              <% If ModMultiLingua=True AND TipoUtente=999 Then %>
              <div class="col-sm-2">
                <div class="piccolo"><%= etiLang %></div>
                <select <%= strSelect_onChange %> name="CriterioLang" class="form-control">
                  <% For lang_i=1 to LangMax  
          If eval("lang"& lang_i) Then %>
                  <option value="<%= lang_i %>" <%= selected(CriterioLang,lang_i) %>><%= ltxt(lang_i) %></option>
                  <%
         End If 
      Next
%>
                </select>
              </div>
              <% End If %>
              <div class="col-sm-2">
                <div class="piccolo"><%= etiSEOCriterio %></div>
                <input type="text" class="form-control" name="CriterioNome" size="20"value="<%= Criterionome %>" />
              </div>
            
              <div class="col-sm-2"><br>
                <input name="bolCerca" type="hidden" value="1" />
                <button type="button" class="btn btn-sm btn-light" onClick="clearForm(this.form);return false;"><span class="fas fa-retweet"></span>&nbsp;&nbsp;Reset</button>
                &nbsp;&nbsp;&nbsp;&nbsp;
                <button class="btn btn-sm btn-success" type="submit"><span class="bi bi-search"></span>&nbsp;&nbsp;<%= btnCerca %></button>
              </div>
            </div>
          </div>
          <!--//panel-->
        </form>
        <form method="post" name="FrmElenco" id="FrmElenco">
          <input name="Paramback" type="hidden" value="pg=<%= pg %><%= strLink %>" />
          <div class="table-responsive">
            <table class="table table-bordered">
              <tr>
                <td width="40" align="center">
                <input type="checkbox" id="checkAll" value="" title="Seleziona tutti" data-bs-toggle="tooltip"/>
                <a href="#" data-bs-toggle="tooltip" title="<strong>ATTENZIONE !!!</strong><br>Cancellazione multipla" onClick="javascript:CancellazMultipla();"><i class="bi bi-trash3 fa-lg text-danger"></i></a></td>
                <th width="30">ID</th>
                <th><%= FncIcoOrdina("CriterioNome",etiSEO1, "t") %></th>
                <th>Preset</th>
                
                <% If ModMultiLingua=True AND cnfSEOPresetLang = True Then %>
                <th><%= etiLang %></th>
                <% End If %>
                <th colspan="2"><%= etiAzioni %></th>
              </tr>
              <% 
	If conta = 0 Then 
        Response.Write("<div class=""alert alert-info""><p><i class=""bi bi-search"" aria-hidden=""true""></i></span>&nbsp;&nbsp;" & MsgNoRecords& "</p></div>")
    Else
        Response.Write("<div class=""alert alert-info""><p><i class=""bi bi-search"" aria-hidden=""true""></i></span>&nbsp;&nbsp;" & MsgNRecords & "<strong>" & conta & "</strong></p>")
        If Lang= 1 Then ' italiano
        	Response.Write("<p>Questi sono i <strong>criteri SEO memorizzati nel database</strong>.&nbsp;&nbsp;Li potrai inserire in easyPAGES, easySTORE, ecc. </p>")
        Else
        	Response.Write("<p>These are the <strong>SEO criteria stored in the database</strong>.&nbsp;&nbsp; You can use them in easyPAGES, easySTORE, etc.</p>")
        End If
        Response.Write("</div>")
		
		SQL = "SELECT `CriterioID`, `CriterioNome`, `CriterioPeso`, `CriterioLang`, SEO_criteri.`PresetID`, SEO_criteri.`AnagraficaID`, PresetNome" & JoinSQL & SelectSQL 
		SQL = SQL & OrdinaSQL
		SQL = SQL & " LIMIT " & (AdmPaging*(pg -1))& ", " & AdmPaging
'		Response.Write(SQL)
'		Response.End

		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 	
		%>
              <div class="text-center">
                <% 
			'CreaPaginazione(nPageSel, nTotRecord, nMaxRecordPage, nMaxPageList, strParamLink)
			CreaPaginazione pg, conta, AdmPaging, 6, strLink %>
              </div>
              <%
		Do while not rs.Eof 
			CriterioID = rs("CriterioID")
			
			If CriterioID=CriterioIDsel OR CriterioID=Request("CriterioID") Then bg = "class=""bg-success text-dark bg-opacity-10"""

	%>
              <tr <%= bg %>>
                <td class="bg-danger text-center"><% If Cint(TipoUtente)>=90 OR clng(IDutente) = rs("AnagraficaID") Then %>
                  <input type="checkbox" name="CBCancellaz" value="<%= CriterioID%>" title="Cancella Scheda" class="checkCriteri" />
                  <% Else %>
                  &nbsp;
                  <% End If %></td>
                <td class="text-right text-muted small"><%= CriterioID %></td>
                <td><%= rs("CriterioNome") %></td>
                <td><%= rs("PresetNome") %></td>
               
                <% If cnfSEOPresetLang = True Then %>
                <td><%= ltxt(rs("CriterioLang")) %></td>
                <% End If %>
                <td width="30" class="text-center"><a href="/easyTop/CriterioMod.asp?CriterioID=<%= CriterioID %>&amp;pg=<%= pg %><%= strLink %>" data-bs-toggle="tooltip" title="<%= etiModifica %>"><i class="bi bi-pen fa-lg fa-fw link-dark"></i></a></td>
                <td>&nbsp;</td>
              </tr>
              <% 
	   rs.MoveNext 
	   Loop
	   rs.close
	 End If	'conta = 0 
	  %>
            </table>
          </div>
          <!--//table-responsive-->
        </form>
        <div class="text-center">
          <% 
			'CreaPaginazione(nPageSel, nTotRecord, nMaxRecordPage, nMaxPageList, strParamLink)
			CreaPaginazione pg, conta, AdmPaging, 6, strLink %>
        </div>
        <% 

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

<script>
  $("#checkAll").change(function () {
    $(":checkbox.checkCriteri").not(this).prop("checked", this.checked);
  });
</script>
</body>
<!-- InstanceEnd --></html>
