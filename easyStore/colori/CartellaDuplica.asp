<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

bcLiv2 = etiAvanzate
ModuloID = 2 

Dim CartellaID, CartellaNome
Dim CartellaID2
Dim SQL, rs
Dim SQLDuplica, SQLDuplicaVal
Dim strRandom

Redim CartellaNome(LangMax)

SQLDuplica = ""
cartellaID = request("cartellaID")
CartellaNome = request("CartellaNome" & LangAreaPred)

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'****Copia Valori
SQL = "SELECT * FROM ColoriCartella"
SQL = SQL & " WHERE ColoriCartellaID=" & cartellaID
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If rs("CategoriaCOD")<>"" Then
	SQLDuplica = SQLDuplica & "(" & rs("CategoriaCOD")
Else
	SQLDuplica = SQLDuplica & "('0'"
End If
If CartellaNome<>"" Then 
	SQLDuplica = SQLDuplica & ", '" & CartellaNome & "'"
	SQLDuplica = SQLDuplica & ", '" & CartellaNome & "'"
	SQLDuplica = SQLDuplica & ", '" & CartellaNome & "'"
Else
	strRandom = CreaNumeroRnd(4)
	SQLDuplica = SQLDuplica & ", '" & rs("CartellaNome_it") & "_" & strRandom & "'"
	SQLDuplica = SQLDuplica & ", '" & rs("CartellaNome_en") & "_" & strRandom & "'"
	SQLDuplica = SQLDuplica & ", '" & rs("CartellaNome_fr") & "_" & strRandom & "'"
End If
SQLDuplica = SQLDuplica & ")"
rs.close

'****Duplica Cartella
SQLDuplica = "INSERT INTO ColoriCartella (CategoriaCOD, CartellaNome_it, CartellaNome_en, CartellaNome_fr) VALUES " & SQLDuplica
'Response.Write(SQLDuplica)
'Response.End
Connection.Execute SQLDuplica

'ID Cartella Nuova
SQL = "SELECT MAX(ColoriCartellaID) AS ID FROM ColoriCartella"
rs.Open SQL, Connection
CartellaID2 = rs("ID")
rs.close
If IsNull(CartellaID2) Then CartellaID2=1

'****Copia colori

SQL = "SELECT * FROM ColoriDef"
SQL = SQL & " WHERE ColoriCartellaID=" & cartellaID
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
Do While Not rs.EOF
	SQLDuplicaVal = ""
	SQLDuplicaVal = SQLDuplicaVal & "(" & CartellaID2
	If rs("ColNome_it")<>"" AND Not IsNull(rs("ColNome_it")) Then
		SQLDuplicaVal = SQLDuplicaVal & ", '" & rs("ColNome_it")& "'"
	End If
	If rs("ColNome_en")<>"" AND Not IsNull(rs("ColNome_en")) Then
		SQLDuplicaVal = SQLDuplicaVal & ", '" & rs("ColNome_en2")& "'"
	End If
	If rs("ColNome_fr")<>"" AND Not IsNull(rs("ColNome_fr")) Then
		SQLDuplicaVal = SQLDuplicaVal & ", '" & rs("ColNome_fr")& "'"
	End If
	If rs("ColCodCliente")<>"" Then
		SQLDuplicaVal = SQLDuplicaVal & ", '" & rs("ColCodCliente") & "'"
	Else
		SQLDuplicaVal = SQLDuplicaVal & ", ' '"
	End If
	If rs("ColCoord")<>"" Then
		SQLDuplicaVal = SQLDuplicaVal & ", '" & rs("ColCoord")& "'"
	End If
	SQLDuplicaVal = SQLDuplicaVal & ", '" & rs("ColList")& "'"
	SQLDuplicaVal = SQLDuplicaVal & ", '" & rs("ColFile")& "'"
	If rs("ColAttach")<>"" Then
		SQLDuplicaVal = SQLDuplicaVal & ", '" & rs("ColAttach")& "'"
	End If
	SQLDuplicaVal = SQLDuplicaVal & ")"

	'****Duplica Cartella
	SQLDuplica = "INSERT INTO ColoriDef (ColoriCartellaID " 
	If rs("ColNome_it")<>"" AND Not IsNull(rs("ColNome_it")) Then
		SQLDuplica = SQLDuplica & ", ColNome_it"
	End If
	If rs("ColNome_en")<>"" AND Not IsNull(rs("ColNome_en")) Then
		SQLDuplica = SQLDuplica & ", ColNome_en"
	End If
	If rs("ColNome_fr")<>"" AND Not IsNull(rs("ColNome_fr")) Then
		SQLDuplica = SQLDuplica & ", ColNome_fr"
	End If
	SQLDuplica = SQLDuplica & ", ColCodCliente"
	If rs("ColCoord")<>"" Then
		SQLDuplica = SQLDuplica & ", ColCoord " 
	End If
	SQLDuplica = SQLDuplica & ", ColList, ColFile "
	If rs("ColAttach")<>"" Then
		SQLDuplica = SQLDuplica & ", ColAttach " 
	End If
	SQLDuplica = SQLDuplica & ") VALUES " & SQLDuplicaVal
	'Response.Write(SQLDuplica)
'	Response.End
	Connection.Execute SQLDuplica
	rs.MoveNext
Loop
rs.close
SET rs = Nothing
ConnectionChiudi()

If errore=0 Then Response.Redirect "CartelleColori.asp?CartellaID=" & CartellaID2 &  "#" &CartellaID2%>