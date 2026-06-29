<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If  

ModuloID = 2 
bcLiv2  = "Operazioni Batch"

TitoloPagina = "Ritaglia/ridimensiona immagini"

Dim SchedaID, FotoGruppo
Dim NomeFile, NomeFileZoom
Dim NoSize
Dim NomeFileFull, NomeIcoFull
Dim SliderSize, SliderW, SliderH
Dim FotoZoomW, FotoZoomH
Dim NascondiMenuSxPag, NascondiMenuDxPag
Dim ProgressiveJpeg
Dim SceltaCrop, bolFotoCrop, bolConfirm
Dim objFs
Dim SQL, rs, JoinSQL, selectSQL, cong
Dim conta
Dim i
Dim TabSel
Dim Paramback

Tabsel = 4
'On Error Resume Next

CategoriaID = FixNumInt(Request("CategoriaID"),0)
SchedaID = FixNumInt(Request("SchedaID"),0)
FotoGruppo = FixNumInt(Request("FotoGruppoSel"),1)
NoSize = FixNumInt(Request("NoSize"),0)
bolConfirm = FixBoolean(request("confirm"))
SceltaCrop = FixNumInt(Request("SceltaCrop"),CropImmagine)
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "FotoID")
ParamBack = ParamPagina(ParamBack, "FotoGruppoSel")

'***Dimensioni Slider
SliderSize = eval("opzStoreSliderSize" & FotoGruppo)
SliderW = eval("Slider"& SliderSize & "W")
SliderH = eval("Slider"& SliderSize & "H") 
'Response.Write(SliderSize & " SliderSize<br>")
'Response.Write(SliderW & " SliderW<br>")
'Response.Write(SliderH & " SliderH<br>")

'***backpage
If CategoriaID>0 Then
	backpage = "/easyStore/setup/GestStore.asp?ico=ok&CategoriaID=" & CategoriaID
ElseIf SchedaID>0 Then 
		backpage = "/easyStore/Foto/FotoMod.asp?SchedaID=" & SchedaID & "&FotoGruppoSel=" & FotoGruppo & paramback
Else
	backpage = "/easyStore/setup/GestStore.asp"
End If


'*** Filtro
selectSQL = " WHERE FotoGruppo=" & FotoGruppo
cong = " AND "
If CategoriaID>0 Then
	selectSQL = selectSQL & Cong &" CategoriaID="& CategoriaID 
	Cong = " AND "
End If
If SchedaID>0 Then 
	selectSQL = selectSQL & Cong & "FotoExtra.SchedaID=" & SchedaID
	Cong = " AND "
End If
If NoSize=1 Then
	selectSQL = selectSQL & Cong & "(FotoExtra.FotoW=0 OR FotoExtra.FotoH=0)" 
	Cong = " AND "
End If
If CategoriaID=0 AND SchedaID=0 AND NoSize = 0 Then
	selectSQL = selectSQL & Cong & " Datediff(FotoExtra.FotoDataMod,Now())<0"
	Cong = " AND "
End If
JoinSQL = " FROM FotoExtra LEFT JOIN CatSchede ON FotoExtra.SchedaID=CatSchede.SchedaID"

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT COUNT(FotoExtraID) AS conta "
SQL = SQL & JoinSQL & selectSQL
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic
conta = cdbl(rs("conta"))
rs.close
If conta=0 Then errore = errore + 1

If errore=0 AND bolConfirm = True Then
	'**** seleziono foto
	SQL = "SELECT FotoExtraID, Foto, FotoCrop, FotoList"
	SQL = SQL & JoinSQL & selectSQL
	'Response.Write(SQL & " 95<br>")
	'Response.End
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic
	
	Set objFs = Server.CreateObject("Scripting.FileSystemObject")
	Do While Not rs.EOF
	  If rs("Foto")<>"" Then
		bolFotoCrop = rs("FotoCrop")
		NomeFile = rs("Foto")
		If NomeFile<>"" Then
		  '''*** Ricreo / Ridimensiono Foto Extra Da zoom 
		   NomeFileZoom = eSImgPerc & "orig/"& NomeFile
			If bolEsisteImg(NomeFileZoom) = False Then 
				NomeFileZoom = Server.MapPath(eSImgPerc & "zoom/"& replace(NomeFile,".","_z."))
			Else
				NomeFileZoom = Server.MapPath(NomeFileZoom)
			End If
		  NomeFileFull = Server.MapPath(eSImgPerc & NomeFile)
		  If objFs.FileExists(NomeFileZoom) Then 
			  If objFs.FileExists(NomeFileFull) Then 
				  objFs.DeleteFile NomeFileFull
			  End If
			  objFs.CopyFile NomeFileZoom, NomeFileFull
			  If SceltaCrop<2 Then
				  FileRedim NomeFileFull, SliderW, SliderH, SceltaCrop, FixedImg
				  'Response.Write NomeFileFull& "//" & SliderW & "//" & SliderH & "//" & SceltaCrop & "//" & FixedImg & "<br>"

			  Else
				  FileRedim NomeFileFull, SliderW, SliderH, bolFotoCrop, FixedImg		'impostazioni da DB
			  End If
			  FileParam NomeFileFull, 0
			  Response.Write("Creato: " & NomeFileFull & "  FotoW: " & FotoW & " FotoH: " & FotoH & "<br />")
			  SQL = "UPDATE FotoExtra SET FotoW="& FotoW &", FotoH="& FotoH &" WHERE FotoExtraID=" & rs("FotoExtraID")
			  'Response.Write(SQL & "<br>")
			  Connection.Execute SQL
		  Else
			  Response.Write("<br />File Zoom di: <strong>" & NomeFile & "</strong> non esiste<br />" )
			  'Verifico se la foto "standard" è da ridimensionare
			  FileParam NomeFileFull, 0
			  If FotoW>SliderW OR FotoH>SliderW Then	
				  Response.Write("<br />Creo file zoom <br><br>" )
				  FotoZoomW = FotoW
				  FotoZoomH = FotoH
				  objFs.CopyFile NomeFileFull, NomeFileZoom
				  FileRedim NomeFileFull, SliderW, SliderH, 0, 0
				  FileParam NomeFileFull, 0
				  
				  SQL = "UPDATE FotoExtra SET FotoW="& FotoW &", FotoH="& FotoH &", FotoZoom=1, FotoZoomW="& FotoZoomW &", FotoZoomH="& FotoZoomH &" WHERE FotoExtraID=" & rs("FotoExtraID")
				  Response.Write(SQL & "<br>")
				  Connection.Execute SQL
			  Else		'Aggiorno Info DB
				  FotoW = 0
				  FileParam NomeFileFull, 0
				  
				  If FotoW<>0 Then 
					SQL = "UPDATE FotoExtra SET FotoW="& FotoW &", FotoH="& FotoH &" WHERE FotoExtraID=" & rs("FotoExtraID")
					'Response.Write(SQL & "<br>")
					Connection.Execute SQL
				  End If
			  End If
			  
		  End If
		End If	''NomeFile
	  End If
	  rs.MoveNext
	Loop
	Set objFs = Nothing
	rs.Close
End If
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
        <button type="button" onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-light"><i class="fas fa-arrow-left"></i> <%= btnBack %></button></div>
          <% 
		If errore>0 Then
			errorform "Nessuna immagine selezionata", backpage
		Else
		  If bolConfirm = True Then
		  		Response.Write("Operazione completata")
		  Else	' conf = false
%>
            <form action="<%= ThisPage %>" method="post" name="conferma" id="conferma">
              <div style="width:60%; margin:0 auto;">
                <p><br>
                  Stai per ottimizzare una serie di più immagini: come desideri procedere?<br>
                Ricorda che:<br>
                La foto ingrandita (lo zoom) <strong>non verrà in alcun modo modificata, </strong>sia nelle dimensioni che nell'inquadrura (verticale od orizzontale).<br>
                <strong>Area immagine</strong> = è la &quot;cornice grafica che contiene la foto&quot; ed è di proporzioni e dimensioni definite nel layout del sito</p>
                <p>
                  <label>
                    <input name="SceltaCrop" type="radio" id="SceltaCrop_1" value="1" <%= checked(CropImmagine,1) %>>
                    <strong>Adatta  all'area immagine</strong> : potrebbe tagliare alcune parti della foto se necessario</label>
                  <label>.</label>
                  <br>
                  <label>
                    <input type="radio" name="SceltaCrop" id="SceltaCrop_0" value="0" <%= checked(CropImmagine,0) %>>
                    <strong>Mantieni le proporzioni originali </strong>all'interno dell'area immagine<strong>:</strong>potrebbe mostrare spazi bianchi intorno alla foto. </label>
                  <br>
                  <label>
                    <input type="radio" name="SceltaCrop" id="SceltaCrop_2" value="2" <%= checked(CropImmagine,2) %>>
                    <strong>Elabora le immagini</strong> sulla base delle <strong>singole impostazioni effettuate</strong> nell'elenco immagini</label>
                  .<br>
                </p>
              </div>
            
    
              <div class="text-center"><br>
                <input name="SchedaID" type="hidden" value="<%= SchedaID %>" />
                <input name="FotoGruppoSel" type="hidden" value="<%= FotoGruppo %>" />
                 <input name="Nosize" type="hidden" value="<%= Nosize %>" />
                  <input name="CategoriaID" type="hidden" value="<%= CategoriaID %>" />
                <input name="confirm" type="hidden" value="True" />
                <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
                <button type="button" class="btn btn-secondary" onClick="goToURL('parent','<%= backpage %>');return false"><%= btnBack %></button>
                <button class="btn btn-warning" type="submit"><%= btnsubmit %></button>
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
<!-- InstanceBeginEditable name="scripting" --><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<% 
If err=0 AND bolconfirm=True Then
 Response.Redirect backpage
End If
%>