<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
If TipoUtente<Redazione Then
   Response.Redirect Userpage
End If

Server.ScriptTimeout = 400

Dim NomeDir, NomeDirFull
Dim ElencoFile
Dim objFSO, MyDir
Dim objCSImage
Dim NomeFile, NomeFileFull
Dim file

NomeDir = "/easyUp/store/"
NomeDirFull = Server.MapPath(NomeDir)

Set objFSO = Server.CreateObject("Scripting.FileSystemObject") 
Set MyDir = objFSO.GetFolder(NomeDirFull) 
Set ElencoFile = MyDir.Files
Set objCSImage = Server.CreateObject("csImageFile.Manage")

Response.write "<br />La cartella <strong>"& NomeDir &"</strong>  grande " & cdbl(MyDir.Size/1024) & " KB<br /><br />"
For Each file in ElencoFile
	NomeFile = file.name
	NomeFileFull = Server.MapPath(Nomedir & NomeFile)
	Response.write "<A HREF='" & NomeDir
	Response.write NomeFile
	Response.write "'>"
	Response.write NomeFile
	Response.write "</A>"
	Response.write " - " & cdbl(file.size/1024) & " KB"
	If (right(lcase(NomeFile),4) = ".jpg" OR right(lcase(NomeFile),4) = ".gif" OR right(lcase(NomeFile),4) = ".png")  Then
		objCSImage.ReadFile NomeFileFull
		If objCSImage.Width>eSImgW Then 'immagine orizzontale
			objCSImage.DPI = 96
			objCSImage.Resize eSImgW, 0
			objCSImage.WriteFile NomeFileFull
			Response.write " --> ridimensionato" 
		End If
		If objCSImage.Height>eSImgH Then 'immagine verticale
			objCSImage.DPI = 96
			objCSImage.Resize 0, eSImgH
			objCSImage.WriteFile NomeFileFull
			Response.write " --> ridimensionato" 
		End If
	End If
	Response.write "<br />"
	If err Then
		Response.Write("<br />Numero Errore --> " & err.number & "<br />")
		Response.Write("<br />Descrizione Errore --> " & err.description & "<br /><br />")
		err.clear
	End If
Next

Set objCSImage = Nothing
Set ElencoFile = Nothing 
Set MyDir = Nothing 
Set objFSO = Nothing 
%>
</body>
</html>