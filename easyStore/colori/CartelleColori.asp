<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
'If TipoUtente<Redazione Then
'	Response.Redirect "/entra"
'End If 

ModuloID = 2 
bcLiv2 = etiAvanzate
TitoloPagina = EtiCartelleColori


Dim CartellaNome, CartellaIDsel
Dim cartellaID', coloreID, ColoriDefID
'Dim NomeFile, ColAttach
'Dim arrColori, TotColori
Dim arrCartelle, totCartelle
'Dim ColoreNome, ColoreCod, ColoreImg, ColoreZoom, ColorLinkStart,ColorLinkStop
Dim SQL, rs
Dim SQLtmp
Dim bg
'Dim list
Dim NumCol
'Dim campo,campostart
Dim i, color_i
Dim Paramback
Dim Tabsel
'Dim ajxPageUrl, ajxPageCont

TabSel = 5

'If opzColoreTipo = 0 Then 'colori pieni
'	NumCol = 8
'Else
'	NumCol = 7
'End If
'ajxPageUrl = "/easyStore/colori/Cartella_ajx.asp"
'ajxPageCont = "#cartella-cont"

cartellaIDsel  = FixNumInt(request("cartellaID"),0)
'coloreID  = FixNumInt(request("coloreID"),0)

ConnectionApri() 
Set rs = Server.CreateObject("ADODB.Recordset")

'*** Elenco cartelle
SQL = "SELECT ColoriCartella.ColoriCartellaID, CategoriaCOD, CartellaNome" & LangAreaPred &", count(ColoriDef.ColoriDefID) As totcolori FROM ColoriCartella LEFT JOIN ColoriDef ON ColoriCartella.ColoriCartellaID=ColoriDef.`ColoriCartellaID` GROUP BY ColoriCartella.`ColoriCartellaID` ORDER BY CartellaNome" & LangAreaPred
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.EOF Then
	arrCartelle = rs.GetRows()
	TotCartelle = cdbl(ubound(arrCartelle, 2))
Else
	rs.Close
	'*** Crea Cartella Base
	SQLtmp = "INSERT INTO ColoriCartella (ColoriCartellaID, CategoriaCOD, CartellaNome"& LangAreaPred & ") VALUES (1, 0,'Colori Base')"
	Connection.Execute SQLtmp
	
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	arrCartelle = rs.GetRows()
	TotCartelle = cdbl(ubound(arrCartelle, 2))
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

''*** Elenco colori cartella selezionata
'campostart = 7		'numero di campi che precedono ColNome
'SQL = "SELECT ColoriDefID,ColFile, ColAttach, ColList, ColCoordRGB, ColCoord, ColCodCliente, ColVisibile"
'For i = 1 to LangMax
'  If eval("lang"& i)= True Then
'  	SQL = SQL & ", ColNome" &suffix(i)
'  End If
'Next
'SQL = SQL & " FROM ColoriDef WHERE ColoriCartellaID=" & cartellaID & " ORDER BY ColList, ColNome" & LangAreaPred
'rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
''Response.Write(SQL)
'If not rs.Eof Then
'	arrColori = rs.GetRows()
'	TotColori = ubound(arrColori, 2)
'Else
'	TotColori = -1
'End If
'rs.Close
'Set rs = Nothing 
ConnectionChiudi()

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
          <div class="card shadow mb-3">
            <div class="panel-heading bg-arancio">
              <h4 class="panel-title">NUOVA &nbsp;<%= etiCartellaColori %> vuota </h4>
            </div>
            <div class="card-body">
              <form class="form-inline justify-content-center" method="post" action="/easyStore/colori/CartellaAgg.asp" id="CartellaNuova">
                <label>Nome cartella</label>
                <input name="CartellaNome<%= LangPred %>" type="text" id="CartellaNome<%= LangPred %>" class="form-control">
                <button class="btn btn-primary" type="submit"><i class="fa fa-plus" aria-hidden="true"></i>&nbsp; <%= btnAdd %></button>
              </form>
            </div>
          </div>
          <p class="my3">Sono state impostate <%= TotCartelle+1 %> Cartelle Colori</p>
          <div class="table-responsive">
            <table class="table table-sm table-bordered table-hover">
              <thead>
                <tr>
                  <th width="50" class="text-right">ID</th>
                  <% If TipoUtente=100 Then %>
                  <th width="60" class="text-center">Preview<br>
( alder)</th>
                  <% End If %>
                  <th><%= etiCartellaColori %></th>
                  <th width="80" nowrap="nowrap" class="text-center">Tot. colori</th>
                  <th width="80" nowrap="nowrap" class="text-center">Tot. schede</th>
                  <th width="15%" class="text-center">Rinomina</th>
                  <th width="15%" class="text-center">Duplica</th>
                  <th colspan="3" class="text-center"><%= etiAzioni %></th>
                </tr>
              </thead>
              <tbody>
                <% 
		For i=0 To totCartelle 
			bg = ""
			CartellaID = arrCartelle(0,i)
			CartellaNome = arrCartelle(2,i)
			If CartellaID=CartellaIDsel OR CartellaID=Request("CartellaID") Then bg = "class=""bg-success text-dark bg-opacity-10"""
		%>
                <tr <%= bg %>>
                 
                  <td id="<%= CartellaID %>" class="text-right"><%= CartellaID %></td>
                
                  <td class="text-center"><button class="btn btn-outline-primary preview-cart" data-cartellaid="<%= CartellaID %>" data-cartellanome="<%= CartellaNome %>" title="<%= etiPreview %>"><i class="fas fa-lg fa-palette" aria-hidden="true"></i></button></td>
                  <td><%= CartellaNome %></td>
                  <td width="50" class="text-right"><%= arrCartelle(3,i) %></td>
                  <td width="50"></td>
                  <td width="50"><form class="form-inline" method="post" action="/easyStore/colori/CartellaAgg.asp" >
                      <input name="CartellaNome<%= LangPred %>" class="form-control" type="text"  value="<%= CartellaNome %>" />
                      <input type="hidden" name="CartellaID" value="<%= CartellaID %>" />
                      <button class="btn btn-warning" type="submit"><i class="bi bi-arrow-clockwise" aria-hidden="true"></i></button>
                    </form></td>
                  <td class="bg-grigio" nowrap="nowrap"><form class="form-inline" method="post" action="/easyStore/colori/CartellaDuplica.asp">
                      <input name="CartellaNome<%= LangPred %>" type="text" class="form-control" value="Copia di <%= CartellaNome %>" />
                      <input type="hidden" name="CartellaID" value="<%= CartellaID %>" />
                      <button title="Duplica" class="btn btn-info" type="submit"><i class="fa fa-clone" aria-hidden="true"></i></button>
                    </form></td>
                  <td width="50"><a title="<%= etiModifica %>" data-bs-toggle="tooltip" class="btn btn-primary text-white" href="/easyStore/colori/ColoreMod.asp?CartellaID=<%= CartellaID %>"><i class="fas fa-swatchbook"></i></a></td>
                  <td width="50"><a title="Seleziona colori da immagine campione" data-bs-toggle="tooltip" class="btn btn-secondary text-white" href="/easyStore/colori/CartellaEyeDropper.asp?CartellaID=<%= CartellaID %>"><i class="bi bi-droplet"></i></a></td>
                  <td width="50"><a title="<%= etiCancella %> cartella e tutti i colori" data-bs-toggle="tooltip" class="btn btn-danger text-white" href="/easyStore/colori/CartellaCanc.asp?CartellaID=<%= CartellaID %>"><i class="fas fa-trash" aria-hidden="true"></i></a></td>
                </tr>
                <% Next %>
              </tbody>
            </table>
          </div>
          <!--//responsive--> 
          
        </div>
        <!--tab-content--></div>
      <!--tabbox--> 
      
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->
   <!-- Modal -->
   <div class="modal fade" id="ModalColorChart" role="dialog">
    <div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable">
     <div class="modal-content">
      <div class="modal-header">
        <h4 class="modal-title"><%= etiAnteprima %></h4>
       <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="<%= btnChiudi %>"></button>
      </div>
      <div class="modal-body">
 
      </div>
      <div class="modal-footer">
       
      </div>
     </div>
    </div>
   </div>
      
      
      <!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --> 196
<script>
$(document).ready(function() {
  
  $('.preview-cart').click(function(){
   
   var cartellaid = $(this).data('cartellaid');
   var cartellanome = $(this).data('cartellanome');
   
   $.ajax({
    url: 'Cartella_ajx.asp',
    type: 'get',
    data: "{CartellaID:" + cartellaid + ",json:1}",
	contentType: "text/html;",
	cache: false,
    success: function(response){ 
      $('.modal-title').html(cartellanome);
	  $('.modal-body').html(response);
      $('#ModalColorChart').modal('show'); 
    },
	error: function () {
		alert("Error");
	}
  });
 });
  
	
	
//	$('#ModalColorChart').on('show.bs.modal', function (event) {
//	  var button = $(event.relatedTarget) // Button that triggered the modal
//	  var cartID = button.data('cartella')
//	  var cartnome = button.data('cartellanome') // Extract info from data-* attributes
//	  // If necessary, you could initiate an AJAX request here (and then do the updating in a callback).
//	  // Update the modal's content. We'll use jQuery here, but you could use a data binding library or other methods instead.
//	  var modal = $(this)
//	  modal.find('.modal-title').text(cartnome)
//	  modal.find('.modal-body input').val(cartID)
//	})

});   
</script> 
<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd -->
</html>
