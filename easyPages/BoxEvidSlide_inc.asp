<% 
'Dim arrIndiceRnd 		'array per randomizzazione

If BoxMostra="" AND Home=True Then BoxMostra = "evid2"				
If BoxMostra="" Then BoxMostra = "evid1"				'definito nel "contenitore"

SELECT CASE lcase(BoxMostra)
	case "evid1", "evid2", "evid3"
	  If BoxStile="" Then BoxStile = "box" & BoxMostra
	  BoxRndEvid = eval("l"& BoxMostra)
	  BoxFiltra = " AND "& BoxMostra &"=" & strTrue 
	  BoxFiltra = BoxFiltra & " AND Categoria.CategoriaCOD='"& CategoriaCODNavPred & "'"
	  If sezione<>"" Then BoxFiltra = BoxFiltra & " AND Pages.MenuPos=" & sezione
	  If BaseDatiSito = "MySql" AND BoxRndEvid=True Then
		  BoxOrdina ="RAND()"
	  Else
		  BoxOrdina = "Pages."& BoxMostra &"_list"
	  End If
	  BoxMax = eval( "BoxMax" & BoxMostra)*6
	  BoxOrdina = "Pages."& BoxMostra &"_list"
	  BoxOffset = eval( "BoxMax" & BoxMostra)
	  BoxMax = BoxOffset*3
	  If sezione <> "" Then 
	  	BoxSezione = LabelMenu(sezione)
	  Else
	  	BoxSezione = eval("l" & BoxMostra)
	  End If
		case "categoria"
	  BoxOffset = BoxMaxevid1
	  BoxFiltra = " AND Categoria.CategoriaCOD='"& CategoriaCOD & "'"
	  If CnfMostraDataPub=True Then BoxOrdina = "Pages.DataPubblicazione DESC"
	
	case "categoria"
	  If Home=True Then
	  	BoxMax = 8
	  Else
		BoxMax = 0
		BoxPaging = 36
	  End If
	  BoxOffset = BoxMaxevid1
	  If len(CategoriaCOD)=3 Then
	  	 BoxFiltra = " AND Left(Categoria.CategoriaCOD,3)='"& CategoriaCOD & "' AND MenuLiv=1"
	  Else
	 	 BoxFiltra = " AND Categoria.CategoriaCOD='"& CategoriaCOD & "' AND MenuLiv=1"
	  End If
	  If CnfMostraDataPub=True Then BoxOrdina = "News.DataPubblicazione DESC"
	  
	case "menu"
	  BoxOffset = BoxMaxevid1
	  BoxMax = BoxOffset*2
	  BoxFiltra = " AND Pages.menupos="& SezioneAttiva
	  If CnfMostraDataPub=True Then BoxOrdina = "Pages.DataPubblicazione DESC"
	  BoxSezione = LabelMenu(SezioneAttiva)
	  
	case else		'blog
	  'BoxSezione = "Articoli Recenti"
	  BoxSezione = ""
	  If BoxColStile = "" Then BoxColStile = NewsIndex		'grid da cnfLayout
	  BoxFiltra = " AND Pages.MenuPos=3"
	  BoxOrdina = " datainizio DESC"
	  BoxMax = 4
END SELECT

'If Home=True Then BoxSezione=""
If BoxColStile = "" Then BoxColStile = "col-sm-" & BoxMaxEvid3

BoxRndEvid =  False			'con il carosello la randomizzazzione è inutile (credo)
BoxColStile = "item"

If BoxMax>0 Then
'	'*** creo indice dei box da mostrare se Random è disattivato, saranno numeri consecutivi
'	Redim arrIndiceRnd(BoxMax)		
	BoxNewsCreaSQL BoxFiltra, BoxOrdina, PageID, 1
'	Response.Write(SQLBox)
'	Response.Write(TotBox)
	If BoxMostra = "categoria" Then
	  i = 0
	  BoxNewsLeggiDati()
	  BoxSezione = BoxCategoria
	End If

	If totBox>=0 Then
		Response.Write("<section id=""boxcont-"& BoxMostra &""" class=""boxevidenza "& BoxContStile &" mb-5"">")
		If BoxSezione<>"" then Response.Write("<div class=""heading brd-std""><h2>"& BoxSezione &"</h2></div>")
		Response.Write("<div class=""owl-"& BoxMostra &""" class=""owl-carousel owl-theme list-unstyled"">")
		FOR Box_i = 0 TO TotBox
		  BoxSkip = Box_i
		  BoxNewsLeggiDati()
		  BoxNewsCreaView()		' definita in FncBox
		NEXT 
		Response.Write("</di><!--owl-->")
	  %>
<%
	Response.Write("</section><!--boxcont-->")
  End If ' totBox
End If  'BoxMax
%>