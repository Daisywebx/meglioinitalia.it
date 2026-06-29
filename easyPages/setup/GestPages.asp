<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 1
TitoloPagina = EtiAvanzate


Dim arrRecord, TotRecord
Dim conta
Dim SQL, rs
Dim MsgCase, MsgTipo, MsgTesto
Dim i
Dim TabSel

TabSel = 4

'*DA completare
If request("upd")="1" Then MsgCase = "OperazioneConclusa"

'*** CONTA PAGINE UTENTE
SQL = "SELECT count(Pages.PageID), TipoUtenteEti FROM (Pages"
SQL = SQL & " LEFT JOIN Anagrafica ON Pages.AnagraficaID=Anagrafica.AnagraficaID)"
SQL = SQL & " LEFT JOIN ListTipoutente ON Anagrafica.TipoUtente=ListTipoutente.TipoUtenteID"
SQL = SQL & " WHERE Pages.PageTipo<>3" 'escludo pagine di raccordo
SQL = SQL & " GROUP BY ListTipoutente.TipoUtenteEti"

ConnectionApri()
set rs = GetRecordset(SQL,1)
If not rs.Eof Then
	arrRecord = rs.GetRows()
	TotRecord = ubound(arrRecord, 2)
Else
	TotRecord = -1
End If	
rs.close
set rs = Nothing
ConnectionChiudi()

ModuloConfigura(1)

'*** Messaggi all'utente
SELECT CASE MsgCase
	CASE "OperazioneConclusa"	
	MsgTipo = "aler alert-info"
	MsgTesto = "<strong>OK!</strong> L'operazione è stata eseguita."
	
'	CASE "PaginaNonTrovata"	
'	MsgTipo = "alert alert-warning"
'	MsgTesto = "<strong>ATTENZIONE</strong> Scheda non trovata."
'	
'	CASE "RaggiuntoLimite"	
'	MsgTipo = "alert alert-warning"
'	MsgTesto = "<strong>ATTENZIONE</strong> E' stato raggiunto il limite delle schede che è possibile inserire."
'	
'	CASE Else	'Messaggio generico
'	MsgTipo = "alert alert-warning"
'	MsgTesto = "<strong>Attenzione!</strong> Non abbandonare la scheda prima di aver salvato i dati."
END SELECT
%>
<!doctype html>
<html lang="<%= strLang %>">
<!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= TitoloPagina %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" --><!-- #EndEditable -->
</head>
<body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
      <div id="tabs">
      <ul class="nav nav-tabs">
        <li class="nav-item"> <a class="nav-link active" href="#tabs-1" data-bs-toggle="tab" data-bs-target="#tabs-1" role="tab" aria-controls="tabs-1"><%= EtiAvanzate %></a> </li>
        <li class="nav-item"> <a class="nav-link link-dark" href="#tabs-2" data-bs-toggle="tab" data-bs-target="#tabs-2" role="tab" aria-controls="tabs-2"><%= EtiManutenzione %></a> </li>
      </ul>
      
      <div class="tab-content mb-3">
      
      

      <div role="tabpanel" class="tab-pane active" id="tabs-1">
        <div class="boxmoduli shadow boxpages clearfix mb-5">
          <div class="row">
            <div class="col-sm-4">
              <h5>easyPAGES</h5>
              <p>Il numero massimo di pagine che  possibile realizzare è  &nbsp;<span class="evidword">
                <% If NewsMaxPage=1000 Then %>
                ILLIMITATO
                <% Else %>
                <%= NewsMaxPage %>
                <% End If 'NewsMaxPage %>
                </span><br />
                <% If TotRecord=-1 Then %>
                In questo momento non ci sono pagine disponibili.
                <% Else %>
                Sono state create le seguenti pagine: </p>
              <ul>
                <% For i = 0 to TotRecord %>
                <li><%= arrRecord(0,i) %> pagine (<%= arrRecord(1,i) %>)</li>
                <% Next %>
                <% End If 'conta %>
              </ul>
            </div>
            <div class="col-sm-4">
              <h5>Stile</h5>
              <ul>
                <li><a href="/easyPages/setup/PaginaTest.asp">Esempio foglio di stile</a></li>
              </ul>
              <% If OpzNewsRss = True Then %>
              <div class="alert bg-info">
                <p>L'indirizzo del Feed RSS delle Pagine Redazionali da segnalare negli appositi canali di diffusione (ad esempio: RSS Graffiti di Facebook) è il seguente:</p>
                <div align="center"><a href="/easyPages/FeedRss.asp" target="_blank"><i class="bi bi-rss fa-2"></i> https://www.<%= CDSN %>/easyPages/FeedRss.asp</a></div>
              </div>
              <% End If %>
            </div>
            <div class="col-sm-4">
              <div class="boxico">
                  <div class="boxicotit"><span>easy</span>Pages</div>
                  <div class="boxicon"><i class="fas <%= modIco %> fa-3x" aria-hidden="true"></i></div>
                </div>
            </div>
          </div>
          <!--//row--></div>
        <!--//card-->
          
        <div class="row">
          <div class="col-sm-4">
                      <h5><%= etiOrdinamento %></h5>
            <ul class="elenco">
              <li><a href="/easyPages/BoxEvidSorting.asp"><%= etiOrdinamento %> Box</a></li>
              <li> <a href="/easyPages/PagesSorting.asp"><%= etiOrdinamento %>&nbsp; <%= etiPagine %></a> </li>
            </ul>
          
            <h5><%= EtiAvanzate %></h5>
            <ul class="elenco">
              <li><a href="/easyAdmin/helper/TestiElenco.asp?ModuloID=1">Gestione testi preimpostati (Normative, risposte automatiche etc.)</a></li>
              <% If opzNewsVarianti = True Then %>
              <li><a href="/easyAdmin/varianti/VarMod.asp?ModuloID=1"><%= etiElenco %>&nbsp;<%= EtiVarianti %></a></li>
              <% End If %>
              <% If opzNewsCommenti= True Then %>
              <li><a href="/easyUsers/commenti/CommentiElencoRedaz.asp?ModuloID=<%=ModuloID %>">Elenco Commenti</a></li>
              <% End If %>
              <% If opzTestoScorrevole=True Then %>
              <li><a href="/easyPages/marque/MarqueeEdit.asp">Testo scorrevole</a> [ <a href="/easyPages/marque/MarqueeHorizontal.asp" target="_blank">Orizzontale</a> - <a href="/easyPages/marque/MarqueeVertical.asp" target="_blank">Verticale</a> ]</li>
              <% End If %>
            </ul>
          </div>
          <div class="col-sm-4">
            <h5>File presenti sul server</h5>
           
            <ul class="elenco">
              <li><a href="/easyAdmin/upload/FileAttachAdmin.asp">Elenco allegati</a> sul server</li>
              <li><a href="/easyAdmin/upload/ImgGallery.asp">Gestione immagini</a> sul server</li>
            </ul> <p class="text-danger">ATTENZIONE!! La modifica, cancellazione, spostamento dei file presenti in questa sezione potrebbe interrompere link presenti sullie pagine al pubblico </p>
          </div>
          <div class="col-sm-4">

            <h5>Esportazione testi (per traduzioni)</h5>
            <ul class="elenco">
              <li><a href="/easyPages/batch/EsportaTesti.asp">Esporta testi - HTML</a></li>
              <li><a href="/easyPages/batch/EsportaTestiXML.asp">Esporta Testi - XML</a></li>
            </ul>
          </div>
        </div>
      </div>
      <!-- id="tabs-1" -->
        

       <div role="tabpanel" class="tab-pane" id="tabs-2">   
        <!-- ********** MESSAGGIO ALL'UTENTE ************-->
        <% CreaAvviso MsgTipo, MsgTesto  %>
          
        <!-- ********** MESSAGGIO ALL'UTENTE ************-->
        <h3>Operazione automatiche (BATCH)</h3>
        <div class="row" id="row-manutenzione" onClick="javascript:document.getElementById('avviso').className='alert alert-warning';document.getElementById('avvisotxt').innerHTML='Alcune operazioni richiedono tempo: non abbandonare la pagina prima della conclusione'">
          <div class="col-sm-6">
            <h5>Immagini </h5>
            <ul class="elenco">
              <li><%= EtiRicrea %> <a href="/easyAdmin/media/CreaIcoEvid.asp"><%= EtiIco %> (Anteprima Pagina)</a></li>
              <li><%= EtiRicrea %> <a href="/easyAdmin/media/MultiIcoRedim.asp"><%= EtiIco %> (Gallerie immagini) </a></li>
              <li><%= EtiRicrea %> <a href="/easyPages/foto/MultiFotoRedim.asp">immagini (Gallerie immagini)</a></li>
              <li><a href="/easyPages/batch/BatchDimensioniFotoExtra.asp"> Aggiorna dimensioni immagini nel DB</a></li>
              <li><a href="/easyPages/batch/BATCH_ImgResize.asp">Ridimensiona </a><a href="/easyPages/batch/BATCH_ImgResize.asp">immagini troppo grandi</a></li>
            </ul>
            <h5>Dati pagina </h5>
            <ul class="elenco">
              <li><a href="/easyPages/batch/CreaTestoAnteprima.asp">Aggiorna <strong>Testo di Anteprima Pagina</strong> (solo testi mancanti)</a></li>
              <li><a href="/easyPages/batch/CreaTestoAnteprima.asp?sel=1">Aggiorna <strong>Testo di Anteprima Pagina</strong> (tutte le pagine)</a></li>
              <li><a href="/easyPages/batch/ContaMediaNews.asp"><strong>Conta foto / video / risorse esterne</strong> per pagina</a></li>
              <% If cnfNewsCategorieMax>0 Then %>
              <li><a href="/easyAdmin/categorie/CategoriaSpostaTutti.asp?ModuloID=1"><%= EtiSposta %>&nbsp; <%= EtiCategorie %></a></li>
              <% End If %>
              <li><%= EtiRicrea %> <a href="/easyPages/batch/BATCH_CorreggiTitoli.asp">titoli (da TUTTOMAIUSCOLO --&gt; Iniziale Maiuscola)</a></li>
            </ul>
          </div>
          <!--col-->
          <div class="col-sm-6">
            <% If TipoUtente=100 Then %>
            <h5>Correzioni</h5>
            <ul class="elenco">
              <li><a href="/easyPages/pagecod/CodRicrea.asp?back=2">Ricrea codice delle pagine</a> </li>
              <li>Pagine subordinate: <a href="/easyPages/menu/MenuPosAggBatch.asp"> <%= EtiRicrea %> posizione </a>(<em>MenuPos</em>)</li>
              <li>Attribuisci TUTTE le <a href="/easyPages/batch/BATCH_AnagraficaID.asp">Pages al Gestore</a></li>
              <li><a href="/easyPages/batch/BATCH_ImportazNews.asp">Correggi importazione</a> Pages</li>
            </ul>
            <h5>Test e verifica</h5>
            <ul>
              <li><a href="/easyPages/setup/PaginaTest.asp" target="_blank"><%= EtiEsempio %> foglio di stile</a></li>
              <li><a href="/js/jQuery-File-Upload/test/UploadTest.asp"> TEST UPLOAD Multiplo</a></li>
              <li><a href="/easyAdmin/upload/ImgUploadTest.asp"> TEST UPLOAD</a> Editor</li>
              <li><a href="http://www.aldersoft.com/ckeditor/samples/index.html">CKEditor Esempi applicazione</a></li>
            </ul>
            <% End If ''TipoUtente %>
          </div>
          <!--col--> 
        </div>
        <!--row--> 
          
      </div>
      <!-- //id="tabs-3" -->


      
       </div><!--//tab-content--></div>
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" --> 
<!-- #EndEditable -->
</body>
<!-- #EndTemplate -->
</html>