<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If

ModuloID = 2 

bcLiv2 = EtiCartellaColori
If lang=1 Then
	TitoloPagina = "Upload immagine" 
Else
	TitoloPagina = "Upload image"
End If

Dim CartellaID, IDUpload
Dim objUpload, file
Dim objFS
Dim percFile, PercIco
dim FotoNome, FotoURL
Dim NomeFile, NomeFileFull
Dim FileTipo
'Dim NomeFileIco, NomeFileZoom
'Dim FotoMaxW, FotoMaxH
Dim ProgressiveJpeg
Dim CropImage
Dim ContaFoto
Dim UpdTotFile, UpdSizeFile
Dim SQL, rs

'***ATTENZIONE UpdTotFile = Foto inviate, MAXFoto massimo foto consentite
'On Error Resume Next
CropImage = 0
percFile = ColoreImgPerc
'percFileZoom = ColoreLargePerc
modTitolo = "CartellaColori"


'*** Invio file
CreaObjUpload()
CartellaID = objUpload.Value("CartellaID")
IDUpload = CartellaID

backpage = "/easyStore/colori/CartellaEyeDropper.asp?CartellaID=" & CartellaID

'
'Response.Write(IDUpload & "**********")
'Response.End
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
<!-- InstanceBeginEditable name="head" --><!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
<%
If UpdTotFile=0 Then
	MsgErrore = "Nessuna immagine inviata"
	errore = errore + 1
Else
	If Request.Cookies("CheckImgPerc"&modTitolo)<>"1" Then
		CheckImgPerc()
		Response.Cookies("CheckImgPerc"&modTitolo) = "1"
	End If
	'Response.Write("UpdTotFile " & UpdTotFile & "<br>")
	'Response.Write("NomeFile " & objUpload.NameOnly(0) & "<br>")
	'Response.End
	
	''*** Salvo i file
	If UpdTotFile>0 Then
		FotoUrl = "" 'annullo eventuali URL inserite
		For ContaFoto=0 to (UpdTotFile-1)
		  NomeFile = objUpload.FileName(ContaFoto)
		  If VerificaFileExt(NomeFile, "Images")  = False Then	 
			  MsgErrore = MsgErrore & "<strong>ATTENZIONE!!</strong> Il file <strong>"& NomeFile &"</strong> non risponde ai requisiti richiesti!<br /> Formato immagine non consentito!"
			  errore = errore + 1
		  End If
		  '*** Ridefinisco nome file
		  FileTipo = lcase(objUpload.Extension(ContaFoto))
		  NomeFile = left(objUpload.NameOnly(ContaFoto),40)& CreaNumeroRnd(4) 
		  NomeFile = fixFile(NomeFile)  & "." & FileTipo
		  NomeFileFull = Server.MapPath(percFile & NomeFile)
		  'verifica esistenza file omonimo
		  If objFs.FileExists(NomeFileFull) Then 
			  objFs.DeleteFile NomeFileFull
		  End If
		  objUpload.FileSave(NomeFileFull), 0
		  FileParam NomeFileFull, 0
		Next
	End If		'UpdTotFile


	'*** ridimensiona immagine
	If errore=0 Then
		FileRedim NomeFileFull, 600, 2000, 0, 0
	End If
	DestroyObjUpload()
	
	'*** AGGIORNA DATABASE
	If IDUpload<>"" AND err=0 Then
		ConnectionApri()
		Set rs = Server.CreateObject("ADODB.Recordset")
		SQL = "UPDATE coloricartella SET CartellaImg='" & NomeFile & "' "
		SQL = SQL & " WHERE ColoriCartellaID="& IDUpload
		Connection.Execute SQL
	End If
		
End If
'*** Comunicazione di errore
If Err OR errore>0 Then
	Response.Write("<div class=""alert alert-danger""><p>"& MsgErrore &"</p></div>")
	Response.Write("<div align=""center""><button onClick=""goToURL('parent','"& Backpage&"');return false"" class=""btn btn-danger"" type=""button"">"& BtnBack &"</button></div>")
Else
	Response.Redirect backpage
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
