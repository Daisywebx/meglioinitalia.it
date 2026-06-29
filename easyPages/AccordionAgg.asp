<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

Dim TblRifID, UploadID, FotoID
Dim titolo, didascalia, FotoSeo
Dim FotoNome, FotoUrl, FotoZoom
Dim FotoCrop, FotoCropOld, FotoClassSpecial, FotoUpd
DIm FotoGruppo, FotoList
Dim ParamBack
Dim NomeFile, NomeFileFull
Dim NomeFileOrig
Dim FileTipo
Dim NomeFileIco, NomeFileIcoFull
'Dim MaxWidth, MaxHeight
Dim IcoSize, IcoSizeW, IcoSizeH
Dim SliderSize, SliderW, SliderH
Dim FotoDBW, FotoDBH
Dim ProgressiveJpeg
Dim NomeFileZoom, FotoZoomW, FotoZoomH
Dim SQL, rs
Dim SQL2, rs2
Dim objUpload, objFS
Dim UpdTotFile, UpdSizeFile
Dim campo, NomeIcoFull
Dim FotoAlredyUp, strRandom
Dim conta, i

FotoGruppo = 9
azione = "verifica"

Redim titolo(LangMax)
Redim didascalia(LangMax)
Redim FotoSeo(LangMax)

'*** Invio file
CreaObjUpload()

'*** LEGGO i campi form associati ai file (per backpage)
UploadID = FixNumInt(objUpload.Value("UploadID"),0)
ModuloID = FixNumInt(objUpload.Value("ModuloID"),1)
FotoID = FixNumInt(objUpload.Value("FotoID"),0)
FotoList = FixNumInt(objUpload.Value("FotoList"),9999)
FotoNome = objUpload.DecodeUTF8(objUpload.Value("FotoNome"))
FotoUrl = objUpload.DecodeUTF8(objUpload.Value("FotoUrl")) 'ATTENZIONE! senza DecodeUTF8, ho problemi con la codifica di alcuni caratteri (es. accentate) presenti nel nome originale
FotoZoom = objUpload.Value("FotoZoom")
FotoCrop = objUpload.Value("FotoCrop")	
FotoCropOld = objUpload.Value("FotoCropOld")
FotoClassSpecial = objUpload.Value("FotoClassSpecial")
FotoUpd = objUpload.Value("FotoUpd")
FotoAlredyUp = objUpload.Value("FotoAlredyUp")
ParamBack = objUpload.Value("ParamBack")
For i = 1 to LangMax
	If eval("lang"& i)= True Then
		titolo(i) = objUpload.DecodeUTF8(objUpload.Value("titolo"&i))
		didascalia(i) = objUpload.DecodeUTF8(objUpload.Value("didascalia"&i))
		FotoSeo(i) = objUpload.DecodeUTF8(objUpload.Value("FotoSeo"&i))
		If titolo(i)<>"" Then titolo(i) = left(titolo(i),100)
		If didascalia(i)<>"" Then 
			didascalia(i) = replace(didascalia(i),vbcrlf,"§", 1, -1, 0)
			didascalia(i) = RemoveHtmlTag(didascalia(i))
			didascalia(i) = replace(didascalia(i),"§","<br>", 1, -1, 0)
		End If
		If FotoSeo(i)<>"" Then FotoSeo(i) = left(FotoSeo(i),100)
	End If
Next
 
SELECT CASE ModuloID
	Case 1
	TblRifID = "PageID"
	Case 2
	TblRifID = "SchedaID"
	Case 6
	TblRifID = "EventiID"
END SELECT

'verifica dati obbligatori	
If FotoID = 0 Then 
	azione = "inserisci"
Else
	azione = "modifica"
End If
If UploadID = 0 Then	'**** ATTENZIONE! con aspSmartUpload non funziona errorform 
	MsgErrore = "Si &egrave; verificato un errore: Pagina o scheda non indicata.<br>"
	errore = errore + 1
End If 
'If azione="inserisci" AND UpdTotFile=0 AND FotoUrl="" AND FotoNome="" Then
'	'MsgErrore = "Non è stata inviata alcuna foto<br /> Si prega di selezionare un immagine e ripetere l'invio<br>"
'	'errore = errore + 1 
'End If
backPage = "/easyPages/AccordionMod.asp?FotoID="&FotoID&"&"& TblRifID &"="& UploadID &  "&FotoGruppoSel="& FotoGruppo & ParamBack

If FotoCrop = "" OR IsNull(FotoCrop) Then FotoCrop = 0
If FotoClassSpecial = "" OR IsNull(FotoClassSpecial) Then FotoClassSpecial = 0
If FotoZoom="" OR IsNull(FotoZoom) Then FotoZoom = 0
If FotoList="" OR IsNull(FotoList) Then FotoList=9999
If FotoList = 0 Then FotoList = 1

'***Dimensioni Slider
If ModuloID=2 Then
	SliderSize = eval("opzStoreSliderSize" & FotoGruppo)
	IcoSize = eval("opzStoreIcoSize" & FotoGruppo)
Else
	SliderSize = eval("opzNewsSliderSize" & FotoGruppo)
	IcoSize = eval("opzNewsIcoSize" & FotoGruppo)
End If

SliderW = eval("Slider"& SliderSize & "W")
SliderH = eval("Slider"& SliderSize & "H") 
IcoSizeW = eval("Box"& IcoSize & "W")
IcoSizeH = eval("Box"& IcoSize & "H") 

'*** verifica e crea cartella di destinazione
CheckImgPerc()
 
'If azione="modifica" AND (UpdTotFile=0 AND FotoAlredyUp<>"" AND Not IsNUll(FotoAlredyUp)) Then 
'	NomeFile = FotoAlredyUp
'	NomeFileFull = Server.MapPath(modPercFile & NomeFile)
'End If


If UpdTotFile>0 Then
	'*** verifica tipo file
	NomeFile = objUpload.FileName(0)
	If VerificaFileExt(NomeFile, "Images")  = False  Then	 
		MsgErrore = "ATTENZIONE!! Le immagini inviate non rispondono ai requisiti richiesti!<br /> Formato immagine non consentito!<br>"
		errore = errore + 1	
	End If  ''FileTipo
	'*** Leggo l'origine dei file
	If errore = 0 Then
		FotoUrl = "" 		'annullo eventuali URL inserite
		FotoNome = ""		'annullo eventuali URL inserite
		'*** correggo nome file
		NomeFile = left(FixFile(objUpload.NameOnly(0)),30)
		FileTipo = lcase(objUpload.Extension(0))
		strRandom = CreaNumeroRnd(4)
		NomeFile = lcase(UploadID & "_" & NomeFile & "_" & strRandom & "." & FileTipo)
		NomeFileFull = Server.MapPath(modPercFile & NomeFile)
		'*** verifica esistenza file omonimo
		If objFs.FileExists(NomeFileFull) Then 
			objFs.DeleteFile NomeFileFull
		End If
		objUpload.FileSave(NomeFileFull), 0
	End If	'errore=0
End If	'UpdTotFile

'*** Elaborazione immagine (solo se immagine modificata o uploadata)
If errore=0 AND (UpdTotFile>0 OR FotoUrl<>"" OR FotoNome<>"") Then
	'***Foto già presente sul server
	If FotoNome<>"" Then
		FotoUrl = "" 	'annullo eventuali URL inserite
		'*** Leggo l'origine dei file
		NomeFile = FixFile(FotoNome)
		NomeFile = lcase(SchedaID & "_" & NomeFile)
		NomeFileOrig = Server.MapPath(FotoNome)
		NomeFileFull = Server.MapPath(modPercFile & NomeFile)
		'	Response.Write(NomeFileOrig &"//"& NomeFileFull)
		'	Response.End
		If bolEsisteImg(NomeFile)=True Then
			UpdTotFile = 1
			objFs.CopyFile NomeFileOrig, NomeFileFull
		Else
			errore = errore + 1
		End If
	End If
	'*** Foto copiata da URL
	If FotoUrl<>"" Then		
		'MEMO: ImageSaveUrl( sUrlOrig, sPercDest, sPrefixNomeDest ). Comprende anche FileParam
		ImageSaveUrl FotoUrl, modPercFile, SchedaID 	
	Else
		FileParam NomeFileFull, 0	'*** Leggo parametri immagine uploadata
	End if

	'*** zoom
	If errore = 0 Then
		If FotoW>SliderW OR FotoH>SliderH Then 
			FotoZoom = 1
		Else
			FotoZoom = 0
			FotoZoomW = 0
			FotoZoomH = 0
		End If	

		If FotoZoom >0 Then
			NomeFileZoom = replace(NomeFile,".","_z.")
			NomeFileZoom = Server.MapPath(modPercFile & "zoom/"& NomeFileZoom)
			objFs.CopyFile NomeFileFull, NomeFileZoom
			FileRedim NomeFileZoom, MaxZoomW, MaxZoomH, 0, 0
			FileParam NomeFileZoom, 0
			FotoZoomW = FotoW
			FotoZoomH = FotoH
		End If
	End If ' zoom

	'*** genero le miniatura nei vari formati
	MultiIcoCrea NomeFile, CropIco
	
	'*** Slider 
	If cdbl(FotoW)<>cdbl(SliderW) OR cdbl(FotoH)<>cdbl(SliderH) Then
	  FileRedim NomeFileFull, SliderW, SliderH, FotoCrop, FixedImg
	End If	
	FotoDBW = FotoW
	FotoDBH = FotoH
End If
'*** verifica dimensioni immagini (correggo eventuali errori pregressi)
If UpdTotFile=0 AND FotoAlredyUp<>"" Then
	NomeFile = FotoAlredyUp
	NomeFileFull = Server.MapPath(modPercFile & NomeFile)

	NomeFileZoom = replace(NomeFile,".","_z.")
	NomeFileZoom = Server.MapPath(modPercFile & "Zoom/" & NomeFileZoom)
	If objFs.FileExists(NomeFileZoom) Then 
	  FileParam NomeFileZoom,0
	  FotoZoom = 1
	  FotoZoomW = FotoW
	  FotoZoomH = FotoH		
	  
	   '****Correggo ritaglio
	  If FotoCropOld<>FotoCrop AND FotoUpd="1" Then
	  'cancello foto vecchia
	  objFs.DeleteFile NomeFileFull
	  objFs.CopyFile NomeFileZoom, NomeFileFull
	  FileRedim NomeFileFull, SliderW, SliderH, FotoCrop, FixedImg
	End If	
	Else
	  FotoZoom = 0
	  FotoZoomW = 0
	  FotoZoomH = 0	
	  '****Correggo ritaglio
	  FileRedim NomeFileFull, SliderW, SliderH, FotoCrop, FixedImg
	End If
	FileParam NomeFileFull,0
	FotoDBW = FotoW
	FotoDBH = FotoH
End If

'Response.Write(FotoDBW& "<br>")
'Response.Write(FotoDBH& "<br>")
'Response.Write(FotoZoom & "<br>")
'Response.Write(FotoZoomW& "<br>")
'Response.Write(FotoZoomH& "<br>")
'Response.End
'*** AGGIORNA DB
If errore=0 Then
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT * FROM FotoExtra WHERE FotoExtraID ="& FotoID 
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	If rs.EOF Then
		rs.AddNew
		rs(TblRifID) = UploadID
		rs("FotoDataIns") = Now()
	End If
	rs("FotoList") = FotoList
	rs("FotoGruppo") = FotoGruppo
	rs("FotoCrop") = FotoCrop
	rs("FotoClassSpecial") = FotoClassSpecial
	For i = 1 to LangMax
		If eval("lang"& i)= True Then
			If didascalia(i)<>"" Then
				rs("fotod"& suffix(i)) = didascalia(i)
			Else 
				rs("fotod"& suffix(i)) = ""
			End If
			If titolo(i)<>"" Then
				rs("fotot"& suffix(i)) = titolo(i)
			Else 
				rs("fotot"& suffix(i)) = ""
			End If
			If FotoSeo(i)<>"" Then
				rs("FotoSeo"& suffix(i)) = FotoSeo(i)
			Else 
				rs("FotoSeo"& suffix(i)) = ""
			End If
		End If
	Next
	If UpdTotFile>0 OR FotoUrl<>"" Then
		If NomeFile<>"" Then
			rs("Foto") = NomeFile
		End If
		If NomeFileIco<>"" Then
			rs("FotoM") = NomeFileIco
		End If
		
	End If
	If FotoDBH<>"" AND IsNull(FotoDBH)=False Then rs("FotoH") = FotoDBH
	If FotoDBW<>"" AND IsNull(FotoDBW)=False Then rs("FotoW") = FotoDBW
	rs("FotoZoom") = FixNumInt(FotoZoom,0)
	rs("FotoZoomW") = FixNumInt(FotoZoomW,0)
	rs("FotoZoomH") = FixNumInt(FotoZoomH,0)
	rs.Update
	FotoID = rs("FotoExtraID")
	rs.Close
	
	'*** FotoID
	If FotoID="" Then
		SQL = "SELECT FotoExtraID FROM FotoExtra ORDER BY FotoExtraID DESC "
		SQL = SQL & " LIMIT 1 "
		rs.Open SQL, connection
		FotoID = rs("FotoExtraID")
		rs.close
	End If
	'***ricrea numerazione
	i = 0
	SQL = "SELECT FotoExtraID FROM FotoExtra WHERE "& TblRifID &"=" & UploadID
	SQL  = SQL & " AND FotoExtraID<>" & FotoID
	SQL  = SQL & " AND FotoGruppo=" & FotoGruppo
	SQL  = SQL & " ORDER BY FotoGruppo, FotoList" 
	rs.Open SQL, connection
	Set rs2 = Server.CreateObject("ADODB.Recordset")
	Do While Not rs.EOF
		i = i + 1
		If i=cint(FotoList) Then i=i+1
		SQL2 = "UPDATE FotoExtra SET FotoList=" &  i
		SQL2 = SQL2 & " WHERE FotoExtraID=" & rs("FotoExtraID")
		rs2.Open SQL2, connection
		rs.Movenext
	Loop
	SET rs2 = Nothing
	rs.close

	Set rs = Nothing
End If
DestroyObjUpload()
Titolopagina = CDSN & " - upload"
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
<% 
ConnectionChiudi()
'*** Comunicazione di errore
If Err OR errore>0 Then
	RiepilogoErrori()
Else
	Response.Redirect backPage & "#" & FotoID
End If  ''errore>0 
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
<!-- InstanceBeginEditable name="scripting" --><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
