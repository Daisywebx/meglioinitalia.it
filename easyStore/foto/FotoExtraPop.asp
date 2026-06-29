<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<html>
<head>
<title>Vedi foto</title>
<meta http-equiv="Content-Type" content="text/html; charset=iso-8859-1">
<link rel="stylesheet" href="/stile.css" type="text/css">
</head>
<BODY leftmargin="0" topmargin="0">
<% 
Dim IDfoto, foto, i
Dim SQL, rs
Dim fs

IDfoto= Request("ID")
i= Request("i")
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT foto"&i&",  foto" & i & "t, foto" & i & "d, foto" & i & "vt FROM catFotoExtra WHERE IDCatSchede="& IDfoto
'Response.Write(SQL)
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
If Not rs.EOF Then
	foto = "/easyup/store/" & rs("foto"&i)
	Set fs = Server.CreateObject("Scripting.FileSystemObject")
	If Not fs.FileExists(Server.MapPath(foto)) Then
		foto = "/easyAdmin/common/images/spacer.gif"
	End If
	Set fs = Nothing
	If rs("foto" & i & "vt")=True Then
%>
<object classid="clsid:D27CDB6E-AE6D-11cf-96B8-444553540000" codebase="http://download.macromedia.com/pub/shockwave/cabs/flash/swflash.cab#version=6,0,29,0" name="Virtual Tour" width="400" height="225" id="Virtual Tour">
  <param name="movie" value="/flash/vt.swf">
  <param name="quality" value="high">
  <param name="FlashVars" value="foto=<%=foto%>">
  <embed src="/flash/vt.swf" width="400" height="225" quality="high" pluginspage="http://www.macromedia.com/go/getflashplayer" type="application/x-shockwave-flash" name="Virtual Tour" flashvars="foto=<%=foto%>"></embed>
</object>
<% 
	Else
%>
	  <blockquote>
	    <p class="didascalia"><a href="JavaScript:onClick= window.close()"><img src="<%= foto %>" border="0" alt="<%= rs("foto"&i&"t")%>"></A><br><br>
          <strong><%= rs("foto"&i&"t") %></strong><br><br>
          <%= rs("foto"&i&"d") %></p>
      </blockquote>
<%
	End If
End If
rs.Close
Set rs = Nothing
%><!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
</body>
</html>
