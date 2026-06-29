<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 1  'Pages
bcLiv2 = etiElenco & " " & etiPagine
TitoloPagina = etiElenco & " " & etiPagine
MostraTopSlider = False

TitoloPagina = "Esempio Foglio di stile" 
ConnectionApri()
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#">
<!-- InstanceBegin template="/Templates/base.dwt.asp" codeOutsideHTMLIsLocked="false" -->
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
<!-- InstanceEndEditable -->
</head>
<!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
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
        <div class="page-cont">
          <nav aria-label="breadcrumb">
            <ol class="breadcrumb">
              <li class="breadcrumb-item"><a href="#">Amministrazione sito</a></li>
              <li class="breadcrumb-item"><a href="#">Proprietà avanzate</a></li>
              <li class="breadcrumb-item active" aria-current="page"><%= TitoloPagina %></li>
            </ol>
          </nav>
          <div class="row">
            <div class="col-sm-4">
              <div class="occhiello">Occhiello occhiello  occhiello</div>
              <h1>Titolo H1</h1>
              <div class="sottotitolo">Sottotitolo sottotitolo sottotitolo sottotitolo sottotitolo sottotitolo sottotitolo sottotitolo</div>
              <h2>Titolo H2</h2>
              <h3>Titolo H3</h3>
              <h4>Titolo H4</h4>
              <h5>Titolo H5</h5>
              <h6>Titolo H6</h6>
            </div>
            <div class="col-sm-4"> 
              <!--  <div class="heading">
                <h1>Titolo H1</h1>
              </div>-->
              <div class="heading brd-std">
                <h2>Titolo H2</h2>
              </div>
              <div class="heading brd-std">
                <h3>Titolo H3</h3>
              </div>
              <div class="heading brd-std">
                <h4>Titolo H4</h4>
              </div>
              <div class="heading brd-right">
                <h5>Titolo H5</h5>
              </div>
              <!--              <div class="heading">
                <h6>Titolo H6</h6>
              </div>--> 
            </div>
            <div class="col-sm-4"> 
              <!--  <div class="heading">
                <h1>Titolo H1</h1>
              </div>-->
              <div class="heading brd-vert">
                <h2>Titolo H2</h2>
              </div>
              <div class="heading brd-vert">
                <h3>Titolo H3</h3>
              </div>
              <div class="heading brd-vert">
                <h4>Titolo H4</h4>
              </div>
              <div class="heading brd-sides">
                <h5>Titolo H5</h5>
              </div>
              <!--              <div class="heading">
                <h6>Titolo H6</h6>
              </div>--> 
            </div>
          </div>
          <!--//row-->
          
          <p>Testo paragrafo. <span class="evidword">Parole in evidenza</span>. Testo paragrafo Testo paragrafo Testo paragrafo Testo paragrafo Testo paragrafo Testo paragrafo Testo paragrafo <span class="evidword2">Parole in evidenza 2</span> Testo paragrafo Testo paragrafo Testo paragrafo Testo paragrafo Testo paragrafo <a href="#">link link link</a>.&nbsp;</p>
          <hr>
          <p ><span class="grande"> Testo GRANDE grande grande grande grande grande grande. </span><span class="piccolo">Testo PICCOLO</span> piccolo piccolo  piccolo piccolo piccolo piccolo. </p>
          <p class="lead"> This is a lead paragraph. It stands out from regular paragraphs. </p>
          <hr>
          <div class="info">Info Info Info Info Info InfoInfo Info InfoInfo Info InfoInfo Info InfoInfo Info InfoInfo Info InfoInfo Info InfoInfo Info InfoInfo Info Info</div>
          <div class="citazione">
            <p>Questo è il testo di una citazione Questo è il testo di una citazione Questo è il testo di una citazione. Questo è il testo di una citazione.</p>
          </div>
          <figure class="text-right">
            <blockquote class="blockquote">
              <p>Questa è una citazione contenuta in un elemento blockquote</p>
            </blockquote>
            <figcaption class="blockquote-footer text-right"> Someone famous in <cite title="Source Title">Source Title</cite> </figcaption>
          </figure>
          <h5>Capolettera</h5>
          <p><span class="dropcap">D</span>ropcap lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum</p>
          <p><span class="dropcap-bg">D</span>ropcap lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum</p>
          <div class="text-center">
            <nav aria-label="Esempio paginazione">
              <ul class="pagination">
                <li class="page-item"><a class="page-link" href="#"><i class="fas fa-fast-backward"></i></a></li>
                <li class="page-item"><a class="page-link" href="#">1</a></li>
                <li class="page-item"><a class="page-link" href="#">2</a></li>
                <li class="page-item"><a class="page-link" href="#">3</a></li>
                <li class="page-item"><a class="page-link" href="#"><i class="fas fa-fast-forward"></i></a></li>
              </ul>
            </nav>
          </div>
          <h2>Tabelle - esempi</h2>
          <div class="row mb-3">
            <div class="col-sm-4">
              <h5>Tabella base</h5>
              <table class="table table-hover">
                <thead>
                  <tr>
                    <th width="25%">testo th</th>
                    <th width="25%">testo th</th>
                    <th width="25%">testo th</th>
                    <th width="25%">testo th</th>
                  </tr>
                </thead>
                <tbody>
                  <tr>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                  </tr>
                  <tr>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                  </tr>
                  <tr>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                  </tr>
                </tbody>
              </table>
            </div>
            <div class="col-sm-4">
              <h5>Tabella con bordo</h5>
              <table class="table table-bordered">
                <thead class="thead-light">
                  <tr>
                    <th width="25%">testo th</th>
                    <th width="25%">testo th</th>
                    <th width="25%">testo th</th>
                    <th width="25%">testo th</th>
                  </tr>
                </thead>
                <tbody>
                  <tr>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                  </tr>
                  <tr>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                  </tr>
                  <tr>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                  </tr>
                </tbody>
              </table>
            </div>
            <div class="col-sm-4">
              <h5>Tabella a strisce alternate</h5>
              <table class="table table-striped">
                <thead class="thead-dark">
                  <tr>
                    <th width="25%">testo th</th>
                    <th width="25%">testo th</th>
                    <th width="25%">testo th</th>
                    <th width="25%">testo th</th>
                  </tr>
                </thead>
                <tbody>
                  <tr>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                  </tr>
                  <tr>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                  </tr>
                  <tr>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                    <td>testo td</td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>
          <h5>Tabella scura</h5>
          <div class="table-responsive">
            <table class="table table-dark">
              <thead>
                <tr>
                  <th scope="col">#</th>
                  <th scope="col">Nome </th>
                  <th scope="col">Cognome</th>
                  <th scope="col">Telefono</th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <th scope="row">1</th>
                  <td>Marco</td>
                  <td>Bianchi</td>
                  <td>010 123</td>
                </tr>
                <tr>
                  <th scope="row">2</th>
                  <td>Giovanna</td>
                  <td>Verdi</td>
                  <td>010 987</td>
                </tr>
                <tr>
                  <th scope="row">3</th>
                  <td>Paolo</td>
                  <td>Rossi</td>
                  <td>06 456</td>
                </tr>
              </tbody>
            </table>
          </div>
          <div class="row">
            <div class="col-md-4">
              <p>Punto elenco standard</p>
              <ul>
                <li>Riga 1</li>
                <li>Riga 2</li>
                <li>Riga 3 Elenco nidificato
                  <ul>
                    <li>Riga 3 - 1</li>
                    <li>Riga 3 - 2</li>
                    <li>Riga 3 - 3</li>
                  </ul>
                </li>
                <li>Riga 3</li>
              </ul>
            </div>
            <div class="col-md-4">
              <p>Punto elenco stile 1</p>
              <ul class="bullet bullet-deco1">
                <li>Riga 1</li>
                <li>Riga 2</li>
              </ul>
              <p>Punto elenco stile 3</p>
              <ul class="bullet bullet-deco3">
                <li>Riga 1</li>
                <li>Riga 2</li>
              </ul>
            </div>
            <div class="col-md-4">
              <p>Punto elenco stile2</p>
              <ul class="bullet bullet-deco2">
                <li>Riga 1</li>
                <li>Riga 2</li>
              </ul>
              <p>Punto elenco stile 4</p>
              <ul class="bullet bullet-deco4">
                <li>Riga 1</li>
                <li>Riga 2</li>
              </ul>
            </div>
          </div>
          <div class="evidenza">Paragrafo in evidenza.</div>
          <div class="evidenza2">Paragrafo in evidenza2.</div>
          <div class="mb-3" style="display:flex; justify-content:space-between;">
            <button class="btn btn-primary">Bottone Primary</button>
            <button class="btn btn-secondary">Bottone secondary</button>
            <button class="btn btn-warning">Bottone Warning</button>
            <button class="btn btn-danger">Bottone Danger</button>
            <button class="btn btn-success">Bottone Success</button>
            <button class="btn btn-info text-white">Bottone Info</button>
            <button class="btn btn-dark">Bottone Dark</button>
            <button class="btn btn-light">Bottone Light</button>
          </div>
          <div class="mb-3 bg-light" style="display:flex; justify-content:space-between;">
            <button class="btn btn-outline-primary">Outline Primary</button>
            <button class="btn btn-outline-secondary">Outline secondary</button>
            <button class="btn btn-outline-warning">Outline Warning</button>
            <button class="btn btn-outline-danger">Outline Danger</button>
            <button class="btn btn-outline-success">Outline Success</button>
            <button class="btn btn-outline-info">Outline Info</button>
            <button class="btn btn-outline-dark">Outline Dark</button>
            <button class="btn btn-outline-light">Outline Light</button>
          </div>
          <div class="mb-3">
            <button class="btn btn-primary btn-pill">bottone pill</button>
            <button class="btn btn-outline-primary btn-pill">outline pill</button>
            <button class="btn btn-danger btn-circle"><i class="fas fa-long-arrow-alt-right"></i></button>
            <button class="btn btn-outline-danger btn-circle"><i class="fas fa-long-arrow-alt-right"></i></button>
            <button class="btn btn-success btn-circle btn-xl"><i class="fas fa-heart"></i></button>
            <button class="btn btn-outline-success btn-circle btn-xl"><i class="fas fa-heart"></i></button>
          </div>
          <hr>
          <h2>Box</h2>
          <div class="row">
            <div class="col-md-3">
              <div class="box">
                <div class="boxstatus">
                  <% 
			    If etiStoreEvid1<>"-" Then Response.Write("<div title="""& etiStoreEvid1 &""" class=""ribbon ribbon-evid1""></div>")
	  If etiStoreEvid2<>"-"  Then Response.Write("<div title="""& etiStoreEvid2 &""" class=""ribbon ribbon-evid2""></div>")
	  If etiStoreEvid3<>"-"  Then Response.Write("<div title="""& etiStoreEvid3 &""" class=""ribbon ribbon-evid3""></div>")
	  If etiStoreSlide<>"-"  Then Response.Write("<div title="""& etiStoreSlide &""" class=""ribbon ribbon-evid4""></div>")
			   %>
                </div>
                <div class="boxico"><a href="#"><img src="https://www.aldersoft.com/easyUp/store/square/100_bussola04_4_m.jpg" alt="bussola" class="img-fluid" /></a></div>
                <div class="boxcontent"><a href="#">
                  <h3 class="boxtitolo">Box</h3>
                  <p class="boxtesto">boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto </p>
                  </a> </div>
                <div class="boxlink"><a class="btn btn-lg" href="#">Leggi tutto</a></div>
              </div>
            </div>
            <div class="col-md-9">
              <div class="box boxhorizontal">
                <div class="boxico"><a class="btn btn-lg" href="#"><img src="https://www.aldersoft.com/easyUp/store/square/100_bussola04_4_m.jpg" alt="bussola" class="img-fluid" /></a></div>
                <div class="boxcontent"><a href="#">
                  <h3 class="boxtitolo">Box orizzontale</h3>
                  <p class="boxtesto">boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto </p>
                  </a> </div>
                <div class="boxlink"><a class="btn btn-lg" href="#">Leggi tutto</a></div>
              </div>
            </div>
            <div class="col-md-3">
              <div class="box boxoverlay">
                <div class="boxico"><a href="#"><img src="https://www.aldersoft.com/easyUp/store/square/100_bussola04_4_m.jpg" alt="bussola" class="img-fluid" /></a></div>
                <div class="boxcontent"><a href="#">
                  <h3 class="boxtitolo">Box Overlay</h3>
                  <p class="boxtesto">boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto</p>
                  </a> </div>
                <div class="boxlink"><a class="btn btn-lg" href="#">Leggi tutto</a></div>
              </div>
            </div>
            <div class="col-md-3">
              <div class="box boxnoimage">
                <div class="boxico"><a href="#"><img src="https://www.aldersoft.com/easyUp/store/square/100_bussola04_4_m.jpg" alt="bussola" class="img-fluid" /></a></div>
                <div class="boxcontent"><a href="#">
                  <h3 class="boxtitolo">Box solo testo</h3>
                  <p class="boxtesto">boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto </p>
                  </a> </div>
                <div class="boxlink"><a class="btn btn-lg" href="#">Leggi tutto</a></div>
              </div>
            </div>
            <div class="col-md-3">
              <div class="box boxicona">
                <div class="boxico"><a href="#"><i class="fas fa-cloud-sun-rain"></i></a></div>
                <div class="boxcontent"><a href="#">
                  <h3 class="boxtitolo">Box Icona</h3>
                  <p class="boxtesto">boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto </p>
                  </a> </div>
                <div class="boxlink"><a class="btn btn-lg" href="#">Leggi tutto</a></div>
              </div>
            </div>
          </div>
          <!--//row-->
          <hr>
          <h2>Cards</h2>
          <div class="clearfix">
            <% If TipoUtente=100 Then %>
            <p>Riferimento completo (solo ALDER): <br>
              https://getbootstrap.com/docs/5.3/components/card/
              </p>
            <% End If %>
            <div class="row">
              <div class="col-lg-4 col-sm-6 mb-3">

              <div class="card text-white bg-info mb-3"> <img src="https://www.aldersoft.com/easyUp/store/rect/165_cuba3_hwzq_m.jpg" class="card-img-top" alt="...">
                <div class="card-body">
                  <h5 class="card-title">Card title</h5>
                  <p class="card-text">Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.</p>
                </div>

                <div class="card-footer bg-transparent"><small class="text-white">Leggi tutto</small></div>
              </div>
              </div>
              <div class="col-lg-4 col-sm-6 mb-3">
              <div class="card bg-light mb-3"> <img src="https://www.aldersoft.com/easyUp/store/rect/165_cuba1_5rr9_m.jpg" class="card-img-top" alt="...">
                <div class="card-body">
                  <h5 class="card-title">Card title</h5>
                  <p class="card-text">Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.</p>
                  <p class="card-text"></p>
                </div>
                <div class="card-footer bg-transparent"><small class="text-muted">Leggi tutto</small></div>
              </div>
              </div>
              <div class="col-lg-4 col-sm-6 mb-3">
              <div class="card text-white bg-dark mb-3"> <img src="https://www.aldersoft.com/easyUp/store/rect/165_cuba2_t3ra_m.jpg" class="card-img-top" alt="...">
                <div class="card-body">
                  <h5 class="card-title">Card title</h5>
                  <p class="card-text">Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.</p>
                </div>
                <div class="card-footer bg-transparent"><small class="text-white">Leggi tutto</small> </div>
              </div>
            </div></div>

          </div>
          <hr>
          <h2>Callout</h2>
          <div class="row">
            <div class="col-md-3">
              <div class="callout callout-block">
                <h1><a href="#">Callout Block</a></h1>
                <p>boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto </p>
              </div>
            </div>
            <div class="col-md-3">
              <div class="callout callout-bubble">
                <h1><a href="#">Callout Bubble</a></h1>
                <p>boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto </p>
              </div>
            </div>
            <div class="col-md-6">
              <div class="callout callout-dark">
                <h1><a href="#">Callout Dark</a></h1>
                <p>boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto </p>
              </div>
            </div>
            <div class="col-md-6">
              <div class="callout callout-blue">
                <h1><a href="#">Callout Blue</a></h1>
                <p>boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto </p>
              </div>
            </div>
            <div class="col-md-3">
              <div class="callout callout-light">
                <h1><a href="#">Callout Light</a></h1>
                <p>boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto </p>
              </div>
            </div>
            <div class="col-md-3">
              <div class="callout callout-teal">
                <h1><a href="#">Callout Teal</a></h1>
                <p>boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto boxtesto </p>
              </div>
            </div>
          </div>
          <h1 class="display-1">Display 1</h1>
          <h1 class="display-2">Display 2</h1>
          <h1 class="display-3">Display 3</h1>
          <h1 class="display-4">Display 4</h1>
          <h1 class="display-5">Display 5</h1>
          <h1 class="display-6">Display 6</h1>
          <div class="jumbotron">
            <h1 class="display-4">Jumbotron</h1>
            <p class="lead">Questa è una semplice unità Hero, un elemento tipografico per richiamare l'attenzione su contenuti o informazioni in primo piano</p>
            <hr class="my-4">
            <p>E' possibile includere elementi di tipo diverso, quali titolo, bottoni, separatori etc.</p>
            <a class="btn btn-primary btn-lg" href="#" role="button">Esempio di bottone</a> </div>
        </div>
        <!--//page-cont--> 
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
<!-- InstanceBeginEditable name="scripting" --><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd -->
</html>
<% ConnectionChiudi() %>
