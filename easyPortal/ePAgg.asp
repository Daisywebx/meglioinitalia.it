<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyPortal/inc/UtentePDCLayout_inc.asp"-->
<%
ModuloID = 3	
TitoloPagina = "Inserisci / Modifica Dati" 

Dim PortaleID
Dim MappaCoordID
Dim POazienda, POdescr, POTipo, POurl, POemail(5)
Dim PoIndirizzo, POcap, POcitta, POprov, POnaz
Dim POtel(3), POfax
Dim arrRegioniSel
Dim POvisibile, POEvid
Dim POdataPub
Dim PObool(3)
Dim SQL, rs, cong
Dim AnagraficaID
Dim blnMail
Dim contacat
Dim i
Dim ParamBack
Dim strCategoria, arrCategoria, TotCategoria
Dim conta
Dim arrRecord, TotRecord

PortaleID = FixNumInt(Request("PortaleID"),0)
CategoriaCOD = Request("CategoriaCOD")
POTipo = FixNumInt(Request("POTipo"),1)
arrRegioniSel = Request("arrRegioni")
POdescr =  FixTestoEditor(Request("POdescr"))
POurl =  Request("POurl")
POazienda = Fixtesto(Request("POazienda"))
MappaCoordID = FixNumInt(Request("MappaCoordID"),0)
PoIndirizzo = Fixtesto(Request("PoIndirizzo"))
POcitta =  Fixtesto(Request("POcitta"))
POcap =  Request("POcap")
POprov =  Request("POprov")
POfax = Request("POfax")
POnaz = "IT"	'Request("POnaz")
backpage = request("back") 
ParamBack = Request("ParamBack") 
For i = 1 to 3
	PObool(i) = Request("PObool"&i)
	POtel(i) = Trim(left(request("POtel"&i),20))
Next
POvisibile = Request("POvisibile")
POEvid = Request("POEvid")
POdataPub = request("POdataPub")

If arrRegioniSel="" Then arrRegioniSel = "99"
'*** Verifica e integrazione dati
If PortaleID = 0 Then
	azione = "inserisci"
Else
	azione = "modifica"
End If
If TipoUtente >= Redazione Then
	AnagraficaID = FixNumInt(Request("AnagraficaID"),0)
	backpage = "/easyPortal/ePElenco.asp"
Else
	AnagraficaID = IDutente
	'backpage = "/easyPortal/ePMod.asp"
	If Request.Cookies("NuovoAccount")="1" Then  
		backpage = "/easyPortal/AccountFoto.asp?PortaleID=" & PortaleID
	Else
		backpage = "/easyPortal/AccountAzienda.asp"
		'backpage = "/easyPortal/AccountAnagrafica.asp"
	End If
End If
If PoIndirizzo<>"" Then PoIndirizzo = Fixtesto(left(PoIndirizzo, 150))
If POazienda<>"" Then POazienda = Fixtesto(left(POazienda, 150))
If POcitta<>"" Then POcitta = Fixtesto(left(POcitta, 50))
If POcap<>"" Then POcap = Fixtesto(left(POcap, 10))
If POprov<>"" Then POprov = Fixtesto(left(POprov,2))
If POfax<>"" Then POfax = Fixtesto(left(POfax, 50))
If Ponaz="" Then
	POnaz = "IT"
Else
	POnaz = Fixtesto(POnaz)
End If
If PoUrl<>"" Then
	'*** Pulizia URL	
	POurl= Fixtesto(left(POurl, 250))
	'POurl = Replace(POurl, "http://", "")
'	POurl = Replace(POurl, " ", "")
'	If INSTR(POurl, "/") Then
'		POurl = LEFT(POurl, INSTRrev(POurl, "/")-1)
'	End If
'	If INSTR(POurl, "\") Then
'		POurl = LEFT(POurl, INSTRrev(POurl, "\")-1)
'	End If
	'*** fine pulizia URL
End If		''**PoUrl

%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= TitoloPagina %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
<%
If CategoriaCOD="" OR CategoriaCOD="0" OR IsNull(CategoriaCOD) Then
	errorform "Non è stata specificata la categoria", backpage
End If

'***Categoria
If Instr(CategoriaCOD,",")>0 Then
	arrCategoria = split(strCategoria, ",")
	TotCategoria = UBound(arrCategoria)
	CategoriaCOD = arrCategoria(0)
End If


''*** rilevo CategoriaID 
cong = " AND "
SQL = "SELECT Categoria.CategoriaID, Sottocategoria.SubcatID, Categoria.CategoriaCOD, Sottocategoria.SubcatCOD FROM (Categoria LEFT JOIN Settore On Categoria.SettoreID=Settore.SettoreID )LEFT JOIN Sottocategoria ON Categoria.CategoriaID=Sottocategoria.CategoriaID WHERE Settore.ModuloID=" & ModuloID
If TotCategoria>0 Then
  For i = 0 to TotCategoria
	  If len(Trim(arrcategoria(i)))=9 Then
		  SQL = SQL & cong & " Sottocategoria.SubcatCOD='"& Trim(arrcategoria(i)) &"'"
		  cong = " OR "
	  Else
		  SQL = SQL & cong & " Categoria.CategoriaCOD='"& Trim(arrcategoria(i)) &"' "
		  cong = " OR "
	  End If
  Next
Else
	SQL = SQL & cong & " Categoria.CategoriaCOD='"& CategoriaCOD &"'"
End If

ConnectionApri()	
Set rs = Server.CreateObject("ADODB.Recordset")	
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
If not rs.Eof Then
	arrRecord = rs.GetRows()
	TotRecord = ubound(arrRecord, 2)
	CategoriaID = arrRecord(0,0)
	If len(CategoriaID)=9 Then
		SubcatID = arrRecord(1,0)
	Else
		SubcatID = 0
	End If
Else
	TotRecord = -1
End If	
rs.close
If IsNull(SubcatID) Then SubcatID = 0	

'If Request("approva")<>"True" AND TipoUtente<Redazione Then
'	azione = "verifica"
'	errorform "Siamo spiacenti, se non si sottoscrive il regolamento non  possibile il proseguimento della segnalazione. ", backpage
'End If
	
'**** EMAIL
For i=1 to 5
	POemail(i) = Request("POemail"&i)
	If len(POemail(i)) = 0 Then
		'If TipoUtente>=Redazione Then
			POemail(i) = Null
'		Else
'			azione ="verifica"
'			errorform "Per favore inserire l'indirizzo <b>Email</b> - Please write the <b>Email</b> address", backpage
'		End If
	Else 'verifica correttezza formale
		blnMail=CBool(CheckMail(POemail(i)))
		If blnMail=False Then
			azione ="verifica"
			errorform "Indirizzo <b>Email "& i&"</b> non valido - <b>Email</b> address is not valid", backpage
		End If
	End If
	If POemail(i) = ""  Then POemail(i) = Null
Next

'*** Inizia aggiornamento tabella 
If errore = 0 Then
	If azione="inserisci" Then
		SQL = "INSERT INTO Portale "
		SQL = SQL & " (POdatains, POtipo, AnagraficaID, CategoriaID) "
		SQL = SQL & " VALUES "
		SQL = SQL & " ('"& FixDateTime(Now()) &"', "& POtipo &", "& AnagraficaID &","& CategoriaID&" ) "
		rs.Open SQL, connection
		'*** Definisci SchedaID
		SQL = "SELECT PortaleID FROM Portale ORDER BY PortaleID DESC"
		SQL = SQL & " LIMIT 0, 1"
		rs.Open SQL, Connection
		PortaleID = rs("PortaleID")
		rs.close
	End If
	
	SQL = "UPDATE Portale SET POdataMod=Now() , AnagraficaID=" & AnagraficaID & ", CategoriaID=" & CategoriaID
	If TipoUtente>=90 Then SQL = SQL & ", POtipo=" & POtipo
	If POazienda<>"" Then
		SQL = SQL & ", POazienda='" &  POazienda & "'"
	Else
		SQL = SQL & ", POazienda=''"
	End If
	If POdescr<>"" Then
		SQL = SQL & ", POdescr='" & POdescr & "'"
	Else
		SQL = SQL & ", POdescr=''"
	End If
	If POurl<>"" Then
		SQL = SQL & ", POurl='" & lcase(POurl) & "'"
	Else
		SQL = SQL & ", POurl=''"
	End If
	For i=1 to 5
		SQL = SQL & ", POemail"&i&"='" & lcase(POemail(i)) & "'"
	Next
	If PoIndirizzo<>"" Then
		SQL = SQL & ", PoIndirizzo='" & PoIndirizzo & "'"
	Else
		SQL = SQL & ", PoIndirizzo=''"
	End If
	If POcitta<>"" Then
		SQL = SQL & ", POcitta='" &  POcitta & "'"
	Else
		SQL = SQL & ", POcitta=''"
	End If
	If POcap<>"" Then
		SQL = SQL & ", POcap='" &  POcap & "'"
	Else
		SQL = SQL & ", POcap=''"
	End If
	If POprov<>"" Then
		SQL = SQL & ", POprov='" &  POprov & "'"
	Else
		SQL = SQL & ", POprov=''"
	End If
	If POnaz<>"" Then
		SQL = SQL & ", POnazione='" &  POnaz & "'"
	Else
		SQL = SQL & ", POnazione=''"
	End If
	SQL = SQL & ", arrRegioni='"& arrRegioniSel &"'"
	SQL = SQL & ", POdataPub='" & FixDateTime(POdataPub) & "'"
	For i=1 to 3
		If POtel(i)<>"" Then
			SQL = SQL & ", POtel"&i&"='" & POtel(i) & "'"
		End If
		
		If PObool(i) = "1"  Then
			SQL = SQL & ", PObool"&i&"='1'"
		Else
			SQL = SQL & ", PObool"&i&"='0'"
		End If
	Next
	If POfax<>"" Then
		SQL = SQL & ", POfax='" &  POfax & "'"
	End If
	If POvisibile = "0" Then
		SQL = SQL & ", POvisibile='0'"
	Else
		SQL = SQL & ", POvisibile='1'"
	End If
	If POEvid = "1" Then
		SQL = SQL & ", POEvid1='1'"
	Else
		SQL = SQL & ", POEvid1='0'"
	End If
	SQL = SQL & " WHERE PortaleID="& PortaleID
'	Response.Write(SQL & "<br>")
'	Response.End
	rs.Open SQL, Connection


End If 		''errore=0	

'Session("NuovoAccount") = "0"
'Request.Cookies("NuovoAccount")


If errore=0 Then
	''*** TABELLA CATEGORIE (Inserzione nel portale)
	'*** Conta
	SQL = "SELECT COUNT(ID) as Conta FROM PortalexCategoria WHERE PortaleID=" & PortaleID
	rs.Open SQL, Connection
	Conta = cdbl(rs("Conta"))
	rs.Close

	If cnfPortalCategorieMulti=True Then 
	  For i=0 to TotCategoria
		  If Conta=0 Then	'Inserisci
			  SQL = "INSERT INTO PortalexCategoria (CategoriaID, PortaleID, List) VALUES"
			  SQL = SQL & "(" & arrCategoria (i) & ", "& PortaleID & ", " & (i + 1 )& ")"
		  Else	'Aggiorna
			  SQL = "UPDATE PortalexCategoria SET "
			  SQL = SQL & " CategoriaID=" & arrCategoria (i)
			  SQL = SQL & " WHERE PortaleID=" & PortaleID
			  SQL = SQL & " AND List=" & (i + 1)
		  End If
		  Connection.Execute SQL
		  'Response.Write(SQL & "<br>")
	  Next
	  'Cancella Categorie con list superiore a quelli selezionati
	  SQL = "DELETE  FROM PortalexCategoria WHERE PortaleID=" & PortaleID & " AND (List>" & TotCategoria+1 & " OR List=0)"
	  Connection.Execute SQL
	Else
		If conta=0 Then	'Inserisci
			SQL = "INSERT INTO PortalexCategoria (CategoriaID, PortaleID, List) VALUES"
			SQL = SQL & "(" & CategoriaID & ", "& PortaleID & ", 1)"
		  Else	'Aggiorna
			SQL = "UPDATE PortalexCategoria SET "
			SQL = SQL & " CategoriaID=" & CategoriaID
			SQL = SQL & " WHERE PortaleID=" & PortaleID
			SQL = SQL & " AND List=1"
		  End If
		  Connection.Execute SQL
	End If
	
	If MappaCoordID>0 Then
		SQL = "SELECT MappaCoordID, PortaleID FROM TblRelazioni WHERE PortaleID=" & PortaleID
		rs.Open SQL, Connection
		If rs.EOF Then
			rs.close
			SQL = "INSERT INTO TblRelazioni (MappaCoordID, PortaleID, TabRelazModuloID) VALUES ("& MappaCoordID & ", "& PortaleID &",3)"
			Connection.Execute SQL
		Else
			rs.close
			SQL = "UPDATE TblRelazioni SET MappaCoordID="& MappaCoordID & " WHERE PortaleID="& PortaleID &""
			Connection.Execute SQL
		End If
	
	End If
	'SQL = "SELECT * FROM AdvContaclick WHERE PortaleID=" & PortaleID
'	rs.Open SQL, Connection
'	If rs.EOF Then
'		rs.AddNew
'		rs("PortaleID") = PortaleID
'		rs("DataInizio") = Now()
'		rs("clicks") = 0
'		rs("clickunici") = 0
'		rs("status") = 2
'	End If
'	rs("nome") = fixtesto(POazienda)
'	rs("url") = lcase(POurl)
'	rs.Update
'	rs.close
End If 'errore=0
'	Response.End
Set rs = Nothing
ConnectionChiudi()

If errore=0 Then ' Conferma e reindirizzamento
	Response.Cookies("nav")("CategoriaID") = CategoriaID
	
	If TipoUtente>=Redazione Then
		Response.Redirect Backpage & "?PortaleID=" & PortaleID  & Paramback
	Else
		Response.Redirect Backpage
	End If
End If 'fine di Errore=0
	  %>
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>