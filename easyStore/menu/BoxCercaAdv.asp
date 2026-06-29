<%  
If ProdDataVedi = True Then FrmAttivaLibrerie = True		'serve per date

Dim arrBoxCercaAdv
Dim bolCercaBoxStringa, bolCercaBoxPrezzo, bolCercaBoxEvid
Dim MostraRiga
Dim arrModelliCerca, totModelliCerca
Dim itemBmk, bolfound
Dim bolEvid1, bolEvid2, bolEvid3, bolEvidSconto
Dim bolMostraBottoni
Dim i_boxCerca

strInput_onClick = " onClick=""document.frmCercaAdv.submit()""" 

'bolcerca = True	'??? non sono sicura
bolCercaBoxStringa = False
bolCercaBoxEvid = True
bolCercaBoxPrezzo = False
'If TipoUtente>=eSUtentePrezzoVedi Then  bolCercaBoxPrezzo = True
bolMostraBottoni = False
 
If ModuloID=2 Then PageCod = CategoriaCOD
'If pagecod="" Then bolCercaBoxEvid = False
arrParamSel = Fixtesto(request("param"))
'VariantiID = Fixtesto(request("VariantiID"))
'If VariantiID="" OR IsNull(VariantiID) Then 
'	VariantiID = "0"
'Else
'	arrMarcheSel = split(VariantiID,",",-1,1)
'End If
'
If arrParamSel="" OR IsNull(arrParamSel) Then 
	arrParamSel="99"	'99 per non fare selezionare nessun campo
Else
	arrParamSel = split(arrParamSel,",",-1,1)
End If

If ModuloID = 2 Then  
  Dim BoxCercaSQL
  BoxCercaSQL = ""
  If collezione>0 Then 
  	CercaAdvParam = "&collezione="& collezione
    BoxCercaSQL = " AND SchCollezione=" & collezione
  End If
  If stagione>0 Then 
  	CercaAdvParam = CercaAdvParam & "&season="& stagione
	BoxCercaSQL = BoxCercaSQL & " AND CatSchede.SchStagione=" & stagione
  End If
  If VariantiID>0 Then 
  	CercaAdvParam = CercaAdvParam & "&VariantiID="& VariantiID
	BoxCercaSQL = BoxCercaSQL & " AND CatSchede.VariantiID=" & VariantiID
  Else
  	If Request("VariantiID")<>"" AND FixNumInt(Request("VariantiID"),0)<>0 Then BoxCercaSQL = BoxCercaSQL & " AND CatSchede.VariantiID IN (" &  FixNumInt(Request("VariantiID"),0) & ")"
  End If
  If ModelloID<>"0" Then 
	  CercaAdvParam = CercaAdvParam = CercaAdvParam & "&ModelloID="& ModelloID
	  BoxCercaSQL = BoxCercaSQL & " AND catschedexmodelli.ModelloID=" & ModelloID
  End If

  If CategoriaCOD<>"" Then
  	ContaEvid(" WHERE CatSchede.SchVisibile='1'" &  BoxCercaSQL &" AND Categoria.CategoriaCOD='" & CategoriaCOD) & "'"
  Else
 	ContaEvid(" WHERE CatSchede.SchVisibile='1'" &  BoxCercaSQL)
  End If
  If bolEvid1=0 AND bolEvid2=0 AND bolEvid3=0 AND bolEvidSconto=0 Then bolCercaBoxEvid = False
  If request("slider-enabled")="1" Then CercaAdvParam = CercaAdvParam & "&rangeprezzo=" & rangeprezzo
'*****
%>

<form action="<%= CreaLinkStoreIndex(lang) %>" method="post" class="vertical" name="frmCercaAdv" id="frmCercaAdv">
  <%
  If VariantiID>0 Then
	paramback = paramPagina(CercaAdvParam,"VariantiID")
	'Response.Write(paramback)
	Response.Write("<div class=""mb-3 clearfix""><span class=""float-end""><img src=""/easyUp/logo/min/"& Varlogo &""" alt="""& Varnome &""" style=""max-width:100px;""></span>Hai selezionato:<br><a class=""close text-danger float-start"" aria-label=""Close"" href=""/easyStore/index.asp?CategoriaCOD="& categoriaCOD & paramback & """><span aria-hidden=""true"">&times;</span></a>&nbsp;"& VarNome)
	If strVarianti<>""  Then Response.Write(" e altre...")
	Response.Write("</div>")
  End If  
  '*** STRCERCA
  If strCerca<>"" Then
	Response.Write("<div class=""mb-3 clearfix"">Hai cercato: <strong>"& strCerca&"</strong></div>") 
  End If
    '*** STAGIONI
  If cnfStoreStagioni = True AND TipoUtente=999 Then
	  Response.Write("<div id=""CercaAdv-Stagioni"" class=""mb-3""><div class=""heading brd-std ""><h4><a data-bs-toggle=""collapse"" data-parent=""#CercaAdv-Stagioni"" href=""#collapseStagioni"" aria-expanded=""true"">"& etiStagioni &"<span class=""float-end""><i class=""fas fa-angle-down""></i></span></a></h4></div>")
	  Response.Write("<div id=""collapseStagioni"" class=""panel-collapse collapse show""><ul class=""list-unstyled listabottoni listabottoni-lg"">") 
	  For i_boxCerca=0 to UBOUND(arrStagione,2)
		Response.Write("<li><label for=""stagione_"& i_boxCerca &""" class=""checkbox-cont""><input name=""stagione"" id=""stagione_"& i_boxCerca &""" type=""radio"" value="""& arrStagione(0,i_boxCerca) &""" "& checked(arrStagione(0,i_boxCerca), stagione)&" "& strInput_onClick&"> <span class=""checkmark checkmark-radio""></span>&nbsp; " & arrStagione(1,i_boxCerca) & "</label></li>")
	  Next
	  Response.Write("<li><label for=""collezione_"& i_boxCerca &""" class=""checkbox-cont""><input name=""collezione"" id=""collezione_"& i_boxCerca &""" type=""radio"" value=""0"" "& checked(0, collezione)&" "& strInput_onClick&"><span class=""checkmark checkmark-radio""></span>&nbsp;"& LVediTutti &"</label></li>")
	  Response.Write("</div>")
	  Response.Write("</div><!--CercaAdv-Collezioni--><div class=""clearfix""></div>") 
  End If		'cnfStoreCollezioni
  '*** COLLEZIONI
  If cnfStoreCollezioni = True AND TipoUtente=999 Then
	  Response.Write("<div id=""CercaAdv-Collezioni"" class=""mb-3""><div class=""heading brd-std ""><h4><a data-bs-toggle=""collapse"" data-parent=""#CercaAdv-Collezioni"" href=""#collapseCollezioni"" aria-expanded=""true"">"& EtiCollezioni &"<span class=""float-end""><i class=""fas fa-angle-down""></i></span></a></h4></div>")
	  Response.Write("<div id=""collapseCollezioni"" class=""panel-collapse collapse show""><ul class=""list-unstyled listabottoni listabottoni-lg"">") 
	  For i_boxCerca=0 to UBOUND(arrCollection,2)
		Response.Write("<li><label for=""collezione_"& i_boxCerca &""" class=""checkbox-cont""><input name=""collezione"" id=""collezione_"& i_boxCerca &""" type=""radio"" value="""& arrCollection(0,i_boxCerca) &""" "& checked(arrCollection(0,i_boxCerca), collezione)&" "& strInput_onClick&"> <span class=""checkmark checkmark-radio""></span>&nbsp; " & arrCollection(1,i_boxCerca) & "</label></li>")
	  Next
	  Response.Write("<li><label for=""collezione_"& i_boxCerca &""" class=""checkbox-cont""><input name=""collezione"" id=""collezione_"& i_boxCerca &""" type=""radio"" value=""0"" "& checked(0, collezione)&" "& strInput_onClick&"><span class=""checkmark checkmark-radio""></span>&nbsp;"& LVediTutti &"</label></li>")
	  Response.Write("</div>")
	  Response.Write("</div><!--CercaAdv-Collezioni--><div class=""clearfix""></div>") 
  End If		'cnfStoreCollezioni
	
	'*** CATEGORIA
	Response.Write("<div id=""CercaAdv-Categorie"" class=""mb-3""><div class=""heading brd-std ""><h4><a data-bs-toggle=""collapse"" data-parent=""#CercaAdv-Categorie"" href=""#collapseCategorie"" aria-expanded=""true"">"& EtiCategorie &"<span class=""float-end""><i class=""fas fa-angle-down""></i></span></a></h4></div>")
	Response.Write("<div id=""collapseCategorie"" class=""panel-collapse collapse show"">") 
	MenuPosiz = 3	'devo specificare un MenuPosiz>2 altrimenti MenuStore rimane sempre aperto
	ScriviMenuStore BoxCercaSQL, ""
	If BoxCercaSQL<>"" AND TipoUtente=999 Then ' mostro il bottone solo quando serve
	%>
  <div class="text-center"><a class="btn btn-light" href="/easyStore/index.asp"><i class="fas fa-level-up" aria-hidden="true"></i> &nbsp;<%= etiCategorie %></a></div>
  <% 
	End If
	Response.Write("</div>")
	Response.Write("</div><!--CercaAdv-Categorie-->") 
	'End If		' pagecod<>"" OR request("bolCerca")="1" Then
	
	If CnfStoreCategorieParamOpz=True AND CategoriaCOD<>"" AND TipoUtente=999 Then
		If totLabel>-1 Then
		  '*** CRITERI
		  Response.Write("<div id=""CercaAdv-Criteri"" class=""mb-3""><div class=""heading brd-std ""><h4><a data-bs-toggle=""collapse"" data-parent=""#CercaAdv-Collezioni"" href=""#collapseCriteri"" aria-expanded=""true"">"& etiFiltri &"<span class=""float-end""><i class=""fas fa-angle-down""></i></span></a></h4></div>")
		  Response.Write("<ul id=""collapseCriteri"" class=""panel-collapse collapse show"">") 
		  For i_param=0 To 9
			  If arrLabel(i_param,ParamAttivi)<>"" Then
				  'NOTA: il volore della selezione è i_param (numero ordinamento campo)
				   %>
  <li>
    <input name="param" type="checkbox" id="param_<%= i_param %>" value="<%= i_param %>" <%= SimpleArrayChecked(i_param, arrParamSel)%> <%= strInput_onClick %>>
    &nbsp;&nbsp;
    <label for="param_<%= i_param %>" class="inline"><%= arrLabel(i_param,ParamAttivi)  %></label>
  </li>
  <% 
			  End If	'arrLabel(i_param)<>"" 
		  Next
		Response.Write("</ul>")
		Response.Write("</div><!--CercaAdv-Criteri-->") 
	  End If		'totLabel>-1
	End If		'CnfStoreCategorieParamOpz

    If bolCercaBoxStringa=True Then 
		bolMostraBottoni = True 
		%>
  <div class="input-group">
    <label for="strCerca"><%= lCerca %></label>
    <input class="form-control" name="strCerca" type="text" id="strCerca" value="<%= Request("strCerca") %>"  />
  </div>
  <!--input-group-->
  <% End If 'bolCercaBoxStringa
	'***** VARIANTI
	If opzVarianti = True Then
		RicercaAdvMarcheArr(0)	
		'ATTENZIONE!!! Viene contata anche VariantiID=0!!! 
		If totVariantiCerca>0 Then 
			bolMostraBottoni = True 
			Response.Write("<div id=""CercaAdv-Marche"" class=""mb-3""><div class=""heading brd-std ""><h4><a data-bs-toggle=""collapse"" data-parent=""#CercaAdv-Marche"" href=""#collapseMarche"" aria-expanded=""true"">"& etiVarianti &"<span class=""float-end""><i class=""fas fa-angle-down""></i></span></a></h4></div>")
			Response.Write("<ul id=""collapseMarche"" class=""list-unstyled collapse show"">")
			itemBmk = 0
			For i_param=0 TO totVariantiCerca
				MostraRiga = False
		'		If len(CategoriaCod)=9 AND arrVariantiCerca(4,i_param)=CategoriaID Then
		'		  MostraRiga = True
		'		End If
		'		If len(CategoriaCod)=6 AND arrVariantiCerca(3,i_param)=CategoriaID Then
		'		  MostraRiga = True
		'		End If
		'		If len(CategoriaCod)=3 AND left(arrVariantiCerca(3,i_param),3)=cstr(CategoriaID) Then
		'		  MostraRiga = True
		'		End If
				If itemBmk<>arrVariantiCerca(0,i_param) Then
					itemBmk = arrVariantiCerca(0,i_param)
					MostraRiga = True
				Else
					MostraRiga = False
				End If''MostraRiga
				If MostraRiga=True Then  
				%>
	<li>
		<label for="VariantiID_<%= i_param %>" class="checkbox-cont">
		<input type="checkbox" name="VariantiID" id="VariantiID_<%= i_param %>" value="<%= arrVariantiCerca(0,i_param) %>" <%= SimpleArrayChecked(Trim(arrVariantiCerca(0,i_param)), arrMarcheSel) %>  <%= strInput_onClick %>>
		<span class="checkmark"></span>&nbsp; <%= arrVariantiCerca(1,i_param) %></label>
	</li>
	<%
				End If''MostraRiga
		  Next
		  Response.Write("</ul></div><!--CercaAdv-Marche-->")
		End If		'totVariantiCerca
	End If 'opzVarianti
	
	If opzModelli=True Then
	  RicercaAdvModelliArr()	
	  If totModelliCerca>0 Then 
	  	MostraRiga = False
		For i_param=0 TO totModelliCerca
		  If arrModelliCerca(2,i_param) = CategoriaCOD Then
			MostraRiga = True
			Exit For
		  End If 
	  	Next
	  If MostraRiga = True Then 'MostraRiga x Categoria
	   '*** Finalità d'uso (modelli)
	  Response.Write("<div id=""CercaAdv-Modelli"" class=""mb-3""><div class=""heading brd-std ""><h4><a data-bs-toggle=""collapse"" data-parent=""#CercaAdv-Modelli"" href=""#collapseModelli"" aria-expanded=""true"">"& etiModelli &"<span class=""float-end""><i class=""fas fa-angle-down""></i></span></a></h4></div>")
	  Response.Write("<ul id=""collapseModelli"" class=""panel-collapse collapse list-unstyled"">") 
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
  <li>
    <input name="ModelloID" type="checkbox" class="checkbox-left" value="<%= arrModelliCerca(0,i_param) %>" <%= SimpleArrayChecked(Trim(arrModelliCerca(0,i_param)), arrModelliSel) %> <%= strInput_onClick %>>
    &nbsp;&nbsp;&nbsp;
    <label for="ModelloID" class="inline"><%= arrModelliCerca(1,i_param) %></label>
  </li>
  <%
			  End If''MostraRiga
		  Next
		  Response.Write("</ul></div><!--CercaAdv-Modelli-->") 
		End If	'MostraRiga x Categoria
	  End If	'totModelliCerca>0
	End If	'Tipoutente=100
	
	'*** SchNum
	For i_boxCerca = 1 to 3
	  If LSchNum(i_boxCerca)<>"" Then
	  	arrBoxCercaAdv = eval("arrSchNum" & i_boxCerca)
	  %>
  <div class="heading brd-std"><h4><%= LSchNum(i_boxCerca) %></h4></div>
  <select name="SchNum<%= i_boxCerca %>" class="form-control">
    <option value="0"><%= LQualsiasi %></option>
    <% For i_param=0 to UBOUND(arrBoxCercaAdv,2) %>
    <option value="<%= arrBoxCercaAdv(0, i_param) %>" <%= selected(eval("SchNum"&i_param),arrBoxCercaAdv(0, i_param)) %>><%= arrBoxCercaAdv(1, i_param) %></option>
    <% Next %>
  </select>
  <%
	  End If
	Next
	
	If ProdDataVedi = True Then  
		bolMostraBottoni = True 
	%>
  <div class="heading brd-std"><h4><%= LData %></h4></div>
  <input class="form-control datepicker" type="text" name="SchDataInizio" value="<%= SchDataInizio %>" size="12" />
  <%
	End If		'ProdDataVedi
	
	'***** RICORRENZE
	If opzVarianti = True AND TipoUtente>=50 Then
	  arrVariantiCerca = arrVariantixMenu(1)
	  If isArrayEmpty(arrVariantiCerca)=False Then 
		  
		  Response.Write("<div id=""CercaAdv-Ricorrenze"" class=""margin-bottom-20""><div class=""heading brd-std ""><h4><a data-bs-toggle=""collapse"" data-parent=""#CercaAdv-Ricorrenze"" href=""#collapseRicorrenze"" aria-expanded=""true"">"& LSchTxt(1) &"</a></h4></div>")
		  Response.Write("<ul id=""collapseRicorrenze"" class=""liv1 nav navbar-nav"">")
		  itemBmk = 0
		  For i_param=0 TO UBOUND(arrVariantiCerca,2)
			  %>
			<li>
			<% If TipoUtente=999 Then 'invia form con valore di categoria etc.%>
			<input name="Schtxt1" type="checkbox" class="checkbox-left" value="<%= arrVariantiCerca(0,i_param) %>" <%= SelCheckboxArrayTxt(SchTxt1, arrVariantiCerca(0,i_param)) %> <%= strInput_onClick %>>
			&nbsp;&nbsp;
			<label for="LSchTxt(1)" class="inline"><%= arrVariantiCerca(1,i_param) %></label>
			<% Else %>
			<a class="nav-link" href="/easyStore/index.asp?SchTxt1=<%= arrVariantiCerca(0,i_param) %>"><%= arrVariantiCerca(1,i_param) %></a>
			<% End If %>
			</li>
			<%
		  Next
		  Response.Write("</ul></div><!--CercaAdv-Marche-->")
	  End If		'totVariantiCerca
	End If 'opzVarianti



	If bolCercaBoxEvid=True Then 
		'bolMostraBottoni = True 
		Response.Write("<div id=""CercaAdv-Evidenza"" class=""mb-3""><div class=""heading brd-std""><h4><a data-bs-toggle=""collapse"" data-parent=""#CercaAdv-Evidenza"" href=""#collapseEvidenza"" aria-expanded=""true"">Evidenza<div class=""float-end""><i class=""fas fa-angle-down""></i></div></a></h4></div>")
		Response.Write("<ul id=""collapseEvidenza"" class=""panel-collapse collapse show list-unstyled"">")
		For i_boxCerca = 1 to 3
			If eval("Evid"& i_boxCerca &"Max")>0 AND eval("bolEvid" & i_boxCerca)>0 Then 
		  %>
  <li>
    <label for="evid<%= i_boxCerca %>" class="checkbox-cont">
      <input <%= strInput_onClick %> type="checkbox" name="evid<%= i_boxCerca %>" id="evid<%= i_boxCerca %>" value="1" <%= checked(request("evid"& i_boxCerca ),1) %>>
      <span class="checkmark"></span>&nbsp; <%= eval("BoxStoreEvid"&i_boxCerca) %></label>
  </li>
  <% 
		  End If		'eval("Evid"& i &"Max")>0
		Next 
		If bolEvidSconto>0 Then
		 %>
  <li>
    <label for="promo" class="checkbox-cont">
      <input <%= strInput_onClick %>  type="checkbox" name="promo" id="promo" value="1" <%= checked(request("promo"),1) %> />
      <span class="checkmark"></span>&nbsp; <%= etiOfferteATempo %></label>
    <% 
		End If		'bolEvidSconto>0
		
		Response.Write("</ul></div><!--CercaAdv-Evidenza-->")
	End If 'bolCercaBoxEvid 
	
	If bolCercaBoxPrezzo=True Then
		bolMostraBottoni = True 
		Response.Write("<div id=""CercaAdv-Prezzo"" class=""mb-3""><div class=""heading brd-std ""><h4><a data-bs-toggle=""collapse"" data-parent=""#CercaAdv-Prezzo"" href=""#collapsePrezzo"" aria-expanded=""true"">"& etiPrezzo &"<div class=""float-end""><i class=""fas fa-angle-down""></i></div></a></h4></div>")
		Response.Write("<div id=""collapsePrezzo"" class=""panel-collapse collapse show"">")
		%>
    <label for="rangeprezzo">
    <input id="slider-enabled" name="slider-enabled" type="checkbox" value="1">
    &nbsp;<%= LCercaxPrezzo %>:
    <input type="text" id="rangeprezzo" name="rangeprezzo" readonly>
    <div id="slider-range"></div>
    </label>
    <%
		Response.Write("</div></div><!--CercaAdv-Prezzo-->")
	End If 'bolCercaBoxPrezzo 
 %>
    <div class="text-center pt-5">
      <input name="bolCerca" type="hidden" value="1" />
      <input name="strCerca" type="hidden" value="<%= strCerca %>" />
      <% If bolCercaBoxEvid = False Then  %>
      <input name="evid1" type="hidden" value="<%= request.querystring("evid1") %>" />
      <input name="evid2" type="hidden" value="<%= request.querystring("evid2") %>" />
      <input name="evid3" type="hidden" value="<%= request.querystring("evid3") %>" />
      <% End If %>
      <% If bolSeleziona=True Then %>
      <input name="CategoriaCod" type="hidden" value="<%= Pagecod %>" />
      <% End If 'bolSeleziona %>
	  <% If bolMostraBottoni = True Then %>
      <!--<button type="button" class="btn btn-light" onClick="clearForm(this.form)">Reset</button>-->
      <button type="button" class="btn btn-secondary" onClick="goToURL('parent','/easyStore/index.asp?CategoriaCOD=<%= CategoriaCod %>');return false">Reset</button>
      &nbsp;&nbsp;&nbsp;&nbsp;
      <button type="submit" class="btn btn-primary"><%= LSeleziona %></button>
      <% End If 'bolMostraBottoni = True  %>
	  </div>
    <!--center-->
    
</form>
<% End If	'len(CategoriaCod)>=3 %>
