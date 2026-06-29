<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<% 
'*** REV Silvia 2019-02-12 (correz e rimoz exif)
'*** REV SILVIA 2019-09-25 (salvataggio foto originale)
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = 1
bcLiv2 = etiGestione & " " & lPagina
bclink = "/easyPages/PagesElenco.asp"


Dim FotoID
Dim titolo, FotoSubT, didascalia, FotoSeo, FotoVisibilita
Dim FotoNome, FotoUrl, FotoZoom, FotoUpd
Dim FotoTxt(3), etiFotoTxt(3)
Dim PageGallery, FileTipo
Dim FotoGruppo, FotoList
Dim ParamBack
Dim NomeFile, NomeFileFull
Dim NomeFileIco, NomeFileIcoFull
Dim objUpload, objFS
Dim UpdTotFile, UpdSizeFile
Dim MaxWidth, MaxHeight
Dim SliderSize , SliderW, SliderH
Dim IcoSize, IcoSizeW, IcoSizeH
Dim FotoDBW, FotoDBH, FileZoomSize, ProgressiveJpeg
Dim SQL, rs, SQL2, rs2
Dim FotoCrop, FotoCropOld, FotoAlredyUp
Dim NomeFileZoom, FotoZoomW, FotoZoomH
Dim NomeFileOrig, FotoOrigW, FotoOrigH
Dim strRandom
Dim i
Dim NomeFileAnteprima, cnt
Dim ContaFoto
Dim CallToAction, FotoClassSpecial
Dim FotoExtraLink, FotoExtraLinkTarget

Redim titolo(LangMax)
Redim FotoSubT(LangMax)
Redim didascalia(LangMax)
Redim FotoSeo(LangMax)
Redim FotoVisibilita(LangMax)
ReDim CallToAction(LangMax)

azione = "verifica"

'*** Invio file
CreaObjUpload()

'*** LEGGO i campi form associati ai file
PageID = FixNumInt(objUpload.Value("PageID"),0)
FotoID = FixNumInt(objUpload.Value("FotoID"),0)
FotoNome = objUpload.Value("FotoNome")
FotoAlredyUp = objUpload.Value("FotoAlredyUp")
FotoUrl = objUpload.Value("FotoUrl")
FotoList = FixNumInt(objUpload.Value("FotoList"),9999)
FotoGruppo = FixNumInt(objUpload.Value("FotoGruppo"),1)
FotoZoom = objUpload.Value("FotoZoom")
FotoCrop = FixNumInt(objUpload.Value("FotoCrop"),0)	
FotoCropOld = objUpload.Value("FotoCropOld")
FotoUpd = objUpload.Value("FotoUpd")
ParamBack = objUpload.Value("ParamBack")
TitoloPagina = objUpload.Value("TitoloPagina")
PageGallery = objUpload.Value("PageGallery") 
FotoExtraLink = objUpload.Value("FotoExtraLink")
FotoExtraLinkTarget = objUpload.Value("FotoExtraLinkTarget")
FotoClassSpecial = objUpload.Value("FotoClassSpecial")
FotoTxt(1) = Fixtesto(objUpload.Value("FotoTxt1"))
FotoTxt(2) = FixTesto(objUpload.Value("FotoTxt2"))
FotoTxt(3) = FixTesto(objUpload.Value("FotoTxt3"))
If FotoClassSpecial<>"" Then FotoClassSpecial = Replace(FotoClassSpecial,", ","")
If FotoClassSpecial<>"" Then FotoClassSpecial = Replace(FotoClassSpecial," ","")
FotoClassSpecial = FixNumInt(FotoClassSpecial, 100)
For i = 1 to LangMax
	If eval("lang"& i)= True Then
		titolo(i) = objUpload.DecodeUTF8(objUpload.Value("titolo"&i))
		FotoSubT(i) = objUpload.DecodeUTF8(objUpload.Value("FotoSubT"&i))
		didascalia(i) = objUpload.DecodeUTF8(objUpload.Value("didascalia"&i))
		FotoSeo(i) = objUpload.DecodeUTF8(objUpload.Value("FotoSeo"&i))
		FotoVisibilita(i) = objUpload.Value("FotoVisibile"& suffix(i))
		If ModMultiLingua=True AND (FotoVisibilita(i)="" OR IsNull(FotoVisibilita(i))) Then 
		  FotoVisibilita(i) = "0"
	  Else
		  FotoVisibilita(i) = "1"
	  End If
	  CallToAction(i) = objUpload.DecodeUTF8(objUpload.Value("CallToAction"&i))
	End If
Next

'*** verifica i dati
If FotoID = 0 Then 
	azione="inserisci"
Else
	azione="modifica"
End If

'*** Dati obbligatori
If PageID=0 Then	'**** ATTENZIONE! con aspSmartUpload non funziona errorform 
	MsgErrore = "Si &egrave; verificato un errore: Pagina non indicata.<br>"
	errore = errore + 1
End If 
If azione="inserisci" AND UpdTotFile=0 AND FotoUrl="" AND FotoNome="" Then
	MsgErrore = "Non è stata inviata alcuna foto<br /> Si prega di selezionare un immagine e ripetere l'invio<br>"
	errore = errore + 1 
End If

For i = 1 to LangMax
	If eval("lang"& i)= True Then
		If titolo(i)<>"" Then titolo(i) = left(titolo(i),100)
		
		If FotoSubT(i)<>"" Then FotoSubT(i) = left(FotoSubT(i),100)
		
		If didascalia(i)<>"" Then didascalia(i) = didascalia(i)
		If FotoSeo(i)<>"" Then FotoSeo(i) = left(FotoSeo(i),150)
	End If
Next

If PageGallery = "" OR IsNull(PageGallery) Then PageGallery = PageGalleryPred
PageGallery = cint(PageGallery)
If FotoCrop = "" OR IsNull(FotoCrop) Then FotoCrop = 0
If FotoZoom = "" OR IsNull(FotoZoom) Then FotoZoom = NewsSlideZoom
ParamBack = ParamPagina(ParamBack,"FotoID")
ParamBack = ParamPagina(ParamBack, "PageID")
ParamBack = ParamPagina(ParamBack, "FotoGruppo")
ParamBack = ParamPagina(ParamBack, "FotoGruppoSel")
backPage = "/easyPages/Foto/FotoMod.asp?pageid="& PageID & "&FotoGruppoSel=" & FotoGruppo& ParamBack

'*** parametri immagini
SliderSize = eval("opzNewsSliderSize" & FotoGruppo)
SliderW = eval("Slider"& SliderSize & "W")
SliderH = eval("Slider"& SliderSize & "H") 
IcoSize = eval("opzStoreIcoSize" & FotoGruppo)
IcoSizeW = eval("Box"& IcoSize & "W")
IcoSizeH = eval("Box"& IcoSize & "H") 

'*** verifica e crea cartella di destinazione
CheckImgPerc()

If azione="modifica" AND (UpdTotFile=0 AND FotoAlredyUp<>"" AND Not IsNUll(FotoAlredyUp)) Then 
	NomeFile = FotoAlredyUp
	NomeFileFull = Server.MapPath(modPercFile & NomeFile)
End If
If UpdTotFile>0 Then
	'*** verifica tipo file
	NomeFile = objUpload.FileName(0)
	If VerificaFileExt(NomeFile, "Images")  = False Then	 
		MsgErrore = "ATTENZIONE!! Le immagini inviate non rispondono ai requisiti richiesti!<br /> Formato immagine non consentito!<br>"
		errore = errore + 1	
	End If  ''FileTipo
	'*** Leggo l'origine dei file
	If errore = 0 Then
		FotoUrl = "" 		'annullo eventuali URL inserite
		FotoNome = ""		'annullo eventuali URL inserite
		'*** correggo nome file
		NomeFile = FixFile(objUpload.NameOnly(0))
		FileTipo = lcase(objUpload.Extension(0))
		strRandom = CreaNumeroRnd(4)
		'NomeFile = lcase(PageID & "_" & NomeFile & "_" & strRandom & "." & FileTipo)
		NomeFile = lcase(PageID & "_" & NomeFile & "." & FileTipo)

		'*** salvo il file originale senza modificarlo
		NomeFileOrig = Server.MapPath(modPercFile & "orig/" & NomeFile)
		NomeFileFull = NomeFileOrig
		
		' verifica esistenza file omonimo
		If objFs.FileExists(NomeFileFull) Then 
			objFs.DeleteFile NomeFileFull
		End If

		objUpload.FileSave(NomeFileFull), 0

		'*** corregge orientamento e rimuove exif
		ImageOrientation(modPercFile & "orig/" & NomeFile)
		
		FileRedim NomeFileFull, 2560, 2560, 0, 0	'4k
	End If	'errore=0
Else	'immagine modificata o uploadata
	'***Foto già presente sul server
	If FotoNome<>"" Then
		FotoUrl = "" 	'annullo eventuali URL inserite
		'*** Leggo l'origine dei file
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
	End if
End If	'UpdTotFile

If UpdTotFile = 0 AND FotoNome="" AND FotoUrl="" AND FotoAlredyUp="" Then 
	errore = errore + 1
	MsgErrore = "Nessun file inviato"
End If

'*** Elaborazione immagine (solo se immagine modificata o uploadata)
If errore=0 AND UpdTotFile>0 Then
	FileParam NomeFileOrig, 0 
	FotoOrigW = FotoW
	FotoOrigH = FotoH	'*** Leggo parametri immagine uploadata	
	
	'*** zoom
	If FotoOrigW>SliderW OR FotoOrigH>SliderH Then 
	  FotoZoom = 1
	  NomeFileZoom = replace(NomeFile,".","_z.")
	  NomeFileZoom = Server.MapPath(modPercFile & "zoom/"& NomeFileZoom)
	  objFs.CopyFile NomeFileOrig, NomeFileZoom
	  
	  FileRedim NomeFileZoom, MaxZoomW, MaxZoomH, 0, 0
	  FileParam NomeFileZoom, 0
	  FotoZoomW = FotoW
	  FotoZoomH = FotoH
	  FileZoomSize = FileSize 
	Else
		FotoZoom = 0
		FotoZoomW = 0
		FotoZoomH = 0
	End If	

	'*** file standard /slider
	NomeFileFull = Server.MapPath(modPercFile & NomeFile)
	'*** verifica esistenza file omonimo
	If objFs.FileExists(NomeFileFull) Then 
		objFs.DeleteFile NomeFileFull
	End If
	objFs.CopyFile NomeFileOrig, NomeFileFull
	If FotoOrigW<>cdbl(SliderW) OR FotoOrigH<>cdbl(SliderH) Then
	  FileRedim NomeFileFull, SliderW, SliderH, FotoCrop, FixedImg
	End If	
	FotoDBW = FotoW
	FotoDBH = FotoH

	'*** genero le miniatura nei vari formati
	MultiIcoCrea NomeFile, CropIco
End If

'*** verifica dimensioni immagini (correggo eventuali errori pregressi)
If errore=0 AND UpdTotFile=0 AND FotoUpd = "1" Then
	NomeFile = FotoAlredyUp
	NomeFileOrig = modPercFile & "orig/"& NomeFile
	NomeFileFull = Server.MapPath(modPercFile & NomeFile)
	
	NomeFileZoom = replace(NomeFile,".","_z.")
	NomeFileZoom = Server.MapPath(modPercFile & "zoom/" & NomeFileZoom)
	If objFs.FileExists(NomeFileZoom) Then 
	  FileParam NomeFileZoom,0
	  FotoZoom = 1
	  FotoZoomW = FotoW
	  FotoZoomH = FotoH
	  FileZoomSize = FileSize 		
	 
	  '****Correggo ritaglio
	 If FotoCropOld<>FotoCrop OR FotoUpd="1" Then
		'cancello foto vecchia
		objFs.DeleteFile NomeFileFull
		If bolEsisteImg(NomeFileOrig)=True Then
			objFs.CopyFile Server.MapPath(NomeFileOrig), NomeFileFull
		Else
			objFs.CopyFile NomeFileZoom, NomeFileFull
		End If
		FileRedim NomeFileFull, SliderW, SliderH, FotoCrop, FixedImg
	  End If
	Else
	  FotoZoom = 0
	  FotoZoomW = 0
	  FotoZoomH = 0	
	  '****Correggo ritaglio
	  FileRedim NomeFileFull, SliderW, SliderH, FotoCrop, FixedImg
	End If
	FileParam NomeFileFull, 0
	FotoDBW = FotoW
	FotoDBH = FotoH
End If
DestroyObjUpload()

'*** AGGIORNA DB
If errore=0 Then
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT * FROM FotoExtra WHERE FotoExtraID ="& FotoID 
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic
	If rs.EOF Then
		rs.AddNew
		rs("PageID") = PageID
		rs("FotoDataIns") = Now()
	End If
	rs("FotoList") = FotoList
	rs("FotoGruppo") = FotoGruppo
	rs("FotoCrop") = FotoCrop
	If NomeFile<>"" Then
		rs("Foto") = NomeFile
	End If
	If NomeFileIco<>"" Then
		rs("FotoM") = NomeFileIco
	End If
	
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
			If FotoSubT(i)<>"" Then
			  rs("FotoSubT"& suffix(i)) = FotoSubT(i)
			Else 
				rs("FotoSubT"& suffix(i)) = ""
			End If	
			If FotoSeo(i)<>"" Then
				rs("FotoSeo"& suffix(i)) = FotoSeo(i)
			Else 
				rs("FotoSeo"& suffix(i)) = ""
			End If
			rs("FotoVisibile"& suffix(i)) = FotoVisibilita(i)
			If CallToAction(i)<>"" Then
				rs("CallToAction"& suffix(i)) = Fixtesto(CallToAction(i))
			Else
				rs("CallToAction"& suffix(i)) = ""
			End If
		End If
	Next
	If FotoExtraLink<>"" Then
		rs("FotoUrl") = Fixtesto(left(FotoExtraLink, 150)) 
	Else
		rs("FotoUrl") = ""
	End If
	If FotoTxt(1)<>"" Then
		rs("FotoTxt1") = Fixtesto(left(FotoTxt(1), 150)) 
	Else
		rs("FotoTxt1") = ""
	End If
	If FotoTxt(2)<>"" Then
		rs("FotoTxt2") = Fixtesto(left(FotoTxt(2), 150)) 
	Else
		rs("FotoTxt2") = ""
	End If
	If FotoTxt(3)<>"" Then
		rs("FotoTxt3") = Fixtesto(left(FotoTxt(3), 150)) 
	Else
		rs("FotoTxt3") = ""
	End If


	
	If FotoExtraLinkTarget<>"" Then
		rs("FotoUrlTarget") = FotoExtraLinkTarget
	Else
		rs("FotoUrlTarget") = 0
	End If
	rs("FotoClassSpecial") = FotoClassSpecial
	If FotoDBH<>"" AND IsNull(FotoDBH)=False Then rs("FotoH") = FotoDBH
	If FotoDBW<>"" AND IsNull(FotoDBW)=False Then rs("FotoW") = FotoDBW
	If FileSize>0 Then rs("FotoSize") = FileSize
	If FileZoomSize>0 Then rs("FotoZoomSize") = FileZoomSize
	If UpdTotFile>0 OR FotoUpd = "1" Then
	  rs("FotoZoom") = FotoZoom
	  rs("FotoZoomW") = FotoZoomW
	  rs("FotoZoomH") = FotoZoomH
	End If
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
	SQL = "SELECT FotoExtraID FROM FotoExtra WHERE PageID=" & PageID
	SQL  = SQL & " AND FotoExtraID<>" & FotoID
	SQL  = SQL & " AND FotoGruppo=" & FotoGruppo
	SQL  = SQL & " ORDER BY FotoList, Foto" 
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
	
	'Aggiorna ContaFoto
	SQL = "UPDATE Pages set FotoTot=(SELECT COUNT(FotoExtraID) FROM FotoExtra WHERE PageID="& PageID & " AND Foto<>'') WHERE PageID="& PageID
	Connection.Execute SQL

	'***Icona Pagina (procedura di recupero)
	If FotoList=1 Then ' AND FotoGruppo=1
		'Nome icona Pagina
		SQL = "SELECT Foto1 FROM Pages WHERE PageID="& PageID
		rs.Open SQL, connection
		If rs.EOF Then
			NomeFileIco = ""
		Else
			NomeFileIco = rs("Foto1")
			If NomeFileIco<>"" OR IsNull(NomeFileIco)=False Then NomeFileIco = replace(NomeFileIco,".","_m.")
		End If
		rs.close
		'ricreo l'icona della pagina se manca
		If NomeFileIco = "" OR IsNull(NomeFileIco) OR bolEsisteImg(modPercFile & "min/" & NomeFileIco)=False Then 
			'IcoCrea NomeFile, modPercFile & "min/", BoxIcoW, BoxIcoH, CropIco
			'NomeFile = modPercFile & NomeFile
			'Response.Write(NomeFile)
'			Set objFS = Server.CreateObject("Scripting.FileSystemObject")
'			MultiIcoCrea NomeFile, CropIco
'			Set objFS = Nothing
			SQL = "UPDATE Pages SET Foto1='"& NomeFile &"' WHERE PageID=" & PageID
			'Response.Write(SQL)
			Connection.Execute SQL
		End If		'bolEsisteImg
	End If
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
'*** Comunicazione di errore
If Err OR errore>0 Then
	RiepilogoErrori()
Else
	Response.Redirect BackPage & "&FotoID="& FotoID & "#" & FotoID
End If 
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