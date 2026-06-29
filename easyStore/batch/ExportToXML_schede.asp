<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
Dim SQL, JoinSQL
Dim rs 
Dim xmlDoc 

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

'*** JoinSQL
JoinSQL = " CatSchede LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID "
JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatCustom ON CatSchede.SchedaID=CatCustom.SchedaID"
If CnfStoreCategorieMulti = True  Then
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN CatSchedexCategoria ON CatSchede.SchedaID = CatSchedexCategoria.SchedaID"
End If
If CnfStoreCategorieLivMax=3 Then 'Subcat attiva 
	JoinSQL = "(" & JoinSQL & ") LEFT JOIN SottoCategoria ON " & CnfCategorieTbl & ".SubcatID = SottoCategoria.SubcatID"
End If
JoinSQL = "(" & JoinSQL & ") LEFT JOIN Categoria ON " & CnfCategorieTbl & ".CategoriaID = Categoria.CategoriaID"
JoinSQL = "Settore RIGHT JOIN (" & JoinSQL & ") ON Categoria.SettoreID = Settore.SettoreID"
SQL =  "SELECT CatSchede.SchedaID, CatSchede.SchNome" & LangAreaPred &", CatSchede.SchAnteprima" & LangAreaPred &",  CatSchede.Schdescr" & LangAreaPred & ", Settore.SettoreNome"& LangArea & ", Categoria.CatNome"& LangArea &", `Txt2_en`, `Txt3_en`, `Txt4_en`, `Txt5_en`, `Txt6_en`, `Txt7_en`, `Txt8_en`, `Txt9_en`, `Txt10_en` FROM " & JoinSQL & " ORDER BY SettoreList, CatList, CatSchede.SchList"

rs.CursorLocation = 3
rs.Open SQL, connection

Set xmlDoc = Server.CreateObject("Microsoft.XMLDOM")

'Persist the Recorset in XML format to the DOMDocument object.
'The constant value for adPersistXML is 1.
rs.Save xmlDoc,1

rs.Close
Set rs = Nothing
ConnectionChiudi()

'Write out the xml property of the DOMDocument
'object to the client Browser
Response.Clear()
Response.Buffer = True
Response.ContentType = "text/xml"
Response.AddHeader "Content-Disposition", "attachment;filename=schede_export.xml"  

%>
