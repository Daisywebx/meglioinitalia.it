<%
'La ricerca avanzata è attiva solo sul categoria selezionata
If CnfStoreCategorieParamOpz=True AND CategoriaID<>"" Then
	Dim ScriviTitolo
	ScriviTitolo = True 
	
	arrVariantiSel = split(strVarianti,",",-1,1)
	If ParamOpz="" OR IsNull(ParamOpz) Then arrParamSel="99"		'99 per non fare selezionare nessun campo
	arrParamSel = split(ParamOpz,",",-1,1) 
	%>

<div class="boxfiltro">
  <form action="<%= ThisPage %>" method="post" name="frmfiltro" id="frmfiltro">
    <h5>Affina la ricerca: <strong><%= NomeCategoriaFull %></strong></h5>
    <div class="colonna50">
      <label>&nbsp;Cerca</label>
      <input class="bordo" name="strCerca" type="text" id="strCerca" value="<%= Request("strCerca") %>" size="18" />
    </div>
    <div class="colonna50">
      <label>Prezzo</label>
      <select id="MinPrice" name="MinPrice" class="text">
        <option value="0" <%= selected(0,MinPrice) %> >da &#8364; 0</option>
        <option value="250" <%= selected(250,MinPrice) %>>da &#8364; 250</option>
        <option value="500" <%= selected(500,MinPrice) %>>da &#8364; 500</option>
        <option value="750" <%= selected(750,MinPrice) %>>da &#8364; 750</option>
        <option value="1000" <%= selected(1000,MinPrice) %>>da &#8364; 1000</option>
        <option value="1500" <%= selected(1500,MinPrice) %>>da &#8364; 1500</option>
      </select>
      &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
      <select id="MaxPrice" name="MaxPrice" class="text">
        <option value="100000"<%= selected(100000,MaxPrice) %>>a No Limiti</option>
        <option value="249" <%= selected(249,MaxPrice) %>>a &#8364; 249</option>
        <option value="499" <%= selected(499,MaxPrice) %>>a &#8364; 499</option>
        <option value="749" <%= selected(749,MaxPrice) %>>a &#8364; 749</option>
        <option value="999" <%= selected(999,MaxPrice) %>>a &#8364; 999</option>
        <option value="1499" <%= selected(1499,MaxPrice) %>>a &#8364; 1499</option>
        <option value="1999" <%= selected(1999,MaxPrice) %>>a &#8364; 1999</option>
        <option value="2999" <%= selected(2999,MaxPrice) %>>a &#8364; 2999</option>
      </select>
    </div>
    <div class="clear">&nbsp;</div>
    <%
	If TotVarianti>-1 Then
		Dim bolfound
		Dim MostraRiga
		Dim MarcaBmk
		
		MarcaBmk = 0
	
	  For i_param=0 TO TotVarianti
		  MostraRiga = False
		  If len(CategoriaID)=9 AND arrVarianti(2,i_param)=CategoriaID Then
			  MostraRiga = True
		  End If
		  If len(CategoriaID)=6 AND arrVarianti(2,i_param)=CategoriaID Then
			  MostraRiga = True
		  End If
		  If len(CategoriaID)=3 AND left(arrVarianti(2,i_param),3)=cstr(CategoriaID) Then
			  MostraRiga = True
		  End If
		  If MostraRiga = True AND MarcaBmk<>arrVarianti(0,i_param) Then
			  MarcaBmk = arrVarianti(0,i_param)
			  MostraRiga = True
		  Else
			  MostraRiga = False
		  End If''MostraRiga
		  If MostraRiga=True Then  
			If ScriviTitolo=True Then
				Response.Write("<h5 class=""clear"">" & EtiVarianti &"</h5>")
				ScriviTitolo = False
			End If
		  %>
    <div class="colonna25">
      <input name="VariantiID" type="checkbox" value="<%= arrVarianti(0,i_param) %>" <%= SimpleArrayChecked(arrVarianti(0,i_param), arrVariantiSel) %> />
      <%= arrVarianti(1,i_param) %></div>
    <%
		  End If''MostraRiga
	  Next
	End If 	'TotVarianti>-1 
	
	If CnfStoreCategorieParamOpz = True Then
		If totLabel>-1 Then
		  'Response.Write("<h5  class=""clear"">Caratteristiche</h5>")
			  For i_param=0 To 9
				  If arrLabel(i_param,ParamAttivi)<>"" Then
					  'NOTA: il volore della selezione è i_param (numero ordinamento campo)
					   %>
    <div class="colonna25">
      <input name="param" type="checkbox" value="<%= i_param %>" <%= SimpleArrayChecked(i_param, arrParamSel)%> />
      <span><%= arrLabel(i_param,ParamAttivi) %></span></div>
    <% 
				  End If	'arrLabel(i_param)<>"" 
			  Next
		End If		'totLabel>-1
	End If			' CnfStoreCategorieParamOpz
		'*** sezione evid
		For i = 1 to 3
			If eval("Evid"& i &"Max")=0 Then
				ScriviTitolo = False 
			End If
		Next
		If ScriviTitolo=True Then	
	  %>
    <h5 class="clear">Visualizza i prodotti</h5>
    <p>
      <% For i = 1 to 3 %>
      <% If eval("Evid"& i &"Max")>0 Then %>
      <input name="evid<%= i %>" type="checkbox" value="1" />
      <%= eval("LEvid"&i) %>&nbsp;&nbsp;&nbsp;
      <% End If %>
      <% Next %>
    </p>
    <% 
	  
	  End If	'ScriviTitolo=True	- sezione evid
	%>
    <div class="clear">&nbsp;</div>
    <div align="right">
      <button type="button" class="btnmedioscuro" onclick="clearForm(this.form)">Reset</button>
      &nbsp;&nbsp;&nbsp;&nbsp;
      <button type="submit" class="btn btn-primary"><%= lcerca %></button>
      <input name="bolCerca" type="hidden" value="1" />
      <input name="CategoriaID" type="hidden" value="<%= CategoriaID %>" />
    </div>
  </form>
</div>
<!--boxfiltro -->
<% End If 	'CategoriaID %>
