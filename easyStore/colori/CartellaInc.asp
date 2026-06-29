<% 
Dim arrcolore
Dim CartellaNome, ColoreNome, ColoreCod
Dim ColoreImg
Dim SQLcolore, rscolore
Dim arrColori, TotColori
Dim color_i, ColoreZoom
Dim ColorLinkStart, ColorLinkStop

If opzColore>=2 AND CartellaID>0 AND CartellaID<>999 Then   
'	ccolumn = 0
'	maxcolumn = 7
	
	SQLcolore = "SELECT ColoriDef.ColNome"& LangArea &", ColoriDef.ColCoord, ColoriDef.ColCodCliente, ColoriDef.ColFile, ColoriCartella.CartellaNome" & LangArea
	If lang<>LangPred Then
		SQLcolore = SQLcolore & ", ColoriDef.ColNome"& LangAreaPred &", ColoriCartella.CartellaNome" & LangAreaPred
	End IF
	SQLcolore = SQLcolore & " FROM ColoriDef LEFT JOIN ColoriCartella ON ColoriDef.ColoriCartellaID = ColoriCartella.ColoriCartellaID"
	If CartellaID<>"" Then
		SQLcolore = SQLcolore & " WHERE ColoriDef.ColoriCartellaID="& CartellaID
	End If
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
	' Response.Write(TotColori & "***")
  '*** Mostra cartella colore
  If TotColori>=0 Then ''' con opzColore=3 si acquistano  i singoli colori (la cartella non serve)
  		Response.Write("<div class=""heading""><h4>"& etiCartellaColori&"</h4></div>")
		Response.Write("<div class=""boxcolori-cont"">")
		ColoreZoom = ""
      	For color_i=0 to TotColori
		  ColoreNome = Trim(arrColori(0,color_i))
		  ColoreCod = Trim(arrColori(2,color_i))
		  ColoreNome = Trim(ColoreCod & " " & ColoreNome)
		  ColoreImg = ""
		  '*** opzColoreTipo
		  If opzColoreTipo>0 AND arrColori(3,color_i)<>"" AND Not IsNull(arrColori(3,color_i)) Then	'NOME FILE
			ColoreImg = Trim(arrColori(3,color_i))
			ColoreZoom = ColoreLargePerc & replace(ColoreImg,".","_z.")
			If bolEsisteImg(ColoreZoom)=False Then ColoreZoom = ""
			'If bolEsisteImg(ColoreZoom)=False Then ColoreZoom = ColoreImgPerc & ColoreImg
			ColoreImg = "<img src=""" & ColoreImgPerc & ColoreImg & " "" class=""img-fluid"" alt="""& ColoreNome &""" title="""& ColoreNome &""">"
		'
		  Else		'COORDINATE
			ColoreImg = Trim(arrColori(1,color_i))
			ColoreImg = "<div style=""margin:0 auto; width:"& ColoreIcoW &"px;height:"&ColoreIcoH&"px; background-color:#"&ColoreImg&";""><img src=""/easyStore/colori/images/"& ColoreIcoImg &""" class=""img-fluid"" alt="""& ColoreNome &""" title="""& ColoreNome &"""></div>"
		  End If		'opzColoreTipo
		 
		  '*** ZOOM
		  If opzColoreTipo = 2 AND ColoreZoom<>"" Then
			ColorLinkStart = "<a data-fancybox-group=""ColorCard"" data-fancybox-type=""image"" title="""& ColoreNome &""" class=""fancybox"" href="""& ColoreZoom &""" target=""_blank"">"
			ColorLinkStop = "</a>"
		  Else
			ColorLinkStart = ""
			ColorLinkStop = ""
		  End If
%>
<div class="boxcolore text-center" title="<%= ColoreNome %>" data-bs-toggle="tooltip"><%= ColorLinkStart %><%= ColoreImg %><%= ColorLinkStop %>
  <p class="piccolo"><%= ColorLinkStart %><%= ColoreNome %><%= ColorLinkStop %></p>
</div>
<% 
	Next 
	Response.Write("</div><!--colori-cont-->")
	End If 'TotColori>0 AND opzColore=2
End If '** opzColore 
%>
