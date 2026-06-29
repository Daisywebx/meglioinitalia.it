<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2		'composizione/variante 2 da definire e completare
bcLiv2 = "Parametri catalogo"

TitoloPagina = "Elenco " & EtiComposiz
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2

CONST ComposizImg = False	'per eventuali icone - da finire

Dim ComposizioneID
Dim Composizione
Dim CompList, CompGruppo
Dim SQL, rs
Dim SQL2, rs2
Dim IDmodificato
Dim NomeFile, NomeFileFull
Dim objUpload, objFS 
Dim UpdTotFile, UpdSizeFile
Dim ProgressiveJpeg
Dim PercImg
Dim CropImage, NoResize
Dim strRandom
Dim CompImg
Dim newlist
Dim i

ReDim Composizione(LangMax)

azione = "verifica"
backpage = "ComposizMod.asp"

If ComposizImg = True Then
	CreaObjUpload()
	
	NoResize = 0	' Ridimensionamento consentito
	CropImage = 1  	' Crop
	'*** verifica esistenza cartella di destinazione
	CheckImgPerc()

	'*** LEGGO i campi form
	ComposizioneID = objUpload.Value("ComposizioneID")
	CategoriaCOD = objUpload.Value("CategoriaCOD")
	CompGruppo = FixNumInt(objUpload.Value("CompGruppo"),0)
	CompList = FixNumInt(objUpload.Value("CompList"),9999)
	For i = 1 to LangMax
	  If eval("lang"& i)= True Then
		  Composizione(i) = objUpload.DecodeUTF8(objUpload.Value("Composizione" & suffix(i)))
	  End If
  	Next
	If UpdTotFile > 0 Then
		NomeFile = objUpload.NameOnly(0)
		'Response.Write("*******" & NomeFile & "++++++++<br />")
		'Response.Write("*******" & objUpload.FileQty & "++++++++<br />")
		NomeFile = left(FixFile(NomeFile),10)
		NomeFile = lcase(NomeFile & "." & objUpload.Extension(0))
		NomeFileFull = Server.MapPath(PercImg & NomeFile)
		'*** verifica esistenza file omonimo
		If objFs.FileExists(NomeFileFull) Then 
			strRandom = CreaNumeroRnd(4)
			NomeFile = lcase(NomeFile & strRandom & "." & objUpload.Extension(0))
			NomeFileFull = Server.MapPath(PercImg & NomeFile)
		End If
		objUpload.FileSave(NomeFileFull), 0
		FileRedim NomeFileFull, MaxZoomW, MaxZoomH, 0, 1  ', CropImage, 1
	End If
	DestroyObjUpload()
Else
	For i = 1 to LangMax
	  If eval("lang"& i)= True Then
		  Composizione(i) = Trim(Request.Form("Composizione" & i))
	  End If
  	Next
	ComposizioneID = Request.Form("ComposizioneID")
	CategoriaCOD = Request("CategoriaCOD")
	CompList = FixNumInt(Request("CompList"),9999)
	CompGruppo = FixNumInt(Request("CompGruppo"),0)
End If


%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
<% 

'*** Verifica dati
If Composizione(LangPred)="" Or IsNull(Composizione(LangPred)) Then 
	MsgErrore = "Non è stato indicato il nome"
Else
	Composizione(LangPred) = Fixtesto(Composizione(LangPred))
End If

If categoriaCOD="" OR IsNull(categoriaCOD) Then categoriaCOD="0"
If CompList="" OR IsNull(CompList) OR isNumeric(CompList)=False Then CompList = 9999
If errore=0 Then
	If ComposizioneID="" OR IsNull(ComposizioneID) Then
		azione = "inserisci"
	Else
		azione = "modifica"
	End If
	
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	If azione="inserisci" Then
		SQL = "INSERT INTO CatComposizione (CategoriaCOD, CompGruppo, CompList, ModuloID) VALUES "
		SQL = SQL & "('"& CategoriaCOD & "', "& CompGruppo &", 9999, " & ModuloID &")"
		rs.Open SQL, Connection
		
		SQL = "SELECT @@identity"
		rs.Open SQL, Connection
		ComposizioneID = rs(0)
		rs.Close
	End If
	
	'Aggiornamento/integrazione
	SQL = "UPDATE CatComposizione SET "
	SQL  = SQL & " CategoriaCOD='"& CategoriaCOD & "'"
	For i = 1 to LangMax
	  If eval("lang"& i)= True Then
	  	If Composizione(i)="" Then Composizione(i)=Composizione(LangPred)
		Composizione(i) = Fixtesto(Composizione(i))
		SQL  = SQL & ", Composizione"& suffix(i)&"='"& Composizione(i) & "'"
	  End If
  	Next
	If NomeFile<>"" AND IsNull(NomeFile)=False  Then
		SQL  = SQL & ", CompImg='"& NomeFile & "'"
	End If
	SQL  = SQL & ", CompGruppo = " & CompGruppo
	SQL  = SQL & ", CompList = " & CompList
	SQL = SQL & " WHERE ComposizioneID = " & ComposizioneID
	rs.Open SQL, Connection
	
	'*** Riordina tutto
	If CompList<>9999 Then
		SQL = "SELECT ComposizioneID FROM CatComposizione"
		SQL = SQL & " WHERE CompGruppo=" & CompGruppo & " AND ComposizioneID<>" & ComposizioneID
		SQL = SQL & " ORDER BY CompList"
		rs.Open SQL, Connection
		newlist = 0
		Set rs2 = Server.CreateObject("ADODB.Recordset")
		
		Do while not rs.EOF
			newlist = newlist +1
			If cint(newlist)=cint(CompList) Then newlist=newlist+1
			SQL2 = "UPDATE CatComposizione SET CompList = " & newlist
			SQL2 = SQL2 & " WHERE ComposizioneID=" & rs("ComposizioneID")
			rs2.Open SQL2, Connection
			rs.MoveNext
		Loop
		rs.Close
	End If

	Set rs = Nothing
	ConnectionChiudi()
End If

If errore = 0  Then
	Response.Redirect backpage & "?g="& CompGruppo & "&ID=" & ComposizioneID
Else
	RiepilogoErrori()
End If

%>
    <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
