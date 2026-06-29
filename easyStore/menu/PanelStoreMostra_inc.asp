<%
Dim item, fixitem
'Dim VarBmk

'verifico se i parametri arrivo da Form o querystring (paginazione)
'If Request.Form<>"" Then 
'	arrParamCerca = Request.Form
'Else
'	arrParamCerca = Request.Querystring
'End If
%>

<div id="storepanel" class="clearfix">
  <%
If DoubleViewStore=True AND (bolSeleziona=True OR bolCerca=True) Then 
	Response.Write("<div class=""float-start"">")
	MostraDoubleView()
	Response.Write("</div>")
End If	'DoubleView	
%>
  <div class="float-start">
    <% 
	'*** Pagine
	  CreaPaginazione pg, TotSchede, StorePaging, 10, strLink 	
	%>
  </div>
  <div class="float-end">
    <form role="form" action="<%= ThisPage %>" method="post" name="FrmOrdina" id="FrmOrdina" class="form-inline">
      <% 
	strSelect_onChange = " onChange=""document.FrmOrdina.submit()""" 
	If TotSchede>1 Then  
	%>
      <select class="form-select" size="1" name="ordina" <%= strSelect_onChange %>>
        <option value=""><%= etiOrdinaPer %></option>
        <option value="last" <%= selected("last", ordina) %>><%= etiNovita %></option>
        <option value="SchNome<%= LangArea %>" <%= selected("SchNome"&LangArea, ordina) %>><%= lNome %></option>
        <% If opzVarianti = True AND VariantiID=0 Then %>
        <option value="VarNome<%= LangArea %>" <%= selected("VarNome"&LangAreaPred, ordina) %>><%= EtiVarianti %></option>
        <% End If 
			If TipoUtente>=eSUtentePrezzoVedi Then  %>
        <option value="SchPrezzo ASC" <%= selected("SchPrezzo ASC", ordina) %>><%= etiPrezzoBasso %></option>
        <option value="SchPrezzo Desc" <%= selected("SchPrezzo DESC", ordina) %>><%= etiPrezzoAlto %></option>
        <% End If %>
      </select>
      <% End If '''TotSchede>1 %>
      <% If bolcerca=True Then
		  FOR each item in Request.Form
			fixItem = Server.HTMLEncode(Request( item ) )
			If item<>"ordina" AND item<>"pg" Then
			'***ATTENZIONE!! Non passare la pagina (pg) !!!!     %>
      <input name="<%=item %>" type="hidden" value="<%= fixItem %>" />
      <% End If
		  NEXT
	    Else
		  FOR each item in Request.Querystring
			fixItem = Server.HTMLEncode(Request( item ) )
			If item<>"ordina" AND item<>"pg" AND item<>"CategoriaCOD" AND item<>"VariantiID" Then %>
      <input name="<%=item %>" type="hidden" value="<%= fixItem %>" />
      <% 		
			End If
		  NEXT
          
		  If CategoriaCOD<>"" Then %>
      <input name="CategoriaCOD" type="hidden" value="<%= CategoriaCOD %>">
      <% End If 
			  
           If VariantiID>0 Then %>
      <input name="VariantiID" type="hidden" value="<%= VariantiID %>">
      <% End If  %>
      <input name="bolcerca" type="hidden" value="1">
      <% End If   %>
    </form>
  </div>
  <!-- //col--> 
  
</div>
<!--storepanel row--> 