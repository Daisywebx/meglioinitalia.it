<% 
'*** UPD SILVIA 2020-09-03
If PageFrame=4 Then
	Dim sezID, sezTitolo, sezSottoTitolo, sezOcchiello, sezTesto, sezTestoLat, sezModel, sezGalleryPosiz
	Dim stileTitolo, stileTesto, sezLayout, StileSez, StileSlider
	Dim arrSezioni, totSezioni
	Dim i_sez
	
	BoxOrdina = "MenuList"
	stileTitolo = "heading"
	If cnfTitolohover = True Then stileTitolo = "titolomodular titolohover"
	'''*** filtro
	BoxFiltra = " WHERE visibile='1' AND MenuParent=" & PageID 
	If riservato = "1" AND TipoUtente < eNUtenteRis Then
		BoxFiltra = BoxFiltra & " AND riservato='0'"
	End If
	
	If opzNewsCalendario = True AND opzNewsFiltraXData=True Then
		BoxFiltra = BoxFiltra & " AND (datainizio<= Curdate()  AND (datafine>= Curdate()  OR IsNull(datafine)))"
	End If

	SQLBox = "SELECT Pages.PageID, Titolo" & LangArea & ", SottoTitolo" & LangArea & ", Occhiello" & LangArea & ", NascondiTitolo, Testo"& LangArea & ", TestoLat"& LangArea & ", FileNome, Pages.PageGallery, Pages.GalleryPosiz, PageLayout"
	If lang<>LangPred Then
		SQLBox = SQLBox & ", Titolo"& LangAreaPred &", Testo" & LangAreaPred &", TestoLat"& LangAreaPred
	End If
	SQLBox = SQLBox & " FROM Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID" 
	SQLBox = SQLBox & BoxFiltra
	SQLBox = SQLBox &" ORDER BY Pages.PageCod"
	'SQLBox = SQLBox & " LIMIT 10"
	'If TipoUtente=100 Then Response.write SQLBox
'	Response.End
	Set rsBox = GetRecordset(SQLBox,1)
	If Not rsBox.EOF Then
		arrSezioni = rsBox.GetRows()
		totSezioni = UBOUND(arrSezioni,2)
	Else
		totSezioni = -1
	End If 
	rsBox.Close
	Set rsBox = Nothing
	
	Response.Write("<div id=""modular-cont"">")
	FOR i_sez=0 TO totSezioni
	  sezID = arrSezioni(0,i_sez)
	  sezTitolo = arrSezioni(1,i_sez)
	  sezSottoTitolo = arrSezioni(2,i_sez)
	  sezOcchiello = arrSezioni(3,i_sez)
	  sezTesto = arrSezioni(5,i_sez)
	  sezTestoLat = arrSezioni(6,i_sez)
	  sezModel = arrSezioni(8,i_sez)
	  sezGalleryPosiz = arrSezioni(9,i_sez)
	  sezLayout = arrSezioni(10,i_sez)
	  If (sezTitolo="" OR IsNull(sezTitolo)) AND lang<>LangPred Then sezTitolo = arrSezioni(11,i_sez)
	  If (sezTesto="" OR IsNull(sezTesto)) AND lang<>LangPred Then sezTesto = arrSezioni(12,i_sez)
	  If sezGalleryPosiz = 3 OR sezGalleryPosiz=4 Then
		  stileTesto = "col-md-6 col-sm-6"
		  stileSlider = "col-md-6 col-sm-6"
	  Else
		  stileTesto = "col-sm-12"
		  stileSlider = "col-sm-12"
	  End If
	  If sezLayout > 0 Then
		  StileSez = "bg-color" & sezLayout
	  Else
		  StileSez = ""
	  End If
%>
<!-- block BEGIN -->

<section class="mb-4 <%= StileSez %> clearfix"><div id="<%= FixFile(sezTitolo) %>" class="anchor"></div>
  <% If tipoutente>=Redazione Then %>
  <div class="segnapagine">
    <div class="label label-danger"><a href="/easyPages/Editor.asp?pageid=<%= sezID %>" target="_blank" class="link-dark">Page <%= sezID %></a></div>
  </div>
  <% End If %>
  <% 
	'If TipoUtente=100 Then Response.Write(sezModel & "//" & sezGalleryPosiz & " sezModel*************<br>")
	GalleryCreaSQL " PageID=" & sezID, "", sezID 	'RAND()
	ContaFotoxGallery sezID, 1
	
  	'*** INTESTAZIONE 
	If totFotoGruppo(2)>0 Then
	  Response.Write("<div id=""slidetop-"& sezID & """>")
	  MostraGalleryAlt "slidetop", sezID, 2, 5		'Dissolvenza + dots
	  Response.Write("</div>")
	End If
	%>
  <div class="<%= cnfStileGriglia %>">
    <% If arrSezioni(4,i_sez)="0" Then 'Nascondi titolo %>
    <div class="<%= stileTitolo %>">
      <h2>
        <% If sezOcchiello<>"" Then %>
        <span class="occhiello"><%= sezOcchiello %></span><br>
        <% End If %>
        <%= sezTitolo %>
        <% If sezSottoTitolo<>"" Then %>
        <br>
        <span class="sottotitolo"><%= sezSottoTitolo %></span>
        <% End If %>
      </h2>
    </div>
    <% 
	End If ' //Mostra/Nascondi Titolo

	'*** Gallery (Boxed)
    If sezModel>0 AND (sezGalleryPosiz = 1 OR sezGalleryPosiz = 3) Then 
	  'Response.Write("<div class="""& stileSlider &""">")
	  MostraGalleryAlt "pages-slidecont", sezID, 1, sezModel
	  'Response.Write("</div>")
	End If

    If sezID<>pagContatti Then
	  If sezTestoLat<>"" Then
	 %>
    <div class="row row-eq-height">
      <div class="col-sm-8"><div class="page-cont-text pt-3">
        <%= sezTesto %> </div>
		</div>
      <div class="col-sm-4 sidetext bg-grigio"><!-- --> 
        <div class="sidetext-content pt-3"> <%= sezTestoLat %> </div>
      </div>
      <!--//sidetext--> 
    </div>
    <!--//row-->
    <% 
	  Else
		Response.Write(sezTesto)
	  End If	'TestLat
	End If

	If sezModel>0 AND (sezGalleryPosiz = 2 OR sezGalleryPosiz = 4) Then 
	  'Response.Write("<div class="""& stileSlider &""">")
	  MostraGalleryAlt "pages-slidecont", sezID, 1, sezModel
	  'Response.Write("</div>")
	End If
	Response.Write("</div>")
	MostraVideo sezID				'CaroselloVideo sezID		
	
	'*** file inclusi
	If arrSezioni(7,i_sez)<>"" Then 
		Server.Execute arrSezioni(7,i_sez)
	End If 
	
	CreaSezioneAllegati sezID,1
	
	%>
    
  </div>
  <!-- //cnfStileGriglia -->
  <% 
	'If sezModel>0 AND sezGalleryPosiz = 2 Then 
	  Response.Write("<div class=""slidebottom"">")
	  MostraGalleryAlt "slidebottom-"& sezID, sezID, 3, 5		'Dissolvenza + dots
	  Response.Write("</div>")
	'End If	 		 
	%>
</section>
<!-- block END -->
<% 	 
	Next 
	Response.Write("</div>")	
End If	'bolMostraAnteprime %>

<!--modular-cont-->