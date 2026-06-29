<% 
BoxMax = 0			'non mette limiti al numero di box nel recordset
If SettoreCOD = "" Then
	SettoreCOD =  Request("SettoreCOD")
End If

SELECT CASE lcase(BoxMostra)		' default in cnfStore, altrimenti nella pagina "contenitore"
	CASE "evid3" 
	BoxRndEvid = BoxRndEvid3
	SelezioneAttiva = etiStoreEvid3
	If BoxStile = "" Then BoxStile = "boxevid3"
	If BoxVisibili=0 Then BoxVisibili = 12\FixNumInt(Evid2Max,3)
	If BoxColStile="" Then BoxColStile = "col-md-" & BoxVisibili
	
	CASE "evid2" 
	BoxRndEvid = BoxRndEvid2
	SelezioneAttiva = etiStoreEvid2
	If BoxStile = "" Then BoxStile = "boxevid2"
	If BoxVisibili=0 Then BoxVisibili = 12\FixNUmInt(Evid2Max,3)
	If BoxColStile="" Then BoxColStile = "col-md-" & BoxVisibili
	
	CASE Else
	BoxMostra = "evid1"
	BoxRndEvid = BoxRndEvid1
	SelezioneAttiva = etiStoreEvid1
	If BoxStile = "" Then BoxStile = "boxevid1"
	If BoxVisibili=0 Then BoxVisibili = 12\FixNumInt(Evid1Max,3)
	If BoxColStile="" Then BoxColStile = "col-md-" & BoxVisibili
End SELECT

'If BoxVisibili=3 Then BoxColStile = BoxColStile & " col-sm-4 col-xs-12"
'If BoxVisibili=4 Then BoxColStile = BoxColStile & " col-sm-6 col-xs-12"
'If BoxVisibili=6 Then BoxColStile = BoxColStile & " col-sm-"& BoxVisibili & " col-xs-6"
If Home=True Then SelezioneAttiva = ""
'*** Ordinamento Random
'BoxOrdina = " ORDER BY Rand()"
BoxOrdina = " ORDER BY Sch" & BoxMostra & "list"

'*** FILTRO/RICERCA (i campi sempre necessari sono già previsti)
'SelectSQL = ""
SelectSQL = " AND CatSchede.Sch"& BoxMostra &"='1'"
'If SettoreCOD<>"" Then
'	SelectSQL = SelectSQL & " AND Settore.SettoreCOD='" & SettoreCOD & "'"
'End If
'*** Lettura DB
BoxStoreCreaSQL SelectSQL, 0, BoxOrdina	

If BoxVisibili>0 AND totBox>-1 Then
   	Response.Write("<section id=""boxstorecont-"& BoxMostra &""" class=""boxevidenza "& BoxContStile &""">")
	'Response.Write("<div class="""&cnfStileGriglia &""">")
	If SelezioneAttiva<>"" Then Response.Write("<div class=""heading brd-std""><h4>" & SelezioneAttiva & "</h4></div>")
	Response.Write("<ul class=""list-unstyled row flex-container"">")
	FOR Box_i = 0 TO TotBox 
		BoxStoreLeggiDati(Box_i) 	'legge il SQL
		BoxStoreCreaView()			'scrive il box; definita in fncStore
  	Next 
    Response.Write("</ul>")
	'Response.Write("</div><!--cnfStileGriglia-->")
	Response.Write("</section><!-- slidecont -->")
End If 
%>
