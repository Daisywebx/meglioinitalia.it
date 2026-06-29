<!--#include virtual="/easyAdmin/ASPheader.asp"--> 
<!--#include virtual="/easyStore/setup/CnfStore.asp"--> 
<!--#include virtual="/easyAdmin/class/aspJSON.asp"-->
<% 
ModuloID = 2
TitoloPagina =  etiCartellaColori

Dim CartellaID, coloreID, ColoriDefID
Dim NomeFile, ColAttach
Dim ColoreNome, ColoreCod, ColoreImg, ColoreZoom, ColorLinkStart,ColorLinkStop
Dim arrColori, totColori
Dim SQL, rs
Dim oJSON, jsonstring
Dim campostart
Dim i

campostart = 7		'numero di campi che precedono ColNome

jsonstring = request.querystring
If Instr(jsonstring,"json")>0 Then 
  Set oJSON = New aspJSON
  oJSON.loadJSON(jsonstring)
  CartellaID = FixNumInt(oJSON.data("CartellaID"),0)		
  Set oJSON = Nothing
Else
	CartellaID = FixNumInt(Request("CartellaID"),0)
End If

ConnectionApri() 
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT ColoriDefID,ColFile, ColAttach, ColList, ColCoordRGB, ColCoord, ColCodCliente, ColVisibile"
For i = 1 to LangMax
  If eval("lang"& i)= True Then
  	SQL = SQL & ", ColNome" &suffix(i)
  End If
Next
SQL = SQL & " FROM ColoriDef WHERE ColoriCartellaID=" & cartellaID & " ORDER BY ColList, ColNome" & LangAreaPred
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
'Response.Write(SQL)
If not rs.Eof Then
	arrColori = rs.GetRows()
	totColori = ubound(arrColori, 2)
Else
	totColori = -1
End If
rs.Close
Set rs = Nothing 
ConnectionChiudi()

%>
<div id="boxcolori-cont" class="row">
<% 
For i=0 To totColori 
	ColoreNome = Trim(arrColori(8,i))
	ColoreCod = Trim(arrColori(6,i))
	If opzColoreTipo=1 AND arrColori(1,i)<>"" Then	'*** NOME FILE
	  ColoreImg = ColoreImgPerc & Trim(arrColori(1,i))
	  ColoreImg = "<img src=""" & ColoreImg & """ class=""img-fluid"" alt="""& ColoreNome &""" title="""& ColoreNome &""">"
	Else 	'COORDINATE HEX
	  ColoreImg = Trim(arrColori(5,i))
	  ColoreImg = "<div class=""border shadow"" style=""margin:0 auto; width:"& ColoreIcoW &"px;height:"&ColoreIcoH&"px; background-color:#"&ColoreImg&";""><img src=""/easyStore/colori/images/"& ColoreIcoImg &""" class=""img-fluid"" alt="""& ColoreNome &""" title="""& ColoreNome &"""></div>"
	End If		'opzColoreTipo=0
	If opzColoreTipo = 2 AND arrColori(5,i)<>"" Then		' zoom
	  ColoreZoom = ColoreLargePerc & ColoreImg
	  If bolEsisteImg(ColoreZoom)=False Then ColoreZoom = ColoreImgPerc & ColoreImg
	  ColorLinkStart = "<a data-fancybox-group=""ColorCard"" data-fancybox-type=""image"" title="""& ColoreNome &""" class=""fancybox"" href="""& ColoreZoom &""" target=""_blank"">"
	  ColorLinkStop = "</a>"
	Else
	  ColorLinkStart = ""
	  ColorLinkStop = ""
	End If
%>
<div class="col-lg-2 col-sm-3">
<div class="boxcolore text-center"><%= ColorLinkStart %><%= ColoreImg %><%= ColorLinkStop %>
  <div class="piccolo mb-3"><%= ColorLinkStart %>
	<% If ColoreCod<>"" Then %>
	<%= ColoreCod %><br>
	<% End If %>
	<%= ColoreNome %><%= ColorLinkStop %></div>
</div>
</div>
<% Next %>
</div>
<!--row-->