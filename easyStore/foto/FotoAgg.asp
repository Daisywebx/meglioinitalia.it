<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/ContaFile.asp"
End If 
ModuloID = 2

TitoloPagina = "Foto anteprima Scheda"

Dim SchedaID
Dim FotoNome, FotoUrl
Dim NomeFile, NomeFileFull
Dim NomeFileIco, NomeFileIcoFull
Dim MaxWidth, MaxHeight
Dim objUpload, objFs
Dim UpdTotFile, UpdSizeFile
Dim ContaFile
Dim FotoDBW, FotoDBH
Dim ProgressiveJpeg
Dim ParamBack
Dim CropImage		'',NoResize
Dim SQL, rs
Dim msgTesto

CropImage = 0
CreaObjUpload()

'*** verifica e crea cartella di destinazione
CheckImgPerc()

'*** LEGGO i campi form associati ai file (per backpage)
SchedaID = objUpload.Value("SchedaID")
FotoNome = objUpload.DecodeUTF8(objUpload.Value("FotoNome"))
FotoUrl = objUpload.Value("FotoUrl")
CategoriaCOD = objUpload.Value("CategoriaCOD")
VariantiID = objUpload.Value("VariantiID")
ParamBack = objUpload.Value("ParamBack")

%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" --> 
<title><%= TitoloPagina %></title>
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
'verifica dati obbligatori	
If SchedaID = 0 Then
	'**** ATTENZIONE! con aspSmartUpload non funziona errorform 
	MsgTesto ="Manca l'indicazione della SchedaID. Si prega di ripetere l'invio"
	errore = errore + 1
End If 
 
'*** Leggo l'origine dei file
If objUpload.FileQty > 0 Then
	FotoUrl = "" 'annullo eventuali URL inserite
	'*** ICONA
	If objUpload.TagNameIndex("IcoUp") > -1 Then '
		ContaFile = objUpload.TagNameIndex("IcoUp")
		NomeFileIco = objUpload.NameOnly(ContaFile)
		NomeFileIco = left(FixFile(NomeFileIco),20)
		NomeFileIco = SchedaID & "_" & NomeFileIco & "_m." & lcase(objUpload.Extension(ContaFile))
		NomeFileIcoFull = Server.MapPath(BoxIcoPerc & NomeFileIco)
		'''*** verifica esistenza file omonimo
		If objFs.FileExists(NomeFileIcoFull) Then 
			objFs.DeleteFile NomeFileIcoFull
		End If
		objUpload.FileSave(NomeFileIcoFull), ContaFile
		'Response.Write(NomeFileIco & "jjjjjjjj<br>")
	End If
	'''*** FOTO
	If objUpload.TagNameIndex("FotoUp")>-1 Then '
		ContaFile = objUpload.TagNameIndex("FotoUp")
		NomeFile = objUpload.NameOnly(ContaFile)
		NomeFile = left(FixFile(NomeFile),20)
		NomeFile = SchedaID & "_" & NomeFile & "_sch." & lcase(objUpload.Extension(ContaFile))
		NomeFileFull = Server.MapPath(eSImgPerc & NomeFile)
		'Response.Write(NomeFile & "--NomeFile<br>")
		'Response.Write(NomeFileFull & "--NomeFileFull<br>")

		'''*** verifica esistenza file omonimo
		If objFs.FileExists(NomeFileFull) Then 
			objFs.DeleteFile NomeFileFull
		End If
		objUpload.FileSave(NomeFileFull), ContaFile
	End If
Else
	'Response.Write("bbbbbbbbbbbbbbbbbbbbbbbbb<br>")
	If FotoUrl<>"" Then
		NomeFile = SchedaID & right(FotoUrl,4)
	Else 'campo DB o file su server
		NomeFile = FotoNome
	End If
	If NomeFile<>"" Then
		NomeFileFull = Server.MapPath(eSImgPerc & NomeFile)
	End If
End If
Set objUpload = Nothing


If errore=0 AND (NomeFileFull<>"" OR NomeFileIco<>"" OR FotoUrl<>"") Then
	''''*** Leggo parametri immagini
	If FotoUrl<>"" Then
		FileParam FotoUrl, 1
	Else
		If NomeFileIco<>"" Then FileParam NomeFileIcoFull, 0
		If NomeFileFull<>"" Then FileParam NomeFileFull, 0
	End if
	'''*** Ridimensionamento
	'MaxWidth = eSImgW
'	MaxHeight = eSImgW
'	FileRedim NomeFileFull, MaxWidth, MaxHeight, 1, 0
'	FotoDBW = FotoW
'	FotoDBH = FotoH
	
	'Response.Write(NomeFileIco & "--NomeFileIco<br>")
'	Response.Write(NomeFileIco & "--NomeFileIco<br>")
'	Response.End
	''''*** genero la miniatura da file grande
	MultiIcoCrea NomeFile, CropIco
	
	DestroyObjUpload()
	
'	Response.Write(NomeFileIco & "--NomeFileIco<br>")
'	Response.Write(NomeFile & "--NomeFile<br>")
	'''*** AGGIORNA DB
	If errore=0 Then
		ConnectionApri()
		Set rs = Server.CreateObject("ADODB.Recordset")
		SQL = "SELECT * FROM CatSchede WHERE SchedaID="& SchedaID
		'Response.Write(sql & "--sql<br>")
		'Response.End
		rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
		If NomeFileIco<>"" Then
			rs("SchFotom") = NomeFileIco
		End If
		If NomeFile<>"" Then
			rs("SchFoto") = NomeFile
		End If
'		Response.Write(SQL)
'		Response.End
		rs.Update
		rs.Close
		Set rs = Nothing
		ConnectionChiudi()
	End If
End If

'*** Comunicazione di errore
If Err OR errore>0 Then
	RiepilogoErrori()
Else
	Response.Redirect "/easyStore/foto/FotoMod.asp?SchedaID="& SchedaID &  ParamBack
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
