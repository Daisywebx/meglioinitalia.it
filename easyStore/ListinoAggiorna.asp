<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2

bcLiv2= etiElenco & " " & etiSchede
TitoloPagina = "Listino " & Cdsn
 
Dim SchedaID, ProdottoID
Dim ProdPrezzo, ProdSconto,ProdNonScontabile, ProdIVA
Dim ProdListino1, ProdListino2, ProdListino3
DIm ProdSconto1, ProdSconto2, ProdSconto3
Dim ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione
Dim SQL, rs, SelectSQL
Dim pg, rowCount, i
Dim conta
Dim bg
Dim cong
Dim categoriaBMK
Dim strLink, strLinkPag
Dim visibilita, StrVisibilita   ' funzione di ricerca
Dim giacenza

SettoreNome = ""
CategoriaNome = ""

ProdottoID = FixNumInt(Request("ProdottoID"),0)
SchedaID = FixNumInt(Request("SchedaID"),0)
VariantiID = FixNumInt(Request("VariantiID"),0)
CategoriaCOD = Trim(Request("CategoriaCOD"))
pg = FixNumInt(Request( "pg" ),1)
ProdGiacenza = Request("prodGiacenza")
ProdGiacenzaVerifica = FixNumInt(Request("ProdGiacenzaVerifica"),0)
ProdFuoriProduzione = FixNumInt(Request("ProdFuoriProduzione"),0)
ProdPrezzo = Request("ProdPrezzo")
ProdSconto = Request("ProdSconto")
ProdIVA = Request("ProdIVA")
ProdListino1 = Request("ProdListino1")
ProdListino2 = Request("ProdListino2")
ProdListino3 = Request("ProdListino3")
ProdSconto1 = FixNumInt(Request("ProdSconto1"),0)
ProdSconto2 = FixNumInt(Request("ProdSconto2"),0)
ProdSconto3 = FixNumInt(Request("ProdSconto3"),0)
visibilita = lcase(Request("visibilita"))
giacenza = Request("giacenza")

'***.Verifica i dati
If ProdSconto="" OR IsNull(ProdSconto) Then ProdSconto = 0
If ProdGiacenza="" OR IsNull(ProdGiacenza) OR IsNumeric(ProdGiacenza)=False Then
	ProdGiacenza = 0
	ProdGiacenzaVerifica = 0
Else
	prodGiacenza = Replace(prodGiacenza,",",".")
End If
If ProdPrezzo<>"" AND Not IsNull(ProdPrezzo) AND IsNumeric(ProdPrezzo) Then 
	ProdPrezzo = replace(ProdPrezzo,",",".")
Else
	ProdPrezzo = 0
End If
If ProdSconto<>"" AND Not IsNull(ProdSconto) AND IsNumeric(ProdSconto) Then 
	ProdSconto = replace(ProdSconto,",",".")
Else
	ProdSconto = 0
End If
If ProdIVA="" OR IsNull(ProdIVA) OR IsNumeric(ProdIVA)=False Then 
	ProdIVA = ZonaVAT		'in cnfStore
End If
If ProdListino1<>"" AND Not IsNull(ProdListino1) AND IsNumeric(ProdListino1) Then 
	ProdListino1 = replace(ProdListino1,",",".")
Else
	ProdListino1 = 0
End If
If ProdListino2<>"" AND Not IsNull(ProdListino2) AND IsNumeric(ProdListino2) Then 
	ProdListino2 = replace(ProdListino2,",",".")
Else
	ProdListino2 = 0
End If
If ProdListino3<>"" AND Not IsNull(ProdListino3) AND IsNumeric(ProdListino3) Then 
	ProdListino3 = replace(ProdListino3,",",".")
Else
	ProdListino3 = 0
End If

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'**** Aggiorna ProdPrezzo
If ProdottoID>0 Then
	SQL = "UPDATE CatProdotti SET"
	If opzProdGiacenza=True Then 
		SQL = SQL & cong & " prodGiacenza=" &  prodGiacenza & ", ProdGiacenzaVerifica='"& ProdGiacenzaVerifica &"', ProdFuoriProduzione='"& ProdFuoriProduzione &"'"
	Else
		SQL = SQL & cong & " prodGiacenza=0, ProdGiacenzaVerifica='0', ProdFuoriProduzione='0'"
	End If
	SQL = SQL & cong & ", ProdPrezzo=" &  ProdPrezzo
	SQL = SQL & cong & ", ProdSconto=" &  ProdSconto
	SQL = SQL & cong & ", ProdIVA=" &  ProdIVA
	SQL = SQL & cong & ", ProdListino1=" &  ProdListino1
	SQL = SQL & cong & ", ProdListino2=" &  ProdListino2
	SQL = SQL & cong & ", ProdListino3=" &  ProdListino3
	SQL = SQL & cong & ", ProdSconto1=" &  ProdSconto1
	SQL = SQL & cong & ", ProdSconto2=" &  ProdSconto2
	SQL = SQL & cong & ", ProdSconto3=" &  ProdSconto3
	SQL = SQL & " WHERE ProdottoID=" & ProdottoID
	Connection.Execute SQL
	
	If SchedaID>0 Then CalcolaValoriScheda SchedaID
End If

'*** Filtro
SelectSQL = ""
strLink = "&VediAdmin=1"
cong = " WHERE "
If CategoriaCOD<>"" AND CategoriaCOD<>"0" Then
	If len(CategoriaCOD)=9 Then
		SelectSQL = SelectSQL & cong & " SottoCategoria.SubcatCOD='" & CategoriaCOD &"'"
	Else
		SelectSQL = SelectSQL & cong & " Categoria.CategoriaCOD='" & CategoriaCOD &"'"
	End If
	cong = " AND "
	strLink = strLink & " &CategoriaCOD=" & CategoriaCOD
End If
If VariantiID>0 Then
	SelectSQL = SelectSQL & cong & " CatSchede.VariantiID=" & VariantiID 
	cong = " AND "
	strLink = strLink & " &VariantiID=" & VariantiID
End If
If giacenza<>"" Then
	If giacenza="-1" Then
		SelectSQL = SelectSQL & cong & " (Catprodotti.ProdGiacenza<0)"
	ElseIf giacenza="0" Then
		SelectSQL = SelectSQL & cong & " (Catprodotti.ProdGiacenza=0)"
	Else
		SelectSQL = SelectSQL & cong & " (Catprodotti.ProdGiacenza  BETWEEN 1 AND " & FixNumInt(giacenza,0) &")"
	End If
	cong = " AND "
	strLink = strLink & " &giacenza=" & giacenza
End If
If visibilita<>"" Then
	Select Case visibilita
		Case "riservato"
			StrVisibilita = "solo utenti abilitati"
			SelectSQL = SelectSQL & cong & " Sch"& visibilita &"=" & strTrue
		Case "home", "evid1"
			visibilita = "evid1"	'serve per il Back da SchedeVisibilita.asp - verificare???????????????
			StrVisibilita = etiStoreEvid1
			SelectSQL = SelectSQL & cong & " SchEvid1=" & strTrue
		Case "evid2"
			StrVisibilita = etiStoreEvid2
			SelectSQL = SelectSQL & cong & " SchEvid2=" & strTrue
		Case "evid3"
			StrVisibilita = etiStoreEvid3
			SelectSQL = SelectSQL & cong & " SchEvid3=" & strTrue
		Case "nonvisibile"
			StrVisibilita = "non visibili"
			SelectSQL = SelectSQL & cong & " SchVisibile=" & strFalse & " OR SettoreVisibilita=0 OR SettoreVisibilita=3 OR CatVisibilita=0"
			If CnfStoreCategorieLivMax=3 AND len(CategoriaCOD)=9 Then 
				SelectSQL = SelectSQL & " AND (SubCatVisibilita=0 OR IsNull(SubCatVisibilita))"
			End If
		Case "visibile"
			StrVisibilita = "visibili"
			SelectSQL = SelectSQL & cong & " SchVisibile=" & strTrue & " AND SettoreVisibilita=1 AND CatVisibilita=1"
			If CnfStoreCategorieLivMax=3 AND len(CategoriaCOD)=9 Then 
				SelectSQL = SelectSQL & " AND (SubCatVisibilita=1 OR IsNull(SubCatVisibilita))"
			End If
		Case "SlideFlash"
			StrVisibilita = "Slide Flash"
			SelectSQL = SelectSQL & cong & " SchSlide="& strTrue 	
		Case "feedrss", "FeedRSS"
			StrVisibilita = "FeedRss"
			SelectSQL = SelectSQL & cong & " SchFeedRss="& strTrue 	
		Case "attachyes"
			StrVisibilita = "Con allegati"
			'HavingSQL = " HAVING Count(TblDocumentiRelaz.DocumentoID)>0"
			SelectSQL = SelectSQL & cong & " SchAllegatiTot>0" 	
		Case "attachno"
			StrVisibilita = "Senza allegati"
			'HavingSQL = " HAVING Count(TblDocumentiRelaz.DocumentoID)=0"
			SelectSQL = SelectSQL & cong & " SchAllegatiTot=0" 
		Case "daclassificare"
			SelectSQL = SelectSQL & cong & " CatSchede.CategoriaID=0" 
		Case "priceyes"
			StrVisibilita = "Con prezzo attribuito"
			SelectSQL = SelectSQL & cong & " ProdPrezzo>0" 	
		Case "priceno"
			StrVisibilita = "Senza prezzo attribuito"
			SelectSQL = SelectSQL & cong & " ProdPrezzo=0" 
		Case "sconto"
			StrVisibilita = "Prezzo scontato (Promo)"
			SelectSQL = SelectSQL & cong & " ProdSconto>0"
		Case "offertetemp"	
		  StrVisibilita = "Offerte temporizzate"
		  SelectSQL = SelectSQL & cong & " SchDataInizio>'0000-00-00 00:00:00'"
		Case "noinglese"
			StrVisibilita = "Inglese da completare"
			SelectSQL = SelectSQL & cong & " (SchDescr"& LangaArea &"='' OR IsNull(SchDescr"& LangaArea &"))" 	
	End Select 
	cong = " AND "
	TitoloPagina = TitoloPagina & ": "& StrVisibilita
	strLink = strLink & "&visibilita=" & visibilita
End If

'******* Conteggio Righe dettaglio
SQL = "SELECT COUNT(DISTINCT(CatProdotti.ProdottoID)) as conta" & eSJoinSQL & SelectSQL
'Response.Write(SQl)
'Response.End
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
conta  = clng(rs("conta"))
rs.close

%>
<!doctype html>
<html lang="<%= strLang %>"><!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= TitoloPagina %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- InstanceBeginEditable name="head" -->
<% If ProdottoID>0 Then %>
<script>
    window.onload=function() {
      var anchorHash = '<%= ProdottoID %>';
      document.getElementsByName(anchorHash)[0].scrollIntoView();
    }
    </script>
<% End If %>
<!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <div class="panel panel-success noprint">
        <div class="panel-body">
          <form name="FrmCerca" id="FrmCerca" action="<%= ThisPage %>" >
            <% strSelect_onChange = " onChange=""document.FrmCerca.submit()""" %>
            <div class="h_title2"><%= LCerca %></div>
            <table class="table">
              <tr>
                <td><div class="piccolo"><%= EtiCategorie %></div>
                  <% SelectCategoria "CategoriaCOD", ModuloID, False, ""  %>
                 </td>
                <% If opzVarianti=True Then %>
                <td><div class="piccolo"><%= EtiVariante %></div>
                  
                  <% CreaSelezioneVarianti ModuloID, 0, "VariantiID", VariantiID, "select" %></td>
                <% End If %>
                <td><div class="piccolo">Status</div>
                  <select name="visibilita"  <%= strSelect_onChange %>>
                    <option value="" <%= selected("", visibilita)%>><%= lscegli %></option>
                    <% If Evid1Max>0 Then %>
                    <option value="evid1" <%= selected("evid1", visibilita)%>><%=etiStoreEvid1%></option>
                    <% End If %>
                    <% If Evid2Max>0 Then %>
                    <option value="evid2" <%= selected("evid2", visibilita)%>><%= etiStoreEvid2 %></option>
                    <% End If %>
                    <% If Evid3Max>0 Then %>
                    <option value="evid3" <%= selected("evid3", visibilita)%>><%= etiStoreEvid3 %></option>
                    <% End If %>
                    <% If cnfStoreSlideMax>0 Then %>
                    <option value="SlideFlash" <%= selected("SlideFlash", visibilita)%>><%= etiStoreSlide %></option>
                    <% End If %>
                    <option value="visibile" <%= selected("visibile", visibilita)%>>Visibili online</option>
                    <option value="nonvisibile" <%= selected("nonvisibile", visibilita)%>>Non visibili online</option>
                    <% If CnfStoreTipo=0  Then 'catalogo prodotto %>
                    <option value="priceYes" <%= selected("priceYes", visibilita)%>>Con prezzi</option>
                    <option value="priceNo" <%= selected("priceNo", visibilita)%>>Senza prezzi</option>
                    <option value="sconto" <%= selected("sconto", visibilita)%>>Prezzo scontato</option>
                    <option value="offertetemp" <%= selected("offertetemp", visibilita)%>>Offerte temporizzate</option>
                    <% End If 'CnfStoreTipo %>
                    <option value="attachYes" <%= selected("attachYes", visibilita)%>>Con allegati</option>
                    <option value="attachNo" <%= selected("attachNo", visibilita)%>>Senza allegati</option>
                    <% If cnfStoreFeedRss=True Then %>
                    <option value="FeedRSS" <%= selected("FeedRSS", visibilita)%>>FeedRSS</option>
                    <% End If %>
                    <% If eSUtenteSchedeRis > 0 Then %>
                    <option value="riservato" <%= selected("riservato", visibilita)%>>Schede Riservate</option>
                    <% End If %>
                    <option value="daclassificare" <%= selected("daclassificare", visibilita)%>>Da classificare</option>
                    <% If ModMultiLingua = True Then %>
                    <!--<option value="noinglese" <%= selected("noinglese", visibilita)%>>Inglese da compilare</option>-->
                    <% End If %>
                  </select></td>
                  <td>
                  
                  <div class="piccolo">Giacenza</div>
                  <select name="giacenza"  <%= strSelect_onChange %>>
                    <option value=""><%= lscegli %></option>
                
                    <option value="0" <%= selected("0", giacenza)%>>0</option>
                    <option value="5">tra 1 e 5 </option>
                    <option value="-1">da verificare </option>
                  </select>
                  
                  
                  </td>
                  
                <td><br>
                   <td class="text-right" nowrap="nowrap" ><br>
                <input name="bolCerca" type="hidden" value="1" />
                <button type="button" class="btn btn-sm btn-light" onClick="clearForm(this.form);return false;"><span class="fas fa-retweet"></span>&nbsp;&nbsp;Reset</button>
                &nbsp;&nbsp;&nbsp;&nbsp;
                <button class="btn btn-sm btn-success" type="submit"><span class="bi bi-search"></span>&nbsp;&nbsp;<%= btnCerca %></button></td></td>
              </tr>
            </table>
          </form>
        </div>
      </div>
      <%
''''Mostra listino
SQL = "SELECT CatSchede.CategoriaID, Settore.SettoreNome"& LangAreaPred &", Categoria.CatNome"& LangAreaPred &", CatSchede.SchedaID, CatSchede.SchCod, CatSchede.SchNome"& LangAreaPred &", CatSchede.SchDescr"& LangAreaPred &", CatSchede.SchPrezzo, CatSchede.SchSconto, CatProdotti.ProdottoID, CatProdotti.ProdCod, CatProdotti.ProdNome"& LangAreaPred &", CatProdotti.ProdPrezzo, CatProdotti.ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione, CatProdotti.ProdSconto, ProdIVA, CatProdotti.ProdListino1, CatProdotti.ProdListino2, CatProdotti.ProdListino3, CatProdotti.ProdSconto1, CatProdotti.ProdSconto2, CatProdotti.ProdSconto3, CatProdotti.ProdMisure"
SQL = SQL & eSJoinSQL & SelectSQL
SQL = SQL & " ORDER BY Settore.SettoreList, Categoria.CatList, CatSchede.SchList"
SQL = SQL & " LIMIT " & (StorePaging*(pg -1))& ", " & StorePaging
'Response.write sql
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 

If rs.EOF Then 
	Response.Write "<p class=""evidenza"">Non ci sono prodotti presenti per il settore richiesta o &egrave; stato cancellato l'ultimo prodotto contenuto in una categoria: occorre effettuare una nuova selezione</p>" 
Else
	If conta>1 Then 
		Response.Write "<p>Sono presenti " & conta & " righe dettaglio/prezzi</p>"
	Else
		Response.Write "<p>&Egrave; presente una sola riga dettaglio/prezzo</p>"
	End If
	If BaseDatiSito = "MSAccess" Then 
	  rs.PageSize = StorePaging      ' n&deg; items per ogni pagina
	  rs.AbsolutePage = pg    ' definisce la pagina corrente di visualizzazione dei record
	End If
	 
	strLinkPag = ThisPage & "?pg="& i & strLink
	CreaPaginazione pg, conta, StorePaging, 10, strLink 
	 %>
      <table align="center" cellpadding="4" cellspacing="1" class="table table-bordered table-sm" >
        <% '''Visualizza elenco
categoriaBMK = ""
WHILE NOT rs.EOF 
	rowCount = rowCount + 1
	If (rowCount MOD 2)<> 0 Then ' colore righe alternate
		bg = "bg1"
	Else
		bg = "bg2"
	End If
	
	If ProdottoID = (rs("ProdottoID")) Then
		bg = "bg-success text-dark bg-opacity-10"
	End If
	If SchMultiProd = False Then
		ProdPrezzo = rs("SchPrezzo")
		ProdSconto = rs("SchSconto")
	Else
		ProdPrezzo = rs("ProdPrezzo")
		ProdSconto = rs("ProdSconto")
	End If
  ProdSconto1 = rs("ProdSconto1")
  ProdSconto2 = rs("ProdSconto2")
  ProdSconto3 = rs("ProdSconto3")
'	RigaEti = rs("SchNome" & LangAreaPred)
'	If rs("ProdNome" & LangAreaPred)<>RigaEti Then
'		RigaEti = RigaEti & " - " & rs("ProdNome" & LangAreaPred)
'	End If
	RigaEti = rs("ProdNome" & LangAreaPred)
	'*** Inizio Settore/Categoria
	If categoriaBMK <> rs("CategoriaID") Then 
		categoriaBMK = rs("CategoriaID")
		SettoreNome = rs("SettoreNome" & LangAreaPred)
		CategoriaNome = rs("CatNome" & LangAreaPred) %>
        <tr>
          <th colspan="11"><h3><%= UCASE(SettoreNome) %> - <%= CategoriaNome %></h3></th>
        </tr>
        <tr>
          <th  align="left">SchedaID</th>
          <th width="25%"  align="left">Scheda</th>
          <th  align="left">ProdCod</th>
          <th width="25%" >&nbsp;Nome</th>
          <% If opzMisure=True Then %>
          <th width="25%" >Misure</th>
          <% End If %>
          <% If opzProdGiacenza=True Then %>
          <th width="40" class="text-center" >Giacenza</th>
          <th width="40" class="text-center" >Considera<br>
            giacenza</th>
          <th width="40" class="text-center" >Fine<br>
            Serie</th>
          <% End If %>
          <th width="40" class="text-center" >IVA</th>
          <th width="60" align="right" ><%= ListinoBaseEti %>&nbsp;</th>
          <% If ProdListino1Utente<999 Then %>
          <th ><%= Listino1Eti %>&nbsp;</th>
          <% End If %>
          <% If ProdListino2Utente<999  Then %>
          <th><%= Listino2Eti %>&nbsp;</th>
          <% End If %>
          <% If ProdListino3Utente<999  Then %>
          <th><%= Listino3Eti %>&nbsp;</th>
          <% End If %>
          <th >&nbsp;</th>
        </tr>
        <% End If  'Inizio Settore/Categoria %>
        <form action="<%=ThisPage%>" method="post" name="AggiornaPrezzo<%= rs("ProdottoID") %>" id="AggiornaPrezzo<%= rs("ProdottoID") %>">
          <tr class="<%= bg %>">
            <td rowspan="2"  class="text-right"><a href="/easyStore/SchedeMod.asp?SchedaID=<%= rs("SchedaID")  %>" target="_blank"><%= rs("SchedaID") %></a></td>
            <td rowspan="2"  align="left"><%= rs("SchCod") %>&nbsp;<%= rs("SchNome" & LangAreaPred)  %></td>
            <td rowspan="2"  align="left"><a name="<%= rs("ProdottoID")  %>"></a><b><%= rs("ProdCod")  %></b></td>
            <td rowspan="2" ><%= RigaEti %></td>
            <% If opzMisure=True Then %>
            <td rowspan="2" ><%= rs("ProdMisure")  %></td>
            <% End If %>
            <% If opzProdGiacenza=True Then %>
            <td rowspan="2" align="right"  nowrap="nowrap"><input name="ProdGiacenza" type="text" value="<%= rs("ProdGiacenza") %>" size="6" /></td>
            <td rowspan="2" class="text-center"><input name="ProdGiacenzaVerifica" type="checkbox" value="1" <%= checked(rs("ProdGiacenzaVerifica"),1) %> /></td>
            <td rowspan="2" class="text-center"><input name="ProdFuoriProduzione" type="checkbox"  value="1" <%= checked(rs("ProdFuoriProduzione"),1) %> /></td>
            <% End If 'opzProdGiacenza%>
            <td rowspan="2" align="right"  nowrap="nowrap"><input name="ProdIVA" type="text" value="<%= rs("ProdIVA") %>" size="4" /></td>
            <td align="right"  nowrap="nowrap"><input name="ProdPrezzo" type="text" value="<%= ProdPrezzo %>" size="10" />
              <strong>&#8364;</strong>&nbsp;</td>
            <% If ProdListino1Utente<999 Then %>
            <td nowrap="nowrap"><input name="ProdListino1" type="text" value="<%= rs("ProdListino1") %>" size="10" />
              &nbsp;<strong>&#8364;</strong></td>
            <% End If %>
            <% If ProdListino2Utente<999  Then %>
            <td nowrap="nowrap"><input name="ProdListino2" type="text" value="<%= rs("ProdListino2") %>" size="10" />
              &nbsp;<strong>&#8364;</strong></td>
            <% End If %>
            <% If ProdListino3Utente<999  Then %>
            <td nowrap="nowrap"><input name="ProdListino3" type="text" value="<%= rs("ProdListino3") %>" size="10" />
              &nbsp;<strong>&#8364;</strong></td>
            <% End If %>
            <td rowspan="2" ><input name="ProdottoID" type="hidden" value="<%= rs("ProdottoID") %>" />
              <input name="SchedaID" type="hidden" value="<%= rs("SchedaID") %>" />
              <input name="CategoriaCOD" type="hidden" value="<%= CategoriaCOD %>" />
              <input name="VariantiID" type="hidden" value="<%= VariantiID %>" />
              <input name="visibilita" type="hidden" value="<%= visibilita %>" />
              <input name="pg" type="hidden" value="<%= pg %>" />
              <input type="submit" class="btn btn-primary" value="ok" /></td>
          </tr>
          
          <tr class="<%= bg %>">
            <td nowrap="nowrap"><% If ProdScontoVedi=True Then %><input name="ProdSconto" type="text" value="<%= ProdSconto %>" size="4" />
              &nbsp;% <% End If %></td>
            <% If ProdScontoVedi=True AND ProdListino1Utente<999 Then %>
            <td nowrap="nowrap">
              <input name="ProdSconto1" type="text" value="<%= ProdSconto1 %>" size="4" />
              &nbsp;%<% End If %></td>
           
           
            <td nowrap="nowrap"> <% If ProdScontoVedi=True AND ProdListino2Utente<999 Then %>
              <input name="ProdSconto2" type="text" value="<%= ProdSconto2 %>" size="4" />
              &nbsp;%<% End If %></td>
            
            
            <td nowrap="nowrap"><% If ProdScontoVedi=True AND ProdListino3Utente<999 Then %>
              <input name="ProdSconto3" type="text" value="<%= ProdSconto3 %>" size="4" />
              &nbsp;% <% End If %></td>
            
          </tr>
         
        </form>
        <%
	rs.MoveNext
WEND
%>
      </table>
      <% CreaPaginazione pg, conta, StorePaging, 10, strLink
End If 'rs.EOF
rs.Close
Set rs = Nothing
%>
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->