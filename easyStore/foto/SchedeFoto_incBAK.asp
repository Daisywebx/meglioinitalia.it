<%
Function MostraIcoEvidenza()
	'*** icone evidenza
	Response.Write("<div class=""boxstatus"">")
	If evid1="1" OR evid1=True Then Response.Write("<div title="""& etiStoreEvid1 &""" class=""ribbon ribbon-evid1""></div>")
	If evid2="1" OR evid2=True Then Response.Write("<div title="""& etiStoreEvid2 &""" class=""ribbon ribbon-evid2""></div>")
	If evid3="1" OR evid3=True Then Response.Write("<div title="""& etiStoreEvid3 &""" class=""ribbon ribbon-evid3""></div>")
	If evid4="1" OR evid3=True Then Response.Write("<div title="""& etiStoreSlide &""" class=""ribbon ribbon-4""></div>")
	Response.Write("</div><!-- boxstatus -->")
End Function

Dim LinkRicarica, FotoAttiva

LinkRicarica = "/easystore/schedevedi.asp?SchedaID=" & SchedaID
If TipoUtente>=50 Then LinkRicarica = LinkRicarica & "&VediAdmin=1"
FotoAttiva = 0

If bolAttiva360 = True AND request("rotate")="360" Then 
%>

<iframe src="/easyStore/foto/view360.asp?SchedaID=<%= SchedaID %>" width="100%" height="<%= SliderCst1H %>px"  style="max-width:<%= SliderCst1W %>px; margin:0 auto;" frameborder="0" scrolling="no">
<p>Your browser does not support iframes.</p>
</iframe>
<div class="text-center"> <a class="btn btn-info" href="<%= LinkRicarica %>&rotate=0"><span class="fas fa-lg fa-camera-retro"></span> &nbsp;Vedi Immagini statiche</a></div>
<%
Else	'no rotate
	
	Dim classVertical, strVertical
	Dim MaxIcoVisibili
	Dim SQLEx, rsEx
	Dim i_foto
	Dim strFotoSelect, StoreSlidesel
	
	FotoGruppoID = 1
	StoreSlidesel = StoreSlidePred		'slider definito in cnfLayout
	fotoZoomBtn = "<div class=""zoom-overlay""><i class=""bi bi-search"" aria-hidden=""true""></i></div>"
	If CropImmagine = 0 Then
		fotoStile = "object-fit-contain"
	Else
		fotoStile = "object-fit-cover"
	End If
	'***Dimensioni Slider e icone
	SliderSize = eval("opzStoreSliderSize" & FotoGruppoID)
	SliderW = eval("Slider"& SliderSize & "W")
	SliderH = eval("Slider"& SliderSize & "H") 
	IcoSize = eval("opzStoreIcoSize" & FotoGruppoID)
	IcoSizeW = eval("Box"& IcoSize & "W")
	IcoSizeH = eval("Box"& IcoSize & "H")
	
	strFotoSelect = "FotoGruppo="& FotoGruppoID &" AND FotoExtra.SchedaID=" & SchedaID
	If FotoExtraIDsel>0 Then
		strFotoSelect = strFotoSelect & " AND (CatProdotti.FotoExtraID=" & FotoExtraIDsel & " OR IsNull(CatProdotti.FotoExtraID))"
	End If
	If ProdottoID>0 Then
		strFotoSelect = strFotoSelect & " AND (CatProdotti.ProdottoID=" & ProdottoID & " OR IsNull(CatProdotti.ProdottoID))"
'		strFotoSelect = strFotoSelect & " AND (CatProdotti.ProdottoID=" & ProdottoID &")"
	End If
	'strJavascriptOnInit = strJavascriptOnInit & "$("".fancybox"").fancybox();" & vbcrlf
	
	''*** Elenco foto
	GalleryCreaSQL strFotoSelect, "", SchedaID	'RAND()
	'****Immagine grande
	'Immagine cover diversa dalla prima in FotoExtra (oppure importazione da vecchio sistema)
	If FotoExtraIcoAuto=False Then 
		If SchFoto<>"" Then 
		  foto = EsisteImg(eSImgPerc & SchFoto) 
		  FotoTitolo = SchNome 
		  FotoDidascalia = ""
		Else
			foto = ""
		End If
	Else	
	  If TotFoto=-1 Then 
	  	foto = ""
	  Else
	  	GalleryLeggiDati(0)
	  End If
	End If	
	
	Response.Write("<div id=""store-slidecont"& FotoGruppoID &""" class=""slidecont"">")
	If foto = "" Then 
		'*** NO FOTO
		Response.Write("<div class=""slideimg""><img src=""/easyUp/Nofoto.jpg"" class="""& fotoStile &"""></div>")
	Else
	 	'***************** solo una foto - no icone, no slide **********************
		If TotFoto<=0 Then 	
			If TotFoto>=0 Then GalleryLeggiDati(0)
			Response.Write("<div class=""slideimg"">"& MostraIcoEvidenza() & LinkStart & "<img alt="""& FotoSEO&""" title="""& FotoTitolo&""" src="""& foto &""" class="""& fotoStile &""">" & fotoZoomBtn & LinkStop)
			ScriviDidascalia()
			Response.Write("</div><!-- slideimg-->")
		'***************** TotFoto >0 (slide + icone) **********************
		Else	
		  StoreSlidesel = 99
		  SELECT CASE StoreSlidesel
			CASE 99
			%>
			<div class="row">
				<div class="col-sm-2 order-sm-1 order-2">
					<div class="slider-nav">
						<% 
						For i_foto=0 to TotFoto
							GalleryLeggiDati(i_foto) %>
							<div><img src="<%= replace(fotom,"min/","thumb/") %>" class="object-fit-contain" style="width: 100%; height: <%= BoxIcoThumbH %>px;"></div>
						<% 
						Next %>
					</div>
					
				</div>
				<div class="col-sm-10 order-sm-2 order-1">
					<div class="slider-for">
						<% 
						For i_foto=0 to TotFoto
							GalleryLeggiDati(i_foto)	
							'FileParam Server.MapPath(foto), 0
							If FotoSelectedItemID = ProdottoID Then FotoAttiva = i_foto
							%>
							<div>
								<% MostraIcoEvidenza() %>
								<%= LinkStart %><%= FotoZoomBtn %><img src="<%= foto %>" class="<%= fotoStile %>" style="width: <%= SliderCst1W %>px; height: auto;" alt="<%= FotoSEO %>" title="<%= FotoTitolo %>"><%= LinkStop  %>
								<% ScriviDidascalia() %>
							</div>
							<% 
						Next %>
					</div>
				</div>
			</div>
			<%
			CASE 7	''*** Foto grande, icone lazy + Shadowbox
			AnimazAttiva = ""
			LazyAttivo = True
			'''***Foto grande
			GalleryLeggiDati(0)	
			Response.Write("<div class=""slideimg"">")
			Response.Write(LinkStart & FotoZoomBtn)
			Response.Write("<img alt="""& FotoSEO &""" title="""& FotoTitolo&""" src="""& foto &""" class=""" & fotoStile & """>")
			Response.Write(LinkStop)
			ScriviDidascalia()
			Response.Write("</div><!--//slideimg-->")
			'''icone
			Response.Write("<div class=""col-nopadding""><div class=""row slideico-cont"">")
			For i_foto=0 To TotFoto 
			
			  '*** foto slide
			  GalleryLeggiDati(i_foto)
			%>
          <div class="col-lg-1 col-sm-2 col-xs-3 slideico"><%= LinkStart %><img xxsrc="/easyAdmin/common/images/grey.gif" data-original="<%= fotom %>" alt="<%= FotoSEO %>" title="<%= FotoTitolo %>" class="lazy <%= fotoStile%>" />
            <noscript>
            <img src="<%= fotom %>" >
            </noscript>
            <%= LinkStop %></div>
          <% 
		Next
		Response.Write("</div><!--//slideico-cont--</div>>")
			
			CASE 2, 3	' Foto + carosello orizz. / Foto + carosello vert. (masterslider)
			   AnimazAttiva = "masterslider" %>
          <div> 
        <!-- masterslider -->
        <div class="master-slider ms-skin-default" id="masterslider">
    <% 
		  For i_foto=0 to TotFoto
		  	GalleryLeggiDati(i_foto)
	%>
    <div class="ms-slide"> <img src="/js/masterslider/style/blank.gif" data-src="<%= foto %>" alt="<%= FotoSEO %>"/> <img class="ms-thumb" src="<%= fotom %>" alt="<%= FotoSEO %>" title="<%= FotoTitolo %>"><%= fotoZoomBtn %><%= LinkStart %><%= LinkStop %>
      <% If FotoTitolo<>"" OR FotoDidascalia<>"" Then %>
      <div class="ms-layer ms-caption">
        <% ScriviDidascalia() %>
      </div>
      <% End If %>
    </div>
    <!--ms-slide-->
    <% Next %>
  </div>
  <!-- end of masterslider --> 
</div>
<!--ms-showcase2-template-->
<% 
		
	 END SELECT
	  End If		'TotFoto   '***************** Fine TotFoto  **********************
	  Response.Write("</div><!--// store-slidecont-->")
	End If	' almeno 1 foto  (foto<>"")
	If bolAttiva360 = True Then 
	%>
<div class="text-center" style="padding: 10px;"> <a class="btn btn-info" href="<%= LinkRicarica %>&rotate=360"><span class="fas fa-lg fa-sync"></span>&nbsp; Vedi 360°</a></div>
<% End If ' bolAttiva360%>
<% End If 'rotate 360%>
