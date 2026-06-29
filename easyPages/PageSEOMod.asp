<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<%

'*** REV. Davide 2024-07-25

If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/entra"
End If 

ModuloID = 1
bcLiv2 = etiGestione & " " & lPagina

Dim AnagraficaID, TipoAnagrafica
Dim MenuTit, Titolo, Anteprima, MetaDescr, Keywords, UrlRewrite
Dim sottotitolo, occhiello
Dim PageSEO, PageMetaDescr, strPaginaCanonical, LinkVedi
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
          <form action="/easyPages/PageSEOAgg.asp" method="post" name="FrmModificaDati" id="FrmModificaDati" novalidate>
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
                  <!--#include virtual="/easyTop/ModuloSEO.asp" -->

                  <tr>
                    <th class="hidden-xs"><% RowCounter rowcount, i %></th>
                    <th > <%= EtiFullTitle %> <%= FncIconRequired%></th>
                    <td colspan="2" >
                    <div class="input-group">
                      <input name="titolo<%= i %>" class="form-control snippet-titolo" type="text" id="titolo<%= i %>" value="<%= Titolo(i) %>" required>
                      <div class="invalid-feedback"><%= Requiredmsg %></div>
                      <% CheckLunghezzaTesto "titolo"& i, 100 %>
                    </div>
                    </td>
                    
                  </tr>
                  <tr>
                    <th class="hidden-xs" ><% RowCounter rowcount, i %></th>
                    <th ><%= etiShortTitle %> <%= FncIconRequired%></th>
                    <td colspan="2" >
                      <div class="input-group">
                        <input name="MenuTit<%= i %>"  class="form-control mb-1 " type="text" id="MenuTit<%= i %>" value="<%= MenuTit(i) %>" >
                        <% CheckLunghezzaTesto "MenuTit"& i, 50 %>
                        <div class="invalid-feedback"><%= Requiredmsg %></div>
                      </div>
                    </td>
                   
                  </tr>
                  
                  <% If opzPageOcchiello = True Then %>
                  <tr>
                    <th nowrap="nowrap" class="hidden-xs"><% RowCounter rowcount, i %></th>
                    <th nowrap="nowrap"><%= EtiOcchiello %></th>
                    <td colspan="2">
                      <div class="input-group">
                        <textarea  class="form-control" name="occhiello<%= i %>" cols="75" rows="2" id="occhiello<%= i %>"><%= occhiello(i) %></textarea>
                        <% CheckLunghezzaTesto "occhiello"& i, 100 %>
                      </div>
                    </td>
                   
                  </tr>
                  <% End If %>
                  <% If opzPageSottotitolo = True  Then %>
                  <tr>
                    <th nowrap="nowrap" class="hidden-xs"><% RowCounter rowcount, i %></th>
                    <th nowrap="nowrap"><%= EtiSottoTitolo %> </th>
                    <td colspan="2">
                     <div class="input-group">
                        <textarea  class="form-control" name="sottotitolo<%= i %>" cols="75" rows="2" id="sottotitolo<%= i %>"><%= sottotitolo(i) %></textarea>
                        <% CheckLunghezzaTesto "sottotitolo"& i, 300 %>
                      </div>
                    </td>
                    
                  </tr>
                  <% End If %>
                  <% 
                  strPaginaCanonical = URLRewrite(i)
                  If URLRewrite(i)="" Then strPaginaCanonical = Titolo(i)
                  If ModURLRewrite = True Then %>
                  <tr>
                    <th class="hidden-xs"><% RowCounter rowcount, i %>
                    </th>
                    <th ><%= EtiURLRewrite %></th>
                    <td colspan="2" >
                      <div class="input-group">
                        <input name="URLRewrite<%= i %>"  class="form-control" type="text" id="URLRewrite<%= i %>" value="<%= URLRewrite(i) %>" >
                        <% CheckLunghezzaTesto "URLRewrite"& i,50 %>
                      </div>
                      <p>URL attuale: <em><%= CreaLinkNews(strPaginaCanonical, PageID,i) %></em></p></td>
                    
                  </tr>
                  <% End If 'ModURLRewrite%>
                  <!-- QR CODE -->  
                  <tr>
                    <th class="hidden-xs"><% RowCounter rowcount, i %></th>
                    <th >QR Code </th>
                    <td colspan="2" >
                    <%
                    '//*** QR CODE
                    If PageID = pagNewsHome Then
                      strPaginaCanonical = CreaLinkHome(i)
                    Else
                      strPaginaCanonical = CreaLinkNews(Titolo(i), PageID, i)
                    End If
                    MostraQRCode strPaginaCanonical, 150 
                    %>
                    </td>
                  </tr>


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

<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>