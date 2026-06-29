<%
Dim fotoTipo, VideoUrl
Dim arrRecord, TotRecord

If PageID>0 Then GalleryCreaSQL "PageID=" & PageID, "RAND()", PageID
%>
<div id="gallery" class="final-tiles-gallery effect-dezoom effect-fade-out caption-bottom caption-bg">
  <% If TipoUtente=999 Then %>
  <div class="ftg-filters">
    <form  class="form-inline" id="FrmCerca" name="FrmCerca" action="<%= ThisPage %>" >
      <div class="panel panel-default">
        <div class="panel-body">
          <% strSelect_onChange = " onChange=""document.FrmCerca.submit()""" %>
          <% SelectCategoria "CategoriaCOD", ModuloID, False, ""  %>
          
          <% If opzEgVarianti=True AND totFiltri>=0 Then %>
          &nbsp;&nbsp;&nbsp; <a href="#ftg-set-ftgall">All</a>
          <% For i=0 to TotFiltri %>
          &nbsp;<a href="#ftg-set-filter-<%= arrFiltri(0,i) %>"><%= arrFiltri(1,i) %></a>&nbsp;
          <% Next %>
          <% End If %>
        </div>
      </div>
      <!--panel-->
    </form>
  </div>
  <%  
		 
		 SET rs = Nothing
		  %>
  <% End If %>
  <div class="ftg-items" >
    <%
	  For i=0 To TotFoto 
		  GalleryLeggiDati(i)
		  FotoTipo = 0

		  If fotoTipo=1 Then	'VIDEO
		   %>
<div class="tile" data-ftg-keep-aspect-ratio="true">
<iframe width="560" height="315" src="<%= VideoUrl %>" frameborder="0" allowfullscreen="" class="item"></iframe>
</div>
<% 
		  Else
			 If i=0 AND FotoW>400 Then foto="/easyAdmin/upload/ViewImage.asp?crop=1&amp;f=" & foto & "&amp;w="& Round(FotoW*0.5) &"&amp;h=" & Round(FotoH*0.5)
			  If i>0 AND i MOD 5=0 AND FotoW>500 Then foto="/easyAdmin/upload/ViewImage.asp?crop=1&amp;f=" & foto & "&amp;w="& Round(FotoW*0.75) &"&amp;h=" & Round(FotoH*0.75)
			  '*** ritaglio quadrato
			  If i MOD 7=0 AND i MOD 5>0 AND FotoW>500 Then foto="/easyAdmin/upload/ViewImage.asp?crop=1&amp;f=" & foto & "&amp;w="& Round(FotoW*0.4) &"&amp;h=" & Round(Fotow*0.4)
			  If i MOD 9=0 AND i MOD 7>0 AND i MOD 5>0 AND FotoW>300 Then foto="/easyAdmin/upload/ViewImage.asp?crop=1&f=" & foto & "&amp;w="& Round(FotoW*0.65) &"&amp;h=" & Round(FotoH*0.65)

				%>
    <div class="tile"><a class="tile-inner" data-title="<%= FotoTitolo %>&nbsp;<%= FotoDidascalia %>" data-lightbox="gallery" href="<%= fotoZoomSrc %>"> <img class="item" src="data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7" alt="<%= FotoSEO %>" data-src="<%= foto %>" />
      <% If FotoTitolo<>"" Then %>
      <span class="title"><%=FotoTitolo %></span>
      <% End If %>
      <% If FotoDidascalia<>"" AND TipoUtente=999 Then %>
      <span class="subtitle"><%= FotoDidascalia %></span>
      <% End If %>
      </a></div>
    <!--tile-->
    <% End If %>
    <% Next %>
  </div>
  <!--ftg-items--> 
</div><!--gallery-->
