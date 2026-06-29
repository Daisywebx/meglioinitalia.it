<!--#include virtual="/easyAdmin/ASPheader.asp"--> 
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"--> 
<!--#include virtual="/easyPortal/setUp/cnfPortale.asp"-->
<% 
ModuloID = 3

Dim rsPO, SqlPO
Dim arrPortale, PortaleTot
Dim PO_i
Dim PortaleID, POIco, PoIcoMap
Dim POTitolo, POTesto, POurl, POMapCoord
Dim NomeCampo
Dim StileCont
Dim strLink

''** preparo DoubleView Portale
'If RilevaMobile=True OR lCase(Request.ServerVariables ("SERVER_NAME"))="mobile.aldersoft.com" Then
'	StileCont = "boxfull"
'	BoxColStile = "col-sm-12"
'Else
'	StileCont = Request("Stile")
'	If StileCont="" Then StileCont= "boxlarge"
'	If StileCont = "boxfull" Then
'		StileCont = " boxlarge"
'		StileRiga = "on"
'		StileGriglia = "off"
'		BoxColStile = "col-sm-12"
'	End If
'	If StileCont = "box" Then
'		StileCont = ""
'		StileRiga = "off"
'		StileGriglia = "on"
'		BoxColStile = "col-sm-4"
'	End If
'	If StileCont = "boxlarge" Then
'		BoxColStile = "col-sm-6"
'		StileRiga = "off"
'		StileGriglia = "on"
'	End If
'End If
BoxColStile = "col-md-4 col-sm-6"


'If PageID="" Then PageID = Request.queryString("ID")

SELECT CASE PageID
	Case "616"
	NomeCampo = "POeCommerce"
	
	Case "617"
	NomeCampo = "POMobile"
	
	Case "618"
	NomeCampo = "POCompatMobile"
	
	Case "619"
	NomeCampo = "POevid1"
	
	Case "676"
	NomeCampo = "POLastProd"
End Select

ConnectionApri()

Set rsPO = Server.CreateObject("ADODB.Recordset")
SQLPo = "SELECT Portale.PortaleID, Portale.POazienda, Portale.POdescr, Portale.POurl, Portale.PoFoto1, MappaCoord.MappaCoordID, MappaCoord.CoordImg, PoMobile" 
SQLPo = SQLPo & " FROM (Portale LEFT JOIN TblRelazioni ON Portale.PortaleID = TblRelazioni.PortaleID) LEFT JOIN MappaCoord ON TblRelazioni.MappaCoordID = MappaCoord.MappaCoordID" 
SQLPo = SQLPo & " LEFT JOIN PortaleXTipoSito ON Portale.PortaleID = PortaleXTipoSito.PortaleID " 
SQLPo = SQLPo & " WHERE Portale.PortaleID<>2 AND POvisibile='1'" 
If PageID="676" Then 
	SQLPo = SQLPo & " AND "& NomeCampo &"='1'" 
	'SQLPo = SQLPo & " OR DATE_SUB(curdate(),INTERVAL 60 Day)<=PoDataIns  AND PoDataIns<>'0000-00-00 00:00:00'" 'verificare!!!!
	'SQLPo = SQLPo & " OR DATE_SUB(curdate(),INTERVAL 90 Day)<=PoDataMod)"
	SQLPo = SQLPo & " ORDER BY PoDataPub Desc"
Else
	SQLPo = SQLPo & " AND "& NomeCampo &"='1'" 
	SQLPo = SQLPo & " ORDER BY POazienda Asc"
End If
SQLPo = SQLPo & " LIMIT 18"
'If TipoUtente=100 Then Response.Write(SQLPo)
'If TipoUtente=100 Then Response.End
rsPO.Open SQLPo, connection
If not rsPO.EOF Then
	arrPortale = rsPO.GetRows()
	PortaleTot = UBOUND(arrPortale,2)
Else
	PortaleTot = -1
End If 
rsPO.Close
Set rsPO = Nothing

TotBox = PortaleTot
CreaLayoutBox ()		'imposta stile box e larghezza colonne in base alla 
If PortaleTot >= 0 Then
'	If ePDoubleView=True Then  
		'If ModURLRewrite = True Then
'			Dim arrTmp
'			LinkDoubleView = Request.ServerVariables("HTTP_X_REWRITE_URL")
'			'***********
'			If Instr(LinkDoubleView,"?")>0 Then
'				arrTmp = split(LinkDoubleView,"?")
'				LinkDoubleView = arrTmp(0)
'			End If
'		Else
'			LinkDoubleView = ThisPage
'		End If
	'MostraDoubleView()

	Response.write "<div id=""anteprima-cont"" class=""flex-container""><div class=""row"">" 
	'	<div class="""& BoxColStile &"""></div>
	FOR PO_i = 0 TO PortaleTot
		PortaleID = arrPortale(0, PO_i)
		POTitolo = arrPortale(1, PO_i)
		POTitolo = FncDescrBreve(POTitolo,4)
		POTesto = arrPortale(2, PO_i)
		POTesto = FncDescrBreve(POTesto,8)
		POurl = arrPortale(3, PO_i)
		If PageID ="617" AND POurl<>"" Then POurl = Replace(POurl,"www.", "mobile.")
		POMapCoord = arrPortale(5, PO_i)
		POIco =  Trim(arrPortale(4, PO_i))
		IF POIco<>"" AND IsNull(POIco)=False THEN 
			POIco =  "/easyUp/portal/rect/" & POIco			'ePIcoPerc & POIco
		End If
		'If PageID="617" Then POIco = POIco & "_mobi"
		
		PoIcoMap = arrPortale(6, PO_i)
		IF PoIcoMap<>"" OR IsNull(PoIcoMap)=False THEN 
			PoIcoMap =  "/easyUp/maps/min/" & PoIcoMap			'ePIcoPerc & POIco
		Else
			PoIcoMap = Nofoto
		End If
		IF POIco="" OR IsNull(POIco) THEN POIco = PoIcoMap
		'POIco = "/easyAdmin/upload/ViewImage.asp?crop=1&amp;f=" & POIco & "&amp;w="& BoxIcoRectW &"&amp;h=" & BoxIcoRectH
		If PageID="617" AND arrPortale(7, PO_i)="1" Then
			Boxlink = POUrl 
		Else
			Boxlink = "http://" & POUrl 
		End If
		StileCont = "boxevid1"
%>
<div class="<%= BoxColStile %>">
  <div class="box <%= StileCont %>"><a href="<%= Boxlink %>" title="<%= Lvedi %>" target="_blank">
    <div class="boxico thumbnail-kenburn"><img class="img-responsive" src="<%= EsisteImg(POIco) %>" alt="<%= POTitolo %>" title="<%= POTitolo %>" /></div>
    <div class="boxcontent">
      <div class="boxtitolo"><%= POTitolo %></div>
      <div class="boxtesto"><%= POTesto %> </div>
      <div class="boxlink link-altcolor"><%= BtnLeggiTutto %>&nbsp;<span class="glyphicon glyphicon-share-alt"></span></div>
    </div>
    <!--boxcontent--> 
    </a></div>
</div>
<!--box+col-->
<%
	NEXT 
	Response.Write("</div></div>")
End If ' Controllo EOF
%>

<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"--> 
