<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
ModuloID = 1

Dim arrNewsID
Dim pg, strLink
Dim ColVisibili

BoxMostra = lcase(request("sel"))
ColVisibili = FixNumInt(request("col"),0)
PageID = FixNumInt(Request.QueryString("PageID"),0)
pg = FixNumInt(Request.QueryString("pg"),1)

'If PageID=0 Then PageID = pagNewsHome
If ColVisibili>0 Then BoxColStile = "col-sm-" & ColVisibili
strLink = "&PageID=" & PageID

'''*** Seleziono i box da mostrare in base a PageID
'SELECT CASE PageID
'  CASE pagNewsHome
'  	BoxMostra = "evid2"
'  	BoxColStile = "col-sm-4"
'  'CASE 456
'  '	BoxMostra = "evid1"
'  '	BoxColStile = "col-sm-3"
'  'CASE 678
'  '	BoxMostra = "evid3"
'  '	BoxColStile = "col-sm-3"
'END SELECT

ConnectionApri()
%>
<!--#include virtual="/easyPages/BoxEvid_inc.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
