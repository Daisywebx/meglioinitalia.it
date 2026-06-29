<%
Dim MaxCorrelati
Dim arrCorrID, TotCorrID
Dim SelectSQLNewsCorr
Dim NewsCorrelate, fotoNewsCorrelate

MaxCorrelati = 10
StileCont = Request("Stile")
NewsCorrelate = CampoTesto(1)

If NewsCorrelate<>"" Then
	'If StileCont="" Then
		StileCont = "boxcarousel small"
	'End If 'StileCont
	
	
	'*** Filtro di selezione
	SelectSQLNewsCorr = " WHERE visibile=True"
	SelectSQLNewsCorr = SelectSQLNewsCorr & " AND Pages.PageID<>" & PageID
	'SelectSQLNewsCorr = SelectSQLNewsCorr & " AND datainizio<=LOCALTIME() AND DATE_SUB(CURDATE(),INTERVAL 30 DAY) <= datainizio"


	SelectSQLNewsCorr = SelectSQLNewsCorr & " AND ("
	'*** Correlate x PageID
	If OpzNewsCorrelateXScheda=True Then 
		arrCorrID = split(NewsCorrelate, "|" )
		TotCorrID = Ubound(arrCorrID)
		For i = 0 To TotCorrID
		  SelectSQLNewsCorr = SelectSQLNewsCorr & " Pages.PageID=" & Trim(arrCorrID(i)) 
		  If TotCorrID>0 AND i<TotCorrID Then SelectSQLNewsCorr = SelectSQLNewsCorr & " OR "
		Next
	End If
	'If right(SelectSQLNewsCorr,3)=" OR " Then SelectSQLNewsCorr = Left(SelectSQLNewsCorr,len(SelectSQLNewsCorr)-4)
	SelectSQLNewsCorr = SelectSQLNewsCorr & ")"


	'*** seleziona
	If BaseDatiSito = "MSAccess" Then
		strSelectLimit = ""
		strSelectTop = "TOP " & MaxCorrelati
	Else
		strSelectLimit = " LIMIT 0," & MaxCorrelati
		strSelectTop = ""
	End If
	
	SQL = "SELECT "& strSelectTop &" Pages.PageID, Titolo"& LangArea &", Pages.DataInizio, Categoria.CatNome"& LangArea & ", Keywords" & LangArea & ", Pages.foto1, Anteprima"& LangArea
	SQL = SQL & " FROM (Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID)"
	SQL = SQL & " LEFT JOIN Categoria ON Pages.CategoriaID = Categoria.CategoriaID"
	SQL = SQL & SelectSQLNewsCorr
	SQL = SQL &" ORDER BY DataInizio DESC " & strSelectLimit
	'If TipoUtente=100 Then Response.write SQL
	'If TipoUtente=100 Then Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	If Not rs.EOF Then
	  arrBox = rs.GetRows()
	  totBox = ubound(arrBox,2)
	Else
	  totBox = -1
	End If 
	rs.close
	
	If totBox>=0 Then
		Response.Write("<div class=""contnewscorr"">")
		Response.Write("<h3>"& LSchTxt(1) &"</h3>")
		FOR i = 0 TO totBox
			  BoxID = arrBox(0, i)
			  BoxTitolo = arrBox(1, i)
			  Boxtesto = arrBox(6, i)
			  BoxTesto = FncDescrBreve(BoxTesto,12)
			  CategoriaNome = arrBox(3, i)
			  fotoNewsCorrelate  = arrBox(5, i)
			  If fotoNewsCorrelate="" OR IsNull(fotoNewsCorrelate)=True Then
				fotoNewsCorrelate = NoFoto
			  Else
				fotoNewsCorrelate = eNIcoPerc & Replace(fotoNewsCorrelate, ".", "_m.")
			  End If
			  'fotoNewsCorrelate = "/easyAdmin/upload/ViewImage.asp?f="& fotoNewsCorrelate &"&w="& BoxIcoW &"&h=" & BoxIcoW
			 BoxLink =  CreaLinkNews(BoxTitolo, BoxID,lang)
		    %>
            <div class="col-sm-2">   
            <div class="box <%= StileCont %>"><a href="<%= BoxLink %>">
              <div class="boxico"><img src="<%= fotoNewsCorrelate %>" alt="<%= BoxTitolo %>" title="<%= BoxTitolo %>" /></div>
              <div class="boxtitolo"><%= BoxTitolo %></div>
               <%' If BoxFull=True Then %>
              <div class="boxtesto"><%= Boxtesto %></div>
              <%' End If %>

              </a></div><!--box-->
              </div><!--box + column-->
        <% NEXT %>
    
	<div class="clear"></div><!---->
	</div><!--contnewscorr-->
	<% End If 'totBox>=0
End If '''NewsCorrelate<>""  %>
