<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2
bcliv2 = etiAvanzate
TitoloPagina = etiUnitaMisure
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2

Dim MisureID 
Dim MisTitolo, MisNome, arrMisNome
Dim MisUnita, arrNPar
Dim arrNParTmp,MisNparTmp
Dim MisNpar, MisTipo
Dim SQL, rs
Dim i, i_lang

ReDim MisNome(LangMax)

backpage = "MisureElenco.asp"

MisureID = FixNumInt(Request.Form("MisureID"),0)
CategoriaCOD = Request.Form("CategoriaCOD")
MisTitolo = left(Fixtesto(Request.Form("MisTitolo")),50)
MisUnita = Fixtesto(Request.Form("MisUnita"))
MisTipo = FixNumInt(Request.Form("MisTipo"),1)
MisNPar = FixNumInt(Request.Form("MisNPar"),1)
For i_lang = 1 to LangMax
	If eval("lang"& i_lang)= True Then
		MisNome(i_lang) = fixtesto(Request.Form("MisNome" & suffix(i_lang)))
		If len(MisNome(i_lang))<MisNPar+2 AND i_lang<>LangPred Then 
			MisNome(i_lang) =  fixtesto(Request.Form("MisNome" & suffix(LangPred)))
		End If
		If len(MisNome(i_lang))>0 Then 
		   'MisNome(i_lang) = replace(MisNome(i_lang), "#","|")
		   MisNome(i_lang) = replace(MisNome(i_lang), ",","|")
		   MisNome(i_lang) = replace(MisNome(i_lang), "||","|")
		   If right(MisNome(i_lang),1)="|" Then MisNome(i_lang) = Left(MisNome(i_lang),Len(MisNome(i_lang))-1)
		   MisNome(i_lang) = left(MisNome(i_lang), 250)
	  	End If
	End If
Next


'*** verifica dati
If CategoriaCOD="" OR IsNull(CategoriaCOD) Then CategoriaCOD = 0
'MisUnita = replace(MisUnita, "#","|")
MisUnita = replace(MisUnita, ",","|")
'ATTENZIONE!! Non posso rimuovere i doppi || perchè MisUnità non è obbligatorio
'If right(MisUnita,2)="||" Then MisUnita = Left(MisUnita,Len(MisUnita)-2)	'VERIFICARE!!! considera il caso della cancellazione ultimo parametro + campo nuovo
If right(MisUnita,1)="|" Then MisUnita = Left(MisUnita,Len(MisUnita)-1)
MisUnita = left(MisUnita, 100)

'***conta parametri
If MisureID>0 Then		'azione "modifica"
  arrNPar = split(MisNome(LangPred),"|")
  MisNpar = UBound(arrNPar) + 1
Else			'inserisci
	If MisNPar>20 Then MisNPar = 20
End If

'Response.Write(MisNome(1) & "<br>") 
'Response.Write(MisUnita & "<br>")
'Response.Write(MisNPar & "<br>")
'Response.End
'**DEVO correggere i valori mancanti per MisUnita 
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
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
'*** VERIFICA ERRORI INSERIMENTO
If MisTitolo = "" Then
	errorform "E' necessario attribuire un nome all'Unità di Misura", backpage
End If

'Response.Write(MisNome(LangPred) & "<br>")
'Response.Write(MisureID & "<br>")
'Response.End
If MisNome(LangPred) = "" AND MisureID>0 Then
	errorform "E' necessario inserire <strong>un'etichetta per ciascun parametro di misura</strong>", backpage
End If
For i_lang = 1 to LangMax
	If eval("lang"& i_lang)= True and i_lang<>LangPred Then
		arrNParTmp = split(MisNome(i_lang),"|")
  		MisNparTmp = UBound(arrNParTmp) + 1
		If MisNparTmp<>MisNpar AND MisureID<>"" Then
			errorform "E' stato inserito il numero errato di parametri per la lingua <strong>" & ltxt(i_lang) & "</strong>",backpage
		End If
	End If
Next
If cint(MisTipo)="0" AND azione="modifica" Then
  arrNParTmp = split(MisUnita,"|")
  MisNparTmp = UBound(arrNParTmp) + 1
  If MisNparTmp<>MisNpar Then
	  errorform "Il numero delle unità di misura non coincide con il numero dei parametri",backpage
  End If
End If
If MisNPar>20 Then
	errorform "Il numero di parametri inseriti è eccessivo",backpage
End If
'Response.Write(MisNpar)
'Response.End
If errore = 0 Then
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	If MisureID=0 Then
		SQL = "INSERT INTO CatMisure (MisNome_" & l(LangPred) &") VALUES ('"& MisNome(LangPred) &"')"
		rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
		
		SQL = "SELECT @@identity"
		rs.Open SQL, Connection
		MisureID = rs(0)
		rs.Close
	End If
	
	SQL = "UPDATE CatMisure SET "
	SQL = SQL & " Categoria"& extDB &"='" & CategoriaCOD & "'"
	SQL = SQL & ", MisTitolo='" & MisTitolo & "'"
	SQL = SQL & ", MisUnita='" & MisUnita & "'"
	SQL = SQL & ", MisTipo=" & MisTipo
	SQL = SQL & ", MisNpar=" & MisNpar
	For i_lang = 1 to LangMax
		If eval("lang"& i_lang)= True Then
			SQL = SQL & ", MisNome_" & l(i_lang)& "='" &  MisNome(i_lang)& "'"
		End If
	Next
	SQL = SQL & " WHERE MisureID=" & MisureID
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
End If

Set rs = Nothing
ConnectionChiudi()
If errore = 0 Then
	Response.Redirect "MisureElenco.asp?MisureID=" & MisureID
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
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
