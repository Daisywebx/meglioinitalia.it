<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If  

ModuloID = 1
On Error Resume Next

Dim objFs
Dim NomeFile, NomeFileFull
Dim FileOrig, FileDest
Dim SliderSize , SliderW, SliderH
Dim SQL, rs
Dim arrRecord
Dim NewsIDSel
Dim Cong
Dim FotoGruppo, CropFoto
Dim ProgressiveJpeg
Dim DimensioneW, DimensioneH
Dim FotoList, FotoGruppoDb
Dim ParamBack
Dim i

Cong=" WHERE "

CategoriaCOD = Request("CategoriaCOD")
NewsIDSel = Request("PageID")
FotoGruppo = Request("FotoGruppo")
If IsNull(FotoGruppo) Then FotoGruppo = "1"

ParamBack = ParamPagina(Request.QueryString, "PageID")
ParamBack = ParamPagina(ParamBack, "ID")
ParamBack = ParamPagina(ParamBack, "save")

If NewsIDSel<>"" Then
	BackPage = "/easyPages/foto/FotoMod.asp?pageid=" & NewsIDSel & ParamBack
Else
	If CategoriaCOD<>"" Then 
		BackPage = "/easyPages/setup/PagesElenco.asp?ico=ok&CategoriaCOD=" & CategoriaCOD
	Else
		BackPage = "/easyPages/setup/GestPages.asp"
	End If
End If

'*** parametri immagini
modPercFile = eNImgPerc
SliderSize = eval("opzNewsSliderSize" & FotoGruppo)
SliderW = eval("Slider"& SliderSize & "W")
SliderH = eval("Slider"& SliderSize & "H") 

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT FotoExtraID, Foto FROM (FotoExtra INNER JOIN Pages ON FotoExtra.PageID=Pages.PageID) LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
If FotoGruppo<>"" Then
	SQL = SQL & Cong &" FotoGruppo="& FotoGruppo 
	Cong = " AND "
End If 
If CategoriaCOD<>"" Then
	SQL = SQL & Cong &" Categoria.Categoria"& extDB & "='"& CategoriaCOD &"'"
	Cong = " AND "
End If
If NewsIDSel<>"" Then 
	SQL = SQL & Cong & "FotoExtra.PageID=" & NewsIDSel
End If
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection
If Not rs.EOF Then
	arrRecord = rs.GetRows()
	totBox = cdbl(Ubound(arrRecord,2))
Else
	totBox = -1
End If
rs.close
Set rs = Nothing

Set objFs = Server.CreateObject("Scripting.FileSystemObject")
If totBox>-1 Then
	For i=0 To totBox
		If arrRecord(1,i)<>"" Then
			NomeFile = arrRecord(1,i)
			FileOrig = Server.MapPath(modPercFile & "zoom/" & replace(NomeFile,".","_z.")
			If objFs.FileExists(FileOrig)=False Then
				FileOrig = Server.MapPath(modPercFile & NomeFile)
			End If
			If objFs.FileExists(FileOrig)=False Then
				Response.Write("<br>File mancante: " & NomeFile)
				errore = errore + 1
			Else
				FileDest = Server.MapPath(modPercFile & NomeFile) 
				objFs.CopyFile FileOrig, FileDest
				FileRedim FileDest, SliderW, SliderH, CropImmagine, FixedIco
				FileParam FileDest, 0
				'Response.Write("Creato: " & FileDest & "  FotoW: " & FotoW & " FotoH: " & FotoH & "<br />")
				SQL = "UPDATE FotoExtra SET Foto='" & NomeFile &"',FotoW="& FotoW &", FotoH="& FotoH &" WHERE FotoExtraID=" & arrRecord(0,i) 
				Connection.Execute SQL
				If err then
					Response.Write(SQL)
					Response.End
				End if 
			End If
		End If ' arrRecord(1,i)<>"" 
	Next	
End If	''totBox
Set objFs = Nothing
Connection.Close
Set Connection = Nothing

If err Then 
	Response.Write(Err.Description & "<br />")
Else
	Response.Redirect BackPage
End IF
%>
