<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<%

'*** REV. Davide 2024-07-25

If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/entra"
End If 

ModuloID = 3
bcLiv2 = etiGestione & " " & lPagina

'on error resume next
Dim PortaleID, POAzienda
Dim AnagraficaID, TipoAnagrafica
Dim Titolo, MetaDescr, Keywords, POSlug, strPaginaCanonical
Dim PageSEO, PageMetaDescr', PageTitolo, PagePreview, 
Dim LinkVedi
Dim PresetID
Dim SQL, rs
Dim Tabsel, ParamBack
Dim conta, i, y
Dim rowCount

ReDim Titolo(LangMax)
Redim MetaDescr(LangMax)
Redim Keywords(LangMax)
' Redim URLRewrite(LangMax)

TabSel = 2

PortaleID = FixNumInt(Request("PortaleID"),0)
If PortaleID=0 Then PortaleID = Request("ID")
PresetID = Request.Cookies("PresetID")

If TipoUtente>=Redazione Then
	AnagraficaID = Request("AnagraficaID")
End If
ParamBack = ParamPagina(Request.QueryString, "PortaleID")
ParamBack = ParamPagina(ParamBack, "save")
ParamBack = ParamPagina(ParamBack, "mod")

If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "") 'lafunzione restituisce il ? iniziale
If ParamBack="" Then ParamBack = Request.Form("ParamBack")
BackPage = "/easyPages/PagesElenco.asp?" & ParamBack
If AnagraficaID="" Then
	AnagraficaID = IDutente
End If

ConnectionApri()
If tokenSEO <> "" Then CreaSEOPresetAttiviArr(0)
If request("error") = 1 Then	'correzione dati sbagliati
  Titolo(1) = Request("POAzienda")
  MetaDescr(1) = Request("MetaDescr_it")
  Keywords(1) = Request("Keywords_it")
  POSlug = Request("POSlug")
Else
	Set rs = Server.CreateObject("ADODB.Recordset")
	'*** verifica esistenza PortaleID (in caso di lingua aggiunta successivamente
	SQL = "SELECT PortaleID, CategoriaID FROM Portale WHERE PortaleID=" & FixNumInt(PortaleID,0)
	rs.Open SQL, Connection, adOpenStatic, adLockOptimistic
	If rs.EOF Then
		errore = errore + 1
		conta = 0
		PortaleID = 0
	Else
		CategoriaID = rs("CategoriaID")
	End If
	rs.close
	
	If errore=0 Then
		'modifica Pages esistente
		SQL = "SELECT PortaleID, POAzienda, POSlug, MetaDescr_it, Keywords_it FROM Portale WHERE PortaleID="& PortaleID
		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
		If not rs.EOF Then
			conta = 1
			For i=1 to Langmax	
				If Eval("lang"&i)=True Then
					Titolo(i) = rs("POAzienda")
					MetaDescr(i) = rs("MetaDescr_it")
					Keywords(i) = rs("Keywords_it")
				End If
			Next
      POSlug = rs("POSlug")
		End If 		' rs.EOF (modifica)
		rs.close
	End If	'errore=0
	Set rs = Nothing

End If				' Correzione / modifica
ConnectionChiudi()

'*** Messaggi all'utente
Dim MsgCase, MsgTipo, MsgTesto


If request("save")="1" Then MsgCase = "PaginaSalvata"
If conta = 0 Then MsgCase = "PaginaNonTrovata"

SELECT CASE MsgCase
	CASE "PaginaSalvata"	
	MsgTipo = "alert alert-info"
	MsgTesto = "<strong>OK!</strong> La pagina è stata salvata."
	
	CASE "PaginaNonTrovata"	
	MsgTipo = "alert alert-warning"
	MsgTesto = "<strong>ATTENZIONE</strong> Pagina non trovata."
	
	CASE Else	'Messaggio generico
	MsgTipo = ""
	MsgTesto = ""		'"<strong>Attenzione!</strong> Non abbandonare la pagina prima di aver salvato i dati."
END SELECT

POAzienda = Titolo(1) 'serve per la creazione dello snippet
TitoloPagina = Titolo(1) 
TitoloPagina = "<em>" & TitoloPagina & "</em>: " & Titolo(1)
defaultTitle = CDSN & " "& etiPDC&": " & TitoloPagina

%>

<!doctype html>
<html lang="<%= strLang %>">
<!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= defaultTitle %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head>
<body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" --> 
      <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
      <div class="tab-content">
        <% 'CreaAvviso MsgTipo, MsgTesto  ///onClick="javascript:document.getElementById('avviso').className='alert alert-warning';document.getElementById('avvisotxt').innerHTML='<strong>Attenzione!</strong> Non abbandonare la pagina prima di aver salvato i dati.'"%>
       
        <%   
		If errore=0 Then %>
        <form action="/easyPortal/POSEOAgg.asp" method="post" name="ModificaDati" id="ModificaDati" novalidate>
        <% i=1 %>
          <div class="no-table-xs">
            <table width="100%" cellpadding="0" cellspacing="0" class="table table-bordered">

              <!--#include virtual="/easyTop/moduloSEO.asp" -->

              <tr>
                <th ><% RowCounter rowcount, i %></th>
                <th > <%= EtiFullTitle %> <%= FncIconRequired%></th>
                <td colspan="2" ><input name="titolo" type="text" id="titolo<%= langPred %>" value="<%= Titolo(LangPred) %>" class="form-control multilang">
                  <% CheckLunghezzaTesto "titolo"& i, 100 %></td>
                <td width="300" class="hidden-xs"><p>Scrivi un titolo che illustri in sintesi il contenuto della pagina.</p>
                  <p>&nbsp;</p></td>
              </tr>
              <tr>
                <th ><% RowCounter rowcount, i %></th>
                <th ><%= etiURLRewrite %></th>
                <td colspan="2" ><input class="form-control multilang" name="POSlug" type="text" id="POSlug" value="<%= POSlug %>" >
                  <% CheckLunghezzaTesto "POSlug"& i,50 %>
                  <% 
                  strPaginaCanonical = POSlug
                  If POSlug="" Then strPaginaCanonical = Titolo(1)
                  strPaginaCanonical = CreaLinkPortal(strPaginaCanonical, PortaleID,lang)
                  %>
                  <p>URL attuale: <em><%= strPaginaCanonical %></em></p></td>
                  <td width="300"  class="hidden-xs">Scrivi una frase significativa<br>
                  <strong>contenente criteri SEO</strong><br>
                  usando non più di 5/6 parole</td>
              </tr>
              <!-- QR CODE -->  
              <tr>
                <th class="hidden-xs"><% RowCounter rowcount, i %></th>
                <th >QR Code </th>
                <td colspan="2" >
                <%
                '//*** QR CODE
                 MostraQRCode strPaginaCanonical, 150 
                %>
                </td>
              </tr>



            </table>
          </div>
          
          <!-- Tabs --> 
          </div>
          <div class="text-center">
            <input name="AnagraficaID" type="hidden" id="AnagraficaID" value="<%= AnagraficaID %>" />
            <input name="PortaleID" type="hidden" id="PortaleID" value="<%= PortaleID %>" />
            <input type="hidden" value="<%= ParamBack %>" name="ParamBack" />
            <input name="ActiveLang" type="hidden" value="<%= ActiveLang %>" />
            <br />
            <br />
            <button type="button" class="btn btn-secondary" onClick="window.location.href='<%= BackPage %>'"><%= EtiElenco%> <%= EtiPagine %></button>
            &nbsp;&nbsp;&nbsp;
            <button type="submit" class="btn btn-primary"><%= BtnSalvaDati %></button>
          </div>
        </form>
        <% End If  ' errore=0 %>
      </div>
      
      <!-- content --> 
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->
      <div class="modal fade" id="snippet" tabindex="-1" role="dialog" aria-labelledby="exampleModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered" role="document">
          <div class="modal-content">
            <div class="modal-header">
              <button type="button" class="close" data-dismiss="modal" aria-label="<%= BtnChiudi %>"> <span aria-hidden="true">&times;</span> </button>
              <h4 class="modal-title" id="exampleModalLabel">Anteprima snippet*</h4>
            </div>
            <div class="modal-body">
              <div class="snippet-titolo"></div>
              <div class="snippet-link"></div>
              <div class="snippet-testo"></div>
            </div>
            <div class="modal-footer">
              <p class="info">* Questa è un'ipotesi di come verrà visualizzato su Google il tuo snippet</p>
              <button type="button" class="btn btn-primary" data-dismiss="modal"><%= BtnChiudi %></button
            >
            </div>
          </div>
        </div>
      </div>
      <!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->
<script src="/easyTop/assets/gestioneSEO.js"></script>

<script type='text/javascript'>
var linguaAttiva = "<%= ActiveLang %>";
var langmax = "<%= LangMax %>";

<% For i = 1 to LangMax 
  If eval("lang"& i)= True Then %>

  var title = "<%= Keywords(i) %>";
  var descr ="<%= MetaDescr(i) %>";

  var titleDefault ="<%= defaultTitle %>";
  var descrDefault ="<%= defaultDescription %>";

  if (title != "" || descr != ""){
    if (title != ""){
      getValues(title, "<%= etiSEO1 %>", <%= i %>, "Keywords");
    }

    if (descr != ""){
      getValues(descr, "<%= etiSEO2 %>", <%= i %>, "MetaDescr");     
    }
  }

  if (getCookie("presetID_" + <%= i %>)){
      initSearchList('cerca_<%= i %>', <%= i %>, getCookie("presetID_" + <%= i %>));
      createSwapList(<%= i %>, getCookie("presetID_" + <%= i %>));  
  } 
  
  if (!getCookie("presetID_" + <%= i %>)){
      initSearchList('cerca_<%= i %>', <%= i %>);
  }

  let titolo =  $("#titolo" + <%= i %>).val();
  if($("#Keywords1_" + <%= i %>).val() == ""){
    $("#Keywords1_" + <%= i %>).val(titolo)
    buildSnippet(<%= i %>)
  }
  
  initSortable(<%= i %>); // Inizializzo le liste riordinabili per ogni tab quindi a seconda della lingua
<%
  End If
Next
%>

</script>

</body>
<!-- #EndTemplate -->
</html>