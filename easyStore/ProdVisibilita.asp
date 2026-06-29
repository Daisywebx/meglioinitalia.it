<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setUp/cnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

Dim SchedaID, ProdottoID
Dim ProdNonScontabile
Dim valore, campo
Dim SQL, rs
Dim ParamBack
Dim i

campo = Request("campo")
valore = Request("valore")
SchedaID = FixNumInt(Request.Form("SchedaID"),0) 
ProdottoID = FixNumInt(Request("ProdottoID"),0)

ParamBack = ParamPagina(Request.QueryString, "ProdottoID")
ParamBack = ParamPagina(ParamBack, "campo")
ParamBack = ParamPagina(ParamBack, "valore")
ParamBack = replace(ParamBack,"visibilitasel=","visibilita=")
ParamBack = replace(ParamBack,"?","")
If left(ParamBack,1)="&" Then ParamBack = Right(ParamBack, (len(ParamBack)-1))
backpage = "/easyStore/ProdMod.asp?" & ParamBack
If Valore=bolTrue Then Valore=strTrue
If Valore=bolFalse Then Valore=strFalse


If ProdottoID>0 Then
	ConnectionApri()
	SQL="UPDATE CatProdotti SET ProdVisibile=" & Valore & ""
	SQL = SQL & " WHERE ProdottoID=" & ProdottoID
	'Response.Write SQL
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	
	If SchedaID=0 Then
		SQL = "SELECT SchedaID FROM CatProdotti WHERE ProdottoID=" & ProdottoID
		rs.Open SQL, Connection
		SchedaID = rs("SchedaID")
		rs.Close
	End If
	If SchedaID>0 Then CalcolaValoriScheda SchedaID
	Set rs = Nothing
	ConnectionChiudi()
End If

Response.Redirect backpage
%> 


