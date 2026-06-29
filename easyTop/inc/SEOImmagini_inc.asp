<%
Dim percfoto
Dim IDcollegato, IDcollegatoVal, LinkModificaFull

strTitolo = "Titolo immagine"
'***FILTRI
SelectSQL = " WHERE Foto<>''"
cong = " AND "
If visibilita="1" Then
	SelectSQL = SelectSQL & cong & " FotoVisibile='1'"
	If ModuloFoto=1 Then SelectSQL = SelectSQL & " AND Pages.Visibile='1'"
	If ModuloFoto=2 Then SelectSQL = SelectSQL & " AND SchVisibile='1'"
	If ModuloFoto=3 Then SelectSQL = SelectSQL & " AND POVisibile='1'"
	If ModuloFoto=6 Then SelectSQL = SelectSQL & " AND EventiVisibile='1'"
ElseIf visibilita="0" Then
	SelectSQL = SelectSQL & cong & " FotoVisibile='0'"
End If

SELECT CASE ModuloFoto
	CASE 1
	SelectSQL = SelectSQL & cong & " FotoExtra.PageID>0 AND FotoExtra.PageID<>"& pagNewsHome
	IDcollegato = "PageID"
	percfoto = "/easyUp/image/"
	LinkModifica = "/easyPages/Foto/FotoMod.asp?back=key&pg="&pg &strLink&"&PageID="
	MostraModuloEti = arrModuloNome(1)
	joinSQL = " FROM FotoExtra LEFT JOIN Pages ON FotoExtra.PageID=Pages.PageID"

	CASE 2
	SelectSQL = SelectSQL & cong & " FotoExtra.SchedaID>0"
	IDcollegato = "SchedaID"
	percfoto = "/easyUp/store/"
	LinkModifica = "/easyStore/Foto/FotoMod.asp?back=key&pg="&pg &strLink&"&SchedaID="
	MostraModuloEti = arrModuloNome(2)
	joinSQL = " FROM FotoExtra LEFT JOIN CatSchede ON FotoExtra.SchedaID=CatSchede.SchedaID"

	CASE 3
	SelectSQL = SelectSQL & cong & " FotoExtra.PortaleID>0"
	IDcollegato = "PortaleID"
	percfoto = "/easyUp/portal/"
	LinkModifica = "/easyPortal/ePImmaginiMod.asp?back=key&pg="&pg &strLink&"&PortaleID="
	MostraModuloEti = arrModuloNome(2)
	joinSQL = " FROM FotoExtra LEFT JOIN Portale ON FotoExtra.PortaleID=Portale.PortaleID"

	CASE 6
	SelectSQL = SelectSQL & cong & " FotoExtra.EventiID>0"
	IDcollegato = "EventiID"
	percfoto = "/easyUp/events/"
	LinkModifica = "/easyEvents/Foto/EventiFotoInvia.asp?back=key&pg="&pg &strLink&"&EventiID="
	MostraModuloEti = arrModuloNome(6)
	joinSQL = " FROM FotoExtra LEFT JOIN Eventi ON FotoExtra.EventiID=Eventi.EventiID"
END SELECT
cong = " AND "

If statusKeywords="1" Then
	SelectSQL = SelectSQL & cong & " (FotoSEO"& LangArea &"='' OR IsNull(FotoSEO"& LangArea & "))"
	cong = " AND "
End If
If statusKeywords="2" Then
	SelectSQL = SelectSQL & cong & " FotoSEO"& LangArea &"<>''"
	cong = " AND "
End If
If len(strCerca)>1 Then
	SelectSQL = SelectSQL & cong & " ("
	cong = " AND "
	concat = ""
	For i=0 To MaxCerca
		SelectSQL = SelectSQL & concat & " ( (FotoT" & LangArea & " LIKE '%"& arrCerca(i) &"%')  OR (FotoSubT"&LangArea&" LIKE '%"& arrCerca(i) &"%') OR (FotoD"&LangArea&" LIKE '%"& arrCerca(i) &"%' ) OR (FotoSEO"&LangArea&" LIKE '%"& arrCerca(i) &"%' ))"
		concat = " AND "
	Next
	SelectSQL = SelectSQL & ")"
	strLink = strLink & "&strCerca=" & strCerca
End If

SQL = "SELECT COUNT(FotoextraID) as conta " & joinSQL
SQL = SQL & SelectSQL
'Response.Write(SQL & "<br /><br />")
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
conta = cint(rs("conta"))
rs.close

SQL = "SELECT FotoExtraID, Foto, FotoT"& LangArea &", FotoSEO"& LangArea &", FotoD"& LangArea &", FotoSEO" & LangArea & ", FotoExtra.SchedaID, FotoExtra.PageID, FotoExtra.EventiID,  FotoExtra.PortaleID"
SQL = SQL & joinSQL
SQL = SQL & SelectSQL

If ordina="Titolo" Then
	SQL = SQL & " ORDER BY  FotoExtra."& IDcollegato &", FotoT" & LangArea 
ElseIf ordina="Titolo DESC" Then
	SQL = SQL & " ORDER BY  FotoExtra."& IDcollegato &", FotoT" & LangArea & " DESC"
ElseIf ordina="ID" Then
	SQL = SQL & " ORDER BY FotoExtra."& IDcollegato &", FotoExtraID"
ElseIf ordina="ID DESC" Then
	SQL = SQL & " ORDER BY FotoExtra."& IDcollegato &", FotoExtraID DESC"
Else
	SQL = SQL & " ORDER BY FotoExtra."& IDcollegato &", FotoList"
End If

SQL = SQL & " LIMIT " & (Paging*(pg-1))& ", " & Paging

'Response.Write(SQL & " - 100<br /><br />")
'Response.End

rs.Open SQL, Connection, adOpenStatic, adLockReadOnly

If Not rs.EOF Then
	If BaseDatiSito = "MSAccess" Then 
		rs.PageSize = Paging    ' n&deg; items per ogni pagina
		rs.AbsolutePage = pg    	' definisce la pagina corrente di visualizzazione dei record
	End If
	CategoriaBmk = ""
%>
<div class="row mb-3">
  <div class="col-md-2">
    <p>
      <%
		  If conta=0 Then
	Response.Write(MsgNRecords)
Else
	Response.Write(MsgNRecords & conta) 
End If
%>
    </p>
  </div>
  <div class="col-md-4">
    <% CreaPaginazione pg, conta, Paging, 10, strLink  %>
  </div>
</div>
<div class="table-responsive">
<table class="table table-striped" >
<thead>
  <tr>
    <th><%= IDCollegato %></th>
    <th width="60"><%= etiModifica %></th>
    <th width="100"><%= etiPreview %></th>
    <th>File</th>
    <th><%= etiTitolo %></th>
    <th><%= etiSEO1 %></th>
  </tr>
</thead>
<%
	Do While Not rs.EOF  AND rowCount < Paging
		rowcount = rowcount+1
		FotoExtraID = rs("FotoExtraID")
		IDcollegatoVal = rs(IDcollegato)
		If IDcollegato="PageID" AND cint(IDcollegatoVal) = cint(pagNewsHome) Then 
			LinkModificaFull = "/easyPages/foto/CoverMod.asp?pageid=" & pagNewsHome
		Else
			LinkModificaFull = LinkModifica & IDcollegatoVal
		End If
		Response.Write("<tr>"& vbcrlf)
		Response.Write("<td align=""right""><strong>" & IDcollegatoval & "</strong></td>")
		Response.Write("<td class=""text-center""><a class=""btn btn-danger"" title="""& etiSEO1 &""" style=""padding:2px 4px;"" href=""" & LinkModificaFull & """><img src=""/easyAdmin/dashboard/images/icoSEO1.png""></a></td>")
		Response.Write("<td ><img src=""" & percfoto & rs("Foto") &""" class=""img-fluid"" style=""max-width:200px;""></td>")
		Response.Write("<td >" & rs("Foto") &"</td>")
		Response.Write("<td >" & rs("FotoT" & LangArea) &"</td>")
		Response.Write("<td >" & rs("FotoSEO" & LangArea) &"</td>")
		'Response.Write("<td >"& CategoriaSEO &"</td>")
		Response.Write("</tr>" & vbcrlf)
		rs.MoveNext
	Loop
End If
rs.close
%></table>
</div>
<!--//table-responsive-->