<%
Dim arrModelliTxt, arrModellisel

arrModelliTxt = ""
CreaModelliAllArr(0)

If SchedaID>0 Then
  SQL = "SELECT `ModelloID` FROM `catschedexmodelli` WHERE `SchedaID`="& SchedaID
'  Response.Write(SQL & "<**************br>")
'  Response.End
  Set rs = Server.CreateObject("ADODB.Recordset")
  rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
  If not rs.Eof Then
	  Do while not rs.EOF
		arrModelliTxt = arrModelliTxt & "," & rs("ModelloID")
		rs.MoveNext
	  Loop
  End If
  rs.close
  Set rs = Nothing
  arrModellisel = split(arrModelliTxt,",")
End If
If totModelli>0 Then
  For i =0 to totModelli 
 %>
  <div class="col33">
    <input name="ModelloID" type="checkbox" id="ModelloID_<%= i %>" value="<%= arrModelli(0,i) %>"  <%= SimpleArrayChecked(arrModelli(0,i), arrModellisel) %>/>
    <%= arrModelli(1,i) %></div>
  <% 
  Next 
Else
	Response.Write("<p class=""help-text"">"  &msgNoRecords& "</p>")
End If
%>
