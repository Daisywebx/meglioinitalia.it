<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2 
 
Dim cartellaID
Dim SQL, rs

cartellaID = FixnumInt(request("cartellaID"),0)

If cartellaID = 0 Then
	errorform "Non &egrave; stata specificata la Cartella Colore", backpage
End If

backpage = "ColoreMod.asp?cartellaID="& cartellaID

SQL = "UPDATE ColoriDef SET ColList=9999  WHERE ColoriCartellaID=" & cartellaID
ConnectionApri()
Connection.Execute SQL
ConnectionChiudi()

Response.Redirect backpage 
%>