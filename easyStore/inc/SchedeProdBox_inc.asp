<%
Dim SQLprod, rsProd
Set rsProd = Server.CreateObject("ADODB.Recordset")
''***Verifica righe/colonne prodotto da mostrare
SQLprod = "SELECT catprodotti.ProdottoID, catprodotti.FotoExtraID, `Fotom`, `ProdCod`, ProdNome"& LangAreaPred &", ProdPrezzo, ProdSconto FROM `catprodotti` LEFT JOIN FotoExtra ON catprodotti.FotoExtraID=FotoExtra.FotoExtraID  WHERE catprodotti.SchedaID=" & SchedaID
rsProd.Open SQLprod, Connection, adOpenForwardOnly, adLockReadOnly 
If not rsProd.Eof Then
	arrRecord = rsProd.GetRows()
	TotRecord = ubound(arrRecord, 2)
Else
	TotRecord = -1
End If
rsProd.Close

If TotRecord>-1 Then
  Response.Write("<div id=""formati-cont"" class=""flex-container""><div class=""container"">")
  Response.Write("<h5>" & etiFormati & "</h5>")
  Response.Write("<div class=""row"">")
  
  For i=0 To TotRecord
  	Boxico = "/easyUp/store/square/" & arrRecord(2,i)
	boxlink = "/easyStore/SchedeVedi.asp?SchedaID=" & SchedaID & "&ProdottoID=" & arrRecord(0,i)
  %>
<div class="col-sm-4">
  <div class="box boxstore">
    <div class="boxico"><a href="<%= boxlink %>"><img class="img-fluid" src="<%= EsisteImg(Boxico) %>"></a></div>
    <div class="boxcontent">
      <h3 class="boxtitolo"><a href="<%= boxlink %>"><%= arrRecord(4,i) %></a></h3>
    </div>
    <div class="boxlink"><a class="btn btn-pill" href="<%= boxlink %>">Scopri</a></div>
  </div>
</div>
<%
  Next
  Response.Write("</div></div>")
End If



%>
