<% 
If BoxMostra="" Then BoxMostra = "evid1"		'definito nel "contenitore"

SELECT CASE lcase(BoxMostra)
	case "evid1", "evid2", "evid3"
	  BoxSezione = eval("l" & BoxMostra)
	  If BoxColStile = "" Then 
		BoxColStile = "col-sm-" & FixNumInt(12\eval("BoxMax" & BoxMostra),3)	'grid da cnfLayout
		BoxColStile = "col-sm-12"		'colonna singola
	  End If
	  If BoxStile="" Then BoxStile = "box" & BoxMostra
	  BoxRndEvid = eval("BoxRnd"& BoxMostra)
	  BoxFiltra = " AND "& BoxMostra &"=" & strTrue '& " AND MenuLiv=1"
	  '*** Mostra solo pagine redazionali
	  BoxFiltra = BoxFiltra & " AND Categoria.CategoriaCOD='"& CategoriaCODNavPred & "'"
	  If BoxRndEvid=True Then
		  BoxOrdina ="RAND()"
	  Else
		  BoxOrdina = "Pages."& BoxMostra &"_list"
	  End If
	  BoxMax = eval( "BoxMax" & BoxMostra)*5
	  'If Home=True Then BoxSezione = ""
	
	case "categoria"
	   If Home=True Then
	  	BoxMax = 4
	  Else
		BoxMax = 0
		BoxPaging = 36
	  End If
	  If len(CategoriaCOD)=3 Then
	  	 BoxFiltra = " AND Left(Categoria.CategoriaCOD,3)='"& CategoriaCOD & "' AND MenuLiv=1"
	  Else
	 	 BoxFiltra = " AND Categoria.CategoriaCOD='"& CategoriaCOD & "' AND MenuLiv=1"
	  End If
	  If CnfMostraDataPub=True Then BoxOrdina = "News.DataPubblicazione DESC"

	case "regione"
		BoxMax = 4
		RegioneNome = etiArrayMulti(arrRegioni,FixNumInt(RegioneID,0)) 
		BoxFiltra = " AND CategoriaCOD<>'" & CategoriaCODNavPred & "' AND MenuLiv=1 AND Pages.num1=" & FixNumInt(RegioneID,0)
		BoxOrdina = " RAND()"
		BoxSezione = " Tour in <span>" & RegioneNome & "</span>"

	case "new"
	  BoxFiltra = " AND Categoria.CategoriaCOD='"& CategoriaCOD & "' AND MenuLiv=1"
	  BoxOrdina = "Pages.PageID DESC"
	  BoxRndEvid = False
	  BoxMax = 12

	case else		'blog
	  'BoxSezione = "Articoli Recenti"
	  BoxSezione = ""
	  If BoxColStile = "" Then BoxColStile = NewsIndex		'grid da cnfLayout
	  BoxFiltra = " AND Pages.MenuPos=3 AND MenuLiv=1"
	  BoxOrdina = " datainizio DESC"
	  BoxMax = 3
END SELECT


If BoxMax>0 Then 
	'''*** indice dei box da mostrare; se Random è disattivato saranno numeri consecutivi
	Redim arrIndiceRnd(BoxMax)		'array per randomizzazione
	BoxNewsCreaSQL BoxFiltra, BoxOrdina, PageID, 1
	'If tipoutente=100 Then Response.Write(SQLBox)
	
	CreaLayoutBox()
	If totBox>=0 Then
	  If BoxMostra = "categoria" Then
		BoxSkip = 0
		BoxNewsLeggiDati()
		BoxSezione = BoxCategoria
	  End If
	  Response.Write("<section id=""boxcont-"& BoxMostra &""" class="""& BoxContStile &" mb-5"">")
	  If BoxSezione = "" Then 
		  Response.Write("<div class=""heading hidden"">")
	  Else
		  Response.Write("<div class=""heading brd-std"">")
	  End If
	  Response.Write("<h2>"& BoxSezione &"</h2></div>")
	  'CreaPaginazione pg, totBox, BoxPaging, 10, strLink
	  Response.Write("<ul class=""list-unstyled row flex-container justify-content-center"">")

	  '*** verifica limite max
	  If BoxMax>totBox Then 
		  BoxMax = totBox		'non serve correzione (array)
	  Else
		  BoxMax = BoxMax-1 	'valore "reale", quindi devo correggerlo per il loop 
	  End If
	  CreaArrRndUnivoco BoxMax, totBox, BoxRndEvid
	  FOR Box_i=0 TO BoxMax
		  BoxSkip = arrIndiceRnd(Box_i)		'se random disattivato, i numeri sono consecutivi
		  BoxNewsLeggiDati()
		  BoxNewsCreaView()		' definita in FncBox
	  NEXT 
	  Response.Write("</ul></section><!--boxcont + row -->")
  End If ' totBox

End If  'BoxMax
%>
