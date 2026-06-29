<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

On error resume next
ModuloID = 2
bcliv2 = etiavanzate


TitoloPagina= etiUnitaMisure
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2

Dim MisureID, MisureIDsel
Dim MisuraNome, MisUnita, MisTipo, MisNPar
Dim arrRecord, TotRecord
Dim arrMisure, TotMisure
Dim arrMisuraNome, arrMisUnita
Dim InUso, valore
Dim SQL, rs
Dim arrSettori, totSettori, i_Settori
Dim SQLMenuSet, rsMenuSet
Dim bg, i_lang
DIm bolCancella
Dim TabSel
Dim Paramback
Dim i

TabSel = 4
ReDim MisuraNome(LangMax)
ReDim arrMisuraNome(LangMax)

MisureIDsel = Request("MisureID")

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT MisureID, Categoria"& extDB &", MisTitolo, MisUnita, MisUnitaALT, MisTipo, MisNPar"
For i_lang = 1 to LangMax
  If eval("lang"& i_lang)= True Then
	  SQL = SQL & ", MisNome_" & l(i_lang)
  End If
Next
SQL = SQL & " FROM CatMisure ORDER BY MisTitolo"
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrMisure = rs.GetRows()
	TotMisure = ubound(arrMisure, 2)
Else
	TotMisure = -1
End If	
rs.Close

'SQL = "INSERT INTO CatMisure (MisureID, MisNome_"& l(LangPred) &") VALUES(6, 'Scarpe Uomo') "
'Connection.Execute SQL
'SQL = "INSERT INTO CatMisure (MisureID, MisNome_"& l(LangPred) &") VALUES(9, 'Scarpe Donna') "
'Connection.Execute SQL

'''*** Conteggio Unità di Misura in uso
SQL = "SELECT DISTINCT(MisureID) AS ID, Count(MisureID) AS NumDuplicati"
SQL = SQL & " FROM CatSchede" 
SQL = SQL & " GROUP BY MisureID"
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrRecord = rs.GetRows()
	TotRecord = ubound(arrRecord, 2)
Else
	TotRecord = -1
End If	
rs.close
Set rs = Nothing 

'*** Elenco Settori
'If IsArrayEmpty(Session("Settori" & ModuloID))=True Then
	Set rsMenuSet = Server.CreateObject("ADODB.Recordset")
	SQLMenuSet = "SELECT Settore"& extDB &", SettoreNome"& LangArea & " FROM Settore "
	SQLMenuSet = SQLMenuSet & " WHERE ModuloID=" & ModuloID
	SQLMenuSet = SQLMenuSet & " ORDER BY SettoreList, SettoreNome"& LangArea
	'Response.Write(SQLMenuSet)
	'Response.End
	rsMenuSet.Open SQLMenuSet, Connection, adOpenStatic, adLockReadOnly 
	If not rsMenuSet.EOF Then
		arrSettori = rsMenuSet.GetRows()
		TotSettori = ubound(arrSettori, 2)
	Else
		TotSettori = -1
	End If	
	rsMenuSet.close
	Set rsMenuSet = Nothing
	Session("Settori" & ModuloID) =  arrSettori
'	Else
'		arrSettori = Session("Settori" & ModuloID)
'		totSettori = ubound(arrSettori, 2)
'	End If
ConnectionChiudi()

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
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
      <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabboxAdvanced_inc.asp"-->
        <div class="tab-content"> 
          
          <!-- INIZIO inserimento nuova riga -->
          <form action="/easyStore/misure/MisureAgg.asp" class="form-default" method="post" name="FrmRow_0" id="FrmRow_0">
            <div class="panel panel-default">
              <div class="panel-heading bg-arancio">
                <h4 class="panel-title"><%= btnAdd %>&nbsp; <%= etiUnitaMisure %></h4>
              </div>
              <div class="table-responsive">
                <table cellpadding="2" cellspacing="1" class="table table-sm table-striped">
                  <thead>
                    <tr>
                      <% If TipoUtente=100 Then %>
                      <th><%= etiSettore %> <%= FncIconHelp("Selezionare il settore <strong>solo se l'unità di misura deve comparire in un unico settore esclusivo</strong>") %></th>
                      <% End If %>
                      <th><%= etiDescr %></th>
                      <th>Tot. <%= etiParametri %>  <%= FncIconHelp("Indicare il numero di parametri previsti. <br>Potranno essere modificati successivamente.") %></th>
                      <th><%= etiTipo %><%= FncIconHelp("<strong>Valori Numerici</strong>: richiedono l'inserimento di un valore numerico. <br><em>es. Diametro: 50 cm</em><br><br><strong>Checkbox (Sì/No)</strong>: richiedono solo l'inserimento di un check quando la misura è disponibile.") %></th>
                      <th>&nbsp;</th>
                    </tr>
                  </thead>
                  <tr>
                    <% If TipoUtente=100 Then %>
                    <td><select class="form-select" name="CategoriaCOD" size="1" >
                        <option value="0">-</option>
                        <% For i_Settori=0 to TotSettori %>
                        <option value="<%= arrSettori(0,i_Settori) %>"><%= arrSettori(1,i_Settori) %></option>
                        <% Next %>
                      </select></td>
                    <% End If %>
                    <td><input name="MisTitolo" type="text" id="MisTitolo" class="form-control"></td>
                    <td><input name="MisNPar" type="text" id="MisNPar"  class="form-control"></td>
                    <td><select class="form-select" name="MisTipo" id="MisTipo">
                        <option value="0" selected="selected">Valori numerici</option>
                        <option value="1">Checkbox (Si/No)</option>
                      </select></td>
                    <td class="text-right"><button type="submit" class="btn btn-primary"><i class="bi bi-plus-lg"></i> &nbsp;<%= btnAdd %></button>
                      &nbsp;</td>
                  </tr>
                </table>
              </div>
            </div>
          </form>
          <h5>Esempio</h5>
          <ul>
            <li>Per inserire Larghezza, Altezza, Profondità</strong>: <em>Descrizione</em>: <strong>Misure L x H x P</strong>, <em>Tot. Parametri</em>: <strong>3</strong>, <em>Tipo Campo</em>: <strong>Valori Numerici</strong></li>
            <li>Per inserire range di taglie 38-40-42-44-46</strong>: <em>Descrizione</em>: <strong>Abbigliamento donna</strong>, <em>Tot. Parametri</em>: <strong>5</strong>, <em>Tipo Campo</em>: <strong>Checkbox</strong></li>
          </ul>
          <div class="alert alert-warning">
            <p>ATTENZIONE! Data la complessità di questa sezione, si consiglia di <strong>concordare con Aldersoft l'attivazione di nuovi parametri e la modifica di quelli esistenti</strong>.<br>
              <br>
              La modifica di unità di misura già utilizzate può avere ripercussioni sugli articoli inseriti precedentemente: occorre valutare con attenzione tale possibilità. </strong>.</p>
          </div>
          <%  
		  If TotMisure>-1 Then  %>
          <div class="panel panel-default">
            <div class="panel-heading bg-azzurro">
              <h4 class="panel-title"><%= etiList %>&nbsp; <%= etiUnitaMisure %></h4>
            </div>
            <div class="table-responsive">
              <table class="table table-sm table-striped" cellspacing="1" cellpadding="4"  width="100%">
                <tr>
                  <th colspan="2">MisureID</th>
                  <th><%= etiDescr %></th>
                  <th><%= etiTipo %></th>
                  <th>Tot. <%= etiParametri %></th>
                  <th nowrap><%= etiParametri %></th>
                  <th width="60"><%= etiInUso %></th>
                  <th colspan="2"><%= etiAzioni %></th>
                </tr>
                <% For i=0 TO TotMisure
				MisureID = arrMisure(0,i)
				If MisureIDsel = cstr(MisureID) Then
					bg = " class=""success"""
				Else
					bg = ""
				End If 	
				For i_lang = 1 to LangMax
		  			If eval("lang"& i_lang)= True Then
						MisuraNome(i_lang) = arrMisure(i_lang+6,i)
					End If
				Next
				MisUnita = arrMisure(3,i)
				MisTipo = arrMisure(5,i)
				MisNPar = arrMisure(6,i)
				If TotRecord>=0 Then
					InUso = Conteggio(MisureID, arrRecord)
					If InUso="-" Then InUso = 0
					InUso = cdbl(InUso)
                Else
                	InUso = 0
				End If 
				If MisuraNome(LangPred)="" OR IsNull(MisuraNome(LangPred)) Then  
					MisuraNome(LangPred)=""
					For i_param=0 to MisNPar-1
						MisuraNome(LangPred) = MisuraNome(LangPred) & "|"
						MisUnita = MisUnita & "|"
					Next
				End If
				arrMisUnita = split(MisUnita,"|")
%>
                <form action="/easyStore/misure/MisureAgg.asp" class="form-inline" method="post" name="FrmRow_0" id="FrmRow_<%= MisureID %>">
                  <tr <%= bg %>>
                    <td width="30" title="<%= BtnToggle %>" data-bs-toggle="tooltip"><button type="button"  class="btn btn-info text-white" data-bs-toggle="collapse" id="BtnRow_<%= MisureID %>" data-bs-target="#TblRow_<%= MisureID %>" data-rigaID="<%= MisureID %>"><i class="bi bi-caret-down-square"></i></button></td>
                    <td width="30" align="right"><a href="<%= StoreElencoBack %>?bolcerca=1&MisureID=<%= MisureID %>"><%= MisureID %></a></td>
                    <td><input name="MisTitolo" type="text" value="<%= arrMisure(2,i) %>"  class="form-control"></td>
                    <td ><select class="form-select" name="MisTipo">
                        <option value="0" <%= selected(0,MisTipo) %>>Valori numerici</option>
                        <option value="1" <%= selected(1,MisTipo) %>>Checkbox (Si/No)</option>
                      </select></td>
                    <td class="text-center"><%= MisNPar %></td>
                    <td><%= replace(MisuraNome(LangPred),"|",", ") %></td>
                    <td class="text-center"><% If InUso>0 Then %>
                      <span class="label label-info"><%= InUso %></span>
                      <% Else %>
                      <span class="label label-default">0</span>
                      <% End If %>
                      &nbsp;</td>
                    <td width="40" align="center"><input name="MisureID" type="hidden" value="<%= MisureID %>"><input name="MisNPar" type="hidden" value="<%= MisNPar %>">
                      <button class="btn btn-warning" type="submit" title="<%= etiModifica %>&nbsp;riga" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise fa-lg"></i></button></td>
                    <td width="40" align="center"><% If bolCancella = True Then%>
                      <a href="/easyStore/misure/MisureCanc.asp?MisureID=<%= MisureID %>" title="<%= etiCancella %>&nbsp;riga" data-bs-toggle="tooltip"><i class="bi bi-trash3 fa-lg text-danger"></i></a>
                      <% Else %>
                      <i class="fas fa-trash-alt fa-lg grigio" title="Cancellazione non disponibile" data-bs-toggle="tooltip"></i>
                      <% End If %></td>
                  </tr>
                  <tr class="hiddenRow collapse" id="TblRow_<%= MisureID %>">
                    <td colspan="2" align="right">&nbsp;</td>
                    <td colspan="7"><% If MisTipo=1 Then 'Checkbox 
				  For i_lang = 1 to LangMax
		  			If eval("lang"& i_lang)= True Then
					  '***etichette multilingua   	  
					  If MisuraNome(i_lang)="" Then MisuraNome(i_lang) = MisuraNome(LangPred)
					  arrMisuraNome = split(MisuraNome(i_lang),"|")
					  '*** Lingua della riga
					  If ModMultiLingua = True Then 
					  %>
                      <img src="/easyAdmin/common/lang/flag_<%= l(i_lang) %>.png" width="20" height="20"> <strong><%= ltxt(i_lang) %></strong>
                      <% End If %>
                      <div class="row mb-3">
                        <% For i_param=0 to UBOUND(arrMisuraNome) %>
                        <div class="col-sm-1">
                           <input class="form-control" name="MisNome<%= suffix(i_lang) %>" type="text" value="<%= Trim(arrMisuraNome(i_param)) %>"  >
                        </div>
                        <% Next %>
                        <div class="col-sm-1 bg-warning"><input name="MisNome<%= suffix(i_lang) %>" type="text" class="form-control" placeholder="nuovo">
                        </div>
                      </div>
                      <% 
					  	End If
					  Next 'LangMax%>
                      <% Else 'MisTipo=0 (valori Numerici)%>
                      <div class="table-responsive" style="max-width:1000px!important;overflow:auto;">
                        <table class="table table-sm table-bordered" style="width: auto!important;" cellspacing="2" cellpadding="2">
                          <% 
				 For i_lang = 1 to LangMax
		  			If eval("lang"& i_lang)= True Then  
					%>
                          <tr>
                            <th nowrap="nowrap" ><%= etiParametri %> &nbsp;
                              <% If ModMultiLingua = True Then %>
                              <img src="/easyAdmin/common/lang/flag_<%= l(i_lang) %>.png" width="20" height="20"  />
                              <% End If %></th>
                            <% For i_param=0 to MisNPar-1 %>
                            <td><input name="MisNome<%= suffix(i_lang) %>" type="text" value="<%= Trim(arrMisuraNome(i_param)) %>" class="form-control"></td>
                            <% Next %>
                            <td class="warning"><input class="form-control" name="MisNome<%= suffix(i_lang) %>" type="text" placeholder="nuovo"></td>
                          </tr>
                          <% 
					  	End If
					  Next %>
                          <% 
					  If MisTipo=0 Then 
						  If Ubound(arrMisUnita)>=i_param Then
							  valore = Trim(arrMisUnita(i_param))
						  Else
							  valore = ""
						  End If  
						  %>
                          <tr>
                            <th height="26">etiUnitaMisure</th>
                            <% For i_param=0 to MisNPar-1 %>
                            <td><input name="MisUnita" type="text" value="<%= Trim(arrMisUnita(i_param)) %>" class="form-control"></td>
                            <% Next %>
                            <td class="warning"><input name="MisUnita" type="text" placeholder="nuovo" class="form-control"></td>
                          </tr>
                          <% End If %>
                        </table>
                      </div>
                      <% End If 'MisTipo %></td>
                  </tr>
                </form>
                <% Next %>
              </table>
            </div>
          </div>
          <!--panel-->
          <% End If 'TotMisure %>
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> 
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" --><script>
 $(document).ready(function() {  
	// ICONA APERTA / CHIUSA PER COLLAPSE RIGA
	$('[data-bs-toggle="collapse"]').on('click',function(){
	  var objectID = $(this).attr("data-bs-target");
	  var rigaID = $(this).attr("data-rigaID");	
	  var btnClassOpen = "#BtnRow_" + rigaID + " .fa.fa-minus";
	  var btnClassClose = "#BtnRow_" + rigaID + " .fa.fa-plus";		//$("#my_id .my_class")
	  
	  $(objectID).on('shown.bs.collapse', function () {
		 $(btnClassClose).removeClass("fa-plus").addClass("fa-minus");
	  });
	  $(objectID).on('hidden.bs.collapse', function () {
		 $(btnClassOpen).removeClass("fa-minus").addClass("fa-plus");
	  });
	
	}); 
});
</script> <!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
