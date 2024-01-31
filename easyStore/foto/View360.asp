<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
Dim SchedaID
Dim NomeFile, NomeFileZoom, NomeFileBase
Dim strElencoFile, NumCol
Dim SQL, rs
Dim arrRecord, totRecord
Dim i 

strElencoFile = ""
SchedaID = FixNumInt(Request("SchedaID"),0)

SQL = "SELECT Foto FROM `fotoextra` WHERE FotoGruppo=4 AND FotoVisibile='1' AND SchedaID="& SchedaID &" ORDER BY Foto"
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If not rs.EOF Then
	arrRecord = rs.GetRows()
	totRecord = cint(ubound(arrRecord, 2))
	
	NomeFile = arrRecord(0,0)
Else
	totRecord = -1
End If	
rs.close
Set rs = Nothing
ConnectionChiudi()
%>
<!doctype html>
<html>
<head>
<meta charset="utf-8">
<title>Foto 360</title>
<meta charset="UTF-8" />
<!--#include virtual="/easyStore/foto/magic360_inc.asp"-->

</head>
<body>
<% 
If totRecord>-1 Then 
	NomeFileBase = "/easyUp/store/" & replace(NomeFile,"0000.jpg","")
	NomeFileZoom = "/easyUp/store/zoom/" & replace(NomeFile,".","_z.")
	NomeFile = "/easyUp/store/" & NomeFile
	For i=0 to totRecord 
	 strElencoFile = strElencoFile & "/easyUp/store/" & arrRecord(0,i) & " "
	Next
%>
<a class="Magic360" href="<%= NomeFileZoom %>" data-magic360-options="columns:<%= totRecord %>; images: <%= strElencoFile %>; autospin-direction: clockwise; magnify:true; column-start-index: 0; row-start-index: 0;"><img src="<%= NomeFile %>" class="img-fluid" /></a>
<% Else %>
<div align="center">Spiacente: non ci sono immagini disponibili</div>
<% End If 'totRecord %>
</body>
</html>