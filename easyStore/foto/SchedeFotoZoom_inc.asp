<div id="storearea">
<%
Response.Write("<div id=""boxstatus"">")
If evid1=1 Then Response.Write("<div class=""icoevid1""></div>")
If evid2=1 Then Response.Write("<div class=""icoevid2""></div>")
If evid3=1 Then Response.Write("<div class=""icoevid3""></div>")
Response.Write("</div><!-- boxstatus -->")

Dim fotoSrc, fotoIcoSrc
Dim fotoZoom, fotoZoomSrc, fotoZoomBtn
Dim titolo, descrizione
Dim FotoZoomW, FotoZoomH
'Dim LinkStart, LinkStop
Dim arrFoto, totFoto
Dim TitoloShadowBox
Dim SQLEx, rsEx
Dim i_foto

'*** Elenco foto
SQLex = "SELECT fotom, foto, fotoZoom"	'', FotoGruppo
SQLex = SQLex & ", fotoT"& LangArea &", fotoD" & LangArea
SQLex = SQLex & ", FotoW, FotoH, FotoZoomW, FotoZoomH"
SQLex = SQLex & " FROM FotoExtra"
SQLex = SQLex & " WHERE FotoVisibile="& strTrue&" AND SchedaID=" & SchedaID
SQLex = SQLex & " ORDER BY FotoGruppo, FotoList"
'
'Response.Write(SQLex)
'Response.End
Set rsEx = Server.CreateObject("ADODB.Recordset")
rsEx.Open SQLex, Connection, adOpenStatic, adLockReadOnly 
If rsEx.EOF Then
	totFoto = -1
Else
	arrFoto = rsEx.GetRows()
	totFoto = cdbl(UBOUND(arrFoto,2))	
End If
rsEx.close
Set rsEx = Nothing

'****Immagine media
'Immagine cover diversa dalla prima in FotoExtra (oppure importazione da vecchio sistema)
If TotFoto=-1 OR FotoExtraIcoAuto=False Then 
	If SchFoto<>"" Then 
	  fotoSrc = SchFoto
	  titolo = SchNome 
	  descrizione = ""
	End If
Else	
	fotoSrc = arrFoto(1,0)
	titolo = arrFoto(3,0) 			'txt50
	descrizione = arrFoto(4,0) 		'txt250
	If (titolo="" OR IsNull(titolo)) Then titolo = SchNome
End If	

If fotoSrc="" OR bolEsisteImg(fotoSrc)=False Then
	Response.Write("<img src="""& nofoto &""">")
Else
'	If cnfStoreAttivaWatermark = True Then
'		fotosrc = "/easyStore/foto/ViewImageWtm.asp?f=" & fotoSrc
'	End If
	If arrFoto(2,0)="1" Then
		fotoZoomSrc = eSImgPerc & "zoom/"& replace( fotoSrc,".","_z.")
	Else
		fotoZoomSrc = eSImgPerc & fotoSrc
	End If
	'*** verifico se l'immagine è disponibile altrimenti uso img "media" (per slide)
	
	If bolEsisteImg(fotoZoomSrc)=False Then 
		fotoZoomSrc = eSImgPerc & fotoSrc
	End If
'	'*** attiva il watermark quando richiesto
'	If cnfStoreAttivaWatermark = True Then
'		fotoZoomSrc = "/easyStore/foto/ViewImageWtm.asp?f=" & fotoZoomSrc & "&amp;w="& FotoZoomW &"&amp;h=" & FotoZoomH
'	End If
%>
  <!-- foto media -->
  <div class="zoom-container">
    <div class="slidestage"><a id="zoom-target" href="<%= fotoZoomSrc %>"><img class="zoom-image" src="<%= eSImgPerc %><%= fotosrc %>" alt="<%= titolo %>" title="<%= titolo %>"  /> </a></div>
    <!-- slidestage -->
    <% If TotFoto>0 Then %>
    <div class="jcarousel-wrapper">
      <div class="jcarousel">
        <ul class="zoom-gallery">
          <% 
		  For i_foto=0 to TotFoto 
		  	fotoIcoSrc = eSIcoPerc & arrFoto(0, i_foto)
		  	titolo = arrFoto(3, i_foto)
			'*** verifica se l'immagine è disponibile
			If bolEsisteImg(eSImgPerc & arrFoto(1, i_foto))=False Then
			  fotosrc = NoFotoStore
			Else
			  '*** attiva il watermark quando richiesto - ATTENZIONE: QUI NON LO ACCETTA!!!
'			  If cnfStoreAttivaWatermark = True Then
'				  fotosrc = "/easyStore/foto/ViewImageWtm.asp?f=" & arrFoto(1, i_foto)
'			  Else
				  fotosrc = eSImgPerc & arrFoto(1, i_foto) 
'			  End If
			End If
			'*** info foto zoom
			fotoZoom = arrFoto(2, i_foto)
			If fotoZoom=0 Then
				fotoZoomSrc = ""
				LinkStart = "<a class=""zoom-thumbnail"" href=""" & fotosrc &""" data-easyzoom-source="""& fotosrc &""">"
			  	LinkStop = "</a>"
			Else	
			  fotoZoomSrc	= "zoom/"& replace( arrFoto(1, i_foto),".","_z.")
			  '*** verifico se l'immagine è disponibile altrimenti uso img "media" (per slide)
			  If bolEsisteImg(eSImgPerc & fotoZoomSrc)=False Then 
				fotoZoomSrc = arrFoto(1, i_foto)
			  End If
			  '*** attiva il watermark quando richiesto
			  If cnfStoreAttivaWatermark = True Then
				  fotoZoomSrc = "/easyStore/foto/ViewImageWtm.asp?f=" & fotoZoomSrc & "&amp;w="& FotoZoomW &"&amp;h=" & FotoZoomH
			  Else
				  fotoZoomSrc = eSImgPerc & fotoZoomSrc
			  End If
			  LinkStart = "<a class=""zoom-thumbnail"" href=""" & fotoZoomSrc &""" data-easyzoom-source="""& fotosrc &""">"
			  LinkStop = "</a>"
			End If
		  %>
          <li><a class="zoom-thumbnail" href="<%= fotoZoomSrc %>" data-easyzoom-source="<%= fotosrc %>"><img src="<%= fotoIcoSrc %>" alt="<%= titolo %>" title="<%= titolo %>" /> </a></li>
          <% Next %>
        </ul>
      </div>
      <% If TotFoto>3 Then %>
      <a href="#" class="jcarousel-control-prev">&lsaquo;</a> <a href="#" class="jcarousel-control-next">&rsaquo;</a> <% End If %>
      <!--<p class="jcarousel-pagination"> </p>--> 
    </div>
    <!-- jcarousel-wrapper -->
    <% End If 	'TotFoto>0 Then %>
  </div>
  <!-- zoom-container -->
<% End If	'fotoSrc %>
   <div class="clear"></div>
</div>
<!--storearea-->