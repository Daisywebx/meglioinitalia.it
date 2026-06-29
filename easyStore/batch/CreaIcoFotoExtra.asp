<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If  

ModuloID = 2

Dim objFs
Dim NomeFile
Dim NomeFileFull, NomeFileIco


Dim SQL, rs
Dim i
Dim arrRecord
Dim SchedaIDSel
Dim Cong
Dim FotoGruppo, bolCrop
Dim DimensioneW, DimensioneH
Dim FotoList, FotoGruppoDb
Dim ParamBack
'On Error Resume Next
Cong=" WHERE "

CategoriaCOD = Request("CategoriaCOD")
SchedaIDSel = Request("SchedaID")
FotoGruppo = Request("FotoGruppo")
If IsNull(FotoGruppo) Then FotoGruppo = ""

ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "ID")
ParamBack = ParamPagina(ParamBack, "save")

If SchedaIDSel<>"" Then
	BackPage = "/easyStore/foto/FotoMod.asp?SchedaID=" & SchedaIDSel & ParamBack
Else
	If CategoriaCOD<>"" Then 
		BackPage = "/easyStore/setup/GestStore.asp?ico=ok&CategoriaCOD=" & CategoriaCOD
	Else
		BackPage = "/easyStore/setup/GestStore.asp"
	End If
End If


ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT FotoExtraID, Foto, FotoCrop FROM (((CatSchede LEFT JOIN FotoExtra ON CatSchede.SchedaID=FotoExtra.SchedaID) LEFT JOIN SottoCategoria ON CatSchede.SubcatID = SottoCategoria.SubcatID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID)"
SQL = SQL & " LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
If SchedaIDSel<>"" Then 
	SQL = SQL & " WHERE FotoExtra.SchedaID=" & SchedaIDSel
Else
	SQL = SQL & " WHERE Settore.SettoreVisibilita=1 AND CatVisibilita=1 AND (SubCatVisibilita=1 OR IsNull(SubCatVisibilita)) AND SchVisibile='1'"
	Cong = " AND "
	If FotoGruppo<>"" Then
		SQL = SQL & Cong &" FotoGruppo="& FotoGruppo 
		Cong = " AND "
	End If 
	If CategoriaCOD<>"" Then
		If len(CategoriaCOD)=9 Then
			SQL = SQL & Cong &" Sottocategoria.SubcatCOD='"& CategoriaCOD &"'"
		Else
			SQL = SQL & Cong &" Categoria.Categoria"& extDB &"='"& CategoriaCOD &"'"
		End If
		Cong = " AND "
	End If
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
'Response.Write(SQL & "<br>")
'Response.Write(totBox & "<br>")
Set objFs = Server.CreateObject("Scripting.FileSystemObject")
modPercFile = eSImgPerc
If totBox>-1 Then
	For i=0 To totBox
		If arrRecord(1,i)<>"" Then
			NomeFile = arrRecord(1,i)
			bolCrop  = arrRecord(2,i)
			'If IsNull(bolCrop) Then bolCrop = CropIco
			bolCrop = CropIco
			
			Response.Write(bolCrop & " - " & NomeFile & "<br>")
			MultiIcoCrea NomeFile, bolCrop
			SQL = "UPDATE FotoExtra SET FotoM='" & NomeFileIco &"' WHERE FotoExtraID=" & arrRecord(0,i) 
			Connection.Execute SQL
			If err then
				Response.Write(SQL)
				Response.End
			End if 
		  Else
			  Response.Write("<br />Fallito: " & NomeFileFull )
		  End If ' NomeFile<>"" 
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
