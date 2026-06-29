<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--include virtual="/easyAdmin/function/fncAdmin.asp"-->
<% 
ConnectionApri()
ModuloID = 1

'*** Seleziono i box da mostrare in base a PageID
'SELECT CASE PageID
  'CASE 123
  '	BoxMostra = "evid1"
  '	BoxColStile = "col-md-3"
  'CASE 456
  '	BoxMostra = "evid2"
  '	BoxColStile = "col-md-3"
  'CASE 678
  '	BoxMostra = "evid3"
  '	BoxColStile = "col-md-3"
'END SELECT
%>
<!--#include virtual="/easyPages/BoxEvidSlide_inc.asp"-->
<% ConnectionChiudi() %>
<script src="/js/jquery/jquery.min.js"></script>
<script src="/js/owlcarousel/owl.carousel.min.js"></script>
<script>
$(document).ready(function(){
  $("#owl-evid1").owlCarousel({
	  loop: true,
	  autoplay:true,
	  autoplayTimeout: 6000,  	//Set AutoPlay (milliseconds)
	  nav:false,
	  dots:true,
	  items:1,
	  animateOut: 'fadeOut'
	}); 
});
</script>