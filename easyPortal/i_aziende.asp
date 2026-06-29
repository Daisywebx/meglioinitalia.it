<%@LANGUAGE="VBSCRIPT"%>
<% Option Explicit %>
<!--#include virtual="/easyUp/config/cnfSito.asp"-->
<!--#include virtual="/easyAdmin/config/cnfLang.asp"-->
<!--#include virtual="/easyAdmin/function/fncLayout.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
<html>
<head>
<title>Le pagine delle aziende</title>
<meta http-equiv="Content-Type" content="text/html; charset=iso-8859-1">
</head>
<body>
<% 
Dim SQL, rs
Dim ccount, rcount

rcount = 0
ccount = 0
rowmax = 10
colmax = 4
SQL = "SELECT news.PageID, news.AnagraficaID, news.CategoriaID, anagrafica.azienda, anagrafica.txt01, news.livello FROM anagrafica LEFT JOIN news ON anagrafica.AnagraficaID = news.AnagraficaID WHERE ((news.livello)=2))"
SQL = " AND ((Left([CategoriaID],3)='515')"
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
If rs.EOF Then
	Response.Write "non sono stati trovati nominativi"
Else
%>
<table width="100%" align="center" cellpadding="2" cellspacing="0" id="inserzioni">
  <tr>
    <td colspan="<%= colmax %>"><p class="TitoloPagina">aziende negozi servizi -<%= TitoloPagina %></p></td>
  </tr>
  <% 
Do while not rs.EOF AND rcount < rs.PageSize
	rcount = rcount + 1
 %>
<tr>
<td><a href="/easyPages/Page.asp?pageid=<%= rs("PageID") %>"><%= rs("azienda") %></a><br /><%= rs("txt01") %></td>
</tr>
 <% 
	rs.MoveNext
Loop 
%>
</table>
<% 
End If 'rs.EOF
 %>

<%
Set rs = Nothing
%><!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
</body>
</html>
