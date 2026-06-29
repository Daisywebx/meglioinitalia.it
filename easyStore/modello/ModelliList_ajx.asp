<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<% 
Dim ModelloIDsel
Dim SQL, rs
Dim arrModelli, totModelli
Dim i_modello

VariantiID = request("VarID")
ModelloIDsel = request("ModelloID")
If VariantiID<>"" Then
	SQL = "SELECT DISTINCT(CatSchedexModelli.ModelloID), ModelloNome"
	SQL = SQL & " FROM CatModelli "
	SQL = SQL & " LEFT JOIN CatSchedexModelli ON CatModelli.ModelloID=CatSchedexModelli.ModelloID"
	SQL = SQL & " WHERE VariantiID=" & VariantiID
	SQL = SQL & " ORDER BY ModelloNome ASC"
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, connection
	If NOT rs.EOF Then
	  arrModelli = rs.GetRows()
	  totModelli = cint(UBOUND(arrModelli,2))
	Else
	  totModelli = -1
	End If
	rs.Close
	Set rs = Nothing
	Session("ModelliDisp")= arrModelli
	
	arrModelli = Session("ModelliDisp")
	totModelli = cint(UBOUND(arrModelli,2))
	%><p>Scegli il modello:</p>
	<select name="jumpModelloID" id="jumpModelloID" onchange="AggiornaElencoRisultati(this.value); return false;">
	<option value=""><%= lscegli %></option>
	<% 
	For i_modello=0 to totModelli 
	%>
	<option value="<%= arrModelli(0,i_modello) %>" <%= selected(arrModelli(0,i_modello), ModelloIDsel) %>><%= arrModelli(1,i_modello)%></option>
	<% Next %>
	</select>
	<%
End If

%>

<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
