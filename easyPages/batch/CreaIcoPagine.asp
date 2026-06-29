<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<%
If TipoUtente<Redazione Then
   Response.Redirect Userpage
End If
'On error resume next
ModuloID = 1

Dim objFs
Dim NomeFile, NomeFileIco
Dim NomeFileFull, NomeIcoFull
Dim FotoW, FotoH
Dim opzCropIco
DIm arrRecord, TotRecord
Dim SQL, rs
Dim i, cong

modPercFile = eNImgPerc

CategoriaCOD = Request("CategoriaCOD")
PageID = Request("PageID")
Cong = " WHERE "
backpage = "/easyPages/setup/GestPages.asp"


ConnectionApri()
'*** FOTO
SQL = "SELECT PageID, foto FROM FotoExtra Where PageID>0 AND FotoList=1 Group by PageID"
Set rs = Server.CreateObject("ADODB.Recordset")
'Response.Write(SQL & "------<br />")
'Response.End
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrRecord = rs.GetRows()
	TotRecord = ubound(arrRecord, 2)
Else
	TotRecord = -1
End If	
rs.close
For i=0 to TotRecord
  SQL = "UPDATE Pages set Foto1='" & arrRecord(1,i) & "' WHERE (IsNull(Foto1) OR Foto1='') AND PageID="& arrRecord(0,i)
 ' Response.Write(SQL & "------<br />")
  Connection.Execute SQL
Next



'SQL = "SELECT PageID, foto1, Foto"
'SQL = SQL & " FROM (Pages  LEFT JOIN FotoExtra ON Pages.SchedaID=FotoExtra.PageID) LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID "
SQL = "SELECT PageID, foto1, Foto1Crop FROM Pages LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID WHERE foto1<>''"
If CategoriaCOD<>"" Then
	SQL = SQL & " AND left(CategoriaCOD,6)='"& CategoriaCOD &"'"
End If
If PageID<>"" Then
	SQL = SQL & " AND PageID="& PageID 
End If
'SQL = SQL & " AND ((FotoGruppo=1 AND FotoList=1) OR FotoExtraID=Null) "
'SQL = SQL & " ORDER BY FotoList"

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'Response.Write(SQL & "------<br />")
'Response.End
rs.Open SQL, Connection
If not rs.EOF Then
	arrRecord = rs.GetRows()
	TotRecord = Ubound(arrRecord,2)
	TotRecord = cint(TotRecord)
Else
	TotRecord = -1
End IF
rs.close
Set rs = Nothing
ConnectionChiudi()
'Response.Write(TotRecord & "------<br />")
If TotRecord>-1 Then
	Set objFs = Server.CreateObject("Scripting.FileSystemObject")
	For i=0 To TotRecord
		If arrRecord(1,i)<>"" Then
		  NomeFile = replace(arrRecord(1,i),"_m.",".")
		  opzCropIco = arrRecord(2,i)
		  If IsNull(opzCropIco) OR opzCropIco="" Then opzCropIco = CropIco
		  
		  Response.Write(NomeFile & "<br>")
'		  Response.End
		  MultiIcoCrea NomeFile, opzCropIco
'		  SQL = "UPDATE Pages SET foto1='" & NomeFileIco &"' WHERE PageID=" & arrRecord(0,i) 
''		  Response.Write(SQL)
''		  Response.End
'		  Connection.Execute SQL
'		  If err then
'			  Response.Write(SQL)
'			  Response.End
'		  End if 
		Else
			Response.Write("<br />Fallito: " & NomeFile )
		End If
			'If err then 
	'			Response.Write(NomeFileFull & "<br />")
	'			Response.Write(NomeIcoFull& "<br />")
	'			Response.End
	'		End If
	Next
	Set objFs = Nothing
Else
	errorform "Nessuna Immagine disponibile per creare l'icona", backpage
End If		'TotRecord

If errore=0 Then Response.Redirect "/easyPages/setup/GestPages.asp?ico=ok"
%>