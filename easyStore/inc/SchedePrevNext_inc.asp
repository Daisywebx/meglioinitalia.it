<% 
Dim PrevLink, NextLink
Dim SQLLink, rsLink
Dim posiz
'**************  Inizio navigazione scheda next e prev product 
Set rsLink = Server.CreateObject("ADODB.Recordset")
SQLLink = "SELECT SchedaID, SchNome"& LangArea
SQLLink = SQLLink & " FROM Catschede LEFT JOIN Categoria ON Catschede.CategoriaID=Categoria.CategoriaID"
SQLLink = SQLLink & " WHERE Categoria.CategoriaCOD='" & CategoriaCOD & "' AND SchVisibile='1'"
SQLLink = SQLLink& " ORDER BY SchList, SchNome" & LangArea
'Response.Write(SQLLink)
'Response.End
rsLink.Open SQLLink, Connection
If not rsLink.EOF Then
	arrRecord = rsLink.GetRows()
	TotRecord = Ubound(arrRecord,2)
	TotRecord = cint(TotRecord)
Else
	TotRecord = -1
End IF
rsLink.close
Set rsLink = Nothing

For i = 0 to TotRecord
	If arrRecord(0,i)=SchedaID Then
		posiz=cint(i)
		Exit For
	End If
Next
PrevLink = posiz-1
NextLink = posiz+1
If PrevLink<0 Then PrevLink = TotRecord
If NextLink>TotRecord Then NextLink = 0
%>

<div class="row">
  <div class="col-sm-6 col-xs-6 text-right">
    <div id="page-prev"><p><a href="<%= CreaLinkStore(NomeCategoriaFull, CategoriaCOD, pg, arrRecord(1,PrevLink), arrRecord(0,PrevLink), lang) %>" alt="<%= etiPrev %>" title="<%= etiPrev %>"><span class="piccolo"><%= etiPrev %></span><br><%= arrRecord(1,PrevLink) %><br><i class="fas fa-angle-left fa-2x"></i></a></p></div>
  </div>
  <!-- //col -->
  <div class="col-sm-6 col-xs-6 text-left">
    <div id="page-next"><p><a href="<%= CreaLinkStore(NomeCategoriaFull, CategoriaCOD, pg, arrRecord(1,NextLink), arrRecord(0,NextLink), lang) %>" alt="<%= etiNext %>" title="<%= etiNext %>"><span class="piccolo"><%= etiNext %></span><br><%= arrRecord(1,NextLink) %><br><i class="fas fa-angle-right fa-2x"></i></a></p></div>
  </div>
  <!-- //col--> 
</div>
<!-- //row-->



