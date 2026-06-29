<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
Dim cod1new, cod2new
Dim MenuPos
Dim EtiGroup
Dim arrRecord, TotRecord
Dim SQL, rs
Dim i

EtiGroup = ""

cod1new = request("cod1new")
cod2 = request("cod2")
PageID = request("PageID")
MenuPos = request("MenuPos")
CategoriaCOD = request("CategoriaCOD")

If PageID="" Then PageID = 0
If MenuPos<>left(cod1new,1) Then cod1new=""	'svuota elenco precedente quando utente cambia MenuPos

SQL = "SELECT Pages.PageID, PageCod, Titolo"& LangAreaPred &" FROM (Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID"
'SQL = SQL & " WHERE MenuParent=" & MenuParent 
SQL = SQL & " WHERE MenuLiv=2 AND Left(PageCod,3)='"& cod1new &"' AND Right(PageCod,3)='000'"
SQL = SQL & " AND Categoria.Categoria"& ExtDB &"='" & CategoriaCOD & "'"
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

'**** ATTENZIONE!!  Deve esservi sempre del testo o altro  in assenza di risultati
'**** altrimenti non si aggiorna la visualizzazione.
If TotRecord>-1 Then
%>
<select class="form-select" id="cod2new" name="cod2new" size="1" >
  <option value="">-</option>
  <%
   ' If TotRecord>-1 Then
      For i = 0 TO  TotRecord
        cod2new = Left(arrRecord(1,i),6) 	'PageCod
    %>
  <option <%= selected(cod2,cod2new) %> value="<%= cod2new %>"><em><%= arrRecord(0,i) %></em> - <%= arrRecord(2,i) %></option>
  <% 
	  Next 
 ' End If 'TotRecord>-1 
 %>
</select>
<% Else %>
&nbsp;
<% End If %>