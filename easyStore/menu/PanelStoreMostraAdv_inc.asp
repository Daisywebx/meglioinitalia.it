<div id="storepanel" class="clearfix">
  <form role="form" action="<%= ThisPage %>" method="post" name="FrmFiltra" id="FrmFiltra">
    <% 
	strSelect_onChange = " onChange=""document.FrmFiltra.submit()""" 
	'If TotSchede>1 Then  
	
	  '***** VARIANTI
	  arrMarcheSel = split(request("VariantiID[]"),",")
	  RicercaAdvMarcheArr(0)	
	  'ATTENZIONE!!! Viene contata anche VariantiID=0!!! 
	  If totVariantiCerca>-1 Then 
	  	Response.Write("<div class=""panel-filtro""><label>"& etiVarianti&"&nbsp;</label>")
		Response.Write("<select class=""js-basic-multiple form-control"" name=""VariantiID[]"" multiple=""multiple"" >")
		For i_param=0 TO totVariantiCerca
		  MostraRiga = False
		
		  If itemBmk<>arrVariantiCerca(0,i_param) Then
			itemBmk = arrVariantiCerca(0,i_param)
			MostraRiga = True
		  Else
			MostraRiga = False
		  End If''MostraRiga
		  If MostraRiga=True Then  
%>
    <option value="<%= arrVariantiCerca(0,i_param) %>" <%= SimpleArraySelected(Trim(arrVariantiCerca(0,i_param)), arrMarcheSel) %>> <%= arrVariantiCerca(1,i_param) %> </option>
    <%
			End If''MostraRiga
		Next
		Response.Write("</select></div>")
	End If	'totVariantiCerca>0
	
		%>
    <!-- ***************** Finalità d'uso (modelli) ************ -->
    <%
    If opzModelli=True  Then
	  arrModelliSel = split(request("ModelloID[]"),",")
	  RicercaAdvModelliArr()	

	  If totModelliCerca>0 Then 
	   '*** Finalità d'uso (modelli)
	   Response.Write("<div class=""panel-filtro""><label>"& etiModelli &"&nbsp;</label>")
	   Response.Write("<select class=""js-basic-multiple form-control"" name=""ModelloID[]"" multiple=""multiple"" >")
		  itemBmk = 0
		  For i_param=0 TO totModelliCerca
			  MostraRiga = False
			  If itemBmk<>arrModelliCerca(0,i_param) Then
				itemBmk = arrModelliCerca(0,i_param)
				MostraRiga = True
			  Else
				MostraRiga = False
			  End If''MostraRiga
			  If MostraRiga=True Then  
			  %>
    <option value="<%= arrModelliCerca(0,i_param) %>" <%= SimpleArraySelected(Trim(arrModelliCerca(0,i_param)), arrModelliSel) %>> <%= arrModelliCerca(1,i_param) %> </option>
    <%
			  End If''MostraRiga
		  Next
		  Response.Write("</select></div>")
	  End If	'totModelliCerca>0
	End If	'Tipoutente=100
    %>
    <!-- ***************** Materiale ***************** -->
    <div class="panel-filtro">
      <label><%= etiComposiz %></label>
      <!--#include virtual="/easyStore/composiz/ComposizListSel_inc.asp"--></div>
    <%  
'*** "Tipologia" - Num1
arrMarcheSel = split(Num1,",")
RicercaAdvMarcheArr(1)
If totVariantiCerca>-1 Then 
	
%>
    <div class="panel-filtro">
      <label><%= etiVarGruppo(1) %></label>
      <% creaSelectArr "Num1", arrVariantiCerca, "js-basic-single", Num1 %>
    </div>
    <% End If

''*** "Classe di sicurezza" - Num2
arrMarcheSel = split(Num2,",")
RicercaAdvMarcheArr(2)
If totVariantiCerca>-1 Then 
	
%>
    <div class="panel-filtro">
      <label><%= etiVarGruppo(2) %></label>
      <% creaSelectArr "Num2", arrVariantiCerca, "js-basic-single", Num2 %>
    </div>
    <% End If

''*** "Classe di sicurezza" - Num3
arrMarcheSel = split(Num3,",")
RicercaAdvMarcheArr(3)
If totVariantiCerca>-1 Then 
	
%>
    <div class="panel-filtro">
      <label><%= etiVarGruppo(3) %></label>
      <% creaSelectArr "Num3", arrVariantiCerca, "js-basic-single", Num3 %>
    </div>
    <% End If

''*** "Dettagli" - Num4
arrMarcheSel = split(Num4,",")
RicercaAdvMarcheArr(4)
If totVariantiCerca>-1 Then 
	
%>
    <div class="panel-filtro">
      <label><%= etiVarGruppo(4) %></label>
      <% creaSelectArr "Num4", arrVariantiCerca, "js-basic-single", Num4 %>
    </div>
    <% End If
%>
    
    <!-- ***************** ORDINA ***************** -->
    <div class="panel-filtro">
      <label><%= etiOrdinaPer %></label>
      <select class="form-control js-basic-single" size="1" name="ordina" <%= strSelect_onChange %>>
        <option value="SchNome<%= LangArea %>" <%= selected("SchNome"&LangArea, ordina) %>><%= lNome %></option>
        <% If opzVarianti = True AND VariantiID=0 Then %>
        <option value="VarNome<%= LangArea %>" <%= selected("VarNome"&LangAreaPred, ordina) %>><%= EtiVarianti %></option>
        <% End If 
	  
			If TipoUtente>=eSUtentePrezzoVedi Then  %>
        <option value="SchPrezzo ASC" <%= selected("SchPrezzo ASC", ordina) %>><%= etiPrezzoBasso %></option>
        <option value="SchPrezzo DESC" <%= selected("SchPrezzo DESC", ordina) %>><%= etiPrezzoAlto %></option>
        <% End If %>
      </select>
    </div>
    <!--//panel-filtro-->
    
    <% If CategoriaCOD<>"" Then %>
    <input name="CategoriaCOD" type="hidden" value="<%= CategoriaCOD %>">
    <% End If  %>
    <input name="bolcerca" type="hidden" value="1">
    <input name="strCerca" type="hidden" value="<%= strCerca %>">
    <!--<button type="submit" class="btn btn-submit"><%= btnsubmit %></button>-->
    
    <%' End If 'TotSchede>1  %>
  </form>
</div>
<!--storepanel --> 