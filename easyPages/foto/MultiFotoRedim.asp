<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If  

ModuloID = FixNumInt(request("ModuloID"),1) 
bcLiv2  = "Operazioni Batch"

TitoloPagina = "Ritaglia/ridimensiona immagini"

Dim RifID, FotoGruppo
Dim NomeFile, NomeFileZoom
Dim NomeFileFull, NomeIcoFull
Dim SliderSize, SliderW, SliderH
Dim FotoZoomW, FotoZoomH
Dim NascondiMenuSxPag, NascondiMenuDxPag
Dim ProgressiveJpeg
Dim SceltaCrop, bolFotoCrop, bolConfirm
DIm bolEnlarge
Dim PageModel, bolAggiungiCarta
Dim objFs
Dim SQL, rs, JoinSQL, selectSQL, cong
Dim conta
Dim i
Dim TabSel
Dim Paramback
Dim valCrop, valEnlarge
Dim percImg, campoID

Tabsel = 4

CategoriaCOD = FixNumInt(Request("CategoriaCOD"),0)
RifID = FixNumInt(Request("ID"),0)
If RifID = 0 AND ModuloID = 1 Then RifID = FixNumInt(Request("PageID"),0)
FotoGruppo = FixNumInt(Request("FotoGruppoSel"),1)
bolConfirm = FixBoolean(request("confirm"))
SceltaCrop = FixNumInt(Request("SceltaCrop"),CropImmagine)
bolEnlarge = FixNumInt(Request("enlarge"),0)
ParamBack = ParamPagina(Request.QueryString, "ID")
ParamBack = ParamPagina(ParamBack, "FotoID")
ParamBack = ParamPagina(ParamBack, "FotoGruppoSel")
ParamBack = ParamPagina(ParamBack, "ModuloID")
If PageModel=11 Then
	bolAggiungiCarta = 0
Else
	bolAggiungiCarta = FixedImg
End If
'***Dimensioni Slider
SliderSize = eval("opzNewsSliderSize" & FotoGruppo)
SliderW = eval("Slider"& SliderSize & "W")
SliderH = eval("Slider"& SliderSize & "H") 
'Response.Write(SliderSize & " SliderSize<br>")
'Response.Write(SliderW & " SliderW<br>")
'Response.Write(SliderH & " SliderH<br>")

SELECT CASE ModuloID
	CASE 2
	percImg = eSImgPerc
	campoID = "SchedaID"

	CASE 3
	percImg = ePperc
	campoID = "PortaleID"
	backpage = "/easyPortal/ePImmaginiMod.asp?PortaleID="

	CASE 6
	percImg = eEvImgPerc
	campoID = "EventiID"

	CASE Else	'Pages
	percImg = eNImgPerc
	campoID = "PageID"
	'***backpage
	If CategoriaCOD>0 AND RifID=0 Then
		backpage = "/easyPages/setup/GestPages.asp?ico=ok&CategoriaCOD=" & CategoriaCOD
	ElseIf RifID>0 Then 
		backpage = "/easyPages/Foto/FotoMod.asp?"& CampoID &"="  
	Else
		backpage = "/easyPages/setup/GestPages.asp"
	End If
END SELECT
backpage = backpage & RifID & "&FotoGruppoSel=" & FotoGruppo & paramback


'*** Filtro
selectSQL = " WHERE FotoGruppo=" & FotoGruppo 
cong = " AND "
If CategoriaCOD<>"0" AND RifID=0 Then
	selectSQL = selectSQL & Cong &" Categoria.CategoriaCOD='"& CategoriaCOD &"'"
	Cong = " AND "
End If
If RifID>0 Then 
	selectSQL = selectSQL & cong & "FotoExtra."& CampoID &"=" & RifID
	Cong = " AND "
End If
If CategoriaCOD<>"0" Then 
	JoinSQL = " FROM (FotoExtra Left JOIN Pages ON FotoExtra.PageID=Pages.PageID) LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
Else
	JoinSQL = " FROM FotoExtra"
End If

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT COUNT(FotoExtraID) AS conta "
SQL = SQL & JoinSQL & selectSQL
' Response.Write(SQL & " 106<br>")
' Response.End
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic
conta = cdbl(rs("conta"))
rs.close
If conta=0 Then errore = errore + 1

If errore=0 AND bolConfirm = True Then
	'**** seleziono foto
	SQL = "SELECT FotoExtraID, Foto, FotoCrop, FotoList"
	SQL = SQL & JoinSQL & selectSQL
	'Response.Write(SQL & " 11<br>")
	'Response.End
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic
	
	Set objFs = Server.CreateObject("Scripting.FileSystemObject")
	Do While Not rs.EOF
	  If rs("Foto")<>"" Then
		  bolFotoCrop = rs("FotoCrop")
		  If SceltaCrop = 2 Then		'mantieni impostazioni DB
		  	valCrop = bolFotoCrop
		  Else
		  	valCrop = SceltaCrop
		  End If
		  
		  If bolEnlarge = 1 Then
		  	If valCrop=0 Then
			  valEnlarge = 4
			Else
			  valEnlarge = 1
			End If
		  Else
		  	valEnlarge = 0
		  End If
		  
		  NomeFile = rs("Foto")
		  If NomeFile<>"" Then
			  '''*** Ricreo / Ridimensiono Foto Extra Da zoom 
			  NomeFileZoom = Server.MapPath(percImg & "zoom/"& replace(NomeFile,".","_z."))
			  NomeFileFull = Server.MapPath(percImg & NomeFile)
			  If objFs.FileExists(NomeFileZoom) Then 
				If objFs.FileExists(NomeFileFull) Then 
					objFs.DeleteFile NomeFileFull
				End If
				objFs.CopyFile NomeFileZoom, NomeFileFull
				FileRedim NomeFileFull, SliderW, SliderH, valCrop, valEnlarge
				FileParam NomeFileFull, 0
				Response.Write("Creato: " & NomeFileFull & "  FotoW: " & FotoW & " FotoH: " & FotoH & "<br />")
				SQL = "UPDATE FotoExtra SET FotoW="& FotoW &", FotoH="& FotoH &" WHERE FotoExtraID=" & rs("FotoExtraID")
				'Response.Write(SQL & "<br>")
				  Connection.Execute SQL
			  Else
				  'Response.Write("<br />File Zoom di: <strong>" & NomeFile & "</strong> non esiste<br />" )
				  'Verifico se la foto "standard" è da ridimensionare
				  FileParam NomeFileFull, 0
				  If FotoW>SliderW OR FotoH>SliderW Then	
					 ' Response.Write("<br />Creo file zoom <br><br>" )
					  FotoZoomW = FotoW
					  FotoZoomH = FotoH
					  objFs.CopyFile NomeFileFull, NomeFileZoom
					  FileRedim NomeFileFull, SliderW, SliderH, 0, 0
					  FileParam NomeFileFull, 0

					  SQL = "UPDATE FotoExtra SET FotoW="& FotoW &", FotoH="& FotoH &", FotoZoom=1, FotoZoomW="& FotoZoomW &", FotoZoomH="& FotoZoomH &" WHERE FotoExtraID=" & rs("FotoExtraID")
					  'Response.Write(SQL & "<br>")
					  Connection.Execute SQL
				  Else		'Aggiorno Info DB
					  FileParam NomeFileFull, 0
					  SQL = "UPDATE FotoExtra SET FotoW="& FotoW &", FotoH="& FotoH &" WHERE FotoExtraID=" & rs("FotoExtraID")
					  'Response.Write(SQL & "<br>")
					  Connection.Execute SQL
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
        <button type="button" onClick="goToURL('parent','<%= backpage %>');return false" class="btn btn-secondary"><i class="fas fa-arrow-left"></i> <%= btnBack %></button></div>
          <% 
		If errore>0 Then
			errorform "Nessuna immagine selezionata", backpage
		Else
		  If bolConfirm = True Then
		  		Response.Write("Operazione completata")
		  Else	' conf = false
%>
            <form action="<%= ThisPage %>" method="post" name="conferma" id="conferma">
              <div class="container">
                <p><br>Stai per ridimensionare una serie di foto: come desideri procedere?<br>
Ti ricordiamo che l'immagine originale (visibile nello zoom), manterrà comunque le proporzioni originali.</p>
                <p><label><input name="enlarge" type="checkbox" value="1" checked>&nbsp;&nbsp;Ingrandisci se troppo piccole (potrebbe deteriorarsi la qualità dell'immagine)</label></p>
                <p><label>
                    <input type="radio" name="SceltaCrop" id="SceltaCrop_0" value="0" <%= checked(CropImmagine,0) %>>
                    <strong>Mantieni proporzione originale</strong> (potrebbero apparire aree vuote ai lati della foto)<br>
Scegliere questa opzione per NASTRO FOTO, MOSAICO, ELENCO VERTICALE</label>
                  <br>
                  <label>
                    <input name="SceltaCrop" type="radio" id="SceltaCrop_1" value="1" <%= checked(CropImmagine,1) %>>
                    <strong>Ritagliarle tutte</strong>, quando necessario, per adattarle all'area di visualizzazione.</label>
                  <br>
                  
                  <label>
                    <input type="radio" name="SceltaCrop" id="SceltaCrop_2" value="2" <%= checked(CropImmagine,2) %>>
                    <strong>Ritagliarle in base alle impostazioni date a ciascuna foto</strong></label>
(opzione <%= etiCrop %>)                 <br>
                </p>
              </div>
            
              <div class="clear"></div>
              <div class="text-center"><br>
                <input name="PageID" type="hidden" value="<%= PageID %>" />
				<input name="ID" type="hidden" value="<%= RifID %>" />
                <input name="FotoGruppoSel" type="hidden" value="<%= FotoGruppo %>" />
                <input name="confirm" type="hidden" value="True" />
				<input type="hidden" name="ModuloID" value="<%= ModuloID %>" />
                <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
                <button type="button" class="btn btn-secondary" onClick="goToURL('parent','<%= backpage %>');return false"><%= btnBack %></button>
                <button class="btn btn-warning" type="submit"><%= EtiRicrea %></button>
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