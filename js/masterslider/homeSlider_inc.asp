<!-- ************ DESKTOP ************ -->
<div class="ms-static-layers-template d-none d-md-block noprint">
  <div class="master-slider ms-skin-default" id="masterslider">
    <% 
  For eB_i=0 To TotfotoBanner 
	AnimazLeggiDati(eB_i)
	ContenutiSlide(eB_i)
  Next 
  %>
  </div>
</div>

<!-- ************ MOBILE ************ -->
<div class="ms-static-layers-template d-block d-md-none noprint">
  <div class="master-slider ms-skin-default" id="masterslider-mobile">
    <% 
 For eB_i=0 To TotfotoBanner 
    AnimazLeggiDati(eB_i) 
	  BannerFoto = replace(BannerFoto,"/eBanner/", "/eBanner/vert/")
	  BannerFoto = replace(BannerFoto,".", "_m.")
    'BannerVideo = replace(BannerVideo, "1080","360")
    ContenutiSlide(eB_i)
 Next 
%>
  </div>
</div>

<!-- ************ STAMPA ************ -->
<div id="masterslider-stampa" class="only4print">
<% 
AnimazLeggiDati(0)
%>
<img src="<%= BannerFoto %>" class="img-fluid">
<div class="didascalia">
  <% If BannerTitolo<>"" Then %>
  <h3 class="riga1"><%= BannerTitolo %></h3>
  <% End If %>
  <% If BannerTitolo2<>"" Then %>
  <h4 class="riga2"><%= BannerTitolo2 %></h4>
  <% End If %>
  <% If BannerTesto<>"" Then %>
  <p class="riga3"><%= BannerTesto %></p>
  <% End If %>
	</div>
</div>