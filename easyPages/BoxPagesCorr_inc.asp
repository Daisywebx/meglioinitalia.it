<%
'If (OpzNewsCorrelate=True OR OpzNewsCorrelateKeywords=True) AND NewsCorrelate<>"" Then
Function FncNewsCorr()
	Dim arrCorrID, totCorrID
	Dim record
	
	BoxMax = 100					'max news correlate
'	BoxStile = ""
'	BoxColStile = "col-md-4 col-sm-6"
	BoxStile = "boxhorizontal"
	BoxMostra = ""
	BoxColStile = "col-sm-12"
	If ModuloID=2 Then 
		PageID = 0
		BoxStile = "boxcorr"
		If lang>1 Then
			etiBoxNewsCorr = "Additional services"
		Else
			etiBoxNewsCorr = "Servizi aggiuntivi"
		End If
	End If
	NewsCorrelate = replace(NewsCorrelate,",","|")
	
	If NewsCorrelate<>"" Then
	  '*** Filtro di selezione
	  BoxFiltra = " AND ("
	  '*** Correlate x Keywords
	  If OpzNewsCorrelateKeywords=True Then 
		  arrKeywords = split(NewsCorrelate, "|" )
		  TotKeywords = Ubound(arrKeywords)
		  If TotKeywords>3 Then TotKeywords=3   '''limita chiavi di ricerca
		  For i = 0 To TotKeywords
			  If len(arrKeywords(i))>=3 Then
				  If i>0 Then BoxFiltra = BoxFiltra & " OR "
				  BoxFiltra = BoxFiltra & " Keywords" & LangArea &" LIKE '%" & Trim(arrKeywords(i)) &"%'"
				  BoxFiltra = BoxFiltra & " OR Titolo" & LangArea &" LIKE '%" & Trim(arrKeywords(i)) &"%'"
				  'If TotKeywords>1 AND i<TotKeywords Then BoxFiltra = BoxFiltra & " OR "
			  End If
		  Next
		  If right(BoxFiltra,3)="OR " Then BoxFiltra = Left(BoxFiltra, (len(BoxFiltra)-3))
	  End If
	  '*** Correlate x PageID
	  If OpzNewsCorrelate=True OR ModuloID=2 Then 
		  arrCorrID = split(NewsCorrelate, "|" )
		  totCorrID = Ubound(arrCorrID)
		  For i = 0 To TotCorrID
			  If IsNumeric(arrCorrID(i)) AND arrCorrID(i)<>PageID AND arrCorrID(i)<>"" AND Not IsNull(arrCorrID(i)) Then
				  If i>0 Then 
					  BoxFiltra = BoxFiltra & " OR "
				  End If
				  BoxFiltra = BoxFiltra & " pages.PageID=" & Trim(arrCorrID(i)) 
				  
			  End If
		  Next
	  End If
	  'If right(BoxFiltra,3)=" OR " Then BoxFiltra = Left(BoxFiltra,len(BoxFiltra)-4)
	  BoxFiltra = BoxFiltra & ")"
	  BoxOrdina = " DataPubblicazione DESC"		'" ORDER BY DataInizio DESC " 
	Else		'NewsCorrelate
		
		BoxMax = 100	'TEMP: non ricordo come fare	
		BoxFiltra = " AND CategoriaCOD<>'" & CategoriaCODNavPred & "' AND Pages.Num1=" & RegioneID
		BoxOrdina = "SettoreList, CatList" 
	End If

	'**** Leggi DB
	BoxNewsCreaSQL BoxFiltra, BoxOrdina, PageID, 1
	CreaLayoutBox()
	  
	If totBox>=0 Then
		If RegioneID>0 Then
			%>
			<!--#include virtual="/cst/BoxArticolixRegione_inc.asp"-->
			<%
		Else
			Response.Write("<section id=""newscorr-cont"" class=""col-nopadding clearfix"">")
			Response.Write("<div class=""heading brd-std""><h4>"& etiBoxNewsCorr &"</h4></div>")
			Response.Write("<div class=""row"">")
			'BoxColStile = "item"	
			'Response.Write("<ul class=""list-unstyled owl-carousel owl-carousel-std owl-theme"">")
			'Response.Write("<ul class=""list-unstyled row flex-container"">")
			FOR Box_i=0 TO TotBox
				BoxSkip = Box_i
				BoxNewsLeggiDati()
				BoxNewsCreaView()		' definita in FncBox
			Next 
			'Response.Write("</ul>")
			Response.Write("</div></section><!--newscorr-cont + row-->")
		End If
	End If 'totBox>=0
End Function
If NewsCorrelate<>"" OR RegioneID>0 Then FncNewsCorr()
%>
