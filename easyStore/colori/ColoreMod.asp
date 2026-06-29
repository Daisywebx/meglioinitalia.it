<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2 
bcLiv2 = etiAvanzate
TitoloPagina = EtiCartelleColori


Dim CartellaNome
Dim cartellaID, coloreID, ColoriDefID
Dim NomeFile, ColAttach
Dim arrColori, TotColori
Dim arrCartelle, totCartelle
Dim ColoreNome, ColoreCod, ColoreImg, ColoreZoom, ColorLinkStart,ColorLinkStop
Dim SQL, rs
Dim SQLtmp
Dim bg
Dim list
Dim NumCol
Dim campo,campostart
Dim i, color_i
Dim Paramback
Dim Tabsel

TabSel = 5

If opzColoreTipo = 0 Then 'colori pieni
	NumCol = 8
Else
	NumCol = 7
End If
cartellaID  = FixNumInt(request("cartellaID"),0)
coloreID  = FixNumInt(request("coloreID"),0)

ConnectionApri() 
Set rs = Server.CreateObject("ADODB.Recordset")

'*** Elenco cartelle
SQL = "SELECT ColoriCartellaID, CategoriaCOD, CartellaNome" & LangAreaPred &" FROM ColoriCartella ORDER BY CartellaNome" &LangAreaPred
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.EOF Then
	arrCartelle = rs.GetRows()
	TotCartelle = ubound(arrCartelle, 2)
Else
	rs.Close
	'*** Crea Cartella Base
	SQLtmp = "INSERT INTO ColoriCartella (ColoriCartellaID, CategoriaCOD, CartellaNome"& LangAreaPred & ") VALUES (1, 0,'Colori Base')"
	Connection.Execute SQLtmp
	
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	arrCartelle = rs.GetRows()
	TotCartelle = ubound(arrCartelle, 2)
End If
rs.Close


If CartellaID=0 Then CartellaID = arrCartelle(0,0)
For i=0 To totCartelle
'Response.Write(arrCartelle(0,i) & " ** <br>")
	If cdbl(arrCartelle(0,i)) = cdbl(CartellaID) Then
		CartellaNome = arrCartelle(2, i)
		exit for
	End If
Next


'*** Elenco colori cartella selezionata
campostart = 7		'numero di campi che precedono ColNome
SQL = "SELECT ColoriDefID,ColFile, ColAttach, ColList, ColCoordRGB, ColCoord, ColCodCliente, ColVisibile"
For i = 1 to LangMax
  If eval("lang"& i)= True Then
  	SQL = SQL & ", ColNome" &suffix(i)
  End If
Next
SQL = SQL & " FROM ColoriDef WHERE ColoriCartellaID=" & cartellaID & " ORDER BY ColList, ColNome" & LangAreaPred
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
'Response.Write(SQL)
If not rs.Eof Then
	arrColori = rs.GetRows()
	TotColori = ubound(arrColori, 2)
Else
	TotColori = -1
End If
rs.Close
Set rs = Nothing 
ConnectionChiudi()

TitoloPagina = CartellaNome
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2
%>
<!doctype html>
<html lang="<%= strLang %>">
<!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- InstanceBeginEditable name="head" -->
<link rel="stylesheet" type="text/css" href="/js/colorpicker/css/colorpicker.css">
<!-- InstanceEndEditable -->
</head>
<body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxAdvanced_inc.asp"-->
        <div class="tab-content">
          <div class="panel panel-default">
            <div class="panel-heading bg-arancio">
              <h4 class="panel-title">Nuovo colore in &nbsp;<%= UCASE(CartellaNome) %></h4>
            </div>
            <table class="table table-bordered" id="TblNuovoColore">
              <tr>
                <th width="120"><%= etiOrdinamento %> <%= FncIconHelp("Ordinamento manuale. <br>Modificare solo se si desidera un ordinamento diverso da quello predefinito (alfabetico x nome)") %></th>
                <% If MostraColoreCod = True Then %>
                <th><%= etiCodice %></th>
                <% End If %>
                <th width="40%"><%= etiColoreNome %>&nbsp; <%= FncIconRequired%></th>
                <th width="100">Coordinate <%= FncIconRequired%> <%= FncIconHelp("Inserire le coordinate esadecimali (Hex) oppure RGB, a scelta, del colore desiderato.") %></th>
                <% If opzColoreTipo>0 Then %>
                <th >Nome File</th>
                <% End If %>
                <th>&nbsp;</th>
              </tr>
              <form action="/easyStore/colori/ColoreAgg.asp" method="post" <% If opzColoreTipo>0 Then %>enctype="multipart/form-data"<% End If %> name="NuovoColDef" id="NuovoColDef">
                <tr>
                  <td rowspan="2" align="center"><input name="ColList" type="text" id="ColList" size="2" /></td>
                  <% If MostraColoreCod = True Then %>
                  <td rowspan="2" align="center"><span class="text-center">
                    <input name="ColList" class="form-control" type="text" <% If list<>0 AND list<>9999  Then %>value="<%= list %>"<% End If %>
 size="3" />
                    </span></td>
                  <% End If %>
                  <td rowspan="2"><div class="row"><% For lang_i=1 to LangMax
				If Eval("lang"&lang_i)=True Then %><div class="col-sm-6">
                    <% If ModMultiLingua=True Then %>
                    <img src="/easyAdmin/common/lang/flag_<%= l(lang_i) %>.png" style="width:20px;margin-right:5px;" class="float-start" alt="<%= ltxt(lang_i) %>" title="<%= ltxt(lang_i) %>" />
                    <% End If %>
                    <input name="ColNome<%= lang_i %>" type="text" class="form-control multilang"  value=""/>
                    </div>
                    <% End If
                Next %></div></td>
                  <td align="left"><div class="inputcolore" id="newcoord">
                      <input name="ColCoord" type="text"  size="8" />
                      &nbsp;<span></span></div></td>
                  <% If opzColoreTipo>0 Then %>
                  <td><span class="piccolo">Invia file:</span><br />
                    <input name="ColFile" type="file" id="ColFile" size="26" /></td>
                  <% End If %>
                  <td  rowspan="2" align="center"><input type="hidden" name="CartellaID" value="<%= CartellaID %>" />
                    <button class="btn btn-primary" type="submit"><i class="fas fa-plus" aria-hidden="true"></i>&nbsp; <%= EtiInserisci %></button></td>
                </tr>
                <tr>
                  <td nowrap="nowrap">R
                    <input name="ColCoordR" type="text" id="ColCoordR"  size="3" />
                    G
                    <input name="ColCoordG" type="text" id="ColCoordG"  size="3" />
                    B
                    <input name="ColCoordB" type="text" id="ColCoordB"  size="3" /></td>
                  <% If opzColoreTipo>0 Then %>
                  <td><% If MostraColoreAttach = True Then %>
                    Allegato:<br />
                    <input name="ColAttach" type="text" class="form-control" />
                    <br />
                    <% End If %>
                    <% 'If TipoUtente=999 Then %>
                    <span class="piccolo">File già sul server:</span><span class="float-end"><%= FncIconHelp("Il file deve essere già presente nella cartella <em>/easyUp/colori/</em>.<br>Inserire solo il nome del file senza percorso.") %></span><br />
                    <input name="NomeFile" type="text" class="form-control" />
                    <%' End If %></td>
                  <% End If %>
                </tr>
              </form>
            </table>
          </div>
          <!--panel  -->
          <div class="text-right mb-3"><a class="btn btn-info" href="#" data-bs-toggle="modal" data-bs-target="#ModalColorChart" title="<%= etiPreview %>"><i class="fa fa-lightbulb" aria-hidden="true"></i>&nbsp; <%= etiAnteprima %></a> &nbsp;&nbsp; <a class="btn btn-warning" href="../colori/ColoreOrdCanc.asp?CartellaID=<%=CartellaID%>"><i class="fa fa-sort-alpha-up" aria-hidden="true"></i>&nbsp; Annulla ordinamento attuale</a></div>
          <div class="panel panel-default">
            <div class="panel-heading bg-azzurro">
              <h4 class="panel-title">Cartella selezionata:&nbsp;<%= UCASE(CartellaNome) %></h4>
            </div>
            <table  class="table table-bordered " id="TblColorChart">
              <thead>
                <tr>
                  <th class="text-center">ID</th>
                  <th class="text-center"><%= etianteprima %><%= FncIconHelp("Anteprima del colore memorizzato") %></th>
                  <th class="text-center" colspan="2"><%= etiOrdinamento %> <%= FncIconHelp("Ordinamento manuale.<br>Modifica solo se desideri un ordinamento diverso da quello predefinito (alfabetico x nome)") %></th>
                  <% If MostraColoreCod = True Then %>
                  <th><%= etiCodice %> <a class="btn btn-light btn-sm float-end" title="<%= etiOrdina %> x <%= etiCodice %>" data-bs-toggle="tooltip" data-placement="top" href="../colori/ColoreOrdina.asp?CartellaID=<%= CartellaID %>&o=cod"><span class="fa fa-sort-alpha-up rosso active"></span> <%= etiOrdina %></a></th>
                  <% End If %>
                  <th><%= etiColoreNome %>&nbsp; <%= FncIconRequired%> <a class="btn btn-light btn-sm float-end" title="<%= etiOrdina %> x <%= lNome %>" data-bs-toggle="tooltip" data-placement="top" href="../colori/ColoreOrdina.asp?CartellaID=<%= CartellaID %>&o=nome"><span class="fa fa-sort-alpha-up rosso active"></span> <%= etiOrdina %></a></th>
                  <th>Coordinate <%= FncIconRequired%> <%= FncIconHelp("Inserire le coordinate esadecimali (Hex) del colore.<br>Nel quadratino anteprima del colore come verrà salvato in caso di modifica") %></th>
                  <% If opzColoreTipo>0 Then %>
                  <th>Nome File</th>
                  <% End If %>
                  <th colspan="3" class="text-center"><%= etiAzioni %></th>
                </tr>
              </thead>
              <tbody>
                <% 
For i=0 To TotColori
		ColoriDefID = arrColori(0,i)
		NomeFile = arrColori(1,i)
		ColAttach = arrColori(2,i)
		list = arrColori(3,i)
		If cstr(coloreID) = cstr(ColoriDefID) Then
			bg = " class=""bg-success bg-opacity-25"""
		Else
			bg =""
		End If
	%>
              <form method="post" action="/easyStore/colori/ColoreAgg.asp" id="FrmColDef<%= ColoriDefID %>" name="FrmColDef<%= ColoriDefID %>" <% If opzColoreTipo>0 Then %>enctype="multipart/form-data"<% End If %> >
                <tr <%= bg %>>
                  <td align="center"><div id="ColoriDefID<%= ColoriDefID %>"><%= ColoriDefID %></div></td>
                  <td class="text-center"><% If opzColoreTipo>0 AND NomeFile<>"" Then %>
                    <img src="/easyUp/colori/<%= NomeFile %>" />
                    <% Else %>
                    <div class="bollocolore" style="background-color:#<%= arrColori(5,i) %>;"></div>
                    <% End If %></td>
                  <td width="80" class="text-center"><input name="ColList" class="form-control" type="text" <% If list<>0 AND list<>9999  Then %>value="<%= list %>"<% End If %>
 size="3" /></td>
                  <td align="center" nowrap="nowrap" ><% If i=0 Then %>
                    <i class="fa fa-arrow-circle-up grigio" aria-hidden="true"></i>
                    <% Else %>
                    <a href="../colori/ColoreOrdina.asp?CartellaID=<%= CartellaID %>&ColoriDefID=<%= arrColori(0,i) %>&new=<%= i %>"><i class="fa fa-arrow-circle-up link-dark" aria-hidden="true"></i></a>
                    <% End If 'i=0 %>
                    &nbsp;&nbsp;
                    <% If i=TotColori Then %>
                    <i class="fa fa-arrow-circle-down grigio" aria-hidden="true"></i>
                    <% Else %>
                    <a href="../colori/ColoreOrdina.asp?CartellaID=<%= CartellaID %>&ColoriDefID=<%= arrColori(0,i) %>&new=<%= i+2 %>"><i class="fa fa-arrow-circle-down link-dark" aria-hidden="true"></i></a>
                    <% End If 'TotColori %></td>
                  <% If MostraColoreCod = True Then %>
                  <td align="center" ><input name="ColCodCliente" class="form-control" type="text" value="<%= arrColori(6,i) %>" size="6" /></td>
                  <% End If %>
                  <td ><div class="row"><%
				campo = campostart 
				For lang_i=1 to LangMax	
					If Eval("lang"& lang_i)=True Then 
						campo = campo + 1
					%>
                    <% If ModMultiLingua=True Then %><div class="col-sm-6">
                    <img src="/easyAdmin/common/lang/flag_<%= l(lang_i) %>.png" style="width:20px;margin-right:5px;" class="float-start" alt="<%= ltxt(lang_i) %>" title="<%= ltxt(lang_i) %>" />
                    <% End If %>
                    <input name="ColNome<%= lang_i %>" type="text" class="form-control multilang" value="<%= arrColori(campo,i) %>"/>
                   </div>
                    <% End If
				 Next %></div></td>
                  <td ><div class="inputcolore" id="<%= ColoriDefID %>">
                      <input name="ColCoord" type="text" class="form-control" value="<%= arrColori(5,i) %>" maxlength="6" style="width:80px; display:inline-block;" />&nbsp;
                    <span></span></div></td>
                  <% If opzColoreTipo>0 Then %>
                  <td class="row"><span class="piccolo">Invia file:</span><br />
                    <input name="ColFile" type="file" id="ColFile" size="20" />
                    <br>
                    <span class="piccolo">File già sul server:</span><span class="float-end"><%= FncIconHelp("Il file deve essere già presente nella cartella <em>/easyUp/colori/</em>.<br>Inserire solo il nome del file senza percorso.") %></span><br />
                    <input name="NomeFile" type="text" value="<%= NomeFile %>" class="form-control" />
                    <% If MostraColoreAttach = True Then %>
                    <br />
                    Allegato:<br />
                    <input name="ColAttach" type="text"  class="form-control" value="<%= ColAttach %>" />
                    <% End If %></td>
                  <% End If %>
                  <td width="40" ><input type="hidden" name="CartellaID" value="<%= CartellaID %>" />
                    <input type="hidden" name="coloreID" value="<%= ColoriDefID %>" />
                    <input type="hidden" name="TotColori" value="<%=TotColori %>" />
                    <button class="btn btn-warning" type="submit" title="<%= etiModifica %>&nbsp;riga" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise"></i></button></td>
                  <td width="40"  class="text-center"><% If arrColori(7,i) Then %>
                    <a class="btn btn-light" href="../colori/ColVisibilita.asp?campo=visibile&valore=<%= bolFalse %>&coloreID=<%=ColoriDefID%>&CartellaID=<%= CartellaID %>&<%= ParamBack %>" title="La riga è visibile al pubblico" data-bs-toggle="tooltip"><i class="fa fa-eye link-dark"></i></a>
                    <% Else  %>
                    <a class="btn btn-light" href="../colori/ColVisibilita.asp?campo=visibile&valore=<%= bolTrue %>&coloreID=<%=ColoriDefID %>&CartellaID=<%= CartellaID %>&<%= ParamBack %>" title="La riga NON è visibile al pubblico" data-bs-toggle="tooltip"><i class="bi bi-eye-slash grigio"></i></a>
                    <% End If %></td>
                  <td width="40"  class="text-center"><a class="btn btn-light" title="<%= etiCancella %>&nbsp;riga" data-bs-toggle="tooltip" href="/easyStore/colori/ColoreCanc.asp?ColoreID=<%= ColoriDefID %>"><i class="fa fa-trash rosso"></i></a></td>
                </tr>
              </form>
              <%
		Next
	%>
                </tbody>
              
            </table>
          </div>
          <!--panel--> 
        </div>
        <!--tab-content--></div>
      <!--tabbox--> 
      
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->
      <% CreaModalColorChart("ModalColorChart") %>
      <!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><script src="/js/colorpicker/colorpicker.js"></script><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd -->
</html>
