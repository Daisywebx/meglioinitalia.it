<!--#include virtual="/easyAdmin/ASPheader.asp"--> 
<!--include virtual="/easyAdmin/function/fncAdmin.asp"--> 
<!--#include virtual="/easyStore/setup/CnfStore.asp"--> 
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<% 
ModuloID = 2

'Dim descrizione, arrDescr
'Dim strlink
'Dim col, contacol
'Dim BoxCodice
'Dim BoxPrezzo, BoxPrezzoVedi
'Dim BoxSconto, BoxPrezzoScontato
Dim mese, MeseData, meseSel
Dim imgmese
Dim JoinSQL, SelectSQL

PageID = 46
MeseData = Month(Date())
If  Day(Date())>15 Then MeseData = MeseData + 1

meseSel = FixDatiInput(request("m"))
If meseSel="" Or IsNull(meseSel) Or IsNumeric(meseSel)= False Then meseSel = MeseData
'If clng(meseSel)<MeseData Then meseSel=MeseData
If clng(meseSel)>12 Then meseSel=12

Response.Write("<div class=""barramesi"">")
For mese=MeseData to 12
	imgmese = "/Pagine/Sfondi/btn"& mese &".png"
	If mese = cint(meseSel) Then imgmese = "/Pagine/Sfondi/btn"& mese &"_sel.png" %>
<a href="/easyPages/Page.asp?pageid=<%= PageID %>&m=<%= mese %>"><img src="<%= imgmese %>" width="58" alt="<%= MonthName(mese) %>" title="<%= MonthName(mese) %>" /></a>
<% 
Next
If MeseData>1 Then
	For mese=1 to MeseData-1
	  imgmese = "/Pagine/Sfondi/btn"& mese &".png"
	  If mese = cint(meseSel) Then imgmese = "/Pagine/Sfondi/btn"& mese &"_sel.png" %>
<a href="/easyPages/Page.asp?pageid=<%= PageID %>&m=<%= mese %>"><img src="<%= imgmese %>" width="58" alt="<%= MonthName(mese) %>" title="<%= MonthName(mese) %>" /></a>
<% 
	Next
End If
Response.Write("<div class=""clear""></div>")
Response.Write("</div>")

%>
<div id="scheda"> 
  <!--#include virtual="/easyStore/BoxStoreXMeseProd_inc.asp"--></div>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"--> 
