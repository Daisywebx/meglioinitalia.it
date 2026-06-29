<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
ModuloID = 2

Dim CategoriaBMK
Dim miniatura, LinkSuggerimento
Dim arrRecord, totRecord
Dim SQL, rs
Dim i, y
Dim NomeCampo, Titolo
Dim SelectSQL

strCerca = FixCercaTesto(Request("queryString"))

If strCerca<>"" Then
	'''*** preparo stringa di ricerca
	If len(strCerca)>1 Then
		tmpArray = split(strCerca," ",-1,1)
		MaxCerca = UBound(tmpArray)
		If MaxCerca>4 Then MaxCerca=4		'cerco un massimo di 4 parole per non appesantire il server
		Redim arrcerca(MaxCerca)
		y = 0
		For i=0 To MaxCerca	'esamino tutte le parole inserite
			If i>=1 Then	'parole sucessive alla prima
			   If len(tmpArray(i-1))<=2 Then		'articoli, particelle e preposizione li accorpo alla parola successiva
				arrCerca(y) = Trim(arrCerca(y) & " " & tmpArray(i))
			   Else
				  y = y + 1
				  arrCerca(y) = Trim(tmpArray(i))
			   End If
			 Else	'prima parola
				arrCerca(y) = Trim(tmpArray(i))
			 End If
		Next
		MaxCerca = y
		TitoloPagina = LCerca & ": " & strCerca
	End If
	'''*** Campo di ricerca
	NomeCampo = "SettoreNome"& LangArea & ", CatNome" & LangArea & ", SchNome"& LangArea &", SchCod, ProdCod"
	Titolo = " SchNome"& LangArea
	If opzVarianti = True Then 
		NomeCampo = NomeCampo & ", VarNome" & LangAreaPred 
		NomeCampo = "CONCAT_WS(' '," & Titolo & ", VarNome" & LangAreaPred &")"
	End If
	If cnfStoreCategorieLivMax = 3 Then NomeCampo = NomeCampo & ", SubcatNome" & LangArea
	
	NomeCampo = "CONCAT_WS(' '," & NomeCampo & ")"

	SelectSQL = eSSelectSQL
	If MaxCerca=0 Then
		SelectSQL = SelectSQL & " AND INSTR(" & NomeCampo & ",'"& strCerca &"')>0"
	Else
		SelectSQL = SelectSQL & " AND ("
		For i=0 To MaxCerca
		  If i>0 Then
			  SelectSQL = SelectSQL & " AND "
		  End If
		  SelectSQL = SelectSQL & " InSTR("& NomeCampo &", '"& arrCerca(i) &"')>0 "
		Next
		SelectSQL = SelectSQL & ")"
	End If
	
	SQL = "SELECT CatSchede.SchedaID, SchFotom,"& Titolo &", Categoria.CategoriaCOD, SettoreNome"&LangArea &", CatNome"& LangArea 
	If opzVarianti = True Then 
		SQL = SQL & ", VarNome" & LangArea
	End If
	SQL = SQL & eSJoinSQL & SelectSQL
	SQL = SQL & " GROUP BY CatSchede.SchedaID ORDER BY Categoria.CategoriaCOD" 
	SQL = SQL & " LIMIT 6"
'	Response.Write(SQL & "----<br>")
'	Response.End
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If not rs.EOF Then		'non riporto  i risultati negativi
		arrRecord = rs.GetRows()
		totRecord = ubound(arrRecord, 2)
	Else
		totRecord = -1
	End If
	rs.close
	Set rs = Nothing
	ConnectionChiudi()
	If totRecord >= 0 Then
		CategoriaBMK = ""
		Response.Write("<p id=""searchresults"">")
		For i=0 to totRecord
			If CategoriaBMK<>arrRecord(3,i) Then
				Response.Write("<span class=""category"">" & arrRecord(4,i) &"</span>")
				CategoriaBMK = arrRecord(3,i)
			End If
			NomeCategoriaFull = arrRecord(4,i) & " " & arrRecord(5,i)
			miniatura = esisteimg("/easyUp/store/thumb/"& arrRecord(1,i))
			LinkSuggerimento = CreaLinkStore(NomeCategoriaFull, arrRecord(3,i), 1, arrRecord(2,i), arrRecord(0,i), lang)
			Response.Write("<a href="""& LinkSuggerimento &""">")
			Response.Write("<img src="""& (miniatura) &""" style=""width:60px; height:auto;""  class=""img-fluid"" alt="""&arrRecord(0,i)&""" >")
			Response.Write("<span class=""searchheading"">"& FncDescrBreve(arrRecord(2,i),50) &"</span>")
			'Response.Write("<span>"& FncDescrBreve(arrRecord(5,i),10) &"</span></a>")    
			Response.Write("</a>")     		
		Next
		Response.Write("<br><br><button type=""button"" class=""btn btn-primary btn-block"" onClick=""goToURL('parent','"&CreaLinkStoreIndex(lang)&"?bolcerca=1&amp;strCerca="&strCerca&"');return false"" title="""& LVediTutti&"""><i class=""fas fa-external-link-square""></i> &nbsp;&nbsp;"&LVediTutti&"</button>")
		'Response.Write("<br><br><span class=""separator""><a class=""btn btn-primary btn-sm"" href="""&CreaLinkStoreIndex(lang)&"?strCerca="&strCerca&""" title="""&LVediTutti&"""><i class=""fas fa-external-link-square""></i> &nbsp;&nbsp;"&LVediTutti&"</a></span><br class=""break"" />")
		
		
		
		Response.Write("</p>")
	End If		'totRecord >= 0
End if		'strCerca<>""
%>