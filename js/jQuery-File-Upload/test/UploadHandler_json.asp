<%
Dim oJSON, newitem
Dim fromWho, toWho, toBcc, Subject, Body 

'arrFoto: 0 : nome; 1: dimensione
Set oJSON = New aspJSON
Set oJSON.data("files") = oJSON.Collection()
If TotFoto>0 Then
  For i=0 to TotFoto-1
	Set newitem = oJSON.AddToCollection(oJSON.data("files"))
	newitem.add "name", arrFoto(0, i)
	newitem.add "size", arrFoto(1, i)
	newitem.add "url", percImg & arrFoto(0, i)
	newitem.add "thumbnailUrl", percIco & replace(arrFoto(0, i),".","_m.")
	newitem.add "deleteUrl", percImg & arrFoto(0, i)
	newitem.add "deleteType", "DELETE"
  Next
'Else		'cancellazione
'	Set newitem = oJSON.AddToCollection(oJSON.data("files"))
''	'newitem.add "/easyUp/image/_ald1317_zo52h.jpg", true
'	newitem.add data_url, true
''	newitem.add "name", data_url
''	newitem.add "error", "File rimosso"
End If
'Return the object
Response.AddHeader "Content-Type", "application/json"
Response.Write oJSON.JSONoutput()
%>     
