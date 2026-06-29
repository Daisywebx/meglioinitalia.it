<% 
Dim PrevLink, NextLink
Dim SQLLink, rsLink
Dim posiz

posiz = 0
'**************  Inizio navigazione scheda next e prev product 
Set rsLink = Server.CreateObject("ADODB.Recordset")
SQLLink = "SELECT Pages.PageID, Titolo" & LangArea
SQLLink = SQLLink & " FROM ((Settore RIGHT JOIN ((Pages LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID) LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID) ON Settore.SettoreID = Categoria.SettoreID) LEFT JOIN Varianti ON Pages.VariantiID = Varianti.VariantiID) LEFT JOIN MenuSezioni ON Pages.MenuPos = MenuSezioni.MenuSezPos"
SQLLink = SQLLink & " WHERE Categoria.CategoriaCOD='" & CategoriaCOD & "' AND Visibile='1' AND Pages.MenuPos='"& SezioneAttiva &"' AND MenuLiv=" & PageLiv
If ModMultiLingua=True Then
	SQLLink = SQLLink & " AND Visibile" & LangArea &"='1'"
End If
SQLLink = SQLLink& " ORDER BY PageCod, MenuList"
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
	If arrRecord(0,i)=PageID Then
		posiz = FixNumInt(i,0)
		Exit For
	End If
Next
PrevLink = posiz-1
NextLink = posiz+1
If PrevLink<0 Then PrevLink = TotRecord
If NextLink>TotRecord Then NextLink = 0
%>
<% If posiz>0 Then %>
<div class="row row-eq-height">
  <div class="col-sm-6 col-xs-6 text-right">
    <div id="page-prev"><p><a href="<%= CreaLinkNews(arrRecord(1,PrevLink), arrRecord(0,PrevLink),lang) %>" alt="<%= etiPrev %>" title="<%= etiPrev %>"><span class="piccolo"><%= etiPrev %></span><br><%= arrRecord(1,PrevLink) %><br><i class="fas fa-angle-left fa-2x"></i></a></p></div>
  </div>
  <!-- //col -->
  <div class="col-sm-6 col-xs-6 text-left">
    <div id="page-next"><p><a href="<%= CreaLinkNews(arrRecord(1,NextLink), arrRecord(0,NextLink),lang) %>" alt="<%= etiNext %>" title="<%= etiNext %>"><span class="piccolo"><%= etiNext %></span><br><%= arrRecord(1,NextLink) %><br><i class="fas fa-angle-right fa-2x"></i></a></p></div>
  </div>
  <!-- //col--> 
</div>
<!-- //row-->
<% End If 'posiz>0 %>
