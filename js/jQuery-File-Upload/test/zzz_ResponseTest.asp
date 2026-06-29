<!--#include virtual="/easyAdmin/class/aspJSON.asp"-->
<%
Set oJSON = New aspJSON
'Make collection
Set oJSON.data("files") = oJSON.Collection()

'Add instances to collection
Set newitem = oJSON.AddToCollection(oJSON.data("files"))
newitem.add "name", "629_letti_3.jpg"
newitem.add "size", 902604
newitem.add "url", "/easyUp/image/629_letti_3.jpg"
newitem.add "thumbnailUrl", "/easyUp/image/min/629_letti_3_m.jpg"
newitem.add "deleteUrl", "/easyUp/image/629_letti_3.jpg"
newitem.add "deleteType", "DELETE"

Set newitem = oJSON.AddToCollection(oJSON.data("files"))
newitem.add "name", "629_letti_4.jpg"
newitem.add "size", 902604
newitem.add "url", "/easyUp/image/629_letti_4.jpg"
newitem.add "thumbnailUrl", "/easyUp/image/min/629_letti_4_m.jpg"
newitem.add "deleteUrl", "/easyUp/image/629_letti_4.jpg"
newitem.add "deleteType", "DELETE"


'Return the object
Response.AddHeader "Content-Type", "application/json"
Response.Write oJSON.JSONoutput()

%>     
