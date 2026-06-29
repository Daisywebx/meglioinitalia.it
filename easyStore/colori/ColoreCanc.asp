<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2 

Dim cartellaID, coloreID
Dim NomeFile
Dim fs
Dim SQL, rs

cartellaID  = FixNumInt(request("cartellaID"),0)
coloreID  = FixNumInt(request("coloreID"),0)

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

'Cancella Singolo colore
If coloreID>0 Then
	SQL="SELECT * FROM ColoriDef WHERE ColoriDefID=" & coloreID
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	If Not rs.EOF Then
		cartellaID = rs("ColoriCartellaID")
		NomeFile = rs("ColFile")
		'Response.Write("Cancellato " & coloreID )
		rs.Delete
	End If
	rs.Close
End If
Set rs = Nothing 

'*** Cancella file
If NomeFile<>"" Then
	Set fs = Server.CreateObject("Scripting.FileSystemObject")
	NomeFile = Server.MapPath("/easyUp/colori/" & NomeFile)
	If fs.FileExists(NomeFile) Then
		fs.DeleteFile NomeFile
	End If
	Set fs = Nothing 
End If

ConnectionChiudi()

Response.Redirect "ColoreMod.asp?cartellaID=" & cartellaID 
%>
