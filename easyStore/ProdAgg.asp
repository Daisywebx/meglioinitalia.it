<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2 
TitoloPagina = etiSchedaRighe

Dim SchedaID, ProdottoID, FotoExtraID
Dim ProdNome, ProdCod, ProdCodEAN, ProdList
Dim ProdPrezzo, ProdIva, ProdSconto
Dim ProdPrezzoScheda
Dim ProdListino1, ProdListino2, ProdListino3
Dim ProdSconto1, ProdSconto2, ProdSconto3
Dim ProdFSped, ProdTipoTrasporto, ProdDisponibilita
Dim ProdMinOrd, ProdMaxOrd, ProdUM
Dim ProdNonScontabile, ProdNonQuotato
Dim ColoriCartellaID
Dim ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione
Dim ProdTxt(3),ProdNum(3), ProdBool(3)
Dim ProdMisure, i, MisNPar
Dim strTaglie, strColori
Dim DataInizio, DataFine
Dim ProdVisibile
Dim SQL, rs
Dim SQL2
Dim FileTxtFolder, FileTxtNome, FileTxtTesto
Dim cnt, cong
Dim ParamBack
Dim conta

ReDim ProdNome(LangMax)

azione = "verifica"
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "ProdottoID")
If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "")

SchedaID = FixNumInt(Request.Form("SchedaID"),0) 
ProdottoID = FixNumInt(Request("ProdottoID"),0)
FotoExtraID = FixNumInt(Request("FotoExtraID"),0)
ProdCod = FixTesto(Request("ProdCod"))
ProdCodEAN = FixTesto(Request("ProdCodEAN"))
ProdList = FixNumInt(Request("ProdList"),9999)
ProdPrezzo = Trim(Request("ProdPrezzo"))
ProdIva = Trim(Request("ProdIva"))
ProdSconto = Trim(Request("ProdSconto"))
ProdPrezzoScheda = FixNumInt(Request("ProdPrezzoScheda"),0)
ProdListino1 = Trim(Request("ProdListino1"))
ProdListino2 = Trim(Request("ProdListino2"))
ProdListino3 = Trim(Request("ProdListino3"))
ProdSconto1 = FixNumInt(Request("ProdSconto1"),0)
ProdSconto2 = FixNumInt(Request("ProdSconto2"),0)
ProdSconto3 = FixNumInt(Request("ProdSconto3"),0)
ProdFSped = Trim(Request("ProdFSped"))
ProdDisponibilita= Trim(Request("ProdDisponibilita"))
ProdMinOrd = Request("ProdMinOrd")
ProdMaxOrd = Request("ProdMaxOrd")
ProdGiacenza = FixNumInt(Request("ProdGiacenza"),0)
ProdGiacenzaVerifica = FixNumInt(Request("ProdGiacenzaVerifica"),0)
ProdFuoriProduzione = FixNumInt(Request("ProdFuoriProduzione"),0)
ProdUM = FixTesto(Request("ProdUM"))
strTaglie = Request("strTaglie")
strColori = Request("strColori")
ColoriCartellaID = FixnumInt(request("ColoriCartellaID"),0)
ProdTipoTrasporto = Request("ProdTipoTrasporto")
DataInizio = Request("DataInizio")
DataFine = Request("DataFine")
ProdMisure = Trim(Request("ProdMisure"))
MisNPar = Trim(Request("MisNPar"))
ProdVisibile = Request("ProdVisibile")
ProdNonScontabile = FixNumInt(Request("ProdNonScontabile"),0)
ProdNonQuotato = FixNumInt(Request("ProdNonQuotato"),0)
For i=1 to 3 
	ProdTxt(i) = Fixtesto(Request("ProdTxt" & i))
	ProdNum(i) = FixNumFloat(Request("ProdNum" & i),-1,0)	'FixNumFloat -1: non tocca i decimali
	ProdBool(i) = Request("ProdBool" & i)
	If ProdBool(i)<>"1" Then ProdBool(i) = "0"
Next

'*** misure
If MisNPar="" OR IsNull(MisNPar) Then MisNPar = -1
If ProdMisure<>"" AND Not IsNull(ProdMisure) Then 
	ProdMisure = replace(ProdMisure,",","|")
Else
	cong = ""
	ProdMisure = ""
	For i=0 To MisNPar
	'	If azione="modifica" Then
	'		misure = misure &"#"& fixtesto(Request("mis"& i & "_" & ProdottoID))
	'	Else
		  ProdMisure = ProdMisure & cong & fixtesto(Request("mis"& i))
		  cong = "|"
	'	End If
	Next
End If
If IsNull(ProdUM) Then ProdUM = ""
For i = 1 to LangMax
	If eval("lang"& i)= True Then
		ProdNome(i) = Trim(Request("ProdNome" & i))
		If Len(ProdNome(i))>0 Then 
			ProdNome(i) = FixTesto(ProdNome(i))
			ProdNome(i) = left(ProdNome(i), 150)
		Else
			ProdNome(i) = ""
		End if
	End If
Next
backpage = "ProdMod.asp?SchedaID="& SchedaID &"&"& ParamBack
%>
<!doctype html><html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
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
'***verifica
If SchedaID=0 Then
	errorform "ERRORE TECNICO. Prova a ripetere l'inserimento", backpage
End If

''se il prodotto è invibile non si può impostare come " Prezzo "a partire da""
If ProdVisibile="0" Then ProdPrezzoScheda = 0

If (ProdNome(LangPred)="" OR IsNull(ProdNome(LangPred))) AND ProdCod = "" Then
	errorform "Attenzione: non è stato inserito il nome/la descrizione del prodotto", backpage
End If

If ProdCod<>"" AND not IsNull(ProdCod) Then 
	ProdCod = left(ProdCod,50)
Else
	ProdCod = ""
End if	''ProdCod
If ProdCodEAN<>"" AND not IsNull(ProdCodEAN) Then 
	ProdCodEAN = left(ProdCodEAN,50)
Else
	ProdCodEAN = ""
End if	''

If ProdPrezzo<>"" AND IsNumeric(ProdPrezzo)=True Then 
	ProdPrezzo = FixDecimal4Calc(ProdPrezzo,-1)
	If Isnumeric(ProdPrezzo)=False Then
		errorform "C'è un errore nel prezzo inserito", backpage
		ProdPrezzo = 0		'''serve per non bloccare le operazioni successive: non togliere o si genera errore
	End If
Else
	ProdPrezzo = 0
End if

If ProdSconto<>"" Then
	ProdSconto = FixDecimal4Calc(ProdSconto,-1)
	If Isnumeric(ProdSconto) Then
		ProdSconto = Abs(ProdSconto)
		If ProdSconto>100 Then
			ProdSconto = 0
		End If
	Else
		errorform "C'è un errore nello sconto inserito", backpage
	End If
Else
	ProdSconto = 0
End if		'''**** ProdSconto 

If ProdIva<>"" Then
	ProdIva = FixDecimal4Calc(ProdIva,-1)
	If Isnumeric(ProdIva) Then
		ProdIva = Abs(ProdIva)
		If ProdIva>100 Then
			ProdIva = 0
		End If
	Else
		errorform "C'è un errore nell'IVA inserita", backpage
	End If
Else
	ProdIva = 0
End if		'''**** ProdSconto 

If ProdListino1<>"" Then 
	ProdListino1 = FixDecimal4Calc(ProdListino1,-1)
	If Isnumeric(ProdListino1)=False Then
		errorform "C'è un errore nel campo <strong>"& Listino1Eti&"</strong>", backpage
	End If
Else
	ProdListino1 = 0
End if

If ProdListino2<>"" Then 
	ProdListino2 = FixDecimal4Calc(ProdListino2,-1)
	If Isnumeric(ProdListino2)=False Then
		errorform "C'è un errore nel campo <strong>"& Listino2Eti&"</strong>", backpage
	End If
Else
	ProdListino2 = 0
End if

If ProdListino3<>"" Then 
	ProdListino3 = FixDecimal4Calc(ProdListino3,-1)
	If Isnumeric(ProdListino3)=False Then
		errorform "C'è un errore nel campo <strong>"& Listino3Eti&"</strong>", backpage
	End If
Else
	ProdListino3 = 0
End if

If IsNull(ProdDisponibilita) OR IsNumeric(ProdDisponibilita)=False Then ProdDisponibilita=0

If ProdFSped<>"" Then 
	ProdFSped=Replace(ProdFSped,",",".")
	If Isnumeric(ProdFSped)=False Then
		errorform "C'è un errore nel peso inserito", backpage
	End If
Else
	ProdFSped = 0
End if
If IsNull(ProdMinOrd) OR ProdMinOrd="" Then ProdMinOrd=1
If IsNull(ProdMaxOrd) OR ProdMaxOrd="" Then ProdMaxOrd=0
If ProdTipoTrasporto="" OR IsNull(ProdTipoTrasporto) OR IsNumeric(ProdTipoTrasporto)=False Then ProdTipoTrasporto = 0	'standard
'***Date
If datainizio<>"" AND Not IsNull(datainizio) AND Not IsDate(datainizio) Then
	errorform "Attenzione: Verificare la <strong>DATA INIZIO</strong>", backpage
End If
If DataFine<>"" AND Not IsNull(DataFine) AND Not IsDate(DataFine) Then
	errorform "Attenzione: Verificare la <strong>DATA FINE</strong>", backpage
End If

'*** Registro i dati
If errore=0 Then
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	'*** Definisci ProdottoID
	If ProdottoID=0 Then
		SQL = "INSERT INTO CatProdotti (SchedaID, ProdDataIns) VALUES (" & SchedaID & ", Now())"
		Connection.Execute SQL

		SQL = "SELECT @@identity"
		rs.Open SQL, Connection
		ProdottoID = cdbl(rs(0))
		rs.Close
	End If

	SQL = "UPDATE CatProdotti SET ProdCod='"& ProdCod & "', ProdCodEAN='"& ProdCodEAN & "', FotoExtraID=" & FotoExtraID
	For i = 1 to LangMax
		If eval("lang"& i)= True Then
			SQL = SQL & ", ProdNome" & suffix(i) & "='" &  ProdNome(i) & "'"
		End If
	Next
	For i=1 to 3
		If ProdTxt(i)<>"" Then 
			SQL = SQL & ", ProdTxt" & i &"='" & left(ProdTxt(i),100) & "'"
		Else
			SQL = SQL & ", ProdTxt" & i & "=''"
		End If
		SQL = SQL & ", ProdNum" & i & "=" & ProdNum(i)
		SQL = SQL & ", ProdBool" & i &"='" & ProdBool(i) & "'"
	Next
	SQL = SQL & ", ProdPrezzo=" & FixDecimal4DB(ProdPrezzo,-1) & _
	", ProdSconto=" & FixDecimal4DB(ProdSconto,-1) & _
	", ProdIva=" & FixDecimal4DB(ProdIva,-1) & _
	", ProdListino1=" & FixDecimal4DB(ProdListino1,-1) & _
	", ProdListino2=" & FixDecimal4DB(ProdListino2,-1) & _
	", ProdListino3=" & FixDecimal4DB(ProdListino3,-1) & _
	", ProdSconto1=" & FixDecimal4DB(ProdSconto1,-1) & _
	", ProdSconto2=" & FixDecimal4DB(ProdSconto2,-1) & _
	", ProdSconto3=" & FixDecimal4DB(ProdSconto3,-1) & _
	", ProdUM='" & ProdUM & "'" & _
	", ProdPrezzoScheda='" & ProdPrezzoScheda & "'" & _
	", ProdMinOrd=" & ProdMinOrd & _
	", ProdMaxOrd=" & ProdMaxOrd & _
	", ProdGiacenza=" & ProdGiacenza & _
	", ProdGiacenzaVerifica='" & ProdGiacenzaVerifica & "'" & _
	", ProdFuoriProduzione='" & ProdFuoriProduzione & "'" & _
	", ProdFSped=" & ProdFSped & _
	", ProdDisponibilita=" & ProdDisponibilita & _
	", ProdTipoTrasporto=" & ProdTipoTrasporto & _
	", ProdData1='" & FixDateTime(DataInizio) & "'" & _
	", ProdData2='" & FixDateTime(DataFine) & "'" & _
	", ProdMisure='" & ProdMisure & "'" & _
	", ProdColoriCartellaID=" & ColoriCartellaID & _
	", ProdList=" & ProdList & _
	", ProdNonScontabile='" & ProdNonScontabile & "'" & _
	", ProdNonQuotato='" & ProdNonQuotato & "'" & _
	", ProdDataMod='" & FixDateTime(Now()) & "'" & _
	" WHERE ProdottoID="& ProdottoID
	'Response.Write SQL
	'Response.End
	Connection.Execute SQL 

	'*** Aggiorno List
	If ProdList<>9999 Then
	  SQL = "SELECT ProdottoID FROM CatProdotti WHERE ProdottoID<>"& ProdottoID &" AND SchedaID=" & SchedaID & " ORDER BY ProdList"
	  rs.Open SQL, Connection, adOpenForwardOnly, adLockOptimistic 
	  i = 0
	  Do While Not rs.EOF
		  i = i+ 1
		  If i = ProdList Then i = ProdList+1
		  SQL2 = "UPDATE CatProdotti SET ProdList=" & i & " WHERE ProdottoID=" & rs("ProdottoID")
		  Connection.Execute SQL2
		  rs.MoveNext
	  Loop
	  rs.Close
	End If
	
	If ProdPrezzoScheda = "1" Then
	  'azzero ProdPrezzoScheda per le altre righe prodotto
	  SQL = "UPDATE CatProdotti SET ProdPrezzoScheda='0' WHERE CatProdotti.SchedaID=" & SchedaID & " AND ProdottoID<>" & ProdottoID
	  Connection.Execute SQL
	End If

	'*** Aggiorno dati scheda
	If SchedaID>0 Then CalcolaValoriScheda SchedaID
	ConnectionChiudi()
End If


If errore = 0 Then
'	'Creo file "Ultimo Aggiornamento"
'	FileTxtFolder = "/Pagine/inc/"
'	FileTxtNome = "UltimoAggiornamento.txt"
'	FileTxtTesto = cstr(Now())
'	FileTxtTesto = "<% Const cDataAggiornamento = """ & FileTxtTesto &""" %" & ">"
'	ScriviTesto FileTxtFolder, FileTxtNome, FileTxtTesto, 0
	
	Response.Redirect backpage & "ProdottoID=" & ProdottoID & "#pid" & ProdottoID
End If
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
<!-- #BeginEditable "scripting" --><!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
