<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente>0 Then 
  Dim MenuParent
  Dim etiGroup
  Dim arrRecord, TotRecord
  Dim SQL, rs
  Dim i
  
  '***ATTENZIONE! Occorre verificare il funzionamento di menupos "z"
  CategoriaID = FixNumInt(request("CategoriaID"),0)
  CategoriaCOD = FixTesto(request("CategoriaCOD"))
  MenuParent = FixNumInt(request("MenuParent"),0)
  
  SQL = "SELECT Pages.PageID, Titolo"& LangArea &", SettoreCOD, SettoreNome"& LangArea&" FROM ((Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID)LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID"
  SQL = SQL & " WHERE Pages.ModuloID = 1 AND MenuLiv=1 AND Categoria.CategoriaID<>" & CategoriaIDNavPred 
  If CategoriaID>0 Then 
	  SQL = SQL & " AND Categoria.CategoriaID=" & CategoriaID 
  End If
  If CategoriaCOD<>"" Then 
	  SQL = SQL & " AND Categoria.CategoriaCOD='" & CategoriaCOD & "'" 
  End If
  SQL = SQL & " ORDER BY SettoreList, MenuList"
 ' Response.Write(SQL)
  'Response.End
  ConnectionApri()
  Set rs = Server.CreateObject("ADODB.Recordset")
  rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
  If rs.EOF Then
	  TotRecord = -1
  Else
	  arrRecord = rs.GetRows()
	  TotRecord = UBOUND(arrRecord,2)
  End If
  rs.close
  SET rs = Nothing
  ConnectionChiudi()
  %>
  <select name="MenuParent" id="MenuParent" size="1" class="form-control">
	<option <%= selected(MenuParent,0) %> value="">-</option>
	<%
	etiGroup = ""
	For i = 0 TO TotRecord
	  If etiGroup<>arrRecord(2,i) Then
		If etiGroup<>"" Then Response.write "</optgroup>"
		etiGroup = arrRecord(2,i)
		Response.Write ("<optgroup label="""& arrRecord(3,i) &""">") 
	  End If
  %>
	  <option <%= selected(MenuParent,arrRecord(0,i)) %> value="<%= arrRecord(0,i) %>"><%= arrRecord(1,i) %></option>
	<%		
	  Next
	  If etiGroup<>"0" Then Response.Write("</optgroup>")
  %>
  </select>
<% End If 'TipoUtente %>
