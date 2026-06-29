<%
If bolMostraAnteprime=True Then
	ajxPageUrl = "/easyPages/inc/BoxAnteprima_ajx.asp"
	ajxPageCont = "#anteprima-cont"

	'''*** filtro
	If PageLiv=1 Then 	'seleziono Pages di liv3
		BoxFiltra = " AND MenuParent=" & PageID & " AND MenuParent2=0" 
	Else				'seleziono Pages di liv2
		BoxFiltra = " AND MenuParent=" & MenuParent & " AND MenuParent2=" & PageID
	End If
	If opzNewsCalendario = True AND opzNewsFiltraXData=True Then
	'	BoxFiltra = BoxFiltra & " AND (datainizio<= Curdate()  AND (datafine>= Curdate()  OR IsNull(datafine)))"
	End If
'	If TipoUtente=0 Then 
'		BoxFiltra = BoxFiltra &" AND riservato=" & strFalse
'	End If

	'***Conteggio Anteprime
	SQL = "SELECT COUNT(PageID) as conta FROM Pages"
	SQL = SQL & " WHERE visibile='1'" & BoxFiltra 

'	If tipoUtente=100 Then 	  Response.Write(SQL)
'	  'Response.End
'	End If
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection
	BoxConta = cint(rs("conta"))
	rs.close
	Set rs = Nothing
	
	If BoxConta = 0 Then
		bolMostraAnteprime = False
	Else
	  '****Paginazione
	  BoxPaging = NewsPaging 		'serve per impostare la paginazione
	  pgTot = BoxConta \ BoxPaging
	  If BoxConta MOD BoxPaging>0 Then pgTot = pgTot + 1
	  'Response.Write(BoxConta & "*******37<br>")
		  Response.Write("<div class=""row"">")
		  If DoubleView=True Then
			  Response.Write("<div class=""col-sm-6"">")
			  MostraDoubleView()
			  Response.Write("</div><div class=""col-sm-6 text-right"">")
		  Else
			  Response.Write("<div class=""text-center col-sm-12"">")
		  End If	'DoubleView	
		  '*** paginazione + ancoraggio
		  'CreaPaginazione pg, BoxConta, NewsBoxPaging, 10, strLink & "#anteprima-cont" 
		  Response.write "<ul id=""pagination"" class=""pagination""></ul>"
		  Response.Write("</div><div class=""col-sm-12"">")
		  
		  Response.write "<section id=""anteprima-cont""><div class=""preload""><i class=""fas fa-circle-o-notch fa-spin fa-3x fa-fw""></i><span class=""sr-only"">Loading...</span></div></section>"
		  Response.write "<div class=""text-center""><ul id=""pagination2"" class=""pagination""></ul></div>"
		  Response.Write("</div></div><!--row-->")	''**  col + row
	  End If ' BoxConta
End If	'bolMostraAnteprime 
%>
