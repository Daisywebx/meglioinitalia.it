<%
Dim SQLpromo, rspromo
Dim arrPromo
Dim totPromo, pskip, poffset, pCount
Dim PromoID, BoxIcoW, PromoNBreve, PromoCat
Dim promocol, pcol

Randomize

promocol = 1
SQLpromo="SELECT Portale.PortaleID, Settore.SettoreNome1, Portale.POIco, Portale.POazienda, Portale.POdescr, Portale.POcitta, Portale.POprov, Portale.POalder"
SQLpromo = SQLpromo & " FROM (Settore RIGHT JOIN Categoria ON Settore.SettoreID = Categoria.SettoreID) RIGHT JOIN (Portale LEFT JOIN PortalexCategoria ON Portale.PortaleID = PortalexCategoria.PortaleID) ON Categoria.CategoriaID = PortalexCategoria.CategoriaID"
SQLpromo = SQLpromo & " WHERE POvisibile=True AND POalder=True"
SQLpromo = SQLpromo &  " ORDER BY POdatamod DESC, Portale.PortaleID DESC"
'Response.Write(SQLpromo)
Set rspromo = Server.CreateObject("ADODB.Recordset")
rspromo.Open SQLpromo, Connection, adOpenKeyset, adLockOptimistic 

IF rspromo.EOF THEN
	rspromo.Close
Else
	If rspromo.recordCount<PromoCol Then
		PromoCol = rspromo.recordCount
	End If
	pcol = 0
	arrPromo = rspromo.GetRows()
	rspromo.Close
	' Display rspromo Products
	totPromo =  UBOUND( arrPromo, 2 ) + 1
	'If totPromo MOD 2 > 0 Then
	'	numPari = False
	'Else
		'numPari = True
	'End If
	pskip =  totPromo  / ePPromoMax
	IF totPromo <= ePPromoMax THEN pskip = 1
 
	FOR pCount = 0 TO totPromo - 1 STEP pskip
		pcol= pcol+1
		poffset = RND * ( pskip - 1 )
		PromoID = arrPromo( 0, pCount + poffset )
		PromoCat = arrPromo( 1, pCount + poffset )
		BoxIcoW = arrPromo( 2, pCount + poffset )
		PromoNBreve = arrPromo( 3, pCount + poffset )
		
%>
<div class="box">
  <% IF len(BoxIcoW) > 5 THEN %>
  <div class="boxico"><a href="/easyPortal/ePCerca.asp?ID=<%= PromoID %>"><img src="/easyUp/Portal/<%= BoxIcoW%>" alt="<%= lvedi %>" class="img-responsive"></a></div>
  <% END IF %>
  <h5><a href="/easyPortal/ePCerca.asp?ID=<%= PromoID %>"><%= PromoNBreve %></a><br />
    <span class="piccolo">[ <%= PromoCat %> ]</span></h5>
  <% If pcol=promocol Then %>
  <div class="clear"> </div>
  <% pcol=0 %>
  <% End If %>
</div>
<!-- class promo -->
<%	NEXT %>
<%
	If pcol>0 AND pcol<promocol Then  
	%>
<div class="clear"> </div>
<%
	End If 
END IF
Set rspromo = Nothing
%>
