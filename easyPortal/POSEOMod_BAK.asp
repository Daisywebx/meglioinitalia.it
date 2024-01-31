<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<%
If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/entra"
End If 

ModuloID = 3
bcLiv2 = etiGestione & " " & lPagina

'on error resume next
Dim PortaleID
Dim AnagraficaID, TipoAnagrafica
Dim Titolo,MetaDescr_it, Keywords_it, POSlug
Dim PageSEO, PageMetaDescr', PageTitolo, PagePreview, 
Dim LinkVedi
Dim PresetID
Dim SQL, rs
Dim Tabsel, ParamBack
Dim conta, i
Dim rowcount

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
  Titolo = Request("POAzienda")
  MetaDescr_it = Request("MetaDescr_it")
  Keywords_it = Request("Keywords_it")
  POSlug = Request("POSlug")
Else
	Set rs = Server.CreateObject("ADODB.Recordset")
	'*** verifica esistenza PortaleID (in caso di lingua aggiunta successivamente
	SQL = "SELECT PortaleID, CategoriaID FROM Portale WHERE PortaleID=" & PortaleID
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
					Titolo = rs("POAzienda")
					MetaDescr_it = rs("MetaDescr_it")
					Keywords_it = rs("Keywords_it")
					POSlug = rs("POSlug")
				End If
			Next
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


TitoloPagina = etiKeywords 
TitoloPagina = "<em>" & TitoloPagina & "</em>: " & Titolo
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
<script src="/easyTop/assets/gestioneSEO.js"></script>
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
        <form action="/easyPortal/POSEOAgg.asp" method="post" name="ModificaDati" id="ModificaDati"  >

          <div class="no-table-xs">
            <table width="100%" cellpadding="0" cellspacing="0" class="table table-bordered">

              <tr>
                <th class="hidden-xs" ><% rowcount = rowcount+1 %>
                  <%= rowcount %> </th>
                <th><%= etiSEO1%></th>
                <td width="40%" ><textarea name="Keywords1" cols="50" rows="2" id="Keywords1" class="form-control"><%= Keywords_it %></textarea>
                  <% 'CheckLunghezzaTesto "Keywords1"& i, 150 %></td>
                <td nowrap="nowrap" ><% If tokenSEO<>"" Then %>
                  <select id="SEOpreset1_Keywords1" name="preset" size="1" class="form-control">
                    <option value="0" <%= selected("",PresetID) %>><%= lScegli %></option>
            
                    <% For i_preset=0 to totPreset %>
                    <option value="<%= arrPreset(0,i_preset) %>" <%= selected(arrPreset(0,i_preset),PresetID) %>><%= arrPreset(1,i_preset) %></option>
                    <% Next %>
                  </select>
                  <button id="btnSEO1-1" class="btn btn-danger" type="button"><%= etiCrea %> &nbsp;<%= etiSEO1 %></button>
                  <button id="btnPermutaSEO1-Keywords1"  onclick="swapFromText('<%= Keywords_it %>', '<%= etiSEO1 %>',1, 'Keywords')" class="btn btn-info" title="Riordina &nbsp;<%= etiSEO1 %>" type="button"><i class="fas fa-random fa-lg"></i></button>
                  <p id="SEOesito1_Keywords1" class="bg-warning"></p>
                  <% End If %></td>
                <td width="300"  class="hidden-xs"><% If langPred=1 Then %>
                  Questo testo compare nella <strong>prima riga dello snippet</strong>.<br>
                  Usa sempre<strong> criteri suggeriti da Google</strong> !
                  <% Else %>
                  This criteria will be shown in the <strong>first line of the snippet</strong>.<br>
                  Always use criteria <strong>as seen in Google </strong>!
                  <% End If %></td>
              </tr>

              <tr>
                <th class="hidden-xs" > <% rowcount = rowcount+1 %>
                  <%= rowcount %> </th>
                <th ><%= etiSEO2 %></th>
                <td ><textarea name="MetaDescr1" cols="50" rows="3" id="MetaDescr1" class="form-control"><%= MetaDescr_it %></textarea>
                  <%' CheckLunghezzaTesto "MetaDescr1"& i, 250 %></td>
                <td nowrap="nowrap" ><% If tokenSEO<>"" Then %>
                  <select id="SEOpreset2_MetaDescr1" name="preset" size="1" class="form-select">
                    <option value="0" <%= selected("",PresetID) %>><%= lScegli %></option>
                    <% For i_preset=0 to totPreset %>
                    <option value="<%= arrPreset(0,i_preset) %>" <%= selected(arrPreset(0,i_preset),PresetID) %>><%= arrPreset(1,i_preset) %></option>
                    <% Next %>
                  </select>
                  <button id="btnSEO2-1" class="btn btn-warning" type="button"><%= etiCrea %> &nbsp;<%= etiSEO2 %></button>
                  <button id="btnPermutaSEO2-"  onclick="swapFromText('<%= MetaDescr_it %>', '<%= etiSEO2 %>',1, 'MetaDescr')" class="btn btn-info" title="Riordina &nbsp;<%= etiSEO2 %>" type="button"><i class="fas fa-random fa-lg"></i></button>
                  <p id="SEOesito2_MetaDescr" class="bg-warning"></p>
                  <% End If %>
                  <% 

PageSEO = Keywords_it
PageMetaDescr = MetaDescr_it
PageTitolo = Titolo
LinkVedi = CreaLinkNews(POSlug, PortaleID, i)
CreaSnippet 1, PortaleID 
                 ' Response.Write("<button type=""button"" class=""btn btn-success"" data-toggle=""modal"" title=""Simulazione snippet"" data-toggle=""tooltip"" data-target=""#snippet"" data-snptitolo="""& SnippetTitolo &""" data-snptesto="""& SnippetTesto &""" data-snplink="""& SnippetLink &"""><i class=""fas fa-google"" aria-hidden=""true""></i></button>")%></td>
                <td width="300"  class="hidden-xs"><% If langPred=1 Then %>
                  Questo testo compare nella <strong>parte inferiore dello snippet</strong>.<br>
                  Inserisci una frase iniziale (<strong>incipit</strong>) per rendere il tuo <strong>snippet interessante</strong>, che illustri in poche parole cosa troverà nel tuo sito.</%>
                  <% Else %>
                  Write a short phrase (no more than 100 characters) that contains the <strong>SEO criteria</strong> you want.
                  <% End If %></td>
              </tr>
              <tr>
                <th class="hidden-xs"> <% rowcount = rowcount+1 %>
                  <%= rowcount %> </th>
                <th > <%= EtiFullTitle %> <%= FncIconRequired%></th>
                <td colspan="2" ><input name="titolo" type="text" id="titolo" value="<%= Titolo %>" class="form-control multilang">
                  <% CheckLunghezzaTesto "titolo"& i, 100 %></td>
                <td width="300" class="hidden-xs"><p>Scrivi un titolo che illustri in sintesi il contenuto della pagina.</p>
                  <p>&nbsp;</p></td>
              </tr>
              <tr>
                <th class="hidden-xs"><%rowcount = rowcount+1 %>
                  <%= rowcount %> </th>
                <th ><%= etiURLRewrite %></th>
                <td colspan="2" ><input name="POSlug" type="text" id="POSlug" value="<%= POSlug %>" class="form-control multilang">
                  <% CheckLunghezzaTesto "POSlug"& i,50 %>
                  <% 
PaginaCanonical = POSlug
If POSlug="" Then PaginaCanonical = Titolo
%>
                  <p>URL attuale: <em><%= CreaLinkPortal(PaginaCanonical, PortaleID,lang) %></em></p></td>
                <td width="300"  class="hidden-xs">Scrivi una frase significativa<br>
                  <strong>contenente criteri SEO</strong><br>
                  usando non più di 5/6 parole</td>
              </tr>
            </table>
          </div>
          <!-- Tabs --> 
          >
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
<!-- #BeginEditable "scripting" --><script>
<% 

CreaBtnSEO1 "Keywords1", 1
CreaBtnSEO2 "MetaDescr1", 1 

%>
$('#SEOpreset1_Keywords1').change(function() {
  document.getElementById('SEOpreset2_MetaDescr1').value = document.getElementById('SEOpreset1_Keywords1').value;
});

$('#snippet').on('show.bs.modal', function (event) {
  var button = $(event.relatedTarget) // Button that triggered the modal
  var titolo = button.data('snptitolo') // Extract info from data-* attributes
  var testo = button.data('snptesto') // Extract info from data-* attributes
  var link = button.data('snplink') // Extract info from data-* attributes

  var modal = $(this)
  modal.find('.modal-title').text('Simulazione Snippet')
  modal.find('.snippet-titolo').text(titolo)
  modal.find('.snippet-testo').text(testo)
  modal.find('.snippet-link').text(link)
})

</script><!-- #EndEditable -->
</body>
<!-- #EndTemplate -->
</html>