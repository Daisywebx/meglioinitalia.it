<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
   Response.Redirect Userpage
End If

Dim DirOrig, DirDestinaz
Dim arrElencoFile, TotFile
Dim fs, FSOfile
Dim MyDir, NomeDir
Dim ElencoFile, file
Dim strSQL, SQL, rs
Dim i

DirOrig = Server.MapPath(eSImgPerc)
DirDestinaz = Server.MapPath(eSIcoPerc)

Set fs = Server.CreateObject("Scripting.FileSystemObject")

Set MyDir = fs.GetFolder(DirOrig) 
Set ElencoFile = MyDir.Files

TotFile = ElencoFile.Count
Redim arrElencoFile(TotFile)

i= 0
For Each file in ElencoFile

'	Response.End
	If lcase(MID(file.name, (len(file.name)-5), 3)) = "_m." Then
		If fs.FileExists(DirDestinaz & "/"& file.name) Then
			fs.DeleteFile DirDestinaz & "/"& file.name
		End If
		fs.MoveFile DirOrig & "/"& file.name, DirDestinaz & "/"& file.name
'	Else
'		Response.Write "<br />Non spostato: " & file.name  & " -->"
'		Response.Write(MID(file.name, (len(file.name)-5), 3))
	End If
Next

Set ElencoFile = Nothing 
Set MyDir = Nothing 
Set fs = Nothing

Response.Write("<hr /><br />PROCESSO  CONCLUSO<br>")
%>