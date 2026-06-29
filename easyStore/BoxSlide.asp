<!--#include virtual="/easyAdmin/ASPheader.asp"--> 
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<style>
.bg-grigio{
 background-color: #eeeeee;
 padding:30px 0;
}
</style>
<% 
ModuloID = 2
JcarouselAttivo = True

Dim SelezioneAttiva
Dim BoxVisibili
Dim BoxFull, BoxPrezzoVedi
Dim NomeCampo, CampoNext 
Dim ApriLi, ChiudiLi, CarouselScroll
Dim MostraPrezzo
Dim SelectSQL, OrdinaSQL
Dim strLink

ConnectionApri()

SELECT Case PageID
'  Case 15
'  BoxMostra = "evid1"
'  BoxStile = ""
'  BoxColStile = "item"
END SELECT 
%>
<div class="bg-grigio mb-3">
  <div class="container"> 
    <!--#include virtual="/easyStore/BoxSlide_inc.asp"--></div>
</div>
<% 
ConnectionChiudi()
%>
<script src="/js/jquery/jquery.min.js"></script> 
<script src="/js/owl.carousel/owl.carousel.min.js"></script> 
<script>
$(document).ready(function() {
  $(".owl-carousel").owlCarousel({
	loop:true,
	autoplay:true,
	autoplayTimeout: 10000,
	margin:30,
	responsiveClass:true,
	responsive:{
	0:{
		items:1,
		dots:false
	},
	600:{
		items:2
	},
	1000:{
		items:3
	},
	1300:{
		items:4
	}
	}//responsive
  });
  
});
</script>