<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If tipoutente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = 2

Dim SQL, rs
Dim rowCount, i

TitoloPagina = "Modifica batch Schede"
rowCount = 1

CategoriaCOD = request("CategoriaCOD")
lScegli = "Tutti"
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
<!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <div>
        <blockquote>
          <p>ATTENZIONE! </p>
          <p>Le modifiche riguarderanno <strong>TUTTE le schede</strong> appartenenti alla <strong>categoria e /o alla marca</strong> selezionata e <strong>sono irreversibili</strong>. <br />
            <strong> Saranno modificati solo i campi con la checkbox (&quot;Scegli&quot;) attivata</strong></p>
        </blockquote>
      </div>
      <div class="alert alert-info">
        <p><strong>ATTENZIONE! </strong><br />
          Almeno uno dei Criteri di Selezione è obbligatorio.<br />
          <!-- <br />
          Prima di effettuare le modifiche, è consigliato creare un  Backup del Database. <br />
          Questa procedura è sempre consigliabile dopo aggiornamenti significativi dei dati così da creare una copia di sicurezza dei dati. 
          Solo in questo caso, sarà possibile ripristinare i dati originali.<br />
          <a href="/easyAdmin/util/CompactDB.asp?config=www.<%= cdsn %>" target="_blank">Clicca qui</a> per creare il Backup--> </p>
      </div>
      <%	
	SQL = "SELECT Categoria.CategoriaID, Settore.SettoreNome"& LangArea &", Categoria.CatNome"& LangArea &", Count(" & modTab & ".CategoriaID) AS NumDuplicati"
	SQL = SQL & " FROM Settore RIGHT JOIN (" & modTab & " RIGHT JOIN Categoria ON " & modTab & ".CategoriaID = Categoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID"
	SQL = SQL & " WHERE Settore.ModuloID=" & ModuloID
	If ModuloID=2 Then
		SQL = SQL & " OR Settore.ModuloID=0"
	End If
	SQL = SQL & " GROUP BY Categoria.CategoriaID, Settore.SettoreNome"& LangArea &", Categoria.CatNome"& LangArea &", " & modTab & ".CategoriaID, SettoreList, CatList"
	SQL = SQL & " ORDER BY SettoreList, CatList"
	'Response.Write(SQL & "<br />")
	'Response.End
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly	
	
	If Request("esito")="1" Then %>
      <div class="alert alert-success">
        <p>Modifica eseguita con successo</p>
      </div>
      <% End If
	
	If Request("esito")="0" Then %>
      <div class="alert alert-success">
        <p>Nessuna modifica eseguita</p>
      </div>
      <% End If %>
      <form action="/easyStore/batch/MultiProdPrezzoAgg.asp" method="post" name="ModCategoria" id="ModCategoria">
        <table class="table table-bordered" >
          <tr>
            <th colspan="6"><div class="h_title1">Criteri di selezione</div></th>
          </tr>
          <tr>
            <td width="40" class="text-right"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td>Categoria</td>
            <td align="center">&nbsp;</td>
            <td><% SelectCategoriaAll "CategoriaCod", ModuloID, False %></td>
            <td colspan="2"></td>
          </tr>
          <tr>
            <td width="40" class="text-right"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td>Marca</td>
            <td align="center"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td><% CreaSelezioneVarianti ModuloID, 0, "VariantiID", VariantiID, "select" %></td>
            <td colspan="2"></td>
          </tr>
          <% For i= 1 to 3 
			 If eval("BoxEvidMax"&i)>0 Then  %>
          <tr>
            <td width="40" class="text-right"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td>Prodotti <%= ("EtiBoxEvid" & i) %></td>
            <td align="center">&nbsp;</td>
            <td><piccolo>
                <input name="RadioSelEvid<%= i %>" type="radio" id="RadioSelEvid<%= i %>_0" value="True" />
                Solo&nbsp;<%= etiStoreEvid1 %></piccolo>
              <br class="clear" />
              <piccolo>
                <input name="RadioSelEvid<%= i %>" type="radio" id="RadioSelEvid1_<%= i %>" value="False" />
                <%= etiStoreEvid1 %>&nbsp;escluse</piccolo></td>
            <td colspan="2"></td>
          </tr>
          <% End If  ''eval("BoxEvidMax"&i)>0 
		Next %>
          <!-- <'% If PromoMax>0 Then %>
        <tr>
          <td>Prodotti <%'= etiStoreEvid2 %></td>
          <td align="center">&nbsp;</td>
          <td>
             <piccolo>
             <input name="RadioSelEvid2" type="radio" id="RadioSelEvid2_0" value="True" />Solo&nbsp;<%'= etiStoreEvid2 %></piccolo><br class="clear" />
             <piccolo>
             <input name="RadioSelEvid2" type="radio" id="RadioSelEvid2_1" value="False" /><%'= etiStoreEvid2 %>&nbsp;escluse</piccolo>
          </td>
          <td colspan="2"></td>
        </tr>
        <%' End If %>-->
          <tr>
            <th colspan="6"><div class="h_title2">Valori da modificare</div></th>
          </tr>
          <tr>
            <th>&nbsp;</th>
            <th>Campo</th>
            <th align="center">Scegli</th>
            <th>Valore</th>
            <th colspan="2">&nbsp;</th>
          </tr>
          <% If BaseDatiSito="MySql" Then %>
          <tr>
            <td class="text-right"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td>Aggiungi al Nome</td>
            <td align="center" class="giallo"><input name="selSchNomeAggiungi" type="checkbox" id="selSchNomeAggiungi" value="1" /></td>
            <td><input class="form-control" name="SchNomeAggiungi" type="text" id="SchNomeAggiungi" value="" size="30" /></td>
            <td colspan="2"><p><strong>Aggiunge</strong> il testo  IN FONDO al campo <strong>Nome Scheda</strong> (separato da uno spazio)</p></td>
          </tr>
          <tr>
            <td class="text-right"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td>Descrizione </td>
            <td align="center" class="giallo"><input name="selSchDescr_it" type="checkbox" id="selSchDescr_it" value="1" /></td>
            <td><textarea class="form-control" name="SchDescr_it" cols="40" rows="3" id="SchDescr_it"></textarea></td>
            <td colspan="2"><p><strong>Sostituisce completamente la descrizione</strong></p></td>
          </tr>
          <% End If ''BaseDatiSito%>
          <tr>
            <td class="text-right"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td>Prezzo (in &#8364;)</td>
            <td align="center" class="giallo"><input name="selPrezzo" type="checkbox" id="selPrezzo" value="1"  /></td>
            <td><input class="form-control" name="prezzo" type="text" id="prezzo" size="10" />
              &#8364;</td>
            <td colspan="2"><p>Applica a <strong>tutti i prodotti selezionati  lo stesso prezzo.</strong></p></td>
          </tr>
          <tr>
            <td class="text-right"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td>Variazione prezzo</td>
            <td align="center" class="giallo"><input name="selvariazPrezzo" type="checkbox" id="selvariazPrezzo" value="1"  /></td>
            <td><input name="RadioVariazPrezzo" type="radio" id="RadioVariazPrezzo_0" value="aumenta" checked="checked" />
              <piccolo>Aumenta</piccolo>
              <br class="clear" />
              <input type="radio" name="RadioVariazPrezzo" value="diminuisci" id="RadioVariazPrezzo_1" />
              <piccolo>Diminuisci</piccolo>
              <br class="clear" />
              <br class="clear" />
              <piccolo>Valore</piccolo>
              <input class="form-control" name="variazprezzo" type="text" id="variazprezzo" size="10" />
              <span>espresso in:</span>
              <input name="MisuraVariazPrezzo" type="radio" id="MisuraVariazPrezzo_0" value="percentuale" checked="checked" />
              <strong>%</strong>&nbsp;&nbsp;&nbsp;&nbsp;
              <input  name="MisuraVariazPrezzo" type="radio" id="MisuraVariazPrezzo_1" value="assoluta" />
              <strong> &#8364;</strong></td>
            <td colspan="2"><p>Modifica il prezzo originale del valore (espresso in percentuale oppure assoluto) inserito.</p></td>
          </tr>
          <tr>
            <td class="text-right"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td>Sconto</td>
            <td align="center" class="giallo"><input name="selSconto" type="checkbox" id="selSconto" value="1"  /></td>
            <td><input name="sconto" type="text" id="sconto" size="10" />
              %</td>
            <td colspan="2"><p>Applica <strong>a tutti i prodotti selezionati</strong> lo stesso sconto.<br />
                Il prezzo originale non sarà toccato e lo sconto impostato sarà visibile al pubblico. <br />
                Inserisci 0 per annullare eventuali sconti inseriti.</p></td>
          </tr>
          <% If ProdListino1Utente<999 Then %>
          <tr>
            <td class="text-right"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td><%= Listino1Eti %> (in &#8364;)</td>
            <td align="center" class="giallo"><input name="selListino1" type="checkbox" id="selListino1" value="1"  /></td>
            <td><input class="form-control" name="ProdListino1" type="text" id="ProdListino1" size="10" />
              &#8364;</td>
            <td colspan="2">&nbsp;</td>
          </tr>
          <% End If %>
          <% If ProdListino2Utente<999 Then %>
          <tr>
            <td class="text-right"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td><%= Listino2Eti %> (in &#8364;)</td>
            <td align="center" class="giallo"><input name="selListino2" type="checkbox" id="selListino2" value="1"  /></td>
            <td><input class="form-control" name="ProdListino2" type="text" id="ProdListino2" size="10" />
              &#8364;</td>
            <td colspan="2">&nbsp;</td>
          </tr>
          <% End If %>
          <% If ProdListino3Utente<999 Then %>
          <tr>
            <td class="text-right"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td><%= Listino3Eti %> (in &#8364;)</td>
            <td align="center" class="giallo"><input name="selListino3" type="checkbox" id="selListino3" value="1"  /></td>
            <td><input class="form-control" name="ProdListino3" type="text" id="ProdListino3" size="10" />
              &#8364;</td>
            <td colspan="2">&nbsp;</td>
          </tr>
          <% End If %>
          <% If opzProdSpecificaPeso>0 Then %>
          <tr>
            <td class="text-right" ><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td ><%= EtiPeso %></td>
            <td align="center"  class="giallo"><input name="selPeso" type="checkbox" id="selPeso" value="1"  /></td>
            <td ><% If opzProdSpecificaPeso = 2 Then %>
              <% If opzProdSpecificaPeso=1 Then %>
              <input class="form-control" name="ProdFSpedMulti" type="text" id="ProdFSpedMulti" size="8" />
              g.
              <% ElseIf opzProdSpecificaPeso=2 Then %>
              <select class="form-select" name="ProdFSpedMulti">
                <% For i=0 to Ubound(arrPeso,2) %>
                <option value="<%= arrPeso(0,i) %>" ><%= arrPeso(1,i) %></option>
                <% Next %>
              </select>
              <% End If ''opzProdSpecificaPeso%>
              <% Else %>
              <input class="form-control" name="FSped" type="text" id="Fsped" size="10" />
              gr.
              <% End If %></td>
            <td ><div align="left"><strong>Applica a:</strong> </div>
              <div>
                <input type="radio" name="AggiornaFSped" value="tutti" id="AggiornaFSped_0" />
                Tutti i prodotti</div>
              <div>
                <input name="AggiornaFSped" type="radio" id="AggiornaFSped_1" value="peso0" checked="checked" />
                Prodotti con peso non indicato</div>
              <div>
                <input type="radio" name="AggiornaFSped" value="pesominore" id="AggiornaFSped_1" />
                Prodotti con peso inferiore</div></td>
            <td ><p>Il peso inserito verrà applicato a <strong>TUTTI i prodotti della selezione</strong></p></td>
          </tr>
          <% End If ''opzProdSpecificaPeso %>
          <% If opzProdDisponibilita=True Then %>
          <tr>
            <td class="text-right"><%= rowCount %>&nbsp;
                  <% rowCount=rowCount+1 %></td>
            <td><%= etigiacenza %></td>
            <td align="center" class="giallo"><input name="selGiacenza" type="checkbox" id="selGiacenza" value="1"  /></td>
            <td><input class="form-control" name="ProdGiacenzaMulti" type="text" id="ProdGiacenzaMulti" size="8" /></td>
            <td ><div align="left"><strong>Applica a:</strong> </div>
              <div>
                <input type="radio" name="AggiornaProdGiacenza" value="tutti" id="AggiornaProdGiacenza_0" />
                Tutti i prodotti</div>
              <div>
                <input name="AggiornaProdGiacenza" type="radio" id="AggiornaProdGiacenza_1" value="zero" checked="checked" />
                Prodotti con giacenza = 0</div></td>
            <td><p>La giacenza inserita verrà applicata a <strong>TUTTI i prodotti della selezione. </strong></p></td>
          </tr>
          <% End If ''ProdDisponibilita %>
          <% If opzProdGiacenza=True Then %>
          <% End If ''ProdDisponibilita %>
          <tr>
            <td colspan="6"><div align="center"> 
                <!--<input type="submit" name="Submit" value="Modifica" />-->
                <button type="submit" class="btn btn-primary"><%= BtnModifica %></button>
              </div></td>
          </tr>
        </table>
      </form>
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
<% 
rs.close
set rs = Nothing
 %>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->