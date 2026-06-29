<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<%
If tipoutente =0 Then
	Response.Redirect "/entra"
End If 

ModuloID = 3

Dim FotoID
Dim titolo, didascalia
Dim FotoNome, FotoUrl, FotoZoom
Dim FotoGruppo, FotoList
Dim ParamBack
Dim NomeFile, NomeFileFull
Dim NomeFileIco, NomeFileIcoFull
Dim objUpload, objFS
Dim UpdTotFile, UpdSizeFile
Dim MaxWidth, MaxHeight
Dim SliderSize, SliderW, SliderH
Dim FotoDBW, FotoDBH
Dim ProgressiveJpeg
Dim Posinit, PausedTime
Dim SQL, rs
Dim SQL2, rs2
Dim pg ' variabili per il ritorno indietro
Dim NoResize, CropImage
Dim strRandom
Dim UpdTotFile
Dim PercFile, PercFileMin
Dim i
Dim NomeFileZoom, FotoZoomW, FotoZoomH
Dim PageGallery, FotoAlredyUp

Redim titolo(LangMax)
Redim didascalia(LangMax)

azione = "verifica"
NoResize = 0
CropImage = 0

'*** Invio file
CreaObjUpload()

'*** LEGGO i campi form associati ai file (per backpage)
PageID = FixNumInt(objUpload.Value("PageID"),0)
FotoID = FixNumInt(objUpload.Value("FotoID"),0)
FotoNome = objUpload.Value("FotoNome")
FotoAlredyUp = objUpload.Value("FotoAlredyUp")
FotoUrl = objUpload.Value("FotoUrl")
FotoList = objUpload.Value("FotoList")
FotoGruppo = objUpload.Value("FotoGruppo")
FotoZoom = objUpload.Value("FotoZoom")
PosInit = objUpload.Value("FotoPosInit")
ParamBack = objUpload.Value("ParamBack")
TitoloPagina = objUpload.Value("TitoloPagina")
PageGallery = objUpload.Value("PageGallery") 
If PosInit="" OR IsNull(PosInit) Then PosInit = NewsSlideScrollPred
If FotoList="" OR IsNull(FotoList) Then FotoList=1
If FotoGruppo="" OR IsNull(FotoGruppo) Then FotoGruppo=1
ParamBack = ParamPagina(ParamBack,"FotoID")
ParamBack = Replace(ParamPagina(ParamBack, "PageID"),"?","")

PageGallery = PageGalleryPred
For i = 1 to LangMax
	If eval("lang"& i)= True Then
		titolo(i) = objUpload.DecodeUTF8(objUpload.Value("titolo"&i))
		didascalia(i) = objUpload.DecodeUTF8(objUpload.Value("didascalia"&i))
		If titolo(i)<>"" Then titolo(i) = left(titolo(i),100)
		If didascalia(i)<>"" Then didascalia(i) = left(didascalia(i),250)
	End If
Next
CategoriaID = objUpload.Value("CategoriaID")
pg = objUpload.Value("pg")

If FotoID = "" Then 
	FotoID=0
	azione="inserisci"
Else
	azione="modifica"
End If

SliderSize = eval("opzNewsSliderSize" & FotoGruppo)
SliderW = eval("Slider"& SliderSize & "W")
SliderH = eval("Slider"& SliderSize & "H") 

'*** verifica esistenza cartella di destinazione
PercFile = eNImgPerc
PercFileMin = eNIcoPerc
modPercFile = PercFile
'Response.Write(PercFile)
If objFS.FolderExists(Server.MapPath(PercFile))=False Then 
	objFS.CreateFolder (Server.MapPath(PercFile))
End If
If objFS.FolderExists(Server.MapPath(PercFileMin))=False Then 
	objFS.CreateFolder (Server.MapPath(PercFileMin))
End If

'**** verifica dati obbligatori	
If PageID="" Then	'**** ATTENZIONE! con aspSmartUpload non funziona errorform 
	MsgErrore = "Si &egrave; verificato un errore: si prega di ripetere l'invio"
	errore = errore + 1
End If 
backPage = "/easyPages/Foto/UserFotoMod.asp?ID="& PageID & "&pg=" & pg

'Response.Write(FotoNome & "****<br />")
'Response.Write(FotoUrl & "------<br />")
'Response.Write(azione & "------<br />")
'Response.Write(FotoID & "------<br />")
'Response.End
'*** Leggo l'origine dei file
If UpdTotFile > 0 Then
	FotoUrl = "" 'annullo eventuali URL inserite
	If azione="modifica" AND (FotoAlredyUp<>"" AND Not IsNUll(FotoAlredyUp)) Then 
		NomeFile = FotoAlredyUp
	Else
		NomeFile = objUpload.NameOnly(0)		'***Creo nome File
		NomeFile = left(FixFile(NomeFile),30)
		strRandom = CreaNumeroRnd(4)
		NomeFile = lcase(PageID & "_" & NomeFile & "_" & strRandom & "." & objUpload.Extension(0) )
	End If

	NomeFileFull = Server.MapPath(PercFile & NomeFile)
	If objFs.FileExists(NomeFileFull) Then 	'verifica esistenza file omonimo
		objFs.DeleteFile NomeFileFull
	End If
	objUpload.FileSave(NomeFileFull), 0
Else
	If FotoUrl="" Then
		If FotoNome<>"" AND (right(FotoNome,4)<>".jpg" AND right(FotoNome,4)<>".gif" AND right(FotoNome,4)<>".png") Then
			FotoNome = FotoNome & ".jpg"
		End If
		NomeFile = FotoNome
	End If
	If NomeFile<>"" Then
		NomeFileFull = Server.MapPath(PercFile & NomeFile)
	End If
End If

'*** Elaborazione immagine
If errore=0 AND (NomeFileFull<>"" OR FotoUrl<>"") Then
	'*** Leggo prametri immagini
	If FotoUrl<>"" Then
		FileParam FotoUrl, 1
		'FileParam objSmartUp.BinaryData(1), 0		 'legge da upload - da verificare
	Else
		FileParam NomeFileFull, 0
	End if
		
	If NewsSlideZoom>0 Then 
		If FotoW>SliderW OR FotoH>SliderH Then 	''dimensioni fotoExtra della Grande 
			FotoZoom=1
		Else
			FotoZoom=0
		End If
		If FotoZoom=1 Then
			NomeFileZoom = replace(NomeFile,".","_z.")
			NomeFileZoom = Server.MapPath(eNImgPerc & "zoom/"& NomeFileZoom)
			objFs.CopyFile NomeFileFull, NomeFileZoom
			FileRedim NomeFileZoom, MaxZoomW, MaxZoomH, 0, 0
			FileParam NomeFileZoom, 0
			FotoZoomW = FotoW
			FotoZoomH = FotoH
		End If
	End If	''NewsSlideZoom
	
	If PageGallery=1 Then		''Gallery flash
		'*** RIDIMENSIONAMENTO IMMAGINE
		If FotoH>NewsSlideStageH OR FotoW > NewsSlideStageW Then
			If PosInit="0" Then  								'immagine statica
				FileRedim NomeFileFull, NewsSlideStageW, NewsSlideStageH, CropImage, 0
			ElseIf PosInit="A" Then  'scroll automatico
				If FotoH > FotoW Then 	'immagine verticale
					MaxHeight = 2800
					If FotoW>NewsSlideStageW Then
						MaxWidth = NewsSlideStageW 
					Else
						MaxWidth = FotoW 
					End If
					PosInit = "T"
				Else											'immagine orizzontale
					MaxWidth = 2800
					If FotoH>= NewsSlideStageH Then
						MaxHeight = NewsSlideStageH
					Else
						MaxHeight = FotoH
					End If
					PosInit = "L"
				End If
				FileRedim NomeFileFull, MaxWidth, MaxHeight, CropImage, 0
			ElseIf PosInit="T" OR PosInit="B" Then		'scroll verticale
				FileRedim NomeFileFull, NewsSlideStageW, 0, CropImage, 0
			Else										'scroll orizzontale
				FileRedim NomeFileFull, 0, NewsSlideStageH, CropImage, 0
			End If
		End If 	'** Ridimensionamento
	Else '**PageGallery
	
		If cdbl(FotoW)<>cdbl(SliderW) OR cdbl(FotoH)<>cdbl(SliderH) Then
			FileRedim NomeFileFull, SliderW, SliderH, CropImage, FixedIco
		End If
		
		If FotoW >FotoH Then	 'dopo il redimensionamento
			Posinit = "L"
		Else
			Posinit = "T"
		End If
	End If	''PageGallery
	
	FotoDBW = FotoW
	FotoDBH = FotoH

	'*** genero la miniatura
	MultiIcoCrea NomeFile, CropIco
End If
DestroyObjUpload()
'Response.Write(NomeFileFull)
'Response.End
'*** AGGIORNA DB
If errore=0 Then
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "SELECT * FROM FotoExtra WHERE FotoExtraID ="& FotoID 
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic
	If rs.EOF Then
		rs.AddNew
		rs("PageID") = PageID
	End If
	rs("FotoList") = FotoList
	rs("FotoGruppo") = FotoGruppo
	If NomeFile<>"" Then
		rs("Foto") = NomeFile
	End If
	If NomeFileIco<>"" Then
		rs("FotoM") = NomeFileIco
	End If
	For i = 1 to LangMax
		If eval("lang"& i)= True Then
			If didascalia(i)<>"" Then
				rs("fotod"&suffix(i)) = didascalia(i)
			Else
				rs("fotod"&suffix(i)) = ""
			End If
			If titolo(i)<>"" Then
				rs("fotot"&suffix(i)) = titolo(i)
			Else
				rs("fotot"&suffix(i)) = ""
			End If
		End If
	Next
	If UpdTotFile>0 Then
		If FotoDBH<>"" AND IsNull(FotoDBH)=False Then rs("FotoH") = FotoDBH
		If FotoDBW<>"" AND IsNull(FotoDBW)=False Then rs("FotoW") = FotoDBW
		If FotoZoom=1 Then
			rs("FotoZoom") = 1
			rs("FotoZoomW") = FotoZoomW
			rs("FotoZoomH") = FotoZoomH
		Else
			rs("FotoZoom") = 0
		End If
	End If	''UpdTotFile
	rs("FotoPosInit") = PosInit
	rs("FotoPausedTime") = 5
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

	If PageID>0 AND PageGallery<>"" Then 
		'' aggiorno modello pagina in Pages 
		SQL = "Update Pages SET "
		SQL = SQL & "  PageGallery="& PageGallery
		SQL = SQL & ",  AnagraficaID="& IDUtente
		SQL = SQL & ",  DataMod="& Date()
		SQL = SQL & " Where PageID=" & PageID
		Connection.Execute SQL
	End If

'	'*** Aggiorna icona Pages
	If FotoList="1" Then
		If NomeFile="" OR ISNull(NomeFile) Then NomeFile = FotoAlredyUp
		modPercFile = "/easyUp/image/"
		'SQL = "UPDATE Pages SET Foto1='"& NomeFile & "' WHERE (Foto1='' OR IsNull(Foto1)) AND PageID=" & PageID
		SQL = "UPDATE Pages SET Foto1='"& NomeFile & "' WHERE  PageID=" & PageID
		Connection.Execute SQL
		objFs.CopyFile Server.MapPath("/easyUp/image/"& NomeFile), Server.MapPath("/easyUp/users/"& CodUtente &"/min/"& NomeFile)
		NomeFile = "/easyUp/users/"& CodUtente &"/" & NomeFile
		MultiIcoCrea NomeFile, CropIco
	End If

	Set rs = Nothing
	ConnectionChiudi()
End If

'	Response.Write(SQL & "***" & FotoList)
'	Response.End
'*** Comunicazione di errore
If Err OR errore>0 Then
	RiepilogoErrori()
Else
	Response.Redirect BackPage
End If
%>
