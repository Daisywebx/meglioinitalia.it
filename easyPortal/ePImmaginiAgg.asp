<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<% 
'*** REV Silvia 2023-10-12 (correz e rimoz exif)
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = 3
bcLiv2 = etiGestione & " " & lPagina
bclink = "/easyPortal/ePImmaginiMod.asp"
backPage = bclink

Dim UploadID, FotoID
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
UploadID = FixNumInt(objUpload.Value("UploadID"),0)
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
If UploadID=0 Then	'**** ATTENZIONE! con aspSmartUpload non funziona errorform 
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
ParamBack = ParamPagina(ParamBack, "UploadID")
ParamBack = ParamPagina(ParamBack, "FotoGruppo")
ParamBack = ParamPagina(ParamBack, "FotoGruppoSel")
backPage = backpage & "?PortaleID="& UploadID & "&FotoGruppo=" & FotoGruppo& ParamBack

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
		'NomeFile = lcase(UploadID & "_" & NomeFile & "_" & strRandom & "." & FileTipo)
		NomeFile = lcase(UploadID & "_" & NomeFile & "." & FileTipo)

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
	If azione = "inserisci" Then
		SQL = "INSERT INTO FotoExtra (PortaleID, AnagraficaID, FotoDataIns) VALUES  (" & UploadID &", "& IDUtente &", Now()) "
		Connection.Execute SQL

		SQL = "SELECT @@identity"
		rs.Open SQL, Connection
		FotoID = rs(0)
		rs.Close
	End If

	SQL = "UPDATE FotoExtra  SET FotoList="& FotoList &	", FotoGruppo=" & FotoGruppo & ", FotoCrop=" & FotoCrop & ", FotoClassSpecial='" & FotoClassSpecial & "'"
	If NomeFile<>"" Then SQL = SQL & ", Foto='" & NomeFile&"'"
	If NomeFileIco<>"" Then SQL = SQL & ", FotoM='" & NomeFileIco&"'"
	For i = 1 to LangMax
		If eval("lang"& i)= True Then
			If didascalia(i)<>"" Then
				SQL = SQL & ", fotod"& suffix(i) & "='" & didascalia(i) &"'"
			Else 
				SQL = SQL & ", fotod"& suffix(i) & "=''"
			End If
			If titolo(i)<>"" Then
				SQL = SQL & ", fotot"& suffix(i)&"='" & titolo(i)&"'"
			Else
				SQL = SQL & ", fotot"& suffix(i) & "=''"
			End If
			If FotoSubT(i)<>"" Then
			  SQL = SQL & ", FotoSubT"& suffix(i) & "='" & FotoSubT(i)&"'"
			Else 
				SQL = SQL & ", FotoSubT"& suffix(i) & "=''"
			End If	
			If FotoSeo(i)<>"" Then
				SQL = SQL & ", FotoSeo"& suffix(i) & "='" & FotoSeo(i)&"'"
			Else 
				SQL = SQL & ", FotoSeo"& suffix(i) & "=''"
			End If
			SQL = SQL & ", FotoVisibile"& suffix(i) &"='" & FotoVisibilita(i)&"'"
			If CallToAction(i)<>"" Then
				SQL = SQL & ", CallToAction"& suffix(i)&"='" & Fixtesto(CallToAction(i))&"'"
			Else
				SQL = SQL & ", CallToAction"& suffix(i) & "=''"
			End If
		End If
	Next
	If FotoExtraLink<>"" Then 
		SQL = SQL & ", FotoUrl='" & Fixtesto(left(FotoExtraLink, 150)) & "'"
	Else
		SQL = SQL & ", FotoUrl=''"
	End If
	If FotoExtraLinkTarget<>"" Then
		SQL = SQL & ", FotoUrlTarget='"& FotoExtraLinkTarget& "'"
	Else
		SQL = SQL & ", FotoUrlTarget=0"
	End If
	If FotoTxt(1)<>"" Then
		SQL = SQL & ", FotoTxt1='"& Fixtesto(left(FotoTxt(1), 150)) & "'"
	Else
		SQL = SQL & ", FotoTxt1=''"
	End If
	If FotoTxt(2)<>"" Then
		SQL = SQL & ", FotoTxt2='"& Fixtesto(left(FotoTxt(2), 150)) & "'"
	Else
		SQL = SQL & ", FotoTxt2=''"
	End If
	If FotoTxt(3)<>"" Then
		SQL = SQL & ", FotoTxt3='"& Fixtesto(left(FotoTxt(3), 150)) & "'"
	Else
		SQL = SQL & ", FotoTxt3=''"
	End If
	If FotoDBH<>"" AND IsNull(FotoDBH)=False Then SQL = SQL & ", FotoH="& FotoDBH
	If FotoDBW<>"" AND IsNull(FotoDBW)=False Then SQL = SQL & ", FotoW="& FotoDBW
	If FileSize>0 Then SQL = SQL & ", FotoSize= "& FileSize
	If FileZoomSize>0 Then SQL = SQL & ", FotoZoomSize=" & FileZoomSize
	If UpdTotFile>0 OR FotoUpd = "1" Then
	  SQL = SQL & ", FotoZoom=" & FotoZoom
	  SQL = SQL & ", FotoZoomW=" & FotoZoomW
	  SQL = SQL & ", FotoZoomH=" & FotoZoomH
	End If
	SQL = SQL & " WHERE FotoExtraID ="& FotoID 
	'Response.Write( SQL )
	'Response.End
	Connection.Execute SQL

	
	'***ricrea numerazione
	i = 0
	SQL = "SELECT FotoExtraID FROM FotoExtra WHERE PortaleID=" & UploadID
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
	SQL = "UPDATE Portale set POFotoTot=(SELECT COUNT(FotoExtraID) FROM FotoExtra WHERE PortaleID="& UploadID & " AND Foto<>'') WHERE PortaleID="& UploadID
	Connection.Execute SQL

	'***Icona Pagina (procedura di recupero)
	If FotoList=1 AND FotoGruppo=1 Then 
		'Nome icona Pagina
		SQL = "SELECT POFoto1 FROM Portale WHERE PortaleID="& UploadID
		rs.Open SQL, connection
		If rs.EOF Then
			NomeFileIco = ""
		Else
			NomeFileIco = rs("POFoto1")
			If (NomeFileIco<>"" OR IsNull(NomeFileIco)=False) AND INSTR(NomeFileIco, "_m.")=0 Then NomeFileIco = replace(NomeFileIco,".","_m.")
		End If
		rs.close

		'*** ricreo l'icona della pagina se manca
		If NomeFileIco = "" OR IsNull(NomeFileIco) OR bolEsisteImg(modPercFile & "min/" & NomeFileIco)=False Then 
			Set objFS = Server.CreateObject("Scripting.FileSystemObject")
			MultiIcoCrea NomeFile, CropIco
			Set objFS = Nothing
			SQL = "UPDATE Portale SET POFoto1='"& NomeFile &"' WHERE PortaleID=" & UploadID
			'Response.Write(SQL)
			Connection.Execute SQL
		End If		'bolEsisteImg
	End If
	Set rs = Nothing
	ConnectionChiudi()
End If

'*** Comunicazione di errore
If Err OR errore>0 Then
	%>
	<!-- TEMPLATE-->
	<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplStart.asp"-->
	<% RiepilogoErrori() %>
	<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-1.asp"-->
	<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-2.asp"-->
	<%
Else
	Response.Redirect BackPage & "&FotoID="& FotoID & "#" & FotoID
End If 
%>
