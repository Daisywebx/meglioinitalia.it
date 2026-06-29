<link rel="stylesheet" href="/js/easyzoom/css/easyzoom.css" />
<link rel="stylesheet" type="text/css" href="/js/easyZoom/css/jcarousel.basic.css" />
<link rel="stylesheet" type="text/css" href="/js/easyZoom/css/jcarousel.basic_oriz.css" />
<% 
JcarouselAttivo=True
Dim strIDLink
If Totfoto>-1 Then %>
	<div class="zoom-container">
	<%  '*** Inizio carosello icone 
	 
	  If TotFoto>3 Then
			Response.Write("<div class=""jcarousel-wrapper"">")
	  Else
		Response.Write("<div class=""jcarousel-wrapper nopadding"">")
	 End If

	  If TotFoto>0 Then 	'mostro icone se TotFoto>1;
		 Response.Write("<div class=""jcarousel"">")
		 If Totfoto>opzNewsAttivaCarouselMin Then 
			  Response.Write("<ul class=""zoom-gallery"">")
		  End If	'Totfoto>3 AND (PageModel=9 OR PageModel=2)
		  For i=0 To Totfoto
			  GalleryLeggiDati(i)
			  LinkStart = "<a class=""zoom-thumbnail"" href=""" & FotoZoomSrc &""" data-easyzoom-source="""& foto &""">"
			  LinkStop = "</a>"

			  If Totfoto>opzNewsAttivaCarouselMin Then 'jcarousel 
				 Response.Write("<li>")
			  End If %>
			  <div class="boxgallery"><%= LinkStart %><img src="<%= fotom %>" alt="<%= FotoALT %>" title="<%= FotoALT %>" /><%= LinkStop %></div>
             <% If Totfoto>opzNewsAttivaCarouselMin Then 'jcarousel  
                Response.Write("</li>")
			  End If 'opzNewsAttivaCarouselMin
		  Next
		  If Totfoto>opzNewsAttivaCarouselMin Then
			  Response.Write("</ul>")
		  End If	'Totfoto>3 AND (PageModel=9 OR PageModel=2)
		  Response.Write("<div class=""clear""></div>")
		  Response.Write("</div>")
		  If TotFoto>opzNewsAttivaCarouselMin Then %>
      		<a href="#" class="jcarousel-control-prev"></a> <a href="#" class="jcarousel-control-next"></a>
      <% End If 
		 
    End If ''TotFoto>0  
	Response.Write("</div> <!--jcarousel-wrapper-->")

	''*** MOSTRO PRIMA FOTO (intermedia)
	GalleryLeggiDati(0)
	If FotoZoom>0 OR TotFoto>0 Then
		strIDLink = "zoom-target"
	Else
		strIDLink = "no-zoom"
	End If

'	If foto="" OR bolEsisteImg(eNImgPerc & foto)=False Then
'		Response.Write("<img src="""& nofoto &""">")
'	Else
		'*** zoom in shadowbox
		If NewsSlideZoom>0 Then
			If FotoZoom<1 AND TotFoto<=0 Then
				LinkStart = ""
				LinkStop = ""
			Else
				LinkStart = "<a id=""zoom-target"" href="""& FotoZoomSrc &""">"
				LinkStop = "</a>"
			End If
			
		 Else
			LinkStart = ""
			LinkStop = ""
		 End If 	'''NewsSlideZoom 
			
		'***Foto media
		 %>
		
		  <div class="newsimg"><%= LinkStart %>
		  <img class="zoom-image" src="<%= foto %>" alt="<%= FotoALT %>" title="<%= FotoALT %>" />
		  <%= LinkStop %>
          </div>
		  <!-- newsimg -->
	
	<script>    
		var zoomAttivo = 1;
		function attivaZoom() {
		   if(zoomAttivo == 0){
			//document.getElementById('no-zoom').setAttribute("id","zoom-target");
			document.getElementById('no-zoom').id = "zoom-target";
			//alert('TEST!');
			zoomAttivo = 1;}}
			
		function disattivaZoom() {
		   if(zoomAttivo == 1){
			//document.getElementById('zoom-target').setAttribute("id","no-zoom");
			document.getElementById('zoom-target').id = "no-zoom";
			//alert('TEST-NO!');
			zoomAttivo = 0;}}
		  </script>	
    	</div><!-- zoom-container -->
  <% 'End If	'fotoSrc %>
<% End If		'Totfoto>-1 %>