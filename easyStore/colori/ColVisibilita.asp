<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setUp/cnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2 

Dim CartellaID
Dim valore, campo
Dim ColoreID
Dim SQL, rs
Dim ParamBack

campo = Request("campo")
valore = Request("valore")
ColoreID = Request("ColoreID")
CartellaID = Request("CartellaID")

'ParamBack = ParamPagina(Request.QueryString, "ColoreID")
ParamBack = ParamPagina(Request.QueryString, "campo")
ParamBack = ParamPagina(ParamBack, "valore")
ParamBack = replace(ParamBack,"visibilitasel=","visibilita=")
ParamBack = replace(ParamBack,"?","")
If left(ParamBack,1)="&" Then ParamBack = Right(ParamBack, (len(ParamBack)-1))
backpage = "/easystore/colori/coloremod.asp?" & ParamBack
If Valore=bolTrue Then Valore=1
If Valore=bolFalse Then Valore=0

ConnectionApri()
If ColoreID<>"" Then
	SQL="UPDATE ColoriDef SET ColVisibile='" & Valore & "'"
	SQL = SQL & " WHERE ColoriDefID=" & ColoreID
	'Response.Write SQL
	'Response.End
	Connection.Execute SQL
	Set rs = Nothing
End If
ConnectionChiudi()

Response.Redirect backpage & "#ColoriDefID" & ColoreID
%> 


