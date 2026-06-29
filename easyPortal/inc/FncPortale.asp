<% 
SUB arrPortal(strSELECT,strOrder)
  Dim SQL, rs
	
  SQL = "SELECT PortaleID, AnagraficaID, PoAzienda, PoTipo, POPeriodoProva"
  SQL = SQL & " FROM portale "
  If strSELECT<>"" Then
	SQL = SQL & " WHERE " & strSELECT
  End If
  If strSELECT<>"" Then
	SQL = SQL & " ORDER BY " & strOrder
  Else
	SQL = SQL & " ORDER BY PoAzienda"
  End If
  Set rs = Server.CreateObject("ADODB.Recordset")
  '  Response.Write(SQL & "<br />")
  '  Response.End
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly  
  
  If not rs.EOF Then
	  arrPortaleAziende = rs.GetRows()
	  totPortaleAziende = UBound(arrPortaleAziende,2) 'attenzione pate da 0!!!
  End If
  rs.close
  set rs = Nothing
	
END SUB

SUB arrElencoZone(strSELECT,strOrder)
  Dim SQL, rs
  
  If IsArrayEmpty(Session("Mercati"))=True OR TipoUtente>=Redazione Then		
	SQL = "SELECT MappaCoordID, MappaAreaID, MappaElencoID, CoordNome, Citta,ProvinciaSigla "
	SQL = SQL & " FROM mappacoord  "
	If strSELECT<>"" Then
	  SQL = SQL & " WHERE " & strSELECT
	End If
	If strSELECT<>"" Then
	  SQL = SQL & " ORDER BY " & strOrder
	Else
	  SQL = SQL & " ORDER BY Citta, CoordNome"
	End If
	Set rs = Server.CreateObject("ADODB.Recordset")
  '  Response.Write(SQL & "<br />")
  '  Response.End
  	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly  
	If not rs.EOF Then
		arrPortaleZone = rs.GetRows()
		totPortaleZone = UBound(arrPortaleZone,2) 'attenzione pate da 0!!!
	End If
	rs.close
	set rs = Nothing
	Else
		arrPortaleZone = Session("Mercati")
		totPortaleZone = cdbl(ubound(arrZone, 2))
	End If
	'Response.Write(SQLZone & "***********")
END Sub


Dim arrPortaleAziende, totPortaleAziende
Dim arrPortaleZone, totPortaleZone
%>