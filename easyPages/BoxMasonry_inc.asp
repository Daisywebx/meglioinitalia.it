<!--#include virtual="/easyAdmin/ASPheader.asp"-->

<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<% 
ModuloID = 1
MostraTopSlider = False
MenuSxSize = 0
MenuDxSize = 0
ContSize = ContSize + MenuSxSize + MenuDxSize

Dim SQL, rs
Dim SelectSQL, cong

ConnectionApri()
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- InstanceBegin template="/Templates/base.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= TitoloPagina %></title>
<!-- InstanceEndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- InstanceBeginEditable name="head" -->
<link rel="stylesheet" type="text/css" href="/js/masonry/blog_masonry_3col.css">
<!-- InstanceEndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= cssBodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- InstanceBeginEditable name="fullwidth-top" --><!-- InstanceEndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- InstanceBeginEditable name="contenuto" -->

<!--=== Content Part ===-->
<div class="blog_masonry_3col">
  <div class="container content grid-boxes">
    <div class="grid-boxes-in"> <img class="img-fluid" src="../easyPages/assets/img/main/img3.jpg" alt="">
      <div class="grid-boxes-caption">
        <h3><a href="#">Unify Clean and Fresh Fully Responsive Template</a></h3>
        <ul class="list-inline grid-boxes-Pages">
          <li><span>By</span> <a href="#">Kathy Reyes</a></li>
          <li>|</li>
          <li><i class="bi bi-clock"></i> July 06, 2014</li>
          <li>|</li>
          <li><a href="#"><i class="bi bi-chat-right-quote-o"></i> 06</a></li>
        </ul>
        <p>Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.</p>
      </div>
    </div>
    <div class="grid-boxes-in grid-boxes-qoute">
      <div class="grid-boxes-caption grid-boxes-quote bg-color-sea">
        <p>If you can design one thing you can design everything. Just Believe It</p>
        <span>- Htmlstream -</span> </div>
    </div>
    <div class="grid-boxes-in">
      <iframe width="100%" height="305" scrolling="no" frameborder="no" src="https://w.soundcloud.com/player/?url=https%3A//api.soundcloud.com/tracks/82304720&amp;auto_play=false&amp;hide_related=false&amp;visual=true"></iframe>
      <div class="grid-boxes-caption">
        <h3><a href="#">Let's Play Pretend (We Set Sail)</a></h3>
        <ul class="list-inline grid-boxes-Pages">
          <li><span>By</span> <a href="#">John Clark</a></li>
          <li>|</li>
          <li><i class="bi bi-clock"></i> July 04, 2014</li>
          <li>|</li>
          <li><a href="#"><i class="bi bi-chat-right-quote-o"></i> 27</a></li>
        </ul>
        <p>It is a long established fact that a reader will be distracted by the readable content of a page when looking at its layout.</p>
      </div>
    </div>
    <div class="grid-boxes-in">
      <iframe width="100%" scrolling="no" frameborder="no" src="https://w.soundcloud.com/player/?url=https%3A//api.soundcloud.com/tracks/78441806&amp;color=ff5500&amp;auto_play=false&amp;hide_related=false&amp;show_artwork=true"></iframe>
      <div class="grid-boxes-caption">
        <h3><a href="#">SoundCloud Music Integration</a></h3>
        <ul class="list-inline grid-boxes-Pages">
          <li><span>By</span> <a href="#">Kathy Reyes</a></li>
          <li>|</li>
          <li><i class="bi bi-clock"></i> July 02, 2014</li>
          <li>|</li>
          <li><a href="#"><i class="bi bi-chat-right-quote-o"></i> 14</a></li>
        </ul>
        <p>Donec semper a mod felis vel est porttitor interdum. Sed risusdak velit, facilisis et arcu hendrerit, scelerisque iaculis felis...</p>
      </div>
    </div>
    <div class="grid-boxes-in">
      <div class="grid-boxes-caption">
        <h3><a href="#">Donec sit amet arcu a nislae</a></h3>
        <ul class="list-inline grid-boxes-Pages">
          <li><span>By</span> <a href="#">Kathy Reyes</a></li>
          <li>|</li>
          <li><i class="bi bi-clock"></i> July 19, 2014</li>
          <li>|</li>
          <li><a href="#"><i class="bi bi-chat-right-quote-o"></i> 12</a></li>
        </ul>
        <p>There are many variations of passages of Lorem Ipsum available, but the majority have suffered alteration in some form, by injected humour, or randomised words which don't look even slightly believable. If you are going to use a passage of Lorem Ipsum, you need to be sure there isn't anything embarrassing hidden in the middle of text.</p>
      </div>
    </div>
    <div class="grid-boxes-in"> <img class="img-fluid" src="../easyPages/assets/img/main/img1.jpg" alt="">
      <div class="grid-boxes-caption">
        <h3><a href="#">Allan Ingwersen Project</a></h3>
        <ul class="list-inline grid-boxes-Pages">
          <li><span>By</span> <a href="#">Kathy Reyes</a></li>
          <li>|</li>
          <li><i class="bi bi-clock"></i> July 19, 2014</li>
          <li>|</li>
          <li><a href="#"><i class="bi bi-chat-right-quote-o"></i> 12</a></li>
        </ul>
        <p>Donec semper tempus nisi felis vel est porttitor interdum. Sed risusdak velit, facilisis et arcu hendrerit, scelerisque iaculis felis...</p>
      </div>
    </div>
    <div class="grid-boxes-in">
      <div id="myCarousel" class="carousel slide carousel-v1">
        <div class="carousel-inner">
          <div class="item active"> <img src="../easyPages/assets/img/main/img16.jpg" alt="">
            <div class="carousel-caption">
              <p>Facilisis odio, dapibus ac justo acilisis gestinas.</p>
            </div>
          </div>
          <div class="item"> <img src="../easyPages/assets/img/main/img4.jpg" alt="">
            <div class="carousel-caption">
              <p>Cras justo odio, dapibus ac facilisis into egestas.</p>
            </div>
          </div>
          <div class="item"> <img src="../easyPages/assets/img/main/img19.jpg" alt="">
            <div class="carousel-caption">
              <p>Justo cras odio apibus ac afilisis lingestas de.</p>
            </div>
          </div>
        </div>
        <div class="carousel-arrow"> <a class="left carousel-control" href="#myCarousel" data-slide="prev"> <i class="fas fa-angle-left"></i> </a> <a class="right carousel-control" href="#myCarousel" data-slide="next"> <i class="fas fa-angle-right"></i> </a> </div>
      </div>
      <div class="grid-boxes-caption">
        <h3><a href="#">Cras justo odio, dapibus ac facilisis into egestas</a></h3>
        <ul class="list-inline grid-boxes-Pages">
          <li><span>By</span> <a href="#">Kathy Reyes</a></li>
          <li>|</li>
          <li><i class="bi bi-clock"></i> July 27, 2014</li>
          <li>|</li>
          <li><a href="#"><i class="bi bi-chat-right-quote-o"></i> 109</a></li>
        </ul>
        <p>Donec semper tempus nisi, non gravida augue iaculis ate. Maecenas pharetra turpis est, vitae venenatis eleifend itae amet. Mauris sit amet sapien eget lacus posuere . Aliqusa condimen tum purus lectus, id commodo reelit ullamcorpe at. Duis in neque elit. Donec sit amet arcu a nislae rhoncu sodales vel lacus. Quisq sit amet lacus nisl augue. Nullae por ornare erat, commodo ultrices laoreet odio pharetrase. Duispas mod felis vel est porttitor interdum. Sed risusdak velit, facilisis et arcu hendrerit, scelerisque iaculis felis...</p>
      </div>
    </div>
    <div class="grid-boxes-in grid-boxes-qoute">
      <div class="grid-boxes-caption grid-boxes-quote bg-color-blue">
        <p>Computer Science is no more about computers than astronomy is about telescopes.</p>
        <span>- Edsger W. Dijkstra -</span> </div>
    </div>
    <div class="grid-boxes-in"> <img class="img-fluid full-width" src="../easyPages/assets/img/main/img12.jpg" alt="">
      <div class="grid-boxes-caption">
        <h3><a href="#">Facilisis odio, dapibus ac justo acilisis gestinas</a></h3>
        <ul class="list-inline grid-boxes-Pages">
          <li><span>By</span> <a href="#">Kathy Reyes</a></li>
          <li>|</li>
          <li><i class="bi bi-clock"></i> July 22, 2014</li>
          <li>|</li>
          <li><a href="#"><i class="bi bi-chat-right-quote-o"></i> 15</a></li>
        </ul>
        <p>Donec semper tempus nisi, non gravida augue iaculis ate. Maecenas pharetra turpis est, vitae venenatis eleifend itae amet. Mauris sit amet sapien eget lacus posuere.</p>
      </div>
    </div>
    <div class="grid-boxes-in">
      <div class="responsive-video">
        <iframe frameborder="0" src="//player.vimeo.com/video/70528799" webkitallowfullscreen="" mozallowfullscreen="" allowfullscreen=""></iframe>
      </div>
      <div class="grid-boxes-caption">
        <h3><a href="#">Unify Fully Responsive Bootstrap Template</a></h3>
        <ul class="list-inline grid-boxes-Pages">
          <li><span>By</span> <a href="#">Kathy Reyes</a></li>
          <li>|</li>
          <li><i class="bi bi-clock"></i> July 24, 2014</li>
          <li>|</li>
          <li><a href="#"><i class="bi bi-chat-right-quote-o"></i> 32</a></li>
        </ul>
        <p>Donec semper tempus nisi, non gravida augue iaculis ate. Maecenas pharetra turpis est, vitae venenatis eleifend itae amet. Mauris sit amet sapien eget lacus posuere.</p>
      </div>
    </div>
    <div class="grid-boxes-in grid-boxes-qoute">
      <div class="grid-boxes-caption grid-boxes-quote">
        <p>Photography is more than a medium for factual communication of ideas. It is a creative art.</p>
        <span>- Ansel Adams -</span> </div>
    </div>
  </div>
  <!--/container--> 
</div>
<!--=== End Content Part ===--> 

<!-- InstanceEndEditable --> </main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menuDx_inc.asp" --></nav>
      <% End If %>
    </div>
  </div>
  <!--// rox + cnfStileGriglia --> 
  <!-- InstanceBeginEditable name="fullwidth-bottom" --><!-- InstanceEndEditable -->
  <div id="page-note"><!-- InstanceBeginEditable name="note" --><!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><script src="/js/masonry/jquery.masonry.min.js"></script>
<script src="/js/masonry/blog-masonry.js"></script><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<% ConnectionChiudi() %>