<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<% 
ModuloID = 3

DIm PortaleID
Dim SQL, rs
Dim sfoglia
Dim iniz
Dim pg, PgTot, rowcount
Dim i

iniz = request("iniz")
If iniz="" Then
	iniz = "A"
End If
sfoglia = ThisPage & "?iniz=" & iniz 

ConnectionApri()
%>
<!--#include virtual="/pagine/layout/PageTplStart.asp"-->
<div class="container">

	  <table width="100%" align="center" cellpadding="4" cellspacing="0" bordercolor="#FFFFFF" bgcolor="#E2E2E2" id="alfabetico">
            <tr>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=A">A</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=B">B</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=C">C</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=D">D</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=E">E</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=F">F</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=G">G</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=H">H</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=I">I</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=J">J</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=K">K</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=L">L</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=M">M</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=N">N</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=O">O</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=P">P</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=Q">Q</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=R">R</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=S">S</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=T">T</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=U">U</a></td>
              <td width="4%"><a href="<%= ThisPage() %>?iniz=V">V</a></td>
              <td width="3%"><a href="<%= ThisPage() %>?iniz=W">W</a></td>
              <td width="3%"><a href="<%= ThisPage() %>?iniz=X">X</a></td>
              <td width="3%"><a href="<%= ThisPage() %>?iniz=Y">Y</a></td>
              <td width="3%"><a href="<%= ThisPage() %>?iniz=Z">Z</a></td>
            </tr>
      </table>
	  
<%
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT Portale.PortaleID, Portale.AnagraficaID, Portale.POazienda, Categoria.CategoriaID, Categoria.CatNome"& LangArea &", Settore.SettoreNome" & LangArea
SQL = SQL & " FROM Settore RIGHT JOIN ((Portale LEFT JOIN PortalexCategoria ON Portale.PortaleID = PortalexCategoria.PortaleID) LEFT JOIN Categoria ON PortalexCategoria.CategoriaID = Categoria.CategoriaID) ON Settore.SettoreID = Categoria.SettoreID"
SQL = SQL & " WHERE Portale.POvisibile='1'"
SQL = SQL & " AND left(POazienda, 1)='" & iniz & "'"
SQL = SQL & " ORDER BY Portale.POAzienda"
' Response.Write( SQL )
' Response.End
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
If rs.EOF Then
	Response.Write "non sono state trovati nominativi"
Else

	 %>
	 <!-- paginazione -->
	  <div class="paginaz"><%= rs.recordcount %> risultati: 
		<% If pg > 1 Then  %>
		&lt;&lt;&nbsp;<a href="<%= sfoglia %>&amp;pg=<%= pg-1 %>">indietro</a> 
		&nbsp;&nbsp; 
		<% End If ' pg > 1 %>
		<%
		For i = 1 To PgTot 
			If i <> cINT( pg ) THEN %>
		<a href="<%= sfoglia %>&amp;pg=<%=i%>"><%=i%></a> 
		<% ELSE %>
		<b>[ <%=i%> ]</b> 
		<% END IF %>
		<% NEXT %>
	  <% If cint(pg) < cint(PgTot) Then  %>
	  <a href="<%= sfoglia %>&amp;pg=<%= pg+1 %>">avanti</a>&nbsp;&gt;&gt; 
	  <% End If %> </div>
	  <!-- paginazione --> <ul>
		<%
	 DO WHILE Not rs.EOF
	 	Response.Write("<li><a href=""index.asp?ID="&rs("PortaleID")&""">"& rs("POAzienda") & "</a><br />" & rs("SettoreNome" & LangArea) & " - " & rs("CatNome" & LangArea) & "</li>")
	
		rs.MoveNext
	Loop
End If
%>
	  </ul>
	  <%
  rs.Close
  Set rs = Nothing
  %>
</div>

<!--#include virtual="/pagine/layout/PageTplEnd1.asp"-->

<!--#include virtual="/pagine/layout/PageTplEnd2.asp"-->
<%
ConnectionChiudi()
%>
