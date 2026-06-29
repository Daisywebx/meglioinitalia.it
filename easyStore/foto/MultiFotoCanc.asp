<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If  

ModuloID = FixNumInt(request("ModuloID"),1) 
bcLiv2  = "Operazioni Batch"

TitoloPagina = "Cancellazione multipla immagini"

Dim SchedaID, FotoGruppo, CBCancellaz
DIm FotoID, Foto, FotoM
Dim NomeFile, NomeFileZoom
Dim arrRecord, TotRecord
Dim arrFotoCanc, TotFotoCanc, i_fotocanc
Dim bolConfirm, stringa
Dim objFs
Dim SQL, rs, JoinSQL, selectSQL, cong
Dim SQL2
Dim conta, TotFilexCanc
Dim i
Dim TabSel
Dim Paramback

Tabsel = 4
'On Error Resume Next

CategoriaID = FixNumInt(Request("CategoriaID"),0)
SchedaID = FixNumInt(Request("SchedaID"),0)
FotoGruppo = FixNumInt(Request("FotoGruppoSel"),1)
CBCancellaz = Trim(Request("CBCancellaz"))
bolConfirm = FixBoolean(request("confirm"))
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "FotoID")
ParamBack = ParamPagina(ParamBack, "FotoGruppoSel")

'*** selezione per Cancellazione
If CBCancellaz<>"" Then
	arrFotoCanc = split(CBCancellaz,",",-1,1)
	TotFotoCanc = UBound(arrFotoCanc)
	For each i_fotocanc in arrFotoCanc
		If stringa<>"" Then 
			stringa = stringa & " or "
		End If
		stringa = stringa & "FotoExtraID=" & i_fotocanc
	Next
Else
	If SchedaID>0 Then stringa = "FotoExtra.SchedaID=" & SchedaID
End If

'***backpage
If CategoriaID>0 Then
	backpage = "/easyStore/setup/GestStore.asp?ico=ok&CategoriaID=" & CategoriaID
ElseIf SchedaID>0 Then 
	backpage = "/easyStore/Foto/FotoMod.asp?SchedaID=" & SchedaID & paramback
Else
	backpage = "/easyStore/setup/GestPages.asp"
End If

'*** Filtro
If FotoGruppo>0 Then
	selectSQL = " WHERE FotoExtra.FotoGruppo=" & FotoGruppo
	cong = " AND "
Else
	cong = " WHERE "
End If
If CategoriaID>0 Then
	selectSQL = selectSQL & Cong &" CategoriaID="& CategoriaID 
	Cong = " AND "
End If
If SchedaID>0 Then 
	selectSQL = selectSQL & Cong & "FotoExtra.SchedaID=" & SchedaID
	Cong = " AND "
End If
JoinSQL = " FROM FotoExtra LEFT JOIN CatSchede ON FotoExtra.SchedaID=CatSchede.SchedaID"

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT COUNT(FotoExtraID) AS conta "
SQL = SQL & JoinSQL & selectSQL
'Response.Write(SQL & " 70<br>")
'Response.End
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic
conta = cdbl(rs("conta"))
rs.close
If conta=0 Then errore = errore + 1

If errore=0 Then
	If bolConfirm = True AND stringa<>"" Then
		'**** filtro le foto selezionate
		SQL = "SELECT FotoExtraID, Foto FROM FotoExtra WHERE "& stringa& " ORDER BY FotoGruppo, FotoList"
		'Response.Write(SQL & " 87<br>")
		'Response.End
		rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
		If not rs.Eof Then
			arrRecord = rs.GetRows()
			TotRecord = ubound(arrRecord, 2)
		Else
			TotRecord = -1
		End If
		rs.Close
 
		For i=0 To TotRecord
			FotoID = arrRecord(0,i)
			NomeFile = arrRecord(1,i)
'			'***conto le ricorrenze del file nella tabella per decidere quali foto cancellare
			TotFilexCanc = ContaRicorrenze ("fotoextra", "Foto", NomeFile)

			If TotFilexCanc <= 1 Then 
				MultiFileCanc eSImgPerc, NomeFile 	
			End If	
		Next
		
		SQL = "UPDATE `catProdotti` set FotoExtraID=0 WHERE " & stringa
		Connection.Execute SQL
		
		'''*** Ricreo la numerazione 
		SQL = "SELECT FotoExtraID, FotoGruppo FROM FotoExtra WHERE SchedaID=" & SchedaID
		SQL  = SQL & " ORDER BY FotoGruppo, FotoList, Foto"
		'Response.Write(SQL & " 120<br>")
		rs.Open SQL, Connection
		i = 0
		FotoGruppo = 0
		Do While Not rs.EOF
			If FotoGruppo<>rs("FotoGruppo") Then
				FotoGruppo = rs("FotoGruppo")
				i = 1
			Else
				i = i + 1
			End if
			SQL2 = "UPDATE FotoExtra SET FotoList=" &  i
			SQL2 = SQL2 & " WHERE FotoExtraID=" & rs("FotoExtraID")
			'Response.Write(SQL2 & " 134<br>")
			Connection.Execute SQL2	
			rs.Movenext
		Loop
		rs.close
		'cancello record da FotoExtra
		SQL = "DELETE "& strcanc &" FROM FotoExtra WHERE " & stringa
		'Response.Write(SQL & " 92<br>")
		rs.Open SQL, Connection
'		'*** Aggiorna FotoTot
'		SQL = "UPDATE CatSchede set SchFotoTot=" & i &" WHERE SchedaID="& SchedaID
'		Connection.Execute SQL
	Else
	  '**** seleziono TUTTE le foto per la scelta
	  SQL = "SELECT FotoExtraID, Foto"
	  SQL = SQL & JoinSQL & selectSQL & " ORDER BY FotoGruppo, FotoList"
	  'Response.Write(SQL & " 81<br>")
	  'Response.End
	  rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	  If not rs.Eof Then
		  arrRecord = rs.GetRows()
		  TotRecord = ubound(arrRecord, 2)
	  Else
		  TotRecord = -1
	  End If
	  rs.Close
	End If 	'bolconfirm
End If 'errore =0
Set rs = Nothing
Connection.Close
Set Connection = Nothing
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
      <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
        <div class="tab-content">
          <div class="float-end">
            <button type="button" onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-light"><i class="fas fa-arrow-left"></i> <%= btnBack %></button>
          </div>
          <% 
		If errore>0 Then
			errorform "Nessuna immagine trovata", backpage
		Else
		  If bolConfirm = True Then
		  		Response.Write("Operazione completata")
		  Else	' conf = false
%>
          <form action="<%= ThisPage %>" method="post" name="conferma" id="conferma">
            <div class="clearfix">
              <p>Seleziona le foto che desideri cancellare</p>
              <br>
              <div class="alert alert-danger">
                <p><%= msgOperazioneIrreversibile %></p>
              </div>
              <table id="ElencoFoto" class="table table-bordered">
                <tr>
                  <th class="text-center"><input name="chk[]" type="checkbox" title="<%= etiSelezionaTutto %>" onchange="checkAll(this)" value="20"  data-bs-toggle="tooltip"></th>
                  <th>&nbsp;</th>
                  <th>Nome file</th>
                  <th class="text-center"><%= etiPreview %></th>
                </tr>
                <%  
		For i=0 To TotRecord 
			NomeFile = arrRecord(1,i)
		%>
                <tr>
                  <td class="text-center"><input name="CBCancellaz" type="checkbox" value="<%= arrRecord(0,i) %>"></td>
                  <td><strong><%= arrRecord(0,i) %></strong></td>
                  <td><%= ModPercFile & NomeFile %></td>
                  <td><img src="<%= ModPercFile & NomeFile %>" style="max-width:120px; height:auto;" class="img-fluid"></td>
                </tr>
                <% Next %>
              </table>
            </div>
            <div class="clear"></div>
            <div class="text-center"><br>
              <input name="SchedaID" type="hidden" value="<%= SchedaID %>" />
              <input name="confirm" type="hidden" value="True" />
              <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
              <button type="button" class="btn btn-secondary" onClick="goToURL('parent','<%= backpage %>');return false"><%= btnBack %></button>&nbsp; &nbsp; &nbsp;
              <button class="btn btn-danger" type="submit"><%= BtnCancella %></button>
            </div>
          </form>
          <%
			End If	' conf True/False
	End If		'errore=0
%>
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><script>
function checkAll(ele) {
     var checkboxes = document.getElementsByTagName('input');
     if (ele.checked) {
         for (var i = 0; i < checkboxes.length; i++) {
             if (checkboxes[i].type == 'checkbox') {
                 checkboxes[i].checked = true;
             }
         }
     } else {
         for (var i = 0; i < checkboxes.length; i++) {
             console.log(i)
             if (checkboxes[i].type == 'checkbox') {
                 checkboxes[i].checked = false;
             }
         }
     }
 }
</script><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<% 
If err=0 AND bolconfirm=True Then
 Response.Redirect backpage
End If
%>