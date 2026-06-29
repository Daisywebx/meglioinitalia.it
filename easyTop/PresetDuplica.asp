<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<%
If TipoUtente<Redazione Then 
	Response.Redirect "/entra"
End If
on error resume next

ModuloID = 100
bcLiv2 = etiKeywords
TitoloPagina = "Duplica Preset"

Dim PresetID, PresetNome, PresetLang
Dim PresetIDnew
Dim SQL, rs
Dim cong, SelectSQL, JoinSQL, HavingSQL, OrdinaSQL
Dim i

backPage = "/easyTop/PresetElenco.asp"

PresetID = FixNumInt(request("PresetID"),0)
If PresetID>0 Then
	SQL = "SELECT PresetNome, PresetLang FROM SEO_Preset WHERE PresetID=" & PresetID
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	PresetNome  = rs("PresetNome") & "_COPIA"
	PresetLang  = rs("PresetLang")
	rs.close
	
	'*** Begin A Transaction
	Connection.BeginTrans
	SQL = "INSERT INTO `seo_preset`(`PresetNome`, `PresetList`, `PresetLang`, `AnagraficaID`) VALUES ('"& PresetNome &"', 9999, "& PresetLang &",  0) "
	Connection.Execute SQL
	
	SQL = "SELECT LAST_INSERT_ID() as Last"
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	PresetIDnew  = rs("Last")
	rs.close
	
	SQL = "CREATE TEMPORARY TABLE tmp SELECT * from SEO_criteri WHERE PresetID=" & PresetID
	Connection.Execute SQL
	
	SQL = "UPDATE tmp SET PresetID=" & PresetIDnew
	Connection.Execute SQL
	
	SQL = "INSERT INTO SEO_criteri (`CriterioNome`, `CriterioPeso`, `CriterioLang`, `PresetID`, `AnagraficaID`) SELECT `CriterioNome`, `CriterioPeso`, `CriterioLang`, `PresetID`, `AnagraficaID` FROM tmp"
	Connection.Execute SQL
	
	SQL = "DROP TEMPORARY TABLE tmp"
	Connection.Execute SQL
	If err>0 Then
		Connection.RollBackTrans
		msgErrore "Si è verificato un errore: il preset non è stato duplicato"
		errore = errore + 1
	Else
		Connection.CommitTrans 
	End If
	  
	Set rs = Nothing
	ConnectionChiudi()
Else
	msgErrore = "Preset non trovato"
End If

'*** Comunicazione di errore
If Err OR errore>0 Then
	If (Err OR errore>0) AND msgErrore="" Then msgErrore = err.description
	RiepilogoErrori()
Else
	Response.Redirect backPage 
End If  ''errore>0 
%>