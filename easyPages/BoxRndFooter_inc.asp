<% 
'**** DA pensarla un po' meglio...
Sub NewsBoxFooter()
	
'  Dim BoxFull, BoxPrezzoVedi
'  Dim NomeCampo, CampoNext 
'  'Dim BoxCategoriaID, BoxCategoriaFull
'  Dim SelezioneAttiva
'  Dim SelectSQL, JoinSQL

  If BoxMostra="" AND Home=True Then BoxMostra = "evid2"				
  If BoxMostra="" Then BoxMostra = "evid1"				'definito nel "contenitore"
  BoxStile = ""
  
  '
  If BaseDatiSito = "MySql" AND BoxRndEvid=True Then
	  BoxOrdina ="RAND()"
  Else
	  BoxOrdina = "Pages."& BoxMostra &"_list"
  End If
  BoxMax = eval( "BoxMax" & BoxMostra)
  BoxRndEvid = eval("BoxRnd"& BoxMostra)
  'Creo filtro specifico. Quelli generali (visibilita, data etc.) sono già presenti nella funzione
  BoxFiltra = " categoria.Categoria"& extdb &"='"& CategoriaCODNavPred & "' AND "& BoxMostra &"=" & strTrue 
  
  If BoxMax>0 Then
	  '''*** creo indice dei box da mostrare se Random è disattivato, saranno numeri consecutivi
	  Redim arrIndiceRnd(BoxMax)		
  
	  BoxNewsCreaSQL BoxFiltra, BoxOrdina, PageID, 1
	  'Response.Write(SQLBox)
	  If totBox>=0 Then
		Response.Write("<section id=""boxcont-"& BoxMostra &""">")
	  	Response.Write("<h2>" & eval("BoxEti" & BoxMostra) &"</h2>")
		Response.Write("<ul class=""list-unstyled row"">")
		'*** verifica limite max
		If BoxMax>totBox Then 
			BoxMax = totBox		'non serve correzione
		Else
			BoxMax = BoxMax-1 	'valore manuale, quindi devo correggerlo per il loop 
		End If
		CreaArrRndUnivoco BoxMax, totBox, BoxRndEvid
		FOR Box_i=0 TO BoxMax
			BoxSkip = arrIndiceRnd(Box_i)		'se random disattivato, i numeri sono consecutivi
			BoxNewsLeggiDati()
			'*** Elaboro i dati
			'BoxTitolo = FncDescrBreve(BoxTitolo, 4)
			'BoxTesto = FncDescrBreve(BoxTesto,8)
			If BoxIco<>"" Then 
				If Instr(BoxIco,"_m.")=0 Then BoxIco = replace(BoxIco, ".","_m.")
				BoxIco = eNIcoPerc & BoxIco
				'BoxIco = eNIcoPerc & BoxMostra & "/" & BoxIco
			Else
				BoxIco= NoFoto
			End If
			'immagine circolare
			If BoxMostra="evid2" Then
				BoxIco="/easyAdmin/upload/ViewImage.asp?crop=1&f=" & BoxIco & "&amp;w=260&amp;h=260"
				SettoreCod = right(BoxLink,3)
			Else
				SettoreCod = "001"
			End If
%>
		<div class="media">
		 <div class="media-left media-middle"><img class="media-object" src="<%= EsisteImg(BoxIco) %>" alt="<%= removeHtmltag(BoxTitolo) %>" /></div><div class="media-body"><a href="<%= BoxLink %>"><h6 class="media-heading"><%= BoxTitolo %></h6><p><%= BoxTesto %></p></a>
  </div><!-- media-body -->
		</div><!--media-->
	<% Next %>

  <% 
		End If	'totBox
		Response.Write("<div class=""clear""></div></div>")
	End If	'BoxMax
End Sub
NewsBoxFooter()
%>
