<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfstore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2
bcLiv2 = "Informazioni aggiuntive"

 
Dim SchedaID, SchNome
Dim TblRigaID, RigaEti_it, RigaVal_it, RigaEti_en, RigaVal_en
Dim arrRecord,TotRecord 
Dim TotRighe
Dim SQL, rs
Dim i, row_i
Dim item
Dim Tabsel
Dim ParamBack

TabSel = 8

SchedaID = Request("SchedaID")
TotRighe = Request("TotRighe")

ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "RigaID")
ParamBack = ParamPagina(ParamBack, "ID")
ParamBack = ParamPagina(ParamBack, "canc")
ParamBack = ParamPagina(ParamBack, "modifica")
ParamBack = ParamPagina(ParamBack, "TotRighe")
BackPage = "SchedeElenco.asp?" & ParamBack
'SchedaID=0
If SchedaID="" Then errore = errore + 1

If errore=0 Then
  ConnectionApri()
  Set rs = Server.CreateObject("ADODB.Recordset")
  SQL = "SELECT CatSchede.SchCod, CatSchede.SchNome"&LangAreaPred & " FROM CatSchede WHERE CatSchede.SchedaID=" & SchedaID
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
  If Not rs.EOF Then
	  SchNome = rs("SchCod") & " " & rs("SchNome" & LangAreaPred)
	  TitoloPagina = SchNome
  Else
	  
	  If SchedaID=0 Then
	  	TitoloPagina = "Inserimento definizioni"
	  Else
	  	errore = errore + 1
	  End If
  End If
  rs.close
  
  

  '*** Leggi Dati Form
  If request("modifica")="1" Then
	For i = 1 to TotRighe
	  TblRigaID = request("ID"& i&"_RigaID")
	  RigaEti_it = Left(Fixtesto(request("ID"& i&"_RigaEti_it")),150)
	  RigaVal_it = Left(Fixtesto(request("ID"& i&"_RigaVal_it")),300)
	  RigaEti_en = Left(Fixtesto(request("ID"& i&"_RigaEti_en")),150)
	  RigaVal_en = Left(Fixtesto(request("ID"& i&"_RigaVal_en")),300)
	  If RigaVal_en="" Then  RigaVal_en = RigaVal_it
	  	  
	  If TblRigaID=0 Then		'nuova riga
	  	SQL = "INSERT INTO tblcustomrighe(SchedaID, RigaList, RigaEti_it, RigaVal_it, RigaEti_en, RigaVal_en) VALUES ("&SchedaID&", "& i &", '"&RigaEti_it&"', '"&RigaVal_it&"', '"&RigaEti_en &"', '"& RigaVal_en &"')"
	  Else					'aggiorna riga esistente
	  	SQL = "UPDATE tblcustomrighe SET RigaEti_it='"& RigaEti_it &"', RigaVal_it='"& RigaVal_it &"', RigaEti_en='"& RigaEti_en &"', RigaVal_en='"& RigaVal_en &"' WHERE SchedaID="& SchedaID & " AND RigaList=" & i
	  End If
	  'Response.Write(SQL & "<br>")
	  Connection.Execute SQL
	Next
  End If
  
    '*** Leggi Dati Form
  If request("canc")="1" Then
	TblRigaID = request("RigaID")
	SQL = "DELETE FROM tblcustomrighe WHERE SchedaID="& SchedaID & " AND RigaID=" & TblRigaID
	'Response.Write(SQL & "<br>")
	Connection.Execute SQL
  End If
  
  
  '***Leggi DB
  SQL = "SELECT `RigaID`, `RigaEti_it`, `RigaVal_it`, `RigaEti_en`, `RigaVal_en` FROM `tblcustomrighe` WHERE SchedaID="& SchedaID & " ORDER BY RigaList"
  
  rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
  If not rs.Eof Then
	  arrRecord = rs.GetRows()
	  TotRecord = ubound(arrRecord, 2)
  Else
	  TotRecord = -1
  End If
  rs.close
  Set rs = Nothing
  ConnectionChiudi()
End If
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
<style>
.flag {
	margin: 6px 6px 0px 0px;
	float: left;
}
.form-actions {
	padding: 30px 0 0 0;
}
fieldset {
	border: 1px solid #E1E1E1;
	padding: 10px;
}
#addDelButtons {
	Padding: 10px 0 0 0;
}
.ui-autocomplete-loading {
	background: white url('/easyAdmin/common/images/ui-anim_basic_16x16.gif') right center no-repeat;
}
</style>
<!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
        <div class="tab-content">
          <% If errore>0 Then %>
          <div class="alert alert-danger">
            <p>Si è verificato un errore: nessuna scheda valida indicata</p>
          </div>
          <% Else %>
          <form action="<%= ThisPage %>" method="post" id="FrmCustomData" name="FrmCustomData">
            <% 
		If TotRecord=-1 Then
			TotRecord = 1		'serve per inserimento nyova riga
			row_i = 1
		%>
            <div id="entry<%= row_i %>" class="clonedInput">
              <div class="ui-widget">
                <fieldset>
                  <h5 id="reference" name="reference" class="heading-reference"><strong>Riga #<%= row_i %></strong></h5>
                  <div class="row">
                    <div class="col-sm-6">
                      <input class="input_rh" name="ID1_RigaID" type="hidden" value="0">
                      <label class="label_eti_it" for="RigaEti_it"><img src="/easyAdmin/common/lang/flag_it.png" alt="Italiano" width="20" height="20" class="flag" title="Italiano" /> Etichetta:</label>
                      <input name="ID<%= row_i %>_RigaEti_it" type="text" class="input_eti_it" id="RigaEti_it" value="" size="40">
                    </div>
                    <div class="col-sm-6">
                      <label class="label_val_it" for="RigaVal_it"><img src="/easyAdmin/common/lang/flag_it.png" alt="Italiano" width="20" height="20" class="flag" title="Italiano" /> Valore:</label>
                      <input name="ID<%= row_i %>_RigaVal_it" type="text" class="input_val_it" id="RigaVal_it" value="" size="40">
                    </div>
                  </div>
                  <!--row-->
                  
                  <div class="row">
                    <div class="col-sm-6">
                      <label class="label_eti_en" for="RigaEti_en"><img src="/easyAdmin/common/lang/flag_en.png" alt="English" width="20" height="20" class="flag" title="English" /> Etichetta:</label>
                      <input name="ID<%= row_i %>_RigaEti_en" type="text" class="input_eti_en" id="RigaEti_en" value="" size="40">
                    </div>
                    <div class="col-sm-6">
                      <label class="label_val_en" for="RigaVal_en"><img src="/easyAdmin/common/lang/flag_en.png" alt="English" width="20" height="20" class="flag" title="English" /> Valore:</label>
                      <input name="ID<%= row_i %>_RigaVal_en" type="text" class="input_val_en" id="RigaVal_en" value="" size="40">
                    </div>
                  </div>
                  <!--row-->
                </fieldset>
              </div>
              <!-- end #entry1 -->
              <%
		
		
		
		Else
			For i=0 to TotRecord 
  				row_i = i +1 
		%>
              <div id="entry<%= row_i %>" class="clonedInput">
                <fieldset>
                  <h5 id="reference" name="reference" class="heading-reference"><strong>Riga #<%= row_i %></strong>&nbsp;&nbsp;&nbsp;&nbsp;[ <a href="<%= ThisPage %>?canc=1&SchedaID=<%= SchedaID %>&RigaID=<%= arrRecord(0,i) %><%= Paramback %>">cancella</a> ]</h5>
                  <div class="row">
                    <div class="col-sm-6">
                      <input class="input_rh" name="ID<%= row_i %>_RigaID" type="hidden" value="<%= arrRecord(0,i) %>">
                      <label class="label_eti_it" for="RigaEti_it"><img src="/easyAdmin/common/lang/flag_it.png" alt="Italiano" width="20" height="20" class="flag" title="Italiano" /> Etichetta:</label>
                      <input name="ID<%= row_i %>_RigaEti_it" type="text" class="input_eti_it" id="RigaEti_it" value="<%= arrRecord(1,i) %>" size="40">
                    </div>
                    <div class="col-sm-6">
                      <label class="label_val_it" for="RigaVal_it"><img src="/easyAdmin/common/lang/flag_it.png" alt="Italiano" width="20" height="20" class="flag" title="Italiano" /> Valore:</label>
                      <input name="ID<%= row_i %>_RigaVal_it" type="text" class="input_val_it" id="RigaVal_it" value="<%= arrRecord(2,i) %>" size="40">
                    </div>
                  </div>
                  <!--row-->
                  
                  <div class="row">
                    <div class="col-sm-6">
                      <label class="label_eti_en" for="RigaEti_en"><img src="/easyAdmin/common/lang/flag_en.png" alt="English" width="20" height="20" class="flag" title="English" /> Etichetta:</label>
                      <input name="ID<%= row_i %>_RigaEti_en" type="text" class="input_eti_en" id="RigaEti_en" value="<%= arrRecord(3,i) %>" size="40">
                    </div>
                    <div class="col-sm-6">
                      <label class="label_val_en" for="RigaVal_en"><img src="/easyAdmin/common/lang/flag_en.png" alt="English" width="20" height="20" class="flag" title="English" /> Valore:</label>
                      <input name="ID<%= row_i %>_RigaVal_en" type="text" class="input_val_en" id="RigaVal_en" value="<%= arrRecord(4,i) %>" size="40">
                    </div>
                  </div>
                  <!--row-->
                </fieldset>
              </div>
              <!-- end #entry1 -->
              <% Next 
			End If		'TotRecord
			%>
            </div>
            <!--ui-widget-->
            <div id="addDelButtons">
              <input type="button" class="btn btn-sm btn-light" id="btnAdd" value="Aggiungi riga">
              <input type="button" class="btn btn-sm btn-danger" id="btnDel" value="Rimuovi riga soprastante">
            </div>
            <div class="form-actions text-center">
              <input name="SchedaID" type="hidden" value="<%= SchedaID %>">
              <input name="TotRighe" id="TotRighe" type="hidden" value="<%= TotRecord+1 %>">
              <input name="modifica" type="hidden" value="1">
              <input type="submit" class="btn btn-primary" value="<%= btnsubmit %>">
            </div>
          </form>
          <% End If %>
          <div class="clear"></div>
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> 
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><script>
$(function () {
    $('#btnAdd').click(function () {
        var num     = $('.clonedInput').length, //// how many "duplicatable" input fields we currently have
        newNum  = new Number(num + 1),      //// the numeric ID of the new input field being added
        newElem = $('#entry' + num).clone().attr('id', 'entry' + newNum).fadeIn('slow'); // create the new element via clone(), and manipulate it's ID using newNum value
    	//// manipulate the name/id values of the input inside the new element
        //// H2 - section
        newElem.find('.heading-reference').attr('id', 'ID' + newNum + '_reference').attr('name', 'ID' + newNum + '_reference').html('Riga #' + newNum);
 
 
        //// RigaEti_it - text
        newElem.find('.label_eti_it').attr('for', 'ID' + newNum + '_RigaEti_it');
        newElem.find('.input_eti_it').attr('id', 'ID' + newNum + '_RigaEti_it').attr('name', 'ID' + newNum + '_RigaEti_it').val('');
 
        //// RigaVal_it - text
        newElem.find('.label_val_it').attr('for', 'ID' + newNum + '_RigaVal_it');
        newElem.find('.input_val_it').attr('id', 'ID' + newNum + '_RigaVal_it').attr('name', 'ID' + newNum + '_RigaVal_it').val('');
 		
		 //// RigaEti_en - text
        newElem.find('.label_eti_en').attr('for', 'ID' + newNum + '_RigaEti_en');
        newElem.find('.input_eti_en').attr('id', 'ID' + newNum + '_RigaEti_en').attr('name', 'ID' + newNum + '_RigaEti_en').val('');
 
        //// RigaVal_en - text
        newElem.find('.label_val_en').attr('for', 'ID' + newNum + '_RigaVal_en');
        newElem.find('.input_val_en').attr('id', 'ID' + newNum + '_RigaVal_en').attr('name', 'ID' + newNum + '_RigaVal_en').val('');
		
		
		 //// RigaID - hidden
        newElem.find('.input_rh').attr('id', 'ID' + newNum + '_RigaID').attr('name', 'ID' + newNum + '_RigaID').val('0');
 
    	//// insert the new element after the last "duplicatable" input field
        $('#entry' + num).after(newElem);
        $('#ID' + newNum + '_title').focus();
 	
		$( '#ID' + newNum + '_RigaEti_it').autocomplete({
		source: '/easyStore/custom/CstRigheEti_json.asp',
		minLength: 1,
		select: function( event, ui ) {
		  newElem.find('.input_eti_en').attr('id', 'ID' + newNum + '_RigaEti_en').attr('name', 'ID' + newNum + '_RigaEti_en').val(ui.item.id);
		}
	});
	
	
	
	
    	//// enable the "remove" button
        $('#btnDel').attr('disabled', false);
 		$('#TotRighe').val(newNum);
    	//// change to the max number of times the form can be duplicated
        if (newNum == 999)
        //$('#btnAdd').attr('disabled', true).prop('value', "You've reached the limit");
		$('#btnAdd').attr('disabled', true).prop('value', "Hai raggiunto il massimo di righe che puoi aggiungere.");
    });
 
    $('#btnDel').click(function () {
    	//// confirmation
        //if (confirm("Are you sure you wish to remove this section? This cannot be undone."))
		if (confirm("Sei sicuro di voler rimuovere la riga? l'azione non può essere annullata"))
            {
                var num = $('.clonedInput').length;
                // how many "duplicatable" input fields we currently have
                $('#entry' + num).slideUp('slow', function () {$(this).remove();
                // if only one element remains, disable the "remove" button
                    if (num -1 === 1)
                $('#btnDel').attr('disabled', true);
                // enable the "add" button
                $('#btnAdd').attr('disabled', false).prop('value', "Aggiungi riga");});
            }
        return false;
             //// remove the last element
 
    		//// enable the "add" button
        $('#btnAdd').attr('disabled', false);
    });
    $('#btnDel').attr('disabled', true);
});

//AutoSuggest
$(function() {
	$( "#RigaEti_it").autocomplete({
		source: "/easyStore/custom/CstRigheEti_json.asp",
		minLength: 1,
		select: function( event, ui ) {
		document.FrmCustomData.RigaEti_en.value = ui.item.id;
		}
	});



});
</script> 
<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
