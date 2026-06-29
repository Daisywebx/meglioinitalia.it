<%
Dim SQLmisure, rsmisure
Dim arrMisure, TotMisure

'SQLmisure = "SELECT CatMisure.MisureID, CatMisure.MisNome_"& L(LangPred) &" FROM CatMisure ORDER BY MisNome_" & L(LangPred)
SQLmisure = "SELECT CatMisure.MisureID, CatMisure.MisTitolo FROM CatMisure ORDER BY MisTitolo"
'Response.Write(SQLmisure)
'Response.End
Set rsmisure = Server.CreateObject("ADODB.Recordset")
rsmisure.Open SQLmisure, Connection, adOpenKeyset, adLockOptimistic   
If not rsmisure.EOF Then
	arrMisure = rsmisure.GetRows()
	TotMisure = ubound(arrMisure, 2)
Else
	TotMisure = -1
End If	
rsmisure.Close
Set rsmisure= Nothing 
%>
<select class="form-select" name="MisureID" size="1" onChange="AggiornaElencoTaglie(this.value); return false;">
    <option <%= selected(MisureID, 0) %> value="0">-</option>
    <% If TotMisure>-1 Then
  		For i=0 To TotMisure  %>
    		<option <%= selected(arrMisure(0,i), MisureID) %> value="<%= arrMisure(0,i) %>"><%= Replace(arrMisure(1,i), "|", " ") %></option>
    	<% Next 
	End If 'TotMisure>-1 %>
</select>
