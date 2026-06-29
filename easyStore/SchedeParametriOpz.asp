<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
Dim SchedaID
Dim SQL, rs
Dim arrValori, TotValori
Dim ValCampo, ParametriSel
Dim bolfound
Dim i

ParametriSel = 0		'Riga di Etichette Parametro selezionata

CategoriaCOD = request("CategoriaCOD")
SchedaID = FixNumInt(request("SchedaID"),0)

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'**** Recupera CategoriaCOD, se serve
If (CategoriaCOD="" OR IsNull(CategoriaCOD)) AND SchedaID>0 Then
	SQL = "SELECT Categoria.CategoriaCOD, Sottocategoria.SubcatCOD FROM (CatSchede LEFT JOIN Sottocategoria ON CatSchede.SubcatID=Sottocategoria.SubcatID) LEFT JOIN Categoria ON CatSchede.CategoriaID=Categoria.CategoriaID"
	SQL = SQL & " WHERE CatSchede.SchedaID=" & SchedaID
	rs.Open SQL, Connection
	If Not rs.EOF Then
		CategoriaCOD = rs("CategoriaCOD")
		SubcatCOD = rs("SubcatCOD")
	End If
	rs.Close
End If
'If (CategoriaCOD="" OR IsNull(CategoriaCOD)) Then CategoriaCOD = 0
If len(CategoriaCOD)=3 Then
	SettoreCOD = CategoriaCOD
	CategoriaCOD = ""
	SubcatCOD = 0		
End If
If len(CategoriaCOD)=9 Then
	SubcatCOD = CategoriaCOD
	CategoriaCOD = ""
End If
If SettoreCOD = "" Then SettoreCOD = left(CategoriaCOD,3)
If SubcatCOD = "" OR IsNull(SubcatCOD) Then SubcatCOD=0


SQL = "SELECT CatParametriOpz.Param0, CatParametriOpz.Param1, CatParametriOpz.Param2, CatParametriOpz.Param3, CatParametriOpz.Param4, CatParametriOpz.Param5, CatParametriOpz.Param6, CatParametriOpz.Param7, CatParametriOpz.Param8, CatParametriOpz.Param9, CatParametriOpz.SettoreCOD, CatParametriOpz.CategoriaCOD, CatParametriOpz.SubcatCOD"
SQL = SQL & " FROM CatParametriOpz"
If len(CategoriaCOD)=3 Then
	SQL = SQL & " WHERE SettoreCOD='" & SettoreCOD & "'"
ElseIf len(CategoriaCOD) = 6 Then
	SQL = SQL & " WHERE (CategoriaCOD='" & CategoriaCOD & "' AND SubcatCOD='0')"
Else
SQL = SQL & " WHERE SubcatCOD='" & SubcatCOD & "'"
End If
SQL = SQL & " ORDER BY CategoriaCOD, SubcatCOD"
''SQL = SQL & " LIMIT 1"
'Response.Write(SQL)
'Response.End

rs.Open SQL, Connection
If rs.EOF Then
	TotLabel = -1
Else
	arrLabel = rs.GetRows()
	TotLabel = UBOUND(arrLabel,2)
End If
rs.close


'**** rilevo ParametriSel
If TotLabel>=0 Then
	bolfound = False
	For i = 0 to TotLabel
		If arrLabel(17,i)=CategoriaID Then 'SubcatID
			ParametriSel = i
			bolfound = True
			Exit For
		End If	
	Next
	If bolfound = False Then
		For i = 0 to TotLabel
			If arrLabel(16,i)=left(CategoriaID,6) Then 'CategoriaID
				ParametriSel = i
				bolfound = True
				Exit For
			End If	
		Next
	End If
	If bolfound = False Then
		For i = 0 to TotLabel
			If arrLabel(15,i)=left(CategoriaID,3) Then 'SettoreID
				ParametriSel = i
				bolfound = True
				Exit For
			End If	
		Next
	End If
End If

If TotLabel>=0 Then
	SQL = "SELECT CatSchedexParametriOpz.Param0, CatSchedexParametriOpz.Param1, CatSchedexParametriOpz.Param2, CatSchedexParametriOpz.Param3, CatSchedexParametriOpz.Param4, CatSchedexParametriOpz.Param5, CatSchedexParametriOpz.Param6, CatSchedexParametriOpz.Param7, CatSchedexParametriOpz.Param8, CatSchedexParametriOpz.Param9"
	SQL = SQL & " FROM CatSchedexParametriOpz"
	SQL = SQL & " WHERE SchedaID=" & SchedaID
	'Response.Write(SQL & "<br />")
	rs.Open SQL, Connection
	If rs.EOF Then
		TotValori = -1
	Else
		arrValori = rs.GetRows()
		TotValori = UBOUND(arrValori,2)
	End If
	rs.close
	SET rs = Nothing
	
	For i=0 to 14 'numero di campi opzionali
		If arrLabel(i,ParametriSel)<>"" AND Not IsNull(arrLabel(i,ParametriSel)) Then
		  If TotValori>=0 Then 
			  ValCampo = arrValori(i,0)
		  Else
			  ValCampo = False
		  End If
  %>
  <label><input type="checkbox" name="Param<%= i %>" value="1" <%= checked("1", ValCampo) %> id="Param<%= i %>">&nbsp;<%= arrLabel(i,ParametriSel) %></label>
 &nbsp;&nbsp;&nbsp;
<% 
		End If	'arrLabel(i,0)<>""
	Next
Else
	Response.Write("<p>"& msgNoRecords &"</p>")
End If

ConnectionChiudi()
%>