<% 
Dim arrcolore
Dim CartellaNome, ColoreNome, ColoreCod
Dim ColoreImg, ColoreStr
Dim SQLcolore, rscolore
Dim arrColori, TotColori
Dim color_i, ColoreZoom
Dim ColorLinkStart, ColorLinkStop

TotColori = -1

If opzColore=3 AND CartellaID>0 Then   
'	ccolumn = 0
'	maxcolumn = 7
	
	SQLcolore = "SELECT ColoriDef.ColNome"& LangArea &", ColoriDef.ColCoord, ColoriDef.ColCodCliente, ColoriDef.ColFile, ColoriCartella.CartellaNome" & LangArea
	If lang<>LangPred Then
		SQLcolore = SQLcolore & ", ColoriDef.ColNome"& LangAreaPred &", ColoriCartella.CartellaNome" & LangAreaPred
	End IF
	SQLcolore = SQLcolore & " FROM ColoriDef LEFT JOIN ColoriCartella ON ColoriDef.ColoriCartellaID = ColoriCartella.ColoriCartellaID"
	SQLcolore = SQLcolore & " WHERE ColoriDef.ColoriCartellaID="& CartellaID
	SQLcolore = SQLcolore & " ORDER BY ColoriDef.ColList"
	'Response.Write(SQLcolore)
	Set rscolore = Server.CreateObject("ADODB.Recordset")
	rscolore.Open SQLcolore, Connection, adOpenStatic, adLockReadOnly 
	If not rscolore.EOF Then
		arrColori = rscolore.GetRows()
		TotColori = ubound(arrColori, 2)
		
		CartellaNome = arrColori(4,0)
		If lang<>LangPred AND(ColoreNome="" OR IsNull(ColoreNome)) Then ColoreNome = arrColori(6,0)
	Else
		TotColori = -1
	End If 
	rscolore.close
	SET rsColore = Nothing

  '*** Mostra cartella colore
  If TotColori>=0 Then ''' con opzColore=3 si acquistano  i singoli colori (la cartella non serve)
  		Response.Write("<div class=""boxcolori-cont clearfix"">")
		'Response.Write("<h4>"&EtiCartellaColori&"</h4><div class=""row"">")
      	For color_i=0 to TotColori
		  ColoreNome = Trim(arrColori(0,color_i))
		  ColoreCod = Trim(arrColori(2,color_i))
		  ColoreStr = Trim(ColoreCod & " " & ColoreNome)
		  CreaIcoColore()
		  'ColoreImg = ""
'		  '*** opzColoreTipo
'		  If opzColoreTipo>0 AND arrColori(3,color_i)<>"" Then	'NOME FILE
'			ColoreImg = Trim(arrColori(3,color_i))
'			If ColoreImg="" OR IsNull(ColoreImg) Then
'				ColoreImg = "/easyAdmin/common/images/spacer.gif"
'			Else
'				ColoreImg = "<img src=""" & ColoreImgPerc & ColoreImg & " "" class=""img-fluid"" alt="""& ColoreStr &""">"
'			End If		'
'		  Else		'COORDINATE
'			ColoreImg = Trim(arrColori(1,color_i))
'			ColoreImg = "<div style=""margin:0 auto; width:"& ColoreIcoW &"px;height:"&ColoreIcoH&"px; background-color:#"&ColoreImg&";""><img src=""/easyStore/colori/images/"& ColoreIcoImg &""" class=""img-fluid"" alt="""& ColoreStr &"""></div>"
'		  End If		'opzColoreTipo
'		 
'		  '*** ZOOM
'		  If opzColoreTipo = 2 Then
'			ColoreZoom = ColoreLargePerc & ColoreImg
'			If bolEsisteImg(ColoreZoom)=False Then ColoreZoom = ColoreImgPerc & ColoreImg
'			ColorLinkStart = "<a data-fancybox-group=""ColorCard"" data-fancybox-type=""image"" title="""& ColoreNome &""" class=""fancybox"" href="""& ColoreZoom &""" target=""_blank"">"
''	LinkStart = "<a rel=""shadowbox[SchedaZoom];width="& FotoZoomW &";height="& (FotoZoomH +2) &""" title="""& FotoZoomTitolo &""" class=""option""  href="""& fotoZoomSrc &""" 
'			ColorLinkStop = "</a>"
'		  Else
'			ColorLinkStart = ""
'			ColorLinkStop = ""
'		  End If
%>

<div class="col-xl-1 col-lg-1 col-xs-3">
  <div class="boxcolore text-center" title="<%= ColoreStr %>"><label for="<%= ColoreStr %>" class="piccolo"><%= ColoreImg %><%= ColoreStr %></label><br>
    <input title="<%= ColoreStr %>" data-bs-toggle="tooltip" name="RigaNote" id="<%= ColoreStr %>" type="radio" value="<%= ColoreStr %>">
  </div>

  <!--colore--></div>
<!--col-->
<% Next %>
</div>
<!--row-->
</div>
<!--colori-cont-->
<% End If 'TotColori>0 AND opzColore=2
End If '** opzColore 
%>
