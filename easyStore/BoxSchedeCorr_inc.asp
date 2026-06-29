<% 
'If Trim(SchCorrelate)<>"" AND opzSchedeCorrelate=true Then
Dim stringa
If opzSchedeCorrelate=true Then
	BoxStile = "boxsquare"
	'BoxOffset = 12\(opzStoreAttivaCarouselMin)
	BoxOffset = 4
	BoxMax = BoxOffset * 2
	'BoxMax = 0		
	BoxColStile = "col-sm-" & BoxOffset '& " col-xs-6"
		
	stringa = ""
	
	'*** FILTRO/RICERCA (i campi sempre necessari sono già previsti)
	If Trim(SchCorrelate)<>"" Then
		SchCorrelate = replace(SchCorrelate,"|",",")
		If right(SchCorrelate,1)="," Then SchCorrelate = left(SchCorrelate,len(SchCorrelate)-1)
		selectSQLBox = " AND CatSchede.SchedaID IN("& SchCorrelate &")"
	Else
		selectSQLBox = " AND CatSchede.SchedaID<>"& SchedaID &" AND SchVisibile='1' AND left(categoria.CategoriaCOD,6)='"&left(CategoriaCOD,6)  &"'"
		If FixNumInt(collezione,0)>0 Then selectSQLBox =  selectSQLBox &" AND SchCollezione=" & collezione
	End If
	'*** Cerca per zona
	If MappaAreaID>0 AND stringa = "" Then
		 selectSQLBox = selectSQLBox & " AND MappaCoord.MappaAreaID=" & MappaAreaID
	End If
	'*** Lettura DB
	If stringa<>"" OR MappaAreaID>0 Then
		BoxOrdina = " ORDER BY SettoreList, CatList, CatSchede.SchList"
	Else
		BoxOrdina = " ORDER BY Rand() "
	End If
	BoxStoreCreaSQL selectSQLBox, 0, BoxOrdina	
	'Response.Write(totBox & "//" & opzStoreAttivaCarouselMin)
	If totBox>=0 Then
	  Response.Write("<section id=""boxcorr-cont"" class=""noprint"">")
	  Response.Write("<div class=""heading brd-std""><h4>" & EtiProdCorr &"</h4></div>")  
	   
	  '*** JoinSQL
	  'If totBox>=BoxOffset Then
		BoxColStile = "item"	
		Response.Write("<ul id=""owl-carousel-correlati"" class=""list-unstyled owl-carousel owl-carousel-std owl-theme"">")
	 ' Else
	 '	  Response.Write("<ul class=""row flex-slider list-unstyled"">")
	  'End If		'opzStoreAttivaCarouselMin
	  FOR Box_i = 0 TO totBox 
		  BoxStoreLeggiDati(Box_i) 
		  BoxStoreCreaView()
	  Next
	  Response.Write("</ul>")
	  'Response.Write("</div>")
	  Response.Write("</section>")
	End If		'If totBox>=0
End If 'Trim(SchCorrelate)<>""
%>
