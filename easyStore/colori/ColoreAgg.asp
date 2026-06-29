<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 21		'cartelle Colori
bcLiv2 = "Parametri catalogo"

TitoloPagina = "Gestione Cartella Colori"
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2

Dim CartellaID, ColoreID
Dim ColNome, ColCodCliente, ColList
Dim NomeFile, NomeFileFull
Dim NomeFileZoom
Dim NomeFileTxt, ColAttach
Dim ColCoord, ColCoordR, ColCoordG, ColCoordB
Dim ProgressiveJpeg
Dim objFS, objUpload
Dim UpdTotFile, UpdSizeFile
Dim PercImg
Dim CropImage	'', NoResize
Dim strRandom
Dim ReturnPage
Dim SQL, rs
Dim SQL2
Dim i

Redim ColNome(LangMax)

If opzColoreTipo>=1 Then
	CropImage = 1
	PercImg = ColoreImgPerc
	
	CreaObjUpload()
	'*** verifica esistenza cartella di destinazione
	CheckImgPerc()

	'*** LEGGO i campi form
	cartellaID = FixNumInt(objUpload.Value("cartellaID"),0)
	ColoreID = FixNumInt(objUpload.Value("ColoreID"),0)
	NomeFileTxt = objUpload.Value("NomeFile")
	If MostraColoreAttach = True Then
		ColAttach = objUpload.Value("ColAttach")
	End If
	ColCodCliente = objUpload.Value("ColCodCliente")
	ColList = FixNumInt(objUpload.Value("ColList"),9999)
	For i=1 to LangMax
		If Eval("lang"&i)=True Then
			ColNome(i) = objUpload.DecodeUTF8(objUpload.Value("ColNome" & i))
		End If
	Next

	'*** verifica dati
	If ColNome(LangPred)="" OR IsNull(ColNome(LangPred)) Then 
		MsgErrore = " Non è stato inserito il <strong>Nome del colore</strong>"
		errore = errore + 1 
	End If
	ColCoord = FixTesto(objUpload.Value("ColCoord"))
	ColCoordR = FixNumInt(objUpload.Value("ColCoordR"),999)
	ColCoordG = FixNumInt(objUpload.Value("ColCoordG"),999)
	ColCoordB = FixNumInt(objUpload.Value("ColCoordB"),999)
	ReturnPage = objUpload.Value("ReturnPage")
	'*** opzione da verificare?????????????????
	ColAttach = Trim(objUpload.Value("ColAttach"))

	If UpdTotFile > 0 Then
		NomeFile = objUpload.NameOnly(0)
		NomeFile = left(FixFile(NomeFile),20)
		NomeFile = lcase(NomeFile & "." & objUpload.Extension(0))
		NomeFileFull = Server.MapPath(PercImg & NomeFile)
		Response.Write(NomeFileFull & "--75<br>")
		
		'*** verifica esistenza file omonimo
		If objFs.FileExists(NomeFileFull) Then
			NomeFile = objUpload.NameOnly(0)
			NomeFile = left(FixFile(NomeFile),20)
			strRandom = "_" & CreaNumeroRnd(4)
			NomeFile = NomeFile & strRandom
			NomeFile = lcase(NomeFile & "." & objUpload.Extension(0))
			NomeFileFull = Server.MapPath(PercImg & NomeFile)
			
		End If
		Response.Write(NomeFileFull & "--87<br>")
		
		objUpload.FileSave(NomeFileFull), 0
		If opzColoreTipo = 2 Then 		''** Ingrandimento colore
			NomeFileZoom =  Server.MapPath(PercImg & "zoom/" & Replace(NomeFile,".","_z."))
			Response.Write(NomeFileZoom & "--92<br>")
			objUpload.Copy NomeFileFull, NomeFileZoom
			FileRedim NomeFileZoom, MaxZoomW, MaxZoomH, 0, 0
		End If
		FileRedim NomeFileFull, ColoreIcoW, ColoreIcoH, CropImage, 1
	Else
		If NomeFileTxt<>"" Then
			NomeFile = NomeFileTxt
		End If
	End If
	DestroyObjUpload()
Else
	CartellaID = FixNumInt(request("CartellaID"),0)
	coloreID = FixNumInt(Request("ColoreID"),0)
	For i=1 to LangMax
		If Eval("lang"&i)=True Then
			ColNome(i) = Trim(Request("ColNome" & i))
		End If
	Next
	ColCodCliente = Trim(Request("ColCodCliente"))
	ColList = FixNumInt(Request("ColList"),9999)
	ColCoord = FixTesto(Request("ColCoord"))
	ColCoordR = FixNumInt(Request("ColCoordR"),999)
	ColCoordG = FixNumInt(Request("ColCoordG"),999)
	ColCoordB = FixNumInt(Request("ColCoordB"),999)
	ReturnPage = Request("ReturnPage")
	'*** opzione da verificare?????????????????
	ColAttach = Trim(Request("ColAttach"))

End If 'opzColoreTipo
'conversione da RGB a Hex
If ColCoordR<>""  AND ColCoordG<>"" AND ColCoordB<>"" Then
  If cint(ColCoordR)<256 AND cint(ColCoordG)<256 AND cint(ColCoordB)<256 Then
	ColCoordR = Hex(ColCoordR)
	ColCoordG = Hex(ColCoordG)
	ColCoordB = Hex(ColCoordB)
	If len(ColCoordR)=1 Then
		ColCoordR = "0" & ColCoordR
	End If
	If len(ColCoordG)=1 Then
		ColCoordG = "0" & ColCoordG
	End If
	If len(ColCoordB)=1 Then
		ColCoordB = "0" & ColCoordb
	End If
	ColCoord = ColCoordR & ColCoordG & ColCoordB
  End If
End If
If ColList = 0 Then ColList = 9999
If cartellaID=0 Then
	MsgErrore = "Non &egrave; stata specificata la Cartella Colore"
	errore = errore + 1
End If
If ColNome(LangPred)="" AND ColCodCliente="" Then
	MsgErrore = MsgErrore & "<br>E' necessario indicare un nome o un codice per il colore"
	errore = errore + 1
End If
If ColCoord="" AND NomeFileTxt="" AND UpdTotFile=0 Then
	MsgErrore = MsgErrore & "<br>Le coordinate colore inserite non sono corrette o non esiste il file immagine "
	errore = errore + 1
End If
If ReturnPage="eyedropper" Then
	backPage = "/easyStore/colori/CartellaEyeDropper.asp?CartellaID="& CartellaID
Else
	backPage = "/easyStore/colori/ColoreMod.asp?CartellaID="& CartellaID
End If
If ColoreID>0 Then 
	backPage = backPage & "&ColoreID="& ColoreID
End If
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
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
If errore=0 Then
	SQL = "SELECT * FROM ColoriDef"
	SQL = SQL & " WHERE ColoriDefID="& coloreID

	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	
	If coloreID=0 Then ' nuovo inserimento
		rs.AddNew
	End If
	
	rs("ColoriCartellaID") = cartellaID
	
	For i=1 to LangMax
		If Eval("lang"&i)=True Then
			If ColNome(i) = "" Then
				rs("ColNome"& suffix(i)) = ""
			Else
				rs("ColNome"& suffix(i)) = Trim(ColNome(i))
			End If
		End If
	Next
	
	If ColCodCliente = "" Then
		rs("ColCodCliente") = ""
	Else
		rs("ColCodCliente") = ColCodCliente
	End If
	
	If ColCoord = "" Then
		rs("ColCoord") = ""
	Else
		rs("ColCoord") = ColCoord
	End If
	
	If NomeFile<>"" Then
		rs("ColFile") = NomeFile
	End If

	If ColAttach<>"" AND MostraColoreAttach=True Then
		rs("ColAttach") = ColAttach
	Else
		rs("ColAttach") = ""
	End If
	
	If ColList = 0 Then
		rs("ColList") = 9999 
	Else
		rs("ColList") = ColList
	End If
	rs.Update
	rs.Close

 	SQL = "SELECT @@identity"
	rs.Open SQL, Connection
	coloreID = rs(0)
	rs.Close

	'coloreID = rs("ColoriDefID")
	If ColList<9999 Then
	  '*** Aggiorno l'ordinamento
	  SQL = "SELECT ColoriDefID FROM ColoriDef"
	  SQL = SQL & " WHERE ColoriCartellaID=" & cartellaID & " AND ColoriDefID<>" & coloreID
	  SQL = SQL & " ORDER BY ColList, ColoriDefID"
	  'Response.Write(SQL)
	  'Response.End
	  rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic
	  i=0
	  Do While Not rs.EOF
		  i = i +1
		  SQL2 = "UPDATE ColoriDef SET ColList=" & i & " WHERE ColoriDefID=" & rs("ColoriDefID")
		  Connection.Execute SQL2
		  rs.MoveNext
	  Loop
	  rs.Close
	End If
	Set rs = Nothing
	ConnectionChiudi()
End If

If Err OR errore>0 Then
	RiepilogoErrori()
Else
	Response.Redirect backPage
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
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
