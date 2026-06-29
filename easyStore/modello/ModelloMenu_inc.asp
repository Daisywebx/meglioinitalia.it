<form name="FrmCercaMarca" id="FrmCercaMarca">
  <%
Dim MarcaIDsel
Dim arrMarca, totMarca
Dim ModelloIDsel, MarcaModelloSel
Dim ConnCatModelli, strConnCatModelli
Dim arrModelli, totModelli
Dim arrCatModelli, totCatModelli
DIm arrMarcheModelli, TotMarcheModelli
Dim SQLSchede, rsSchede
Dim SQLCat, rsCat
Dim i_modello
Dim ParamBack
Dim arrParam, i_param
Dim LinkModello

LinkModello = ""

MarcaIDsel = request("VariantiID")
CategoriaID = request("CategoriaID")
ModelloIDsel = request("ModelloID") 
MarcaModelloSel = request("ModVariantiID") 
ParamBack = Request.ServerVariables("QUERY_STRING")

If CategoriaID<>"" Then 
	CategoriaID=left(CategoriaID,3)
End If

If ParamBack<>"" Then
	LinkModello = ParamPagina(ParamBack, "VariantiID")
	LinkModello = ParamPagina(LinkModello, "ModelloID")
	LinkModello = ParamPagina(LinkModello, "ModVariantiID")
	If LinkModello<>"" Then LinkModello = replace(LinkModello,"?", "")
End If

Set rsSchede = Server.CreateObject("ADODB.Recordset")

'*** Elenco Marche disponibili
If not IsArrayEmpty(Session("MarcheDisp"))=0 Then
	SQLSchede = "SELECT DISTINCT(Varianti.VariantiID), Varianti.VarNome"& LangAreaPred
	SQLSchede = SQLSchede & " FROM Varianti RIGHT JOIN (CatSchedexModelli LEFT JOIN CatModelli ON CatSchedexModelli.ModelloID = CatModelli.ModelloID) ON Varianti.VariantiID = CatModelli.VariantiID"
	SQLSchede = SQLSchede & " GROUP BY Varianti.VariantiID, Varianti.VarNome"& LangAreaPred
	SQLSchede = SQLSchede & " ORDER BY Varianti.VarNome"& LangAreaPred
'	Response.Write(SQLSchede & "<br />")
'	Response.End
	rsSchede.Open SQLSchede, connection
  	If rsSchede.EOF Then
  		totMarca = -1
  	Else
		arrMarca = rsSchede.GetRows()
		totMarca = cint(UBOUND(arrMarca,2))
  	End If
	rsSchede.Close
	Session("MarcheDisp")= arrMarca
End If
arrMarca = Session("MarcheDisp")
totMarca = UBOUND(arrMarca,2)
%>
  <p>Scegli la marca della stampante:</p>
  <select name="VariantiID" id="jumpVariantiID" onchange="AggiornaElencoModelli(this.value); return false;">
    <option value="">- <%= lScegli %> -</option>
    <% For i_modello=0 to totMarca %>
    <option value="<%= ThisPage %>?VariantiID=<%= arrMarca(0,i_modello) %><%= LinkModello %>" <%= selected(arrMarca(0,i_modello), MarcaIDsel ) %>><%= arrMarca(1,i_modello) %></option>
    <% Next %>
  </select>
  <% '*** Modelli Prodotti
If MarcaIDsel<>"" Then
  SQLSchede = "SELECT DISTINCT(CatSchedexModelli.ModelloID), ModelloNome"
  SQLSchede = SQLSchede & " FROM CatModelli "
  SQLSchede = SQLSchede & " INNER JOIN CatSchedexModelli ON CatModelli.ModelloID=CatSchedexModelli.ModelloID"
  SQLSchede = SQLSchede & " WHERE VariantiID=" & MarcaIDsel
  SQLSchede = SQLSchede & " ORDER BY ModelloNome ASC"
  rsSchede.Open SQLSchede, connection
  If NOT rsSchede.EOF Then
	  arrModelli = rsSchede.GetRows()
	  totModelli = cint(UBOUND(arrModelli,2))
  Else
	  totModelli = -1
  End If
  rsSchede.Close
  Set rsSchede = Nothing
  Session("ModelliDisp")= arrModelli

  arrModelli = Session("ModelliDisp")
  totModelli = cint(UBOUND(arrModelli,2))
  %>
  <p>Scegli il modello:</p>
  <select name="jumpModelloID" id="jumpModelloID" onchange="alderJumpMenu('parent',this,0)" class="combo">
    <option value=""><%= lscegli %></option>
    <% 
	  For i_modello=0 to totModelli 
  %>
    <option value="/easyStore/index.asp?ModelloID=<%= arrModelli(0,i_modello) %><%= LinkModello %>" <%= selected(arrModelli(0,i_modello), ModelloIDsel) %>><%= arrModelli(1,i_modello)%></option>
    <% Next %>
  </select>
  <%
End If


End If 
%>
</form>
