<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%

Dim rs 
Dim xmlDoc 

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

rs.CursorLocation = 3
rs.Open "SELECT Pages.PageID, Titolo" & LangAreaPred &", Anteprima" & LangAreaPred &", Testo" & LangAreaPred & " FROM Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID ORDER BY PageCod", connection

Set xmlDoc = Server.CreateObject("Microsoft.XMLDOM")

'Persist the Recorset in XML format to the DOMDocument object.
'The constant value for adPersistXML is 1.
rs.Save xmlDoc,1

rs.Close
Set rs = Nothing
ConnectionChiudi()

'Write out the xml property of the DOMDocument
'object to the client Browser
Response.ContentType = "text/xml"
Response.Write xmldoc.xml

'Response.Clear()
'Response.Buffer = True
'Response.AddHeader "Content-Disposition", "attachment;filename=export.xls"  
'Response.ContentType = "application/vnd.ms-excel"

%>
