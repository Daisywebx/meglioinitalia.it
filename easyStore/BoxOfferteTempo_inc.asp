<% 
Dim DataFineOfferta
Dim OreDiff, MinutiDiff

boxstile = ""

'*** FILTRO/RICERCA
selectSQLBox =
If SettoreCOD<>"" Then
	selectSQLBox = selectSQLBox & " AND Settore.SettoreCOD='" & SettoreCOD & "'"
End If
strSQLBox = strSQLBox & " AND SchDataInizio<=CURRENT_TIMESTAMP AND SchDataInizio>'0000-00-00 00:00:00' AND (SchDataFine>=CURRENT_TIMESTAMP OR SchDataFine='0000-00-00 00:00:00')"	

'*** Lettura DB
BoxStoreCreaSQL SelectSQL, 0, OrdinaSQL	

If totBox>-1 Then
 	Response.Write("<section id=""boxcont"" class=""flex-container"">")
	Response.Write("<h2>"& EtiOffertaTempo &"</h2>")
	Response.Write("<ul class=""list-unstyled row"">")
	FOR Box_i = 0 TO totBox
		BoxStoreLeggiDati(Box_i) 	'legge il SQL
		OreDiff = DateDiff("n", Now(), BoxDataFine) \ 60
		MinutiDiff = DateDiff("n", Now(), BoxDataFine) Mod 60 
%>
<div class="article <%= stile %>"> <a href="<%= Boxlink %>">
  <div class="boxico"><img src="<%= BoxIco %>" alt="<%= BoxTitolo %>" title="<%= BoxTitolo %>" /></div>
  <h3 class="boxtitolo"><%= BoxTitolo %></h3>
  <p class="boxtesto"> <%= etiPrezzo %> : <span class="barrato"><%= Euro(ListinoBase) %>&#8364;</span><br />
    <span class="evidword"><%= EtiPrezzoOfferta %> :
    <% If SchRigheTot >1 Then %>
    <%= EtiApartire %>&nbsp;
    <% End If %>
    <%= Euro(PrezzoPub) %>&#8364;</span> <br />
    <span class="evidword2">
    <strong><%= OreDiff %></strong> <%= EtiOre %> <strong><%= MinutiDiff %></strong> <%= EtiMinuti %></span>

  </p>
  <!--boxtesto--></a>
  <button class="compra" onClick="goToURL('parent','<%= Boxlink %>');return false"><%= Capitalize(LVedi) %></button>
</article>
<!--box-->
<% 
	Next 
	Response.Write("</ul></section>")
END IF  'totBox>-1
%>
