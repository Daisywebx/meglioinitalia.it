<% 
SUB CalcolaValoriScheda(nSchedaID)
	Dim ProdottoIDsel
	Dim ProdListino1, ProdListino2, ProdListino3
	Dim ProdListino1Sconto, ProdListino2Sconto, ProdListino3Sconto
	Dim MinProdPrezzo, MinProdSconto, ProdIVA
	Dim SchMinPrezzo, SchMaxPrezzo, SchRigheTot, contaSchede
	Dim arrRecord, TotRecord
	Dim i
	
	Set rs = Server.CreateObject("ADODB.Recordset")
	'** La riga prodotto selezionata è  quella predefinita di scheda (prezzo + basso)
	SQL = "SELECT ProdottoID FROM CatProdotti WHERE CatProdotti.SchedaID=" & nSchedaID & " AND ProdVisibile="& strTrue &" AND (ProdPrezzo>0 OR ProdListino1>0) AND ProdPrezzoScheda = "& strTrue  & " ORDER BY ProdPrezzo ASC LIMIT 1"
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If rs.EOF Then
		ProdottoIDsel = 0
	Else
		ProdottoIDsel = rs("ProdottoID")
	End If
	rs.close
	
	If ProdottoIDsel = 0 Then
		'seleziono il prezzo minore tra quelli non selezionati
		SQL = "SELECT ProdottoID FROM CatProdotti WHERE CatProdotti.SchedaID=" & nSchedaID & " AND ProdVisibile='1' AND ProdPrezzo>0  ORDER BY ProdPrezzo ASC LIMIT 1"
		rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
		If rs.EOF Then
			ProdottoIDsel = 0
		Else
			ProdottoIDsel = rs("ProdottoID")
		End If
		rs.close
		
		If ProdottoIDsel>0 Then
			SQL = "UPDATE CatProdotti SET ProdPrezzoScheda='1' WHERE ProdottoID=" & ProdottoIDsel 
			Connection.Execute SQL
		End If
	End If
		  
	'*** conto i prodotti presenti sulla scheda
	'AttenzionE!! deve essere separato dal SQl di selezione dei valori minimi
	SQL = "SELECT Min(ProdPrezzo) AS ProdMinPrezzo, Max(ProdPrezzo) AS ProdMaxPrezzo, COUNT(ProdottoID) as SchRigheTot  FROM CatProdotti WHERE SchedaID=" & nSchedaID & " AND ProdVisibile='1'"
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	SchRigheTot  = cdbl(rs("SchRigheTot"))
	SchMinPrezzo = FixDecimal4Calc(rs("ProdMinPrezzo"),-1)
	SchMaxPrezzo = FixDecimal4Calc(rs("ProdMaxPrezzo"),-1)
	rs.Close
	
	  
	'seleziono i valori minimi
	SQL = "SELECT ProdPrezzo, ProdSconto, ProdIVA, Min(`ProdListino1`) AS ProdListino1, Min(`ProdListino2`) AS ProdListino2, Min(`ProdListino3`) AS ProdListino3, ProdSconto1, ProdSconto2, ProdSconto3 FROM CatProdotti"
	If ProdottoIDsel = 0 Then
		SQL = SQL & " WHERE CatProdotti.SchedaID=" & nSchedaID
	Else
		SQL = SQL & " WHERE ProdottoID=" & ProdottoIDsel
	End If
	SQL = SQL & " AND (ProdPrezzo>0 OR ProdListino1>0) AND ProdVisibile='1'"
	SQL = SQL & " ORDER BY ProdPrezzo ASC"
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	If not rs.EOF Then
		MinProdPrezzo = rs("ProdPrezzo")
		MinProdSconto = rs("ProdSconto")
		ProdIVA = rs("ProdIVA")
		ProdListino1 = rs("ProdListino1")
		ProdListino2 = rs("ProdListino2")
		ProdListino3 = rs("ProdListino3")
		ProdListino1Sconto = FixNumInt(rs("ProdSconto1"),0)
		ProdListino2Sconto = FixNumInt(rs("ProdSconto2"),0)
		ProdListino3Sconto = FixNumInt(rs("ProdSconto3"),0)
	End If
	rs.Close
	
	''controllo che non mi arrivino valori sporchi (es. da importazione)
	If MinProdPrezzo="" OR IsNUll(MinProdPrezzo) Then MinProdPrezzo=0
	If MinProdSconto="" OR IsNUll(MinProdSconto) Then MinProdSconto=0
	If ProdListino1="" OR IsNull(ProdListino1) Then ProdListino1=0
	If ProdListino2="" OR IsNull(ProdListino2) Then ProdListino2=0
	If ProdListino3="" OR IsNull(ProdListino3) Then ProdListino3=0
	If ProdIVA="" OR IsNull(ProdIVA) Then ProdIVA=0
	'If ProdListino1=0 AND MinProdPrezzo>0 Then ProdListino1=MinProdPrezzo
	If SchRigheTot  = "" OR IsNull(SchRigheTot ) Then SchRigheTot  = 0
	
	''' aggiorno Catschede 
	SQL = "Update Catschede SET "
	SQL = SQL & " SchPrezzo='" & replace(MinProdPrezzo,",",".") & "'" 
	SQL = SQL & ", SchSconto='" & MinProdSconto & "'"
	SQL = SQL & ", SchIVA='" & ProdIVA & "'"
	SQL = SQL & ", SchRigheTot ="& SchRigheTot 
	If SchMinPrezzo <> SchMaxPrezzo Then
		SQL = SQL & ", SchPrezziMulti = '1'"
	Else
		SQL = SQL & ", SchPrezziMulti = '0'"
	End If
	SQL = SQL & ", SchListino1='"& replace(ProdListino1,",",".") & "'"
	SQL = SQL & ", SchListino2='"& replace(ProdListino2,",",".") & "'"
	SQL = SQL & ", SchListino3='"& replace(ProdListino3,",",".") & "'"
	SQL = SQL & ", SchSconto1='"& ProdListino1Sconto & ".00'"
	SQL = SQL & ", SchSconto2='"& ProdListino2Sconto & ".00'"
	SQL = SQL & ", SchSconto3='"& ProdListino3Sconto & ".00'"
	SQL = SQL & ", SchNonScontabile='"& ProdNonScontabile &"'"
	SQL = SQL & " WHERE SchedaID=" & nSchedaID
	Connection.Execute SQL
	
	'**** SchGiacenzaTot
	SQL = "SELECT CatSchede.SchedaID, sum(ProdGiacenza) FROM `catschede` Left join CatProdotti on catschede.`SchedaID`=CatProdotti.`SchedaID` GROUP BY CatSchede.SchedaID "
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	If not rs.Eof Then
		arrRecord = rs.GetRows()
		TotRecord = ubound(arrRecord, 2)
	Else
		TotRecord = -1
	End If	
	rs.close
	If TotRecord>-1 Then
	  For i=0 TO TotRecord
		SQL = "UPDATE CatSchede set SchGiacenzaTot="& FixDecimal4DB(arrRecord(1,i),-1) &" WHERE SchedaID=" & arrRecord(0,i)
		Connection.Execute SQL
		'Response.Write(SQL & "<br>")
	  Next
  	  
	  'opzione verifica giacenza
	  SQL = "UPDATE CatSchede LEFT JOIN CatProdotti on CatSchede.`SchedaID`=CatProdotti.`SchedaID` SET SchGiacenzaTot=1 WHERE SchGiacenzaTot=0 AND ProdGiacenzaVerifica='0'"
	  Connection.Execute SQL
  	End if ''TotRecord
	
	Set rs = Nothing
End SUB
If SchedaID>0 Then CalcolaValoriScheda SchedaID
%>