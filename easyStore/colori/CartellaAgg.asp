<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = 2 
TitoloPagina = etiModifica &"&nbsp;" &etiCartellaColori

Dim CartellaID, CartellaNome
Dim SQL, rs
Dim i

Redim CartellaNome(LangMax)

CartellaID = FixNumInt(request("cartellaID"),0)
CategoriaCOD = request("CategoriaCOD")
For i=1 to LangMax
	If Eval("lang"&i)=True Then
		CartellaNome(i) = FixTesto(Request("CartellaNome"&i))
		If len(CartellaNome(i))>0 Then 
			CartellaNome(i) = FncDescrBreve(CartellaNome(i),10)
			CartellaNome(i) = Left(CartellaNome(i), 50)
		End If
	End If
Next

'*** verifica dati	
If CartellaNome(LangPred)="" OR IsNull(CartellaNome(LangPred)) Then CartellaNome(LangPred)= "Nuova Cartella " & Date()

backpage = "/easyStore/colori/CartelleColori.asp"
bcLiv2 = etiCartellaColori
pageMetaTitle = CDSN & " "& etiPDC&": " & EtiEditor
%>
<html>
<head>
<title><%= pageMetaTitle %></title>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8">
</head>
<body>
<% 
If errore=0 Then 
  ConnectionApri()
  Set rs = Server.CreateObject("ADODB.Recordset")
  If cartellaID=0 Then ' nuovo inserimento
  	SQL = "INSERT INTO ColoriCartella (CartellaNome"& LangAreaPred &") VALUES('"& CartellaNome(LangPred) &"')"
'  	Response.Write(SQL)
'	Response.End
	Connection.Execute SQL
	
	SQL = "SELECT @@identity"
	rs.Open SQL, Connection
	CartellaID = rs(0)
	rs.Close
  End If
  
  SQL = "SELECT * FROM ColoriCartella"
  SQL = SQL & " WHERE ColoriCartellaID="& cartellaID
  rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
  If rs.EOF Then
  	errore = errore + 1
  Else
	If CategoriaCOD = "" Then
		rs("CategoriaCOD") = 0
	Else
		rs("CategoriaCOD") = CategoriaCOD
	End If
	For i=1 to LangMax   
	  If Eval("lang"&i) = True Then
		  If IsNull(CartellaNome(i)) OR CartellaNome(i)="" Then CartellaNome(i) = CartellaNome(LangPred)
		  rs("CartellaNome"& suffix(i)) = CartellaNome(i)
	  End If
	Next
	rs.Update  
  End If
  rs.Close
  Set rs = Nothing
  ConnectionChiudi()
  
  Response.Redirect backpage & "?CartellaID="& CartellaID &"#" & cartellaID
End If
%>
</body>
</html>
