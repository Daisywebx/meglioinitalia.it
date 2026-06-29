<% 
If opzSchedeViste = True Then
	Const MaxSchedeViste = 12
	BoxStile = ""
	'BoxOffset = 12\(opzStoreAttivaCarouselMin)
	BoxOffset = 4
	
	BoxColStile = "col-sm-" & BoxOffset '& " col-6"
	BoxMax = 0						'annulla la paginazione
	
	'''***elaboro array
	Dim arrSchedeViste
	Dim arrSchedeTmp, totSchedeTmp
	Dim bolSchedaVista, bolBoxMostra
	Dim strSelectSchedeViste
	Dim i_scheda, ContaSchedeViste

	bolBoxMostra = False
				
	If IsArrayEmpty(Session("SchedeViste"))=True Then
	  'nessuna scheda memorizzata, non mostro box in questa pagina
	  Redim arrSchedeViste(0)
	  arrSchedeViste(0) = SchedaID
	  Session("SchedeViste") = arrSchedeViste
	Else
	  arrSchedeViste = Session("SchedeViste")
	  'verifica che la scheda non sia già presente nell'array
	  bolSchedaVista = False
	  For i_scheda = 0 to ubound(arrSchedeViste)
		If cstr(arrSchedeViste(i_scheda))=cstr(SchedaID) Then
			bolSchedaVista = True		'scheda già vista, nessuna modifica array (non serve)
		End If
	  Next
	  If bolSchedaVista = False Then
		  'ricreo l'array aggiungendo la scheda attiva  
		  totSchedeTmp = Ubound(arrSchedeViste)+1
		  If totSchedeTmp>MaxSchedeViste Then totSchedeTmp = MaxSchedeViste
		  Redim arrSchedeTmp(totSchedeTmp)
		  arrSchedeTmp(0) = SchedaID
		  'Response.Write(totSchedeTmp & " totSchedeTmp - 40<br>")
		  For i_scheda = 1 to totSchedeTmp
			  arrSchedeTmp(i_scheda) = arrSchedeViste(i_scheda-1)
			  'Response.Write(i_scheda & "-" & arrSchedeViste(i_scheda-1))
		  Next
		  Session("SchedeViste") = arrSchedeTmp
		End If		'bolSchedaVista = False
		'*** stringa di selezione Box
		ContaSchedeViste = 0
		strSelectSchedeViste = ""
		For i_scheda = 0 to ubound(arrSchedeViste)
			If arrSchedeViste(i_scheda)<>"" Then
				If ContaSchedeViste>0 Then strSelectSchedeViste = strSelectSchedeViste & " OR "
				strSelectSchedeViste = strSelectSchedeViste & " CatSchede.SchedaID=" & arrSchedeViste(i_scheda)
				ContaSchedeViste = ContaSchedeViste + 1
			End If
		Next
		strSelectSchedeViste = " AND (" & strSelectSchedeViste & ")"
		If (bolSchedaVista = False OR (bolSchedaVista=True AND ubound(arrSchedeViste)>0 )) Then
		  'filtro se ho ricaricato la stessa pagina
		  bolBoxMostra = True
		End If
	End If		'IsArrayEmpty
'	Response.Write( "<br>*** " &strSelectSchedeViste )
'	Response.Write( "<br>Mostra box:  " &bolBoxMostra )
'	Response.End
	If strSelectSchedeViste<>"" Then
	  selectSQLBox = strSelectSchedeViste
	  BoxStoreCreaSQL selectSQLBox, 0, BoxOrdina	
	  'Response.Write(totBox & "//" & opzStoreAttivaCarouselMin)
	  If totBox>=0 Then
		Response.Write("<section id=""boxvisited-cont"" class=""noprint"">")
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
		Response.Write("</div>")
		Response.Write("</section>")
	  End If		'If totBox>=0
	End If
End If 'Trim(SchCorrelate)<>""
%>
