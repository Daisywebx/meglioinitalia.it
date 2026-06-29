<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%

Dim SQL, rs 
Dim xmlDoc 

SQL = "SELECT `ProdottoID`, `ProdNome_en` FROM `catprodotti`"

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

rs.CursorLocation = 3
rs.Open SQL, connection

Set xmlDoc = Server.CreateObject("Microsoft.XMLDOM")
'Persist the Recorset in XML format to the DOMDocument object.
'The constant value for adPersistXML is 1.
rs.Save xmlDoc,1

rs.Close
Set rs = Nothing
ConnectionChiudi()

''Write out the xml property of the DOMDocument
''object to the client Browser
Response.Clear()
Response.Buffer = True
Response.ContentType = "text/xml"
Response.AddHeader "Content-Disposition", "attachment;filename=prodotti_export.xml"  

''Response.Write xmldoc.xml

'Response.Clear()
'Response.Buffer = True
'Response.AddHeader "Content-Disposition", "attachment;filename=schede_export.xls"  
'Response.ContentType = "application/vnd.ms-excel"

%>
