<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
If OpzSchedeCorrelatexNews=True AND SchedeCorrelate<>"" Then 
	
	BoxMostra = "correlati"		'annulla eredità boxevid etc.
	BoxStile = "boxstore"
	'BoxOffset = 12\(opzStoreAttivaCarouselMin)
	BoxOffset = 3
	
	BoxColStile = "col-sm-" & BoxOffset '& " col-xs-6"
	BoxMax = 0						'annulla la paginazione
	
	Dim MostraPrezzo
	
	'*** FILTRO/RICERCA (i campi sempre necessari sono già previsti)
'	If Trim(SchedeCorrelate)<>"" Then
		SchedeCorrelate = Trim(replace(SchedeCorrelate,"|",",")& "0")
		selectSQLBox = " AND CatSchede.SchedaID IN ("& SchedeCorrelate &")"
'	Else
'		selectSQLBox = " AND CatSchede.SchedaID<>"& SchedaID &" AND left(categoria.CategoriaCOD,3)='"&left(CategoriaCOD,3)  &"'"
'	End If
	BoxOrdina = " ORDER BY SettoreList, CatList, CatSchede.SchList"
	'BoxOrdina = " ORDER BY Rand() LIMIT " & BoxOffset * 2
	BoxStoreCreaSQL selectSQLBox, 0, BoxOrdina	
	'Response.Write(totBox & "//" & opzStoreAttivaCarouselMin)
	
	If totBox>=0 Then
	  Response.Write("<section id=""boxcorr-cont"" class=""noprint"">")
	  Response.Write("<div class=""heading brd-std""><h4>" & EtiProdCorr &"</h4></div>")  

	  If totBox>=BoxOffset AND BoxStile <> "boxhorizontal" Then
		BoxColStile = "item"	
		Response.Write("<ul id=""owl-carousel-correlati"" class=""list-unstyled owl-carousel owl-carousel-std owl-theme"">")
	  Else
	 	  Response.Write("<ul class=""row flex-slider list-unstyled"">")
	  End If		'opzStoreAttivaCarouselMin
	  FOR Box_i = 0 TO totBox 
		  BoxStoreLeggiDati(Box_i) 
		  If BoxStile="boxhorizontal" Then 
			If Box_i MOD 2>0 Then
			  BoxStile = "boxhorizontal boxhorizontal-right" 
			Else
			  BoxStile = "boxhorizontal"
			End If
		  End If
		  BoxStoreCreaView()
	  Next
	  Response.Write("</ul>")
	  Response.Write("</section>")
	End If		'If totBox>=0
End If 'Trim(SchedeCorrelate)<>""
%>
