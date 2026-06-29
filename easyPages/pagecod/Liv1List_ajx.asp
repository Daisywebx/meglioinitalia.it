<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
Dim MenuPos
Dim cod1new
Dim etiGroup
Dim arrRecord, TotRecord
Dim SQL, rs
Dim i

'***ATTENZIONE! Occorre verificare il funzionamento di menupos "z"
CategoriaCOD = request("CategoriaCOD")
MenuPos = FixNumInt(request("MenuPos"),0)
cod1 = request("cod1")
PageID = FixNumInt(request("PageID"),0)

'If CategoriaID="" Then CategoriaID = CategoriaCODNavPred

SQL = "SELECT Pages.PageID, PageCod, Titolo"& LangAreaPred &" FROM (Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
SQL = SQL & " WHERE ModuloID=1"		'la gerarchia delle pagine riguarda solo le Pages
SQL = SQL & " AND Categoria.Categoria"& ExtDB &"='" & CategoriaCOD & "'"
SQL = SQL & " AND MenuPos='" & MenuPos & "'"
SQL = SQL & " AND MenuLiv=1"
If PageID<>0 Then
	SQL = SQL & " AND Pages.PageID<>" & PageID
End If
SQL = SQL & " ORDER BY PageCod"
'Response.Write(SQL)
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
%><select class="form-select" name="cod1new" id="cod1new" size="1" onchange="AggiornaElencoLiv2(cod1new.options[cod1new.selectedIndex].value);">
  <option <%= selected(cod1,"") %> value="">Primo livello</option>
  <%
  etiGroup = ""
  For i = 0 TO TotRecord
	cod1new = Left(arrRecord(1,i),3) 	'PageCod
'	If etiGroup<>left(cod1new,1) Then
'		If etiGroup<>"" THEN Response.write "</optgroup>"
'		etiGroup = left(cod1new,1)
'		Response.Write ("<optgroup label="""& LabelMenu(etiGroup) &""">") 
'	End If
%>
		<option <%= selected(cod1,cod1new) %> value="<%= cod1new %>"><%= arrRecord(0,i) %> - <%= arrRecord(2,i) %><%= etiGroup %> </option>
  <%		
	Next
	'If etiGroup<>"0" Then Response.Write("</optgroup>")
%>
</select>