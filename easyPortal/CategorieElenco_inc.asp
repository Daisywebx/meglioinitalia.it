<% 
If tipoutente=100 Then		'da correggere tutto: ho meeso if per errori google
Dim CatReq, CatID
Dim SQLdati, RSdati
Dim IndexCol, ContaCol

CatReq = Request("IDcat")
If CatReq="" Then
	CatReq = left(Request("IDsub"),3)
End If
CatID = ""
ContaCol = 0

If SchermoW<=800 Then
	IndexCol = 2
Else
	IndexCol = 3
End If

Set RSdati = Server.CreateObject("ADODB.Recordset")
SQLdati= "SELECT Settore.SettoreID, Settore.Settore"
SQLdati = SQLdati & " FROM Settore"
SQLdati = SQLdati & " WHERE (((Settore.SettoreID) = ANY(SELECT First(Left(PortalexCategoria.CategoriaID,3)) AS SettoreID FROM PortalexCategoria GROUP BY (Left(PortalexCategoria.CategoriaID,3)))))"
SQLdati = SQLdati & " ORDER BY Settore"
'Response.Write SQLdati
RSdati.Open SQLdati, Connection, adOpenKeyset, adLockOptimistic 

If CatReq="" OR RSdati.EOF Then
	Sottotitolo = "&sub1=Cerca&sub2=+Categorie"
Else
	Sottotitolo = "&sub1=Cerca&sub2=+Sottocategorie"
End If
%>
<!--include virtual="/sottotit_inc.asp"-->
<table width="<%= ContSize %>" align="center" cellpadding="2" cellspacing="4" id="ScegliSettore" >
  <% 
Do While Not RSdati.EOF 
	'*** CREO NUOVA CELLA PER il settore If CatID <> RSdati("SettoreID") OR CatReq = "" Then 
		'*** chiudo cella precedente nelle iteraz. successiva alla prima
		If CatID<>"" Then 
			Response.Write "</td>"
			If ContaCol = IndexCol Then
				Response.Write "</tr>"
				ContaCol=0
			End If
		End If
		If ContaCol = 0 Then
			Response.Write "<tr>"
		End If
		ContaCol = ContaCol + 1
		CatID = RSdati("SettoreID")
		Response.Write "<td width="""& (100\IndexCol) & "%"" valign=""top"" class=""piccolo"">"
		'**** ICONE Settore

			'Response.Write "<img src='/easyup/categorie/ico_"& CatID &".jpg' alt='"& CatID &"' border='0'><br>
		
			 Response.Write "<img src=""/pagine/"& CatID &".gif"" align=""absbottom"">&nbsp;<a href="""& Thispage &"?IDcat=" & CatID&"""><span class=""Settore"">" &  RSdati("SettoreNome1") & "</span></a>&nbsp;"
		
	'End If	'Fine nuova Settore
	
	
	RSdati.MoveNext
Loop  
Response.Write "</td>"
If ContaCol < IndexCol Then
	For ContaCol = ContaCol To (IndexCol-1)
		Response.Write "<td width="""& (100\IndexCol) & "%"" >&nbsp;</td>"
	Next
End If
Response.Write "</tr>"
RSdati.Close
%>
</table>
<% 
'************** VISUALIZZAZIONE CatNome1
If CatReq<>"" Then
	SQLdati = "SELECT PortalexCategoria.CategoriaID, Categoria.CatNome1"
	SQLdati = SQLdati & " FROM PortalexCategoria INNER JOIN Categoria ON PortalexCategoria.CategoriaID = Categoria.CategoriaID"
	SQLdati = SQLdati & " WHERE Left(PortalexCategoria.CategoriaID, 3)=" & CatReq
	SQLdati = SQLdati & " GROUP BY PortalexCategoria.CategoriaID, Categoria.CatNome1"
	SQLdati = SQLdati & " ORDER BY CatNome1"
	RSdati.Open SQLdati, Connection, adOpenKeyset, adLockOptimistic 
%>
<table width="<%= ContSize %>" align="center" cellpadding="2" cellspacing="4" id="CatNome1" >
  <tr>
    <td>
      <%  
	Do While Not RSdati.EOF 
		
	%>
&nbsp;&nbsp;&nbsp;<a href="/easyPortal/index.asp?IDsub=<%= RSdati("CategoriaID") %>"></a>&nbsp;|<a class="menulink" href="/easyPortal/index.asp?IDsub=<%= RSdati("CategoriaID") %>"><%= RSdati("CatNome1") %></a>
      <% 
			
	RSdati.MoveNext
Loop  
RSdati.Close
%>
    </td>
  </tr>
</table>
<%
End If
Set RSdati = Nothing
 %>
<img src="/pagine/spacer.gif" width="400" height="25">
<% End If ' If tipoutente=100 Then%>