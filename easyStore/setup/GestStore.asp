<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If Cint(TipoUtente)<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2

Dim SQL, rs, joinSQL
Dim strStatus
Dim TotSchede, TotProd
Dim TotSchedeVisibili, TotProdVisibili
Dim MaxID, MaxTitolo, MaxData
Dim MaxIDMod, MaxTitoloMod, MaxDataMod
Dim expSQL
Dim Tabsel
Dim i

TabSel = 5
If ModCommerce=True Then
	If CommerceStop = False Then 
		strStatus = " ATTIVO"
	Else
		strStatus = " temporaneamente SOSPESO"
	End If
End If
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

'If CnfStoreCategorieMulti = True Then
'	modTab = "CatSchedexCategoria"
'Else
	modTab = "CatSchede"	
'End If

joinSQL = " FROM Settore RIGHT JOIN (((( Varianti RIGHT JOIN (CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID) ON Varianti.VariantiID = CatSchede.VariantiID) LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID) LEFT JOIN SottoCategoria ON CatSchedexCategoria.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON CatSchedexCategoria.CategoriaID = Categoria.CategoriaID) ON Categoria.SettoreID = Settore.SettoreID"


SQL = "SELECT Count(SchedaID) AS conta FROM CatSchede"
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If Not rs.EOF Then
	TotSchede = cdbl(rs("conta"))
End If
rs.close

If TotSchede>0 Then
  SQL = "SELECT Count("& ModTab &".SchedaID) AS conta FROM (("& ModTab &""
  SQL = SQL & " LEFT JOIN Categoria ON "& ModTab &".CategoriaID = Categoria.CategoriaID)"
  SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID) "
  SQL = SQL & " LEFT JOIN Sottocategoria ON "& ModTab &".SubCatID = Sottocategoria.SubcatID"
  SQL = SQL & " WHERE ModuloID=2 AND SettoreVisibilita=1 AND CatSchede.SchVisibile='1'"
  'Response.Write(SQL)
  'Response.End
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
  TotSchedeVisibili = cdbl(rs("conta"))
  rs.close
  
  SQL = "SELECT Count(ProdottoID) AS conta FROM CatProdotti"
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
  TotProd = cdbl(rs("conta"))
  rs.close
  
  SQL = "SELECT COUNT(ProdottoID) as conta FROM (((CatProdotti"
  SQL = SQL & " LEFT JOIN "& ModTab &" ON CatProdotti.SchedaID = "& ModTab &".SchedaID)"
  SQL = SQL & " LEFT JOIN Categoria ON "& ModTab &".CategoriaID = Categoria.CategoriaID) "
  SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID)"
  SQL = SQL & " LEFT JOIN Sottocategoria ON "& ModTab &".SubcatID = Sottocategoria.SubcatID"
  SQL = SQL & " WHERE ModuloID=2 AND SettoreVisibilita=1 AND SchVisibile='1' AND ProdVisibile=1"
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
  TotProdVisibili = cdbl(rs("conta"))
  rs.close
  
  SQL = "SELECT SchedaID, SchNome"& LangAreaPred &", SchDataIns FROM CatSchede ORDER BY SchedaID DESC LIMIT 1"
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
  MaxID = rs("SchedaID")
  MaxTitolo = rs("SchNome" & LangAreaPred)
  MaxData = rs("SchDataIns")
  rs.close
  
  
  SQL = "SELECT SchedaID, SchNome"& LangAreaPred &", SchDataMod FROM CatSchede ORDER BY SchDataMod DESC LIMIT 1"
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
  MaxIDMod = rs("SchedaID")
  MaxTitoloMod = rs("SchNome" & LangAreaPred)
  MaxDataMod = rs("SchDataMod")
  rs.close
End If		'TotSchede>0
SET rs = Nothing
ConnectionChiudi()


TitoloPagina = EtiAvanzate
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
      <ul class="nav nav-tabs" id="myTab" role="tablist">
        <li class="nav-item" >
          <a class="nav-link active"  data-bs-toggle="tab" data-bs-target="#tabs-1" role="tab" aria-controls="tabs-1" aria-selected="true">Parametri</a>
        </li>
        <li class="nav-item" >
          <a class="nav-link" data-bs-toggle="tab" data-bs-target="#tabs-3" role="tab" aria-controls="tabs-3" aria-selected="false">Funzioni aggiuntive</a>
        </li>
        <li class="nav-item" >
          <a class="nav-link"  data-bs-target="#tabs-2" data-bs-toggle="tab" role="tab" aria-controls="tabs-2" aria-selected="false">Manutenzione</a>
        </li>
      </ul>

      <div class="tab-content">
        <div class="tab-pane active" id="tabs-1">
          <div class="boxmoduli shadow mb-3">
            <div class="color-sez store boxico float-end" >
              <div class="boxicotit"><span>easy</span>Store</div>
              <div class="boxicon"><i class="bi bi-shop-window"></i></div>
            </div>
            <h5>easySTORE</h5>
            <p>Il numero massimo di schede di catalogo che  possibile realizzare è: <span class="evidword">
              <% If StoreMaxProd>=1000 Then %>
              illimitato
              <% Else %>
              <%= StoreMaxProd %> schede
              <% End If %>
              </span></p>
            <p>Nel catalogo sono visibili al pubblico <b><%= TotSchedeVisibili %> Schede</b> (<%= TotSchede %> schede totali)
              <% If SchMultiProd = True Then  %>
              suddivise in <b><%= TotProdVisibili %> righe di Dettaglio Prodotti visibili</b> (<%= TotProd %> righe dettaglio totali )
              <% End If %>
            </p>
            <ul>
              <li>Ultima scheda inserita: <a class="link-dark" href="/easyStore/SchedeVedi.asp?SchedaID=<%= MaxID %>" target="_blank"><strong><%= MaxTitolo %></strong></a> (SchedaID: <%= MaxID %> -
                <% If Not IsNull(MaxData) Then %>
                <%= FormatDateTime(MaxData,2) %>)
                <% End If %>
              </li>
              <li>Ultima scheda modificata: <a class="link-dark" href="/easyStore/SchedeVedi.asp?SchedaID=<%= MaxIDMod %>" target="_blank"><strong><%= MaxTitoloMod %></strong></a> (SchedaID: <%= MaxIDMod %> - <%= FormatDateTime(MaxDataMod,2) %>) </li>
            </ul>
          </div>
          <div class="row mb-3">
            <div class="col-sm-4">
              <h5>Parametri Catalogo</h5>
              <ul class="elenco">
                <li><a class="link-dark" href="/easyAdmin/categorie/SettoreMod.asp"><%= EtiSettori %> e <%= EtiCategorie %></a></li>
                <% If opzVarianti=True Then %>
                <li><a class="link-dark" href="/easyAdmin/varianti/VarMod.asp?ModuloID=<%= ModuloID %>"><%= EtiVarianti %></a> </li>
                <% End If %>
                <% If opzComposizione=True Then %>
                <li><a class="link-dark" href="/easyStore/composiz/ComposizMod.asp"><%= EtiComposiz %></a> </li>
                <% End If %>
                <% If LSchTxt(1)<>"" AND SchTxtType(1)<>"text" AND TipoUtente=100 Then %>
                <li><a class="link-dark" href="/easyStore/custom/SchTxt1Mod.asp"><%= LSchTxt(1) %></a> (da testare) </li>
                <% End If %>
                <% If opzColore>1 Then %>
                <li><a class="link-dark" href="/easyStore/colori/CartelleColori.asp"><%= EtiCartelleColori %></a> </li>
                <% End If %>
                <% If opzModelli = True Then %>
                <li><a class="link-dark" href="/easyStore/modello/ModelloMod.asp"><%= etiElenco %>&nbsp;<%= etiModelli %></a> </li>
                <% End If %>
                <% If opzMisure= True Then %>
                <li><a class="link-dark" href="/easyStore/misure/MisureElenco.asp"><%= etiUnitaMisure %></a><br>
                  (<em>Unità di misura, peso, tabella taglie etc.</em>)</li>
                <% End If %>
                <% If StoreOpzMappa = True Then 'Immobiliari %>
                <li><a class="link-dark" href="/easyStore/map/MappeMod.asp">Elenco Zone</a></li>
                <% End If %>
              </ul>
            </div>
            <div class="col-sm-4">
              <% If opzProdDisponibilita = True Then %>
              <h5>Elenco valori DISPONIBILITA'</h5>
              <ul class="list-unstyled">
                <% For i=0 to UBOUND(arrProDisp,2) %>
                <li><%= arrProDisp(0,i) %> - <%= arrProDisp(1,i) %></li>
                <% Next %>
              </ul>
              <p>I prodotti risultano acquistabili fino al  valore <%= GiacenzaMaxStatusAcquistabile %> compreso.
                <% If TipoUtente=100 Then %>
                <br>
                I valori sono modificabili nel file "/easyStore/setup/CnfStore.asp" (solo ALDER)</a></p>
              <% End If %>
              <% End If 'DISPONIBILITA%>
              <% If opzProdTipoTrasporto=True Then %>
              <h5>Elenco condizioni speciali TRASPORTO</h5>
              <ul class="list-unstyled">
                <% For i=0 to UBOUND(arrSpeseTrasp,2) %>
                <li><%= arrSpeseTrasp(0,i) %> - <%= arrSpeseTrasp(1,i) %></li>
                <% Next %>
              </ul>
              <% End If %>
            </div>
            <div class="col-sm-4">
              <% If cnfStoreCollezioni = True Then %>
              <h5>Elenco COLLEZIONI</h5>
              <ul class="list-unstyled">
                <% For i=0 to UBOUND(arrCollection,2) %>
                <li><%= arrCollection(0,i) %> - <%= arrCollection(1,i) %></li>
                <% Next %>
              </ul>
              <% End If %>
              <% If cnfStoreStagioni = True Then %>
              <h5>Elenco STAGIONI</h5>
              <ul class="list-unstyled">
                <% For i=0 to UBOUND(arrStagione,2) %>
                <li><%= arrStagione(0,i) %> - <%= arrStagione(1,i) %></li>
                <% Next %>
              </ul>
              <% End If %>
            </div>
          </div>
          <!--row//-->
          
          <div class="row mb-3">
            <div class="col-sm-4">
              <h5>Schede</h5>
              <ul class="elenco">
                <li><a class="link-dark" href="/easyStore/SchedeSorting.asp"><%= etiOrdinamento %> manuale&nbsp;<%= etiSchede %></a></li>
                <li><a class="link-dark" href="/easyStore/batch/batch_AggiornaCatschedeDatiProdotti.asp?btnback=1">Aggiorna <strong>Prezzo e Numero articoli</strong></a> (anteprima catalogo e scheda prodotto)</li>
                <li><a class="link-dark" href="/easyStore/batch/ContaMediaStore.asp">Aggiorna conteggio Media (Foto / Video / Allegati)</a></li>
                <li><a class="link-dark" href="/easyStore/batch/CreaTestoAnteprima.asp">Aggiorna <strong>Testo di Anteprima Scheda</strong> (solo testi mancanti)</a></li>
              </ul>
              <% If SchMultiProd = True Then %>
              <h5><%= etiSchedaRighe %></h5>
              <ul class="elenco">
                <li><a class="link-dark" href="/easyStore/batch/MultiProdPrezzoMod.asp">Modifica multipla (selezione per categoria o marca))</a></li>
                <% If ModCommerce=True Then %>
                <li><a class="link-dark" href="/easyAdmin/categorie/CategoriaAttributi.asp">Opzioni <strong>ecommerce</strong> (selezione per categoria)</a></li>
                <% End If %>
              </ul>
              <% End If %>
            </div>
            <div class="col-sm-4">
              <% If ListinoMostra=True Then %>
              <h5><%= etiPrezzoListino %></h5>
              <ul class="elenco">
                <li><a class="link-dark" href="/easyStore/ListinoStampa.asp" target="_blank"><%= LStampa %>&nbsp;Listino</a></li>
                <li><a class="link-dark" href="/easyStore/ListinoAggiorna.asp"><%= etiAggiorna %>&nbsp;<%= etiPrezzoListino %></a></li>
                <li><a class="link-dark" href="/easyStore/batch/ListinoExport.asp">Esporta listino </a></li>
              </ul>
              <% End If %>
            </div>
          </div>
          <!--row//-->
          
          <div class="clear"></div>
        </div>
        <!-- id="tabs-1" -->
        <div class="tab-pane" id="tabs-2">
          <h5>Operazione multiple (BATCH) su Settori/Categorie </h5>
          <ul>
            <li><a class="link-dark" href="/easyAdmin/categorie/CategoriaSpostaTutti.asp">Sposta di <b>Settore/Categoria</b></a> (filtro per Categoria)</li>
            <li>Correggi nomi di Settore/Categoria: <a class="link-dark" href="/easyAdmin/categorie/batch_CorreggiNome.asp"><strong>imposta Minuscolo/Maiuscolo corretto</strong></a> (iniziale maiuscola, corpo della parola minuscolo)</li>
            <% If TipoUtente=100 Then %>
            <li><a class="link-dark" href="/easyStore/batch/InitCategorieMultiple.asp"><strong>Attivaz. Categorie multiple</strong>: inizializza  Tabella (Attenzione: è necessario farlo quando si passa alle categorie multiple)</a></li>
            <% End If %>
            <br>
            <li><a class="link-dark" href="/easyStore/batch/CreaIcoCategorie.asp">Ricrea <strong>Icone Categorie</strong></a></li>
            <% If opzVarianti = True Then %>
            <li><a class="link-dark" href="/easyAdmin/varianti/batch/BatchCreaIcoVarianti.asp">Ricrea <strong>Icone&nbsp;<%= UCASE(EtiVarianti) %></strong></a></li>
            <% End If %>
          </ul>
          <h5>Operazioni multiple su schede e prodotti </h5>
          <ul>
            <li><a class="link-dark" href="/easyStore/batch/batch_CreaRigheProdotto.asp">Crea <strong><%= etiSchedaRighe %></strong> mancanti</a></li>
            <li><a class="link-dark" href="/easyStore/batch/CreaIcoSchede.asp">Ricrea <strong>Icone Scheda</strong> </a></li>
            <li><a class="link-dark" href="/easyStore/batch/UPDCatschedeVisibilita.asp?v=1">Rendi tutte le schede <strong>VISIBILI</strong></a></li>
            <li><a class="link-dark" href="/easyStore/batch/UPDCatschedeVisibilita.asp?v=0">Rendi tutte le schede <strong>INVISIBILI</strong> </a></li>
          </ul>
          <h5><%= etiSlider %></h5>
          <ul>
            <% If TipoUtente=100 Then %>
            <li><a class="link-dark" href="/easyImport/Dir2DB_Foto.asp"><strong>Importa immagini</strong> dalla cartella FTP</a></li>
            <% End If %>
            <li><a class="link-dark" href="/easyStore/batch/BatchDimensioniFotoExtra.asp?zoom=0">Ricalcola <strong>Dimensioni foto standard</strong></a> (correggi info DB) </li>
            <li><a class="link-dark" href="/easyStore/batch/BatchDimensioniFotoExtra.asp">Ricalcola <strong>Dimensioni foto zoom</strong></a> (correggi info DB) </li>
            <li><a class="link-dark" href="/easyStore/foto/MultiFotoRedim.asp?CategoriaID=0&SchedaID=0"><strong><%= etiSlider %> Scheda</strong> - Ridimensiona foto e aggiorna dati</a></li>
            <% For i=1 to StoreSlideGruppiMax %>
            <li><a class="link-dark" href="/easyAdmin/media/MultiIcoRedim.asp?ModuloID=2&FotoGruppo=<%= i %>"><strong><%= etiSlider %> Scheda [<%= Eval("opzStoreSliderEti"&i) %>]</strong> - Ricrea icone</a></li>
            <% Next %>
          </ul>
          <% If TipoUtente=100 Then %>
          <h5>Importazione dati - correzione dati</h5>
          <ul>
            <li><a class="link-dark" href="/easyStore/batch/batch_CatProdottiMancanti.asp">Integra righe dettaglio/varianti mancanti</a></li>
            <li><a class="link-dark" href="/easyStore/batch/BatchAggCategoriaxImport.asp">Popola/Aggiorna <strong>Tabella CatSchedexCategoria</strong></a> (passaggio da categoria multipla a singola e viceversa)</li>
            <li><a class="link-dark" href="/easyStore/batch/BatchDimensioniFotoCatSchede.asp"><strong>Ridimensiona Foto Scheda</strong></a> se troppo grandi (operazione su contenuto cartella)</li>
            <li><a class="link-dark" href="/easyStore/batch/BatchFotoScheda.asp"><strong><%= etislider %></strong> - ricrea immagine standard a partire dall'originale/zoom</a> </li>
            <li><a class="link-dark" href="/easyStore/batch/BatchFotoScheda.asp?p=catschede"><strong>Icona Scheda</strong> - ricrea icona scheda da FotoExtra)</a> </li>
            <li><a class="link-dark" href="/easyStore/batch/PopolaFotoExtra.asp"><strong>Foto Scheda</strong></a> (Copia foto scheda da CatSchede a FotoExtra, immagine + calcolo dimensioni) - vecchi sistemi</li>
            <li><a class="link-dark" href="/easyStore/batch/SpostaMiniature.asp"><strong>Sposta miniature</strong> nella cartella /min</a> - vecchi sistemi </li>
            <li><a class="link-dark" href="/easyStore/batch/batch_StorePulizia.asp">Pulizia dati spuri (Immagini, Categorie, Prodotti)</a></li>
          </ul>
          <% End If %>
          <div class="clear"></div>
        </div>
        <!-- id="tabs-2" -->
        
        <div id="tabs-3" class="tab-pane">
          <h5>Funzioni opzionali</h5>
          <div class="row mb-3">
            <div class="col-sm-4">
              <ul class="elenco">
                <li><a class="link-dark" href="/easyAdmin/helper/TestiElenco.asp?ModuloID=2">Gestione messaggi automatici</a></li>
                <% If opzStoreCommenti= True Then %>
                <li><a class="link-dark" href="/easyUsers/commenti/CommentiElencoRedaz.asp?ModuloID=<%=ModuloID %>"><strong>Elenco Commenti</strong></a></li>
                <% Else %>
                <li>Elenco Commenti (non attivati)</li>
                <% End If %>
                <% If TipoUtente=999 Then %>
                <% If cnfStoreSlideMax>0= True Then %>
                <li><a class="link-dark" href="#"><strong>Presentazione animata schede</strong></a></li>
                <% Else %>
                <li>Presentazione animata schede (non attivata)</li>
                <% End If %>
                <% If cnfStoreFeedRss= True Then %>
                <li><a class="link-dark" href="/easyStore/FeedRss.asp" target="_blank">Generazione automatica<strong> Feed RSS</strong></a></li>
                <% Else %>
                <li>Generazione automatica <strong>Feed RSS</strong> (non attivata)</li>
                <% End If %>
                <% End If 'TipoUtente = 999 %>
              </ul>
              <% If cnfStoreFeedRss = True Then %>
              <div class="alert alert-info">
                <p>L'indirizzo del Feed RSS del Catalogo da segnalare negli appositi canali di diffusione (<%= EtiEsempio %>: RSS Graffiti di Facebook) è il seguente:</p>
                <div align="center"><a class="link-dark" href="/easyStore/FeedRss.asp" target="_blank"><i class="bi bi-rss"></i> <strong><%= CreaLinkCompleto("/easyStore/FeedRss.asp")%></strong></a></div>
              </div>
              <% End If %>
            </div>
            <div class="col-sm-4">
             
              <% If TipoUtente =100 Then %>
               <h5>Connectors - da verificare funzionamnto (solo Alder)</h5>
              <ul class="list-unstyled">
                  <li class="border-bottom" ><a class="link-dark" href="/easyCommerce/connectors/ExportTrovaPrezzi.asp"><i class="bi bi-arrow-clockwise-alt text-danger"></i> TROVAPREZZI</a><% If request("upd_tp")="1" Then %>&nbsp;&nbsp;&nbsp; <span class="fas fa-2x fa-check text-success"></span><% End If %> <span class="float-end"><a class="link-dark" class="btn btn-info text-white" href="/easyUp/connectors/<%= Cdominio %>_TP.csv">Download</a></span></li>
                  <li class="border-bottom" ><a class="link-dark" href="/easyCommerce/connectors/ExportAmazon.asp"><i class="bi bi-arrow-clockwise-alt text-danger"></i> Amazon</a></li>
                  <li class="border-bottom" ><a class="link-dark" href="/easyCommerce/connectors/ExportDoofinder.asp"><i class="bi bi-arrow-clockwise-alt text-danger"></i> Doofinder</a></li>
                  <li class="border-bottom" ><a class="link-dark" href="/easyCommerce/connectors/ExportGoogleMerchant.asp"><i class="bi bi-arrow-clockwise-alt text-danger"></i>  Google Merchant</a> <% If request("upd_gm")="1" Then %>&nbsp;&nbsp;&nbsp; <span class="fas fa-2x fa-check text-success"></span><% End If %>  <span class="float-end"><a class="link-dark"  class="btn btn-info" href="/easyUp/connectors/<%= Cdominio%>_gm.tsv">Download</a></span></li>

                  <li class="border-bottom" ><a class="link-dark" href="/easyCommerce/connectors/ExportKirivo.asp"><i class="bi bi-arrow-clockwise-alt text-danger"></i> Kirivo</a></li>
                </ul>
              <hr>
              <% End If %>
               <h5>Esportazione dati</h5>
              <ul class="list-unstyled">
                <%'*** SCHEDE 
                  expSQL = "SELECT SettoreNome"& LangAreaPred &" AS Settore, CatNome"& LangAreaPred &" AS Categoria, VarNome"& LangAreaPred &" as Marca, CatSchede.SchedaID AS SchedaID, SchCod,SchNome"& LangAreaPred &",SchDescr"& LangAreaPred &",SchNote"& LangAreaPred &", SchVisibile, CONCAT('https://www."& CDSN &"/easyUp/store/', SchFoto) AS Foto, CONCAT('https://www."& CDSN &"/easyStore/SchedaVedi.asp?SchedaID=', CatSchede.SchedaID) AS URL_Scheda " & eSJoinSQL & " ORDER BY SettoreList, CatList, SchNome" & LangAreaPred
                  %>
                <li class="border-bottom" >
                  <% EsportaDati expSQL, "csv", "schede", "Elenco Schede" %>
                </li>
                <% 
               '***PRODOTTI
			          expSQL = "SELECT concat_ws(' ', SettoreNome"& LangAreaPred &", CatNome"& LangAreaPred &"), VarNome_it as Marca, CatSchede.SchedaID AS SchedaID, ProdottoID, SchNome"& LangAreaPred &", ProdCod, ProdCodEAN, ProdNome"& LangAreaPred &", ProdPrezzo, ProdSconto, ProdGiacenza, SchFoto" &  eSJoinSQL & " ORDER BY SettoreList, CatList, CatSchede.SchedaID" 
                %>
                <li class="border-bottom" >
                  <% EsportaDati expSQL, "csv", "prodotti", "Elenco Prodotti" %>
                </li>

                <% 
                'GIACENZA
                expSQL = "SELECT Settore.SettoreNome_it, Categoria.CatNome_it, CatSchede.SchedaID, CatSchede.SchNome_it, CatProdotti.ProdottoID, CatProdotti.ProdCod, CatProdotti.ProdNome_it, CatProdotti.ProdGiacenza FROM Settore RIGHT JOIN (((( Varianti RIGHT JOIN (CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID) ON Varianti.VariantiID = CatSchede.VariantiID) LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID) LEFT JOIN SottoCategoria ON CatSchedexCategoria.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON CatSchedexCategoria.CategoriaID = Categoria.CategoriaID) ON Categoria.SettoreID = Settore.SettoreID ORDER BY Settore.SettoreList, Categoria.CatList, CatSchede.SchList "
                %>
                <li class="border-bottom">
                <% EsportaDati expSQL, "csv", "GiacenzeProdotti", "Prodotti tutte le giacenze" %>
                </li>

                <% 
                'Giacenza 0
                expSQL = "SELECT Settore.SettoreNome_it, Categoria.CatNome_it, CatSchede.SchedaID, CatSchede.SchNome_it, CatProdotti.ProdottoID, CatProdotti.ProdCod, CatProdotti.ProdNome_it, CatProdotti.ProdGiacenza FROM Settore RIGHT JOIN (((( Varianti RIGHT JOIN (CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID) ON Varianti.VariantiID = CatSchede.VariantiID) LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID) LEFT JOIN SottoCategoria ON CatSchedexCategoria.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON CatSchedexCategoria.CategoriaID = Categoria.CategoriaID) ON Categoria.SettoreID = Settore.SettoreID  WHERE ProdGiacenza<1 ORDER BY Settore.SettoreList, Categoria.CatList, CatSchede.SchList "
                %>
                <li class="border-bottom" style="line-height:2.3rem">
                <% EsportaDati expSQL, "csv", "GiacenzeProdottiZero", "Prodotti - giacenza  0" %>
                </li>

                <% '*** Visite
                expSQL = "SELECT VarNome_it, Settore.SettoreNome_it, Categoria.CatNome_it, sum(`Hit`) as VisitePC, sum(`HitMobile`) AS VisiteMobile FROM Settore RIGHT JOIN (((( Varianti RIGHT JOIN CatSchede ON Varianti.VariantiID = CatSchede.VariantiID) LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID) LEFT JOIN SottoCategoria ON CatSchedexCategoria.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON CatSchedexCategoria.CategoriaID = Categoria.CategoriaID) ON Categoria.SettoreID = Settore.SettoreID GROUP BY CAtSchede.VAriantiID, CAtegoria.SettoreID, CatSchede.CAtegoriaID ORDER BY sum(`Hit`) DESC " 
			
				        %>
                <li class="border-bottom" >
                  <% EsportaDati expSQL, "csv", "visite", "Visite per Marca e Categoria" %>
                </li>
              </ul>
            </div>
            <div class="col-sm-4">
              <h5>Esportazionitesti (per traduzioni)</h5>
              <ul class="elenco">
                <li><a class="link-dark" href="/easyStore/batch/EsportaTesti.asp"><strong>Esporta testi</strong></a> (Titolo, Anteprima, Descrizione)  - HTML</li>
                <li><a class="link-dark" href="/easyStore/batch/ExportToXML_schede.asp"><%= etiSchede %> - XML</a></li>
                <li><a class="link-dark" href="/easyStore/batch/ExportToXML_prodotti.asp"><%= etiProdotti %> - XML</a></li
                >
                <% 
                expSQL = "SELECT `SchedaID`, `CategoriaID`, `SubcatID`, `SchNome_it`, `SchDescr_it`, `SchColore_it`, `SchNote_it`, `SchVisibile` FROM `catschede`"
                %>
                <li class="border-bottom">
                <% EsportaDati expSQL, "xls", "ElencoSchede", etiSchede  & " - XLS" %>
                </li>
                <% 
                expSQL = "SELECT `ProdottoID`, `SchedaID`, `ProdCod`, `ProdCodEAN`, `ProdNome_it` FROM `catprodotti`"
                %>
                 <li class="border-bottom">
                <% EsportaDati expSQL, "xls", "ElencoSchede", etiProdotti & " - XLS" %>
                </li>
              </ul>
            </div>
          </div>
          <!--//row--> 
          
        </div>
        
        <!-- id="tabs-3" --> 
        
      </div>
      <!-- tabs --> 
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
<!-- #EndTemplate -->
</html>
