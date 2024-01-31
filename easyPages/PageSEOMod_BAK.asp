<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<%
If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/entra"
End If 

ModuloID = 1
bcLiv2 = etiGestione & " " & lPagina

Dim AnagraficaID, TipoAnagrafica
Dim MenuTit, Titolo, Anteprima, MetaDescr, Keywords, UrlRewrite
Dim sottotitolo, occhiello
Dim PageSEO, PageMetaDescr,  LinkVedi
Dim PresetID
Dim SQL, rs
Dim ParamBack
Dim NewsIDtrad
Dim Tabsel
Dim conta, i, y
Dim rowcount

TabSel = 2

ReDim Titolo(LangMax)
ReDim MenuTit(LangMax)
Redim Anteprima(LangMax)
Redim MetaDescr(LangMax)
Redim Keywords(LangMax)
Redim URLRewrite(LangMax)
Redim sottotitolo(LangMax)
Redim occhiello(LangMax)

PageID = FixNumInt(Request("PageID"),0)
If PageID=0 Then PageID = Request("ID")
PresetID = Request.Cookies("PresetID")


If TipoUtente>=Redazione Then
	AnagraficaID = Request("AnagraficaID")
End If
ParamBack = ParamPagina(Request.QueryString, "PageID")
ParamBack = ParamPagina(ParamBack, "save")
ParamBack = ParamPagina(ParamBack, "mod")
ParamBack = ParamPagina(ParamBack, "ActiveLang")

If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "") 'lafunzione restituisce il ? iniziale
If ParamBack="" Then ParamBack = Request.Form("ParamBack")
BackPage = "/easyPages/PagesElenco.asp?" & ParamBack
If AnagraficaID="" Then
	AnagraficaID = IDutente
End If

ConnectionApri()
If tokenSEO <> "" Then CreaSEOPresetAttiviArr(0)
If request("error") = 1 Then	'correzione dati sbagliati
	For i=1 to LangMax
		If Eval("lang"&i)=True Then
			MenuTit(i) = Request("MenuTit" & i)
			Titolo(i) = Request("Titolo" & i)
			Anteprima(i) = Request("Anteprima" & i)
			MetaDescr(i) = Request("MetaDescr" & i)
			Keywords(i) = Request("Keywords" & i)
			URLRewrite(i) = Request("URLRewrite" & i)
			sottotitolo(i) = Request("sottotitolo"& i) 
			occhiello(i) = Request("occhiello"& i)
		End If
	Next
Else
	Set rs = Server.CreateObject("ADODB.Recordset")
	'*** verifica esistenza PageID (in caso di lingua aggiunta successivamente
	SQL = "SELECT Pages.PageID, PagesLang.PageID AS NewsIDtrad, CategoriaID FROM Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID WHERE Pages.PageID=" & PageID
	rs.Open SQL, Connection, adOpenStatic, adLockOptimistic
	If rs.EOF Then
		errore = errore + 1
		conta = 0
		PageID = ""
	Else
		NewsIDtrad = rs("NewsIDtrad")	'*** verifica esistenza PageID (in caso di lingua aggiunta successivamente
		CategoriaID = rs("CategoriaID")
	End If
	rs.close
	
	If errore=0 Then
		If (NewsIDtrad="" Or IsNull(NewsIDtrad))  Then			'AND (ModLingue>1 OR lang1=False) 
			SQL = "INSERT INTO PagesLang (PageID) VALUES (" & PageID & ")"
			rs.Open SQL, Connection, adOpenStatic, adLockOptimistic
		End If
	
		'modifica Pages esistente
		SQL = "SELECT Pages.PageID"
		For i=1 to Langmax	
			If Eval("lang"&i)=True Then
		SQL = SQL & ", Titolo"& suffix(i) &", sottotitolo"& suffix(i) &", occhiello"& suffix(i) &", MenuTit"& suffix(i) &", URLRewrite"& suffix(i) &", MetaDescr"& suffix(i) &", Keywords"& suffix(i)&", Anteprima"& suffix(i)
			End If
		Next
		SQL = SQL & " FROM "
		If ModLingue>1 OR lang1 = False Then
			SQL = SQL & " (Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID)"
		Else
			SQL = SQL & " Pages"
		End IF
		SQL = SQL & " WHERE Pages.PageID="& PageID
		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
		If not rs.EOF Then
			conta = 1
			For i=1 to Langmax	
				If Eval("lang"&i)=True Then
					Titolo(i) = rs("Titolo"&suffix(i))
					MenuTit(i) = rs("MenuTit"&suffix(i))
					Anteprima(i) = rs("Anteprima"&suffix(i))
					MetaDescr(i) = rs("MetaDescr"&suffix(i))
					Keywords(i) = rs("Keywords"&suffix(i))
					URLRewrite(i) = rs("URLRewrite"&suffix(i))
					sottotitolo(i) = rs("sottotitolo"&suffix(i)) 
					If sottotitolo(i)<>"" Then sottotitolo(i) = replace(sottotitolo(i),"<br>",vbcrlf, 1, -1, 0) 
					occhiello(i) = rs("occhiello"&suffix(i)) 
					If occhiello(i)<>"" Then occhiello(i) = replace(occhiello(i),"<br>",vbcrlf, 1, -1, 0) 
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
	MsgTipo = "alert alert-warning"
	MsgTesto = "<strong>Attenzione!</strong> Non abbandonare la pagina prima di aver salvato i dati."
END SELECT


TitoloPagina = etiKeywords 
TitoloPagina = "<em>" & TitoloPagina & "</em>: " & Titolo(LangPred)
pageMetaTitle = CDSN & " "& etiPDC&": " & TitoloPagina
%>

<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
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
        <% 'CreaAvviso MsgTipo, MsgTesto  %>
        <%  If errore=0 Then %>
          <form action="/easyPages/PageSEOAgg.asp" method="post" name="FrmModificaDati" id="FrmModificaDati">
          <% If ModMultiLingua=True Then %>
            <ul class="nav nav-tabs" id="myTab" role="tablist">
              <%
              For i = 1 to LangMax
                rowcount = 0 
                If eval("lang"& i)= True Then 
                  %>
                  <li class="nav-item" role="presentation">
                  <button class="nav-link <%= FncItemActive( i, ActiveLang) %>" data-bs-toggle="tab" data-bs-target="#tabs-<%= i %>" type="button" role="tab" aria-controls="tabs-<%= i %>" aria-selected="true"><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" alt="<%= ltxt(i) %>" width="20" height="20" title="<%= ltxt(i) %>" />&nbsp;<%= ltxt(i) %></button>
                  </li>
                  <% 
                End If
              Next 
                %>
            </ul>
            <div class="tab-content" id="tabs">
          <% End If 'ModMultiLingua=True %>
          <%  
          '***Inizio loop lingue
          For i = 1 to LangMax
            If eval("lang"& i)= True Then   %>
            <div class="tab-pane fade <%= FncMenuActive( i, ActiveLang) %> clearfix" id="tabs-<%= i %>" role="tabpanel" aria-labelledby="tabs-<%= i %>" tabindex="0">
              <p><%= etiLinguaAttiva %>: <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>"> <strong><%= FixUppercase(UCASE(ltxt(i))) %></strong></p>

              <div class="no-table-mobile">
                <table width="100%" cellpadding="0" cellspacing="0" class="table table-bordered">
                  <% If ModGoogle=True Then %>
                  
                  <tr>
                    <th class="hidden-xs" ><% rowcount = rowcount+1 %>
                      <%= rowcount %>
                    <% If ModLingue>1 Then Response.Write("." & i) %></th>
                    <th><%= etiSEO1%>
                    <br>
                      <button id="btnAddSEO1-<%= i %>" onclick='getValues("<%= Keywords(i) %>", "<%= etiSEO1 %>", <%= i %>, "Keywords")' class="btn btn-danger" type="button" style="margin-top:10px;"><%= etiCrea %> &nbsp;<%= etiSEO1 %></button> 
                    </th>

                    <td width="25%" id="TitleContainer">
                    <!-- Campi input Title -->
                    <% For y=1 to 3 %>
                    <div class="input-group mb-1 titleInput<%= i %>" style="margin-bottom: 10px" id="Keywords<%= y %>_Div<%= i %>" ondrop="drop(event, <%= i %>)" ondragover="allowDrop(event)">
                      <button class="btn btn-outline-secondary" type="button" id="button-addon2" onclick='getValues("<%= Keywords(i) %>", "<%= etiSEO1 %>", <%= i %>, "Keywords", "<%= y %>")'><i class="bi bi-arrow-repeat updateKeyBtn"></i></button>
                      <input type="text" name="Keywords<%= i %>" cols="50" id="Keywords<%= y %>_<%= i %>" class="form-control snippet-titolo">
                      <button class="btn btn-outline-danger" type="button" id="button-addon2" onclick='removeValue(<%= i %>, "Keywords", "<%= y %>")'><i class="bi bi-trash deleteKeyBtn"></i></button>
                    </div>
                    <% Next %>
                    <% 'CheckLunghezzaTesto "Keywords"& i, 150 %>
                    </td>

 

                    <td rowspan="5">
                      <!--  Select Preset -->
                      <select id="SEOpreset_<%= i %>" name="preset" size="1" class="form-control bg-dark text-white" style="margin-bottom: 15px; ">
                        <option value="0" <%= selected("",PresetID) %>><%= lScegli %></option>
                        <% For i_preset=0 to totPreset %>
                        <option value="<%= arrPreset(0,i_preset) %>" <%= selected(arrPreset(0,i_preset),PresetID) %>><%= arrPreset(1,i_preset) %></option>
                        <% Next %>
                      </select>
                      <!-- Lista criteri dai quali scegliere -->
                      <div id="listCriteriSwap" style="overflow-y: scroll; max-height: 300px">
                      <!--  <table class="table" id="tabellaCriteri" style="max-height: 70vh; overflow: auto; width: 100%;">
                          <thead style="width: 100% !important; display: table">Lista Criteri</thead>
                          <tbody id="tbodyCriteri" style="display: block"></tbody>
                        </table>
                      -->
                      </div>
                    </td>
                     <td width="30%" rowspan="2">
                    <div class="text-center small">Simulazione dello <strong>snippet</strong></div>
                    
                    <br>
                    <div class="border p-4 mx-3 border-dark" >
                      <div><strong>Meglioinitalia.it</strong></div>
                      <div class="snippet-link" id="snippetLink">www.meglioinitalia.it/easypages/page.asp?pageid=<%= PageID %></div>
                      <div class="snippet-titolo"><p id="snippetTitle"></p></div>
                      <div class="snippet-testo"><p id="snippetDescr"></p></div>
                    </div>  
                    </td>

                    <!--
                    <td nowrap="nowrap" >
                      <% If tokenSEO<>"" Then %>
                      <p id="SEOesito1_Keywords<%= i %>" class="bg-warning bg-opacity-25"></p>
                      <% End If %>
                    </td>
                    -->
                    <!--
                    <td width="300" class="hidden-xs">
                      <% If langPred=1 Then %>
                      Questo testo compare nella <strong>prima riga dello snippet</strong>.<br>
                      Usa sempre<strong> criteri suggeriti da Google</strong> !
                      <% Else %>
                      This criteria will be shown in the <strong>first line of the snippet</strong>.<br>
                      Always use criteria <strong>as seen in Google </strong>!
                      <% End If %>
                    </td>
                    -->
                  </tr>
                  <% End If 'ModGoogle=True%>
                  <tr>
                    <th class="hidden-xs" > <% rowcount = rowcount+1 %>
                      <%= rowcount %>
                    <% If ModLingue>1 Then Response.Write("." & i) %></th>
                    <th ><%= etiSEO2 %>
                      <br>
                      <button id="btnAddSEO2-<%= i %>" onclick='getValues("<%= MetaDescr(i) %>", "<%= etiSEO2 %>", <%= i %>, "MetaDescr")' class="btn btn-warning" type="button"><%= etiCrea %> &nbsp;<%= etiSEO2 %></button> 
                    </th>

                    <!-- Campi input Description -->
                    <td>
                        <!-- Incipit -->
                        <div class="input-group mb-3 descrInput<%= i %>" style="margin-bottom: 10px" id="MetaDescr99_Div<%= i %>">
                        <button class="btn btn-outline-secondary" type="button" id="button-addon2" onclick='getValues("<%= MetaDescr(i) %>", "<%= etiSEO2 %>", <%= i %>, "MetaDescr", "99")'><i class="bi bi-arrow-repeat updateKeyBtn"></i></button>
                        <input type="text" name="MetaDescr<%= i %>" cols="50" id="MetaDescr99_<%= i %>" class="form-control text-danger">
                      </div>

                      <!-- Campi Description dopo l'incipit -->
                      <% For y=1 to 6 %>
                      <div class="input-group mb-1 descrInput<%= i %>" style="margin-bottom: 10px" id="MetaDescr<%= y %>_Div<%= i %>" ondrop="drop(event, <%= i %>)" ondragover="allowDrop(event)">
                        <button class="btn btn-outline-secondary" type="button" id="button-addon2" onclick='getValues("<%= MetaDescr(i) %>", "<%= etiSEO2 %>", <%= i %>, "MetaDescr", "<%= y %>")'><i class="bi bi-arrow-repeat updateKeyBtn"></i></button>
                        <input type="text" name="MetaDescr<%= i %>" cols="50" id="MetaDescr<%= y %>_<%= i %>" class="form-control">
                        <button class="btn btn-outline-danger" type="button" id="button-addon2" onclick='removeValue(<%= i %>, "MetaDescr", "<%= y %>")'><i class="bi bi-trash deleteKeyBtn"></i></button>
                      </div>
                      <% Next %>
                      <%' CheckLunghezzaTesto "MetaDescr"& i, 250 %>
                    </td>

                    <!--
                    <td nowrap="nowrap" ><% If tokenSEO<>"" Then %>
                      <p id="SEOesito2_MetaDescr<%= i %>" class="bg-warning bg-opacity-25"></p>
                      <% End If %>
                      <% 
                        PageSEO = Keywords(i)
                        PageMetaDescr = MetaDescr(i)
                        PageTitolo = Titolo(i)
                        PagePreview = Anteprima(i)
                        LinkVedi = CreaLinkNews(PaginaURLRewrite, PageID, i)
                        CreaSnippet 1, PageID 
                        'Response.Write("<button type=""button"" class=""btn btn-success"" data-bs-toggle=""modal"" title=""Simulazione snippet"" data-bs-toggle=""tooltip"" data-bs-target=""#snippet"" data-snptitolo="""& SnippetTitolo &""" data-snptesto="""& SnippetTesto &""" data-snplink="""& SnippetLink &"""><i class=""fas fa-google"" aria-hidden=""true""></i></button>")%>
                    </td>
                    -->


                    <!--
                    <td width="300"  class="hidden-xs"><% If langPred=1 Then %>
                      Questo testo compare nella <strong>parte inferiore dello snippet</strong>.<br>
                      Inserisci una frase iniziale (<strong>incipit</strong>) per rendere il tuo <strong>snippet interessante</strong>, che illustri in poche parole cosa troverà nel tuo sito.</%>
                      <% Else %>
                      Write a short phrase (no more than 100 characters) that contains the <strong>SEO criteria</strong> you want.
                      <% End If %>
                    </td>
                    -->

                  </tr>
                  <tr>
                    <th class="hidden-xs"> <% rowcount = rowcount+1 %>
                      <%= rowcount %>
                    <% If ModLingue>1 Then Response.Write("." & i) %></th>
                    <th > <%= EtiFullTitle %> <%= FncIconRequired%></th>
                    <td colspan="2" ><input class="snippet-titolo" name="titolo<%= i %>" type="text" id="titolo<%= i %>" value="<%= Titolo(i) %>" size="50"  />
                    <% CheckLunghezzaTesto "titolo"& i, 100 %></td>
                    <!--<td width="300" class="hidden-xs"><p>Scrivi un titolo che illustri in sintesi il contenuto della pagina.</p>
                      <p>&nbsp;</p></td>-->
                  </tr>
                  <tr>
                    <th class="hidden-xs" > <%rowcount = rowcount+1 %>
                      <%= rowcount %>
                    <% If ModLingue>1 Then Response.Write("." & i) %></th>
                    <th ><%= etiShortTitle %> <%= FncIconRequired%></th>
                    <td colspan="2" ><input name="MenuTit<%= i %>" type="text" id="MenuTit<%= i %>" value="<%= MenuTit(i) %>" size="50" />
                      <% CheckLunghezzaTesto "MenuTit"& i, 50 %></td>
                    <!--<td class="hidden-xs" width="300"><p>Scrivi una versione abbreviata del<strong> Titolo completo</strong>.</p>
                      <p>&nbsp;</p></td>
                  </tr>
                  <% If ModURLRewrite = True Then %>
                  <tr>
                    <th class="hidden-xs"><%rowcount = rowcount+1 %>
                      <%= rowcount %>
                      <% If ModLingue>1 Then Response.Write("." & i) %>
                    </th>
                    <th ><%= EtiURLRewrite %></th>
                    <td colspan="2" ><input name="URLRewrite<%= i %>" type="text" id="URLRewrite<%= i %>" value="<%= URLRewrite(i) %>" size="50" />
                      <% CheckLunghezzaTesto "URLRewrite"& i,50 %>
                      <% 
                      PaginaCanonical = URLRewrite(i)
                      If URLRewrite(i)="" Then PaginaCanonical = Titolo(i)
                      %>
                      <p>URL attuale: <em><%= CreaLinkNews(PaginaCanonical, PageID,i) %></em></p></td>
                    <!--<td width="300"  class="hidden-xs">Scrivi una frase significativa<br>
                      <strong>contenente criteri SEO</strong><br>
                      usando non più di 5/6 parole</td>-->
                  </tr>
                  <% End If 'ModURLRewrite%>
                  <% If opzNewsOcchiello = True Then %>
                  <tr>
                    <th nowrap="nowrap" class="hidden-xs"><% rowcount = rowcount+1 %>
                      <%= rowcount %></th>
                    <th nowrap="nowrap"><%= EtiOcchiello %></th>
                    <td colspan="2"><textarea name="occhiello<%= i %>" cols="75" rows="2" id="occhiello<%= i %>"><%= occhiello(i) %></textarea>
                    <% CheckLunghezzaTesto "occhiello"& i, 100 %></td>
                    <!--<td class="hidden-xs">&nbsp;</td>-->
                  </tr>
                  <% End If %>
                  <% If opzNewsSottotitolo = True  Then %>
                  <tr>
                    <th nowrap="nowrap" class="hidden-xs"><% rowcount = rowcount+1 %>
                      <%= rowcount %></th>
                    <th nowrap="nowrap"><%= EtiSottoTitolo %> </th>
                    <td colspan="2"><textarea name="sottotitolo<%= i %>" cols="75" rows="2" id="sottotitolo<%= i %>"><%= sottotitolo(i) %></textarea>
                    <% 'CheckLunghezzaTesto "sottotitolo"& i, 300 %></td>
                    <!--<td class="hidden-xs">&nbsp;</td>-->
                  </tr>
                  <% End If %>
                </table>
              </div>
            </div>
            <!-- //tab-pane  -->
            <%
					End If		'eval("lang"& i)= True
				  Next
 			   %>
          </div>
          <!--// tab-content (tabs)-->
          <div class="text-center">
            <input name="AnagraficaID" type="hidden" id="AnagraficaID" value="<%= AnagraficaID %>" />
            <input name="PageID" type="hidden" id="PageID" value="<%= PageID %>" />
            <input type="hidden" value="<%= ParamBack %>" name="ParamBack" />
            <input name="ActiveLang" id="ActiveLang" type="hidden" value="<%= ActiveLang %>" />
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
              <h4 class="modal-title" id="exampleModalLabel">Anteprima snippet*</h4>
              <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="<%= BtnChiudi %>"></button>
            </div>
            <div class="modal-body">
              <div class="snippet-titolo"></div>
              <div class="snippet-link"></div>
              <div class="snippet-testo"></div>
            </div>
            <div class="modal-footer">
              <p class="info">* Questa è un'ipotesi di come verrà visualizzato su Google il tuo snippet</p>
              <button type="button" class="btn btn-primary" data-bs-dismiss="modal"><%= BtnChiudi %></button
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

var title = '<%= Keywords(ActiveLang) %>';
var descr ='<%= MetaDescr(ActiveLang) %>';

$('#SEOpreset_<%= ActiveLang %>').on('change', function (e) {
  createSwapList(<%= ActiveLang %>);
});



if (title != "" && descr != ""){
  $('#SEOpreset_<%= ActiveLang %>').val(0);

  getValues(title, "<%= etiSEO1 %>", <%= ActiveLang %>, "Keywords");
  getValues(descr, "<%= etiSEO2 %>", <%= ActiveLang %>, "MetaDescr");
}

buildSnippet(<%= ActiveLang %>);
createSwapList(<%= ActiveLang %>);


</script>

<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>