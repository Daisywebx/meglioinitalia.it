<%
Function popUpZona()
  Dim bkmRegione, bkmProv
  Dim zonanome, ProvNome
  Dim colstile
  
  colstile = "col-lg-4 col-sm-4 col-xs-6"
  bkmRegione = ""
  bkmProv = ""
  Response.Write("<div class=""row clearcont"">")
  For i_VediMenu=0 to totElencoZoneSped 
	  If bkmRegione<>arrElencoZoneSped(0,i_VediMenu) Then
	  	Response.Write("<div class=""col-lg-12 col-sm-12 col-xs-12""><h6>"& UCASE(arrElencoZoneSped(0,i_VediMenu)) &"</h6></div>")
		bkmRegione = arrElencoZoneSped(0,i_VediMenu)
	  End If
	  zonanome = replace(arrElencoZoneSped(3,i_VediMenu),"Santa ","S.")
	  ProvNome = arrElencoZoneSped(2,i_VediMenu)
		%>
	<div class="<%= colstile %> zonanome"><a <%= FncMenuClassSel(ZonaProvSigla, arrElencoZoneSped(1,i_VediMenu)) %>" href="/pagine/ChangeZona.asp?p=<%= arrElencoZoneSped(1,i_VediMenu)%>"><%= ProvNome %></a> </div>
<% 
  Next 
  Response.Write("</div><!--//row-->")
End Function
popUpZona()
%>
