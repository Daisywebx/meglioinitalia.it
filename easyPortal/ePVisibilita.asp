<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyPortal/setup/cnfPortale.asp"-->  
<%
ModuloID = 3
If TipoUtente>0 Then
  Dim valore, campo
  Dim PortaleID
  Dim TblNome
  Dim intAffectedRows
  Dim SQL, rs
  
  
  If TipoUtente>=Redazione Then
  	backpage = "/easyPortal/ePElenco.asp?" & Request.QueryString
  Else
  	backpage = "/easyUsers/UtentePdc.asp" 
  End If
  campo = Request("campo")
  valore = Request("valore")
  PortaleID = FixNumInt(Request("ID"),0)
  
  If valore="True" Then Valore=1
  If valore="False" Then Valore=0
  
  If PortaleID>0 Then
  	ConnectionApri()
	  If TipoUtente>=Redazione AND campo= "LastProd" Then
		SQL = "INSERT IGNORE INTO PortaleXTipoSito (PortaleID, POLastProd,POLastProdData ) VALUES "
		SQL = SQL & "(" & PortaleID & "," & Valore & ",CurDate())"
  '	  Response.Write SQL & "<br />"
  '	  Response.End
		Connection.Execute SQL
	  End If
  '	If campo="visibile" OR campo="Evid1"  Then
		  TblNome = "Portale"
  '	Else
  '		TblNome = "portalextiposito"	
  '	End If
	  
	  SQL = "UPDATE Portale LEFT JOIN PortaleXTipoSito ON Portale.PortaleID = PortaleXTipoSito.PortaleID"
	  SQL = SQL & " SET PO"& campo & "='" & Valore & "'"
'	  If campo= "LastProd" Then
'		  SQL = SQL & ", PODataPub=Now()"
'	  End If
	  SQL = SQL & ", PoDataMod=Now() WHERE Portale.PortaleID=" & PortaleID
'	  Response.Write SQL & "<br />"
'	  Response.End
	  Connection.Execute SQL, intAffectedRows
	  'Response.Write intAffectedRows & "<br />"
	  
	  If campo="visibile" Then
		  SQL = "UPDATE Mappacoord LEFT JOIN TblRelazioni ON Mappacoord.MappaCoordID=TblRelazioni.MappaCoordID SET  CoordVisibile="& Valore &" WHERE TblRelazioni.PortaleID=" & PortaleID
		  Connection.Execute SQL
	  End If
  
	  
  '	'Aggiorna LastProd
  '	If campo= "LastProd" Then
  '		
  '	
  '	 SQL = "SELECT PortaleID,`PoURL`,PODataPub, PoDataMod FROM Portale WHERE PODataPub>'00:00:00' ORDER BY PODataPub DESC "
  ''	 
  ''	 
  ''	 PortaleXTipoSito 
  ''	 
  ''	 (PortaleID, POLastProd) VALUES "
  ''	 SQL = SQL & "(" & PortaleID & "," & Valore & ")"
  '''	  Response.Write SQL & "<br />"
  '''	  Response.End
  ''	  Connection.Execute SQL
  ''	
  ''	
  ''	
  '	
  '	
  '	End If
  
  	ConnectionChiudi()
  End If		'PortaleID
  
  
  
  Response.Redirect backpage
End If		'TipoUtente
%> 