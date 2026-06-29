<!--#include virtual="/easyAdmin/ASPheader.asp"-->

<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<% 
ModuloID = 1

Dim arrNewsID
Dim bolMostraGallery
Dim SQL, rs
Dim selectSQL, cong
Dim strLink
Dim i	

PageID = FixNumInt(Request.QueryString("PageID"),0)
If PageID=0 Then PageID = FixNumInt(Request("ID"),0)
If PageID=0 Then PageID = FixNumInt(Request("IDNews"),0)
SezioneAttiva = FixNumInt(request("pos"),0)			'selezione del menu
If SezioneAttiva=0 Then SezioneAttiva = FixNumInt(Request("menu"),0)
If PageID = pagNewsHome Then Response.Redirect(CreaLinkHome(Lang))

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
%>
<!--#include virtual="/easyPages/inc/PageDati_inc.asp"-->
<%
'''*** Photo Gallery
If PageFotoTot=-1 Then
	bolMostraGallery = False
	TotFoto=-1
Else
	bolMostraGallery = True
	GalleryCreaSQL "PageID=" & PageID, "", PageID 'RAND()
	If NewsSliderGruppiMax>0 Then ShadowBoxAttivo = True
End If

'''*** Layout	
PageFrame=1
NascondiMenuSx = True
NascondiMenuDx = True
MostraTopSlider = False
MostraFooter = False

ContSize = ContSize + MenuSxSize + MenuDxSize
MenuSxSize = 0
MenuDxSize = 0
%>
<!doctype html>
<html lang="<%= strLang %>">
<head>
<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1">
<% If cnfAttivaResponsive=1 Then %>
<meta name="viewport" content="width=device-width, initial-scale=1">
<% End If %>
<title><%= SnippetTitolo %></title>
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<meta name="author" content="Aldersoft / www.aldersoft.com">
<link rel="icon" href="http://<%= CDSN %>/favicon.ico">
<!--#include virtual="/pagine/stile_inc.asp"-->
</head>
<!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="no-js">
<div id="contenuto" class="<%= ContColumns %>">
  <%
If PageExist = False Then ' verifica se la pagina esiste
	Response.Write "<div class=""page-cont""> <div class=""alert alert-danger""><p>Non è stata trovata la pagina richiesta.</p></div></div>"
Else
	If riservato = True AND TipoUtente < eNUtenteRis Then
		Server.Execute "/easyPages/PaginaRiservata.asp"
	Else
		'*** INCLUSIONI TOP
		If FileNome<>"" AND FilePos=1 Then
			Server.Execute FileNome
		End If
		Response.Write("<div class=""page-cont"">")
		Response.Write("<h1>"& TitoloPagina &"</h1>")
		If bolMostraGallery=True Then
          Response.Write("<div id=""pages-slidecont"" class="""& StileColSidebox &" clearfix"">")
          MostraGallery PageGalleryPosiz,1,PageModel
          Response.Write("</div> <!-- Pages-slidecont -->")
        End if
		Response.Write(PageText)
	  	Response.Write("</div>")		'''page-cont	
	  
	   For i=1 to 3
		  	If NewsTxt(i)<>"" AND CampoTesto(i)<>""  Then %>
  <div class="row fullrow"><%= FncLabelMostra(NewsTxt(i),"CampoTesto"&i) %>
    <div id="CampoTesto<%= i %>" class="campo <%= FrmColCampo %>"><%= CampoTesto(i) %></div>
  </div>
  <!--fullrow-->
  <% End If 'CampoTesto(i)<>""
		Next

		   For i=1 to 3
			  If NewsNum(i)<>"" AND CampoNum(i)<>""  Then %>
  <div class="row fullrow"><%= FncLabelMostra(NewsNum(i),"CampoNum"&i) %>
    <div id="CampoNum<%= i %>" class="campo <%= FrmColCampo %>"><%= CampoNum(i) %></div>
  </div>
  <!--fullrow-->
  <% End If 'CampoNum(i)<>""
		   Next
		   For i=1 to 3
			  If NewsBool(i)<>"" AND CampoBool(i)="1" Then 
			  %>
  <div class="row fullrow"><%= FncLabelMostra(NewsBool(i),"CampoBool"&i) %>
    <div id="CampoBool<%= i %>" class="campo <%= FrmColCampo %>"><%= NewsBool(i) %></div>
  </div>
  <!--fullrow-->
  <%
			  End If	'CampoBool(i) 	   
		  Next
		  '**** CAMPI OPZIONALI - Fine
		  
		  '*** Video - Inizio
		  For i=1 to 3
		  	If CampoUrl(i)<>"" AND NewsUrl(i)<>"" Then 
			  %>
  <!-- <div class="btn btn-danger"><a class="fancybox-media" rel="media-gallery" title="<%= NewsUrl(i) %>" target="_blank" href="/easyAdmin/media/VideoPop.asp?pageid=<%= PageID %>&Url=<%= i %>"><i class="bi bi-camera-reels"></i> <%= NewsUrl(i) %></a> </div>-->
  <div class="embed-responsive embed-responsive-16by9 mb-3">
    <iframe class="embed-responsive-item" src="<%= PageVideo(i) %>" frameborder="0" allowfullscreen></iframe>
  </div>
  <%
			  End If		'CampoUrl(i)
		  Next 
		  '// Video - Fine
	  
	   
	  '''**** INCLUSIONI BOTTOM
	  If FileNome<>"" AND FilePos=2 Then 
		  Server.Execute FileNome
	  End If
	End If 		'''pagina riservata	
End If 		''' fine verifica se la pagina esiste
Set rs = Nothing	
%>
</div>
<!--/ contenuto -->

</body>
</html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->