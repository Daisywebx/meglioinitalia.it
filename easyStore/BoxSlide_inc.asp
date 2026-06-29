<% 
BoxMax = 0					'non mette limiti al numero di box nel recordset
CarouselScroll = 5
BoxColStile = "item"

If SettoreCOD = "" Then
	SettoreCOD =  FixDatiInput(Request("SettoreCOD"))
End If
BoxPrezzoVedi = False

SELECT CASE lcase(BoxMostra)		' default in cnfStore, altrimenti nella pagina "contenitore"
	CASE "Novita", "evid1" 
	If Evid1Max>0 Then BoxVisibili = 12\Evid1Max
	BoxRndEvid = BoxRndEvid1
	NomeCampo = "SchEvid1"
	SelezioneAttiva = etiStoreEvid1
	
	CASE "Outlet" , "evid3" 
	If Evid3Max>0 Then BoxVisibili = 12\Evid3Max
	BoxRndEvid = BoxRndEvid3
	NomeCampo = "SchEvid3"
	SelezioneAttiva = etiStoreEvid3
	
	CASE Else
	BoxVisibili = Evid2Max
	If Evid2Max>0 Then BoxRndEvid = 12\Evid2Max
	NomeCampo = "SchEvid2"
	SelezioneAttiva = etiStoreEvid2
End SELECT

'If BoxStile="" Then BoxStile = "box" & BoxMostra

'*** Ordinamento Random
'BoxOrdina = " ORDER BY Rand()"
OrdinaSQL = " ORDER BY Sch" & BoxMostra & "list"

'*** FILTRO/RICERCA (i campi sempre necessari sono già previsti)
SelectSQL = ""
'If SettoreCOD<>"" Then
'	SelectSQL = SelectSQL & " AND Settore.SettoreCOD='" & SettoreCOD & "'"
'End If
SelectSQL = SelectSQL &" AND CatSchede."& NomeCampo &"=" & strTrue

'*** Lettura DB
BoxStoreCreaSQL SelectSQL, 0, OrdinaSQL	

If BoxVisibili>0 AND totBox>-1 Then
	Response.Write("<section id=""boxstorecont-"& BoxMostra &""" class=""boxevidenza "& BoxContStile &""">")
	'Response.Write("<div class="""&cnfStileGriglia &""">")
	Response.Write("<div class=""heading brd-std""><h4>" & SelezioneAttiva & "</h4></div>")
	Response.Write("<ul id=""owl-store"& BoxMostra &""" class=""owl-carousel owl-theme list-unstyled"">")
	FOR Box_i = 0 TO TotBox 
		BoxStoreLeggiDati(Box_i) 	'legge il SQL
		BoxStoreCreaView()			'scrive il box; definita in fncStore
  	Next 
	Response.Write("</ul>")
	'Response.Write("</div><!--cnfStileGriglia-->")
	Response.Write("</section><!-- slidecont -->")
End If 
%>