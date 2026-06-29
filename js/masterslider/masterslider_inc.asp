<% 
Function ContenutiSlide(nSlide)
  Dim datadelay
  Dim FotoClass1, FotoClass2, FotoClass3
  
  datadelay = 6
  If BannerVideo<>"" Then datadelay = 30
%>

<div class="ms-slide slide-<%= eB_i %> <%= BannerSlideStile %>" data-delay="<%= datadelay %>"><img src="/js/masterslider/style/blank.gif" data-src="<%= BannerFoto %>" alt="<%= BannerSEO %>"/>
  <% If BannerTitolo<>"" OR BannerTitolo2<>"" OR BannerTesto<>""  Then %>
  <div class="ms-layer" data-type="text" data-duration="2400" data-delay="300" data-ease="easeOutExpo" >
    <div class="didascalia">
		<div class="<%= cnfStileGriglia %>">
			<div class="bg-testo">
				<% If BannerTitolo<>"" Then %>
				<h3 class="riga1"><%= BannerTitolo %></h3>
				<% End If %>
				<% If BannerTitolo2<>"" Then %>
				<h4 class="riga2"><%= BannerTitolo2 %></h4>
				<% End If %>
				<% If BannerTesto<>"" Then %>
				<p class="riga3"><%= BannerTesto %></p>
				<% End If %>
				<% If BannerFotoLink<>"" AND BannerCtA<>"" Then %>
				<a class="btn btn-slider" href="<%= BannerFotoLink %>" <%= BannerTargetLink %>><%= BannerCtA %></a>
				<% End If	'BannerCtA<>"" %>
			</div>
		</div>
	</div>
  </div>
  <% End If 'BannerTitolo<>"" %>
  <% If BannerVideo<>"" Then %>
  <video data-autoplay="false" data-autopause="false" data-mute="true" data-loop="true" data-fill-mode="fill" data-hide-on-mobile="false">
    <source id="mp4" src="/easyUp/video/<%= BannerVideo %>" type="video/mp4">
  </video>
  <% End If %>
  <% If BannerFotoLink<>"" Then %>
  <a href="<%= BannerFotoLink %>" <%= BannerTargetLink %>>&nbsp;</a>
  <% End If %>
</div>
<% 
END Function 

'*** serve per l'avvio di un nuovo sito
BannerW = FixNumInt(BannerW,SliderFullTopW)
BannerH = FixNumInt(BannerH,SliderFullTopH)

'*** Template Masterslider
SliderTemplate = "gallery"								'gallery
If ModuloID = 2 Then SliderTemplate = "carousel"		'store
If Home = True Then SliderTemplate = "cover"			'home page

%>
<script src="/js/masterslider/masterslider.min.js"></script> 
<script>
var slider = new MasterSlider();	
<% 
SELECT CASE SliderTemplate
	case "cover"		'************HOME %>
	// MOBILE
	var slider2 = new MasterSlider();
	slider2.setup('masterslider-mobile', {
	<% If BannerVideo<>"" Then 'in presenza di video da mantenee "integri" %>
	  fullwidth:true,
      autoHeight:true,  
	<% Else%>
	  layout: 'fillwidth',
	<% End If%>
	  grabCursor: false,
	  //ATTENZIONE: con icovert width: BoxIcoH  e height: BoxIcoW
	  width:<%= BoxIcoH %>,
	  height:<%= BoxIcoW %>,
	  loop:true,
	  autoplay:true,
	  view:'fade'
	});
	
	<% if totfotobanner>0 then %> slider2.control('bullets' ,{autohide:false});<% End If %>
	
	// DESKTOP
	slider.setup('masterslider',{
	width:<%= BannerW %>,
	height:<%= BannerH %>,
	loop:true,
	autoplay:true,
	speed: 20, //velocità di dissolvenza
	<% If TipoUtente<100 Then %>
	autoplay:true,
	<% End If %>
	overPause:false,
	view:'fade',
	//layout:'fullscreen',
	fullscreenMargin:110,
	layout: 'fillwidth'   //boxed  fullscreen  fillwidth   partialview
	});
	// add scroll parallax effect
	MSScrollParallax.setup(slider,50,80,true);
	<% if totfotobanner>0 then %> slider.control('bullets' ,{autohide:false});<% End If %>
	<% if totfotobanner>0 then %> slider.control('arrows');	<% End If %>
	
<%	case "carousel"		'************STORE  %>
	slider.setup('masterslider' , {
	  width:<%= SliderCst1W %>,
	  height:<%= SliderCst1H %>,
	  fillMode:'fit'	//"fill", "fit", "stretch", "center" and "tile".
	});
	slider.control('arrows');
	
	// // ****** icone verticali
	//slider.control('thumblist' , {autohide:false, dir:'v', arrows:true, align:'right', width:<%= BoxIcoThumbW %>, height:<%= BoxIcoThumbH %>, margin:5, space:5, hideUnder:360});
		
	// // ****** icone orizzontali
	slider.control('thumblist' , {autohide:false, dir:'h', arrows:true, align:'bottom', width:<%= BoxIcoThumbW %>, height:<%= BoxIcoThumbH %>, margin:5, space:5});
	  
<%	case else		'************ ALTRO (Gallery boxed icone in basso) %>
	slider.setup('masterslider' ,{
	  width:<%= SliderBoxedW %>,   
	  height:<%= SliderBoxedH %>,
	  space:10,
	  preload:3,
	  view:'basic'
	});
	var gallery = new MSGallery('ms-gallery-1' , slider);
	gallery.setup();
	slider.control('arrows');
<%	
END SELECT
%>
</script>